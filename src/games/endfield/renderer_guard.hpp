#pragma once

#include <type_traits>
#include <utility>

#include "../../mods/shader.hpp"
#include "../../mods/swapchain.hpp"
#include "../../utils/settings.hpp"
#include "./menu.hpp"

namespace endfield::renderer {

inline bool IsSupported(reshade::api::device* device) {
  return device->get_api() == reshade::api::device_api::vulkan
         || device->get_api() == reshade::api::device_api::d3d11;
}

inline void OnOverlay(reshade::api::effect_runtime* runtime) {
  if (!IsSupported(runtime->get_device())) return;
  endfield::menu::Draw(runtime);
}

inline void OnInitEffectRuntime(reshade::api::effect_runtime* runtime) {
  reshade::log::message(reshade::log::level::info,
                       IsSupported(runtime->get_device())
                           ? "Endfield addon active for this renderer."
                           : "Endfield addon inactive: this runtime uses a different graphics API.");
}

inline void Configure(renodx::mods::shader::CustomShaders* shaders) {
  // Never select the renderer from DLL presence or an auxiliary probe device.
  for (const auto api : {reshade::api::device_api::d3d9,
                         reshade::api::device_api::d3d10,
                         reshade::api::device_api::d3d11,
                         reshade::api::device_api::d3d12,
                         reshade::api::device_api::opengl,
                         reshade::api::device_api::vulkan}) {
    if (api != reshade::api::device_api::vulkan && api != reshade::api::device_api::d3d11) {
      renodx::mods::swapchain::ignored_device_apis.insert(api);
    }
  }
  renodx::mods::shader::on_create_pipeline_layout =
      [](reshade::api::device* device, std::span<reshade::api::pipeline_layout_param> params) {
        if (!IsSupported(device)) return false;
        if (device->get_api() == reshade::api::device_api::d3d11) return true;
        // Endfield replacements use an offset-zero block. Appending it after
        // native constants both changes that ABI and can exceed the device limit.
        for (const auto& param : params) {
          if (param.type == reshade::api::pipeline_layout_param_type::push_constants) return false;
        }
        return true;
      };
  renodx::mods::shader::on_init_pipeline_layout =
      [](reshade::api::device* device, reshade::api::pipeline_layout,
         std::span<const reshade::api::pipeline_layout_param> params) {
        if (!IsSupported(device)) return false;
        if (device->get_api() == reshade::api::device_api::d3d11) return true;
        bool has_injection = false;
        for (const auto& param : params) {
          if (param.type != reshade::api::pipeline_layout_param_type::push_constants) continue;
          if (has_injection || param.push_constants.binding != 0u
              || param.push_constants.count != renodx::mods::shader::shader_injection_size
              || param.push_constants.visibility != renodx::mods::shader::minimum_constant_buffer_stages) return false;
          has_injection = true;
        }
        // Do not register an injection offset for layouts that were left native.
        return has_injection;
      };
  for (auto& [hash, shader] : *shaders) {
    // DXBC and SPIR-V must never enter the other API's replacement registry.
    const auto api = ((shader.code_by_device.contains(reshade::api::device_api::d3d11)
                      || (shader.code.size() >= 4u && shader.code[0] == 'D'
                          && shader.code[1] == 'X' && shader.code[2] == 'B' && shader.code[3] == 'C'))
                         ? reshade::api::device_api::d3d11
                         : reshade::api::device_api::vulkan);
    if (!shader.code.empty()) {
      shader.code_by_device.emplace(api, shader.code);
      shader.code = {};
    }
    shader.on_replace = [api, callback = std::move(shader.on_replace)](auto* cmd_list) {
      return cmd_list->get_device()->get_api() == api && (!callback || callback(cmd_list));
    };
    shader.on_inject = [api, callback = std::move(shader.on_inject)](auto* cmd_list) {
      return cmd_list->get_device()->get_api() == api && (!callback || callback(cmd_list));
    };
    if (shader.on_draw) {
      shader.on_draw = [api, callback = std::move(shader.on_draw)](auto* cmd_list) {
        // A foreign API must still execute the original game draw.
        return cmd_list->get_device()->get_api() != api || callback(cmd_list);
      };
    }
    if (shader.on_drawn) {
      shader.on_drawn = [api, callback = std::move(shader.on_drawn)](auto* cmd_list) {
        if (cmd_list->get_device()->get_api() == api) callback(cmd_list);
      };
    }
  }
}

// Auxiliary devices using unsupported APIs must not initialize module state.
template <auto Callback> struct FilterEvent;
template <typename Result, typename First, typename... Args,
          Result (*Callback)(First, Args...)>
struct FilterEvent<Callback> {
  static Result Invoke(First first, Args... args) {
    reshade::api::device* device;
    if constexpr (std::is_same_v<First, reshade::api::device*>) {
      device = first;
    } else {
      device = first->get_device();
    }
    if (!IsSupported(device)) return Result();
    return Callback(first, args...);
  }
};

template <reshade::addon_event Event, auto Callback>
inline void UseEvent(DWORD reason) {
  if (reason == DLL_PROCESS_ATTACH) {
    reshade::unregister_event<Event>(Callback);
    reshade::register_event<Event>(FilterEvent<Callback>::Invoke);
  } else if (reason == DLL_PROCESS_DETACH) {
    reshade::unregister_event<Event>(FilterEvent<Callback>::Invoke);
  }
}

inline void UseRuntimeEvents(DWORD reason) {
  using namespace renodx::mods;
  UseEvent<reshade::addon_event::init_device, shader::OnInitDevice>(reason);
  UseEvent<reshade::addon_event::destroy_device, shader::OnDestroyDevice>(reason);
  UseEvent<reshade::addon_event::init_pipeline_layout, shader::OnInitPipelineLayout>(reason);
  UseEvent<reshade::addon_event::destroy_pipeline_layout, shader::OnDestroyPipelineLayout>(reason);
  if (shader::use_pipeline_layout_cloning) {
    UseEvent<reshade::addon_event::push_constants, shader::OnPushConstants>(reason);
    UseEvent<reshade::addon_event::push_descriptors, shader::OnPushDescriptors>(reason);
    UseEvent<reshade::addon_event::bind_descriptor_tables, shader::OnBindDescriptorTables>(reason);
  } else {
    UseEvent<reshade::addon_event::create_pipeline_layout, shader::OnCreatePipelineLayout>(reason);
  }
  if (shader::using_counted_shaders || shader::push_injections_on_present) {
    UseEvent<reshade::addon_event::present, shader::OnPresent>(reason);
  }
  UseEvent<reshade::addon_event::init_device, swapchain::OnInitDevice>(reason);
  UseEvent<reshade::addon_event::destroy_device, swapchain::OnDestroyDevice>(reason);
  UseEvent<reshade::addon_event::init_swapchain, swapchain::OnInitSwapchain>(reason);
  UseEvent<reshade::addon_event::destroy_swapchain, swapchain::OnDestroySwapchain>(reason);
  UseEvent<reshade::addon_event::present, swapchain::OnPresent>(reason);
  UseEvent<reshade::addon_event::set_fullscreen_state, swapchain::OnSetFullscreenState>(reason);
}

inline void UseOverlay(DWORD reason) {
  if (reason == DLL_PROCESS_ATTACH) {
    reshade::unregister_overlay(renodx::utils::settings::overlay_title.c_str(),
                               renodx::utils::settings::OnRegisterOverlay);
    reshade::register_overlay(renodx::utils::settings::overlay_title.c_str(), OnOverlay);
    reshade::register_event<reshade::addon_event::init_effect_runtime>(OnInitEffectRuntime);
  } else if (reason == DLL_PROCESS_DETACH) {
    reshade::unregister_overlay(renodx::utils::settings::overlay_title.c_str(), OnOverlay);
    reshade::unregister_event<reshade::addon_event::init_effect_runtime>(OnInitEffectRuntime);
  }
}

}  // namespace endfield::renderer
