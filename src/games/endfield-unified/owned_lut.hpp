#pragma once

#include <d3d11.h>
#include <wrl/client.h>
#include <algorithm>
#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <shared_mutex>
#include <span>
#include <sstream>
#include <tuple>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

#include <embed/shaders.h>
#include <include/reshade.hpp>
#pragma include_alias("vk_platform.h", "deps/glad/target/include/vk_platform.h")
#include <deps/glad/target/include/glad/vulkan.h>
#pragma include_alias("vk_platform.h", "vk_platform.h")
#include "../../mods/shader.hpp"
#include "../../utils/render.hpp"
#include "../../utils/resource.hpp"
#include "../../utils/state.hpp"
#include "../../utils/swapchain.hpp"
#include "performance.hpp"
#include "shared.h"
#include "ui/hud_texture_bindings.hpp"

namespace endfield::owned_lut {

static ShaderInjectData* settings = nullptr;
static thread_local bool internal_work = false;

struct Entry {
  reshade::api::resource original = {};
  reshade::api::resource cache = {};
  reshade::api::resource output = {};
  reshade::api::resource_view cache_uav = {};
  reshade::api::resource_view cache_srv = {};
  reshade::api::resource_view output_uav = {};
  reshade::api::resource_view output_srv = {};
  uint32_t width = 0;
  uint32_t height = 0;
  bool captured = false;
  bool submitted = false;
  bool ready = false;
  bool retired = false;
  uint64_t retire_fence = 0;
  std::array<float, 11> parameters = {};
  renodx::utils::render::RenderPass pass;
  VkQueryPool capture_query = VK_NULL_HANDLE;
  VkEvent capture_initialized = VK_NULL_HANDLE;
  PFN_vkDestroyEvent destroy_event = nullptr;
  uint64_t applied_capture_timestamp = 0;

  void Destroy(reshade::api::device* device) {
    if (capture_query != VK_NULL_HANDLE) {
      // The native device dispatch lookup is already removed during teardown.
      device->destroy_query_heap({reinterpret_cast<uint64_t>(capture_query)});
    }
    if (capture_initialized != VK_NULL_HANDLE) {
      destroy_event(reinterpret_cast<VkDevice>(device->get_native()), capture_initialized, nullptr);
    }
    pass.DestroyAll(device);
    for (const auto view : {cache_uav, cache_srv, output_uav, output_srv}) {
      if (view.handle != 0) device->destroy_resource_view(view);
    }
    for (const auto resource : {cache, output}) {
      if (resource.handle != 0) device->destroy_resource(resource);
    }
  }
};

struct __declspec(uuid("0aa778ac-7570-47da-9bb7-21c3ecf948f6")) DeviceData {
  std::shared_mutex mutex;
  std::unordered_map<uint64_t, std::shared_ptr<Entry>> entries;
  std::unordered_map<uint64_t, uint64_t> aliases;
  std::unordered_set<uint64_t> inspected_targets;
  std::vector<std::shared_ptr<Entry>> retired;
  // Immutable descriptor sets are specific to a layout AND a LUT view.
  std::map<std::tuple<uint64_t, uint64_t, uint32_t>, reshade::api::descriptor_table> tables;
  struct RetiredTable {
    reshade::api::descriptor_table table;
    uint64_t fence = 0;
  };
  std::vector<RetiredTable> retired_tables;
  reshade::api::command_queue* capture_queue = nullptr;
  reshade::api::fence fence = {};
  uint64_t fence_value = 0;
  bool failed = false;
  bool missing_view_reported = false;
  reshade::api::resource fallback_cache = {};
  reshade::api::resource_view fallback_uav = {};
  PFN_vkCreateQueryPool create_query_pool = nullptr;
  PFN_vkCreateEvent create_event = nullptr;
  PFN_vkDestroyEvent destroy_event = nullptr;
  PFN_vkGetEventStatus get_event_status = nullptr;
  PFN_vkGetQueryPoolResults get_query_pool_results = nullptr;
  PFN_vkCmdResetQueryPool reset_query_pool = nullptr;
  PFN_vkCmdWriteTimestamp write_timestamp = nullptr;
  PFN_vkCmdSetEvent set_event = nullptr;
  ShaderInjectData settings_snapshot = {};
  uint64_t present_generation = 0;
  uint64_t updated_generation = 0;
};

struct __declspec(uuid("4ca9a5a0-fc54-49b6-8b63-c640a69195cd")) CommandData {
  std::vector<std::shared_ptr<Entry>> captures;
  Microsoft::WRL::ComPtr<ID3D11UnorderedAccessView> previous_uav;
  bool restore_uav = false;
  std::shared_ptr<Entry> pending_capture;
  Microsoft::WRL::ComPtr<ID3D11ShaderResourceView> previous_lut;
  bool restore_lut = false;
};

static CommandData* GetCommandData(reshade::api::command_list* cmd) {
  auto* data = cmd->get_private_data<CommandData>();
  if (data == nullptr) {
    data = cmd->create_private_data<CommandData>();
  }
  return data;
}

static reshade::api::resource CanonicalResource(reshade::api::device* device,
                                                reshade::api::resource_view view) {
  auto resource = device->get_resource_from_view(view);
  renodx::utils::resource::GetResourceInfo(resource, [&](const auto& info) {
    if (info.is_clone) resource = info.fallback;
  });
  return resource;
}

static void OnInitDevice(reshade::api::device* device) {
  if (device->get_api() != reshade::api::device_api::vulkan
      && device->get_api() != reshade::api::device_api::d3d11) return;
  auto* data = device->create_private_data<DeviceData>();
  if (!device->create_fence(0, reshade::api::fence_flags::none, &data->fence)) {
    data->failed = true;
    reshade::log::message(reshade::log::level::error, "Endfield LUT: retirement fence unavailable.");
  }
  auto* shader_data = renodx::utils::data::Get<renodx::mods::shader::DeviceData>(device);
  if (device->get_api() == reshade::api::device_api::d3d11) {
    // Vulkan-only custom views use register spaces unsupported by D3D11.
    auto& ranges = shader_data->injected_descriptor_range_groups[0];
    std::erase_if(ranges, [](const auto& range) { return range.dx_register_space != 0; });
    uint32_t offset = 0;
    for (auto& range : ranges) {
      range.binding = offset;
      offset += range.count;
    }
    shader_data->injected_descriptor_params.resize(1);
    auto& param = shader_data->injected_descriptor_params[0];
    param.type = reshade::api::pipeline_layout_param_type::push_descriptors_with_ranges;
    param.descriptor_table = {static_cast<uint32_t>(ranges.size()), ranges.data()};
    return;
  }
  // DX11 t15/u1 use space zero. Vulkan's native sets must retain their original
  // layouts; its addon resources live exclusively in set four. Shader API
  // gating alone does not exclude foreign views from the core layout merger.
  shader_data->injected_descriptor_range_groups[0].clear();
  shader_data->injected_descriptor_params[0].descriptor_table = {0u, nullptr};
  const auto get_proc = reinterpret_cast<PFN_vkGetDeviceProcAddr>(
      GetProcAddress(reshade::internal::get_reshade_module_handle(), "vkGetDeviceProcAddr"));
  const auto native_device = reinterpret_cast<VkDevice>(device->get_native());
  if (get_proc != nullptr) {
    data->create_query_pool = reinterpret_cast<PFN_vkCreateQueryPool>(get_proc(native_device, "vkCreateQueryPool"));
    data->create_event = reinterpret_cast<PFN_vkCreateEvent>(get_proc(native_device, "vkCreateEvent"));
    data->destroy_event = reinterpret_cast<PFN_vkDestroyEvent>(get_proc(native_device, "vkDestroyEvent"));
    data->get_event_status = reinterpret_cast<PFN_vkGetEventStatus>(get_proc(native_device, "vkGetEventStatus"));
    data->get_query_pool_results = reinterpret_cast<PFN_vkGetQueryPoolResults>(get_proc(native_device, "vkGetQueryPoolResults"));
    data->reset_query_pool = reinterpret_cast<PFN_vkCmdResetQueryPool>(get_proc(native_device, "vkCmdResetQueryPool"));
    data->write_timestamp = reinterpret_cast<PFN_vkCmdWriteTimestamp>(get_proc(native_device, "vkCmdWriteTimestamp"));
    data->set_event = reinterpret_cast<PFN_vkCmdSetEvent>(get_proc(native_device, "vkCmdSetEvent"));
  }
  if (data->create_query_pool == nullptr
      || data->create_event == nullptr || data->destroy_event == nullptr || data->get_event_status == nullptr
      || data->get_query_pool_results == nullptr || data->reset_query_pool == nullptr
      || data->write_timestamp == nullptr || data->set_event == nullptr) {
    data->failed = true;
    reshade::log::message(reshade::log::level::error, "Endfield LUT: capture completion queries unavailable.");
  }
  // The shared fast path intentionally freezes a shader's views on first use.
  // Endfield's LUTs change with scenes, so this game uses one immutable set per
  // view/layout instead of mutating a set referenced by recorded commands.
  for (auto& [hash, shader] : renodx::mods::shader::custom_shaders) {
    if (shader.views.size() != 1 || shader.views[0].space != 4
        || (shader.views[0].slot != 15 && hash != 0xE49A4F8Cu)) continue;
    auto& plan = shader_data->vulkan_binding_slots[shader.binding_slot];
    plan->bind = [hash](reshade::api::command_list* cmd, reshade::api::pipeline_layout layout,
                        reshade::api::shader_stage stages) {
      const auto& binding = renodx::mods::shader::custom_shaders.at(hash).views[0];
      const auto view = binding.get_view(cmd);
      auto* device = cmd->get_device();
      auto* data = device->get_private_data<DeviceData>();
      const std::unique_lock lock(data->mutex);
      if (view.handle == 0) {
        if (!data->missing_view_reported) {
          data->missing_view_reported = true;
          std::stringstream message;
          message << "Endfield LUT: missing texture for shader 0x" << std::hex << hash
                  << "; replacement draw skipped.";
          reshade::log::message(reshade::log::level::error, message.str().c_str());
        }
        return false;
      }
      const auto key = std::make_tuple(layout.handle, view.handle, binding.slot);
      auto it = data->tables.find(key);
      if (it == data->tables.end()) {
        reshade::api::descriptor_table table = {};
        if (!device->allocate_descriptor_table(layout, 4, &table)) return false;
        const reshade::api::descriptor_table_update update = {
            .table = table, .binding = binding.slot, .count = 1, .type = binding.type, .descriptors = &view};
        device->update_descriptor_tables(1, &update);
        it = data->tables.emplace(key, table).first;
      }
      cmd->bind_descriptor_tables(stages, layout, 4, 1, &it->second);
      if (hash == 0xE49A4F8Cu) {
        // Capture only a cache actually bound for the builder. The original
        // render target may no longer be tracked when the pass ends.
        for (const auto& [resource, entry] : data->entries) {
          if (entry->cache_uav == view) {
            GetCommandData(cmd)->pending_capture = entry;
            break;
          }
        }
      }
      return true;
    };
  }
}

static void OnInitCommandList(reshade::api::command_list* cmd) {
  if (cmd->get_device()->get_private_data<DeviceData>() != nullptr) cmd->create_private_data<CommandData>();
}

static void OnInitSwapchain(reshade::api::swapchain* swapchain, bool) {
  auto* device = swapchain->get_device();
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const std::unique_lock lock(data->mutex);
  if (data->fallback_uav.handle != 0) return;
  internal_work = true;
  if (device->create_resource(reshade::api::resource_desc(1, 1, 1, 1,
                                                          reshade::api::format::r32g32b32a32_float, 1, reshade::api::memory_heap::gpu_only,
                                                          reshade::api::resource_usage::unordered_access),
                              nullptr,
                              reshade::api::resource_usage::unordered_access, &data->fallback_cache)) {
    device->create_resource_view(data->fallback_cache, reshade::api::resource_usage::unordered_access,
                                 reshade::api::resource_view_desc(reshade::api::resource_view_type::texture_2d,
                                                                  reshade::api::format::r32g32b32a32_float, 0, 1, 0, 1),
                                 &data->fallback_uav);
  }
  internal_work = false;
}

static void OnResetCommandList(reshade::api::command_list* cmd) {
  if (auto* data = cmd->get_private_data<CommandData>(); data != nullptr) {
    data->captures.clear();
    data->pending_capture.reset();
  }
}

static void OnDestroyCommandList(reshade::api::command_list* cmd) {
  if (cmd->get_private_data<CommandData>() != nullptr) cmd->destroy_private_data<CommandData>();
}

// Called before Vulkan enters the render pass. D3D11 has no render-pass scope.
static void PrepareTarget(reshade::api::command_list* cmd, uint32_t count,
                          const reshade::api::resource_view* targets) {
  if (internal_work || count != 1 || targets == nullptr || targets[0].handle == 0) return;
  auto* device = cmd->get_device();
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const std::unique_lock lock(data->mutex);
  if (data->failed || !data->inspected_targets.insert(targets[0].handle).second) return;
  const auto target_resource = device->get_resource_from_view(targets[0]);
  const auto desc = device->get_resource_desc(target_resource);
  // This only prepares storage. The exact builder hash authorizes capture/use.
  if (desc.type != reshade::api::resource_type::texture_2d || desc.texture.samples != 1
      || desc.texture.depth_or_layers != 1 || desc.texture.levels != 1
      || desc.texture.height < 16 || desc.texture.height > 64
      || (desc.texture.height & (desc.texture.height - 1)) != 0
      || desc.texture.width != desc.texture.height * desc.texture.height) return;
  if (desc.texture.format != reshade::api::format::r16g16b16a16_float
      && desc.texture.format != reshade::api::format::r32g32b32a32_float) return;
  const auto original = CanonicalResource(device, targets[0]);
  if (data->failed || data->entries.contains(original.handle)) return;
  endfield::performance::Scope performance_scope(endfield::performance::Metric::LUT_TRACKING);
  internal_work = true;
  auto entry = std::make_shared<Entry>();
  entry->original = original;
  entry->width = desc.texture.width;
  entry->height = desc.texture.height;
  const auto cache_desc = reshade::api::resource_desc(entry->width, entry->height, 1, 1,
                                                      reshade::api::format::r32g32b32a32_float, 1, reshade::api::memory_heap::gpu_only,
                                                      reshade::api::resource_usage::unordered_access | reshade::api::resource_usage::shader_resource);
  const auto output_desc = reshade::api::resource_desc(entry->width, entry->height, 1, 1,
                                                       desc.texture.format, 1, reshade::api::memory_heap::gpu_only,
                                                       reshade::api::resource_usage::unordered_access | reshade::api::resource_usage::shader_resource);
  const auto make_view = [&](reshade::api::resource resource, reshade::api::format format,
                             reshade::api::resource_usage usage, reshade::api::resource_view* view) {
    return device->create_resource_view(resource, usage,
                                        reshade::api::resource_view_desc(reshade::api::resource_view_type::texture_2d, format, 0, 1, 0, 1), view);
  };
  bool ok = device->create_resource(cache_desc, nullptr, reshade::api::resource_usage::unordered_access, &entry->cache)
                  && device->create_resource(output_desc, nullptr, reshade::api::resource_usage::shader_resource, &entry->output)
                  && make_view(entry->cache, cache_desc.texture.format, reshade::api::resource_usage::unordered_access, &entry->cache_uav)
                  && make_view(entry->cache, cache_desc.texture.format, reshade::api::resource_usage::shader_resource, &entry->cache_srv)
                  && make_view(entry->output, output_desc.texture.format, reshade::api::resource_usage::unordered_access, &entry->output_uav)
                  && make_view(entry->output, output_desc.texture.format, reshade::api::resource_usage::shader_resource, &entry->output_srv);
  if (ok && device->get_api() == reshade::api::device_api::vulkan) {
    entry->destroy_event = data->destroy_event;
    const VkQueryPoolCreateInfo query_info = {.sType = VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO,
                                             .queryType = VK_QUERY_TYPE_TIMESTAMP, .queryCount = 1u};
    const VkEventCreateInfo event_info = {.sType = VK_STRUCTURE_TYPE_EVENT_CREATE_INFO};
    ok = data->create_query_pool(reinterpret_cast<VkDevice>(device->get_native()), &query_info, nullptr,
                                &entry->capture_query) == VK_SUCCESS
         && data->create_event(reinterpret_cast<VkDevice>(device->get_native()), &event_info, nullptr,
                               &entry->capture_initialized) == VK_SUCCESS;
  }
  if (ok) {
    entry->pass.shader_resource_slots.views = {entry->cache_srv};
    entry->pass.unordered_access_slots.views = {entry->output_uav};
    entry->pass.pipeline_subobjects.compute_shader = (device->get_api() == reshade::api::device_api::vulkan
                                                          ? __lut_rebuild_vk
                                                          : __lut_rebuild_dx11);
    entry->pass.dispatch_group_counts = {(entry->width + 7) / 8, (entry->height + 7) / 8, 1u};
    data->entries.emplace(original.handle, std::move(entry));
    if (target_resource.handle != original.handle) data->aliases[target_resource.handle] = original.handle;
  } else {
    entry->Destroy(device);
    data->failed = true;
    reshade::log::message(reshade::log::level::error, "Endfield LUT: cache allocation failed; keeping the game LUT.");
  }
  internal_work = false;
}

static void OnBindTargets(reshade::api::command_list* cmd, uint32_t count,
                          const reshade::api::resource_view* targets, reshade::api::resource_view) {
  if (cmd->get_device()->get_api() == reshade::api::device_api::d3d11) PrepareTarget(cmd, count, targets);
}

static std::shared_ptr<Entry> GetBuilderEntry(reshade::api::command_list* cmd) {
  const auto* state = renodx::utils::data::Get<renodx::utils::swapchain::CommandListData>(cmd);
  auto* data = cmd->get_device()->get_private_data<DeviceData>();
  if (data == nullptr || state == nullptr || state->current_render_targets.size() != 1) return {};
  const auto resource = CanonicalResource(cmd->get_device(), state->current_render_targets[0]);
  const std::shared_lock lock(data->mutex);
  const auto found = data->entries.find(resource.handle);
  return found == data->entries.end() ? nullptr : found->second;
}

static void OnBeginRenderPass(reshade::api::command_list* cmd, uint32_t count,
                              const reshade::api::render_pass_render_target_desc* targets,
                              const reshade::api::render_pass_depth_stencil_desc*) {
  if (count != 1 || targets == nullptr || internal_work) return;
  PrepareTarget(cmd, count, &targets[0].view);
}

static void OnBuilderDrawn(reshade::api::command_list* cmd) {
  auto* command = cmd->get_private_data<CommandData>();
  if (command == nullptr) return;
  auto entry = std::exchange(command->pending_capture, {});
  if (command->restore_uav) {
    auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd->get_native());
    auto* previous = command->previous_uav.Get();
    context->OMSetRenderTargetsAndUnorderedAccessViews(D3D11_KEEP_RENDER_TARGETS_AND_DEPTH_STENCIL,
                                                       nullptr, nullptr, 1, 1, &previous, nullptr);
    command->previous_uav.Reset();
    command->restore_uav = false;
  }
  if (!entry) return;
  auto* data = cmd->get_device()->get_private_data<DeviceData>();
  const std::unique_lock lock(data->mutex);
  entry->captured = true;
  entry->ready = false;
  if (cmd->get_device()->get_api() == reshade::api::device_api::d3d11
      && reinterpret_cast<ID3D11DeviceContext*>(cmd->get_native())->GetType() == D3D11_DEVICE_CONTEXT_IMMEDIATE) {
    entry->submitted = true;
    return;
  }
  if (std::find(command->captures.begin(), command->captures.end(), entry) == command->captures.end()) {
    command->captures.push_back(std::move(entry));
  }
}

static void OnExecuteSecondary(reshade::api::command_list* cmd, reshade::api::command_list* secondary) {
  auto* source = secondary->get_private_data<CommandData>();
  auto* target = cmd->get_private_data<CommandData>();
  if (source == nullptr || target == nullptr) return;
  if (cmd->get_device()->get_api() == reshade::api::device_api::d3d11
      && reinterpret_cast<ID3D11DeviceContext*>(cmd->get_native())->GetType() == D3D11_DEVICE_CONTEXT_IMMEDIATE) {
    auto* data = cmd->get_device()->get_private_data<DeviceData>();
    const std::unique_lock lock(data->mutex);
    for (const auto& entry : source->captures) {
      if (!entry->retired) {
        entry->submitted = true;
        entry->ready = false;
      }
    }
    return;
  }
  for (const auto& entry : source->captures) {
    if (std::find(target->captures.begin(), target->captures.end(), entry) == target->captures.end()) {
      target->captures.push_back(entry);
    }
  }
}

static void OnCloseCommandList(reshade::api::command_list* cmd) {
  if (internal_work || cmd->get_device()->get_api() != reshade::api::device_api::vulkan) return;
  const auto* command = cmd->get_private_data<CommandData>();
  if (command == nullptr || command->captures.empty()) return;
  auto* data = cmd->get_device()->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const std::shared_lock lock(data->mutex);
  const auto native_command = reinterpret_cast<VkCommandBuffer>(cmd->get_native());
  // Closing the list is outside its render passes, where query reset is legal.
  for (const auto& entry : command->captures) {
    if (entry->retired) continue;
    data->reset_query_pool(native_command, entry->capture_query, 0u, 1u);
    data->write_timestamp(native_command, VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT, entry->capture_query, 0u);
    data->set_event(native_command, entry->capture_initialized, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT);
  }
}

static void OnDestroyResource(reshade::api::device* device, reshade::api::resource resource) {
  if (internal_work) return;
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const std::unique_lock lock(data->mutex);
  data->aliases.erase(resource.handle);
  if (const auto it = data->entries.find(resource.handle); it != data->entries.end()) {
    it->second->retired = true;
    data->retired.push_back(it->second);
    data->entries.erase(it);
  }
}

static void OnDestroyView(reshade::api::device* device, reshade::api::resource_view view) {
  if (internal_work) return;
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const std::unique_lock lock(data->mutex);
  data->inspected_targets.erase(view.handle);
  std::erase_if(data->tables, [&](const auto& pair) {
    if (std::get<1>(pair.first) != view.handle) return false;
    data->retired_tables.push_back({.table = pair.second});
    return true;
  });
}

static void OnBarrier(reshade::api::command_list* cmd, uint32_t count,
                      const reshade::api::resource* resources, const reshade::api::resource_usage* before,
                      const reshade::api::resource_usage* after) {
  if (internal_work || cmd->get_device()->get_api() != reshade::api::device_api::vulkan) return;
  auto* data = cmd->get_device()->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const std::shared_lock lock(data->mutex);
  if (data->entries.empty()) return;
  endfield::performance::Scope performance_scope(endfield::performance::Metric::LUT_TRACKING);
  for (uint32_t i = 0; i < count; ++i) {
    if (before[i] == after[i]) continue;
    auto original = resources[i];
    if (const auto alias = data->aliases.find(original.handle); alias != data->aliases.end()) original.handle = alias->second;
    if (const auto it = data->entries.find(original.handle); it != data->entries.end()) {
      // Follow the game's LUT write dependencies, including repeated rebuilds
      // before presentation. The cache remains GENERAL outside regeneration.
      cmd->barrier(it->second->cache, reshade::api::resource_usage::unordered_access,
                   reshade::api::resource_usage::unordered_access);
    }
  }
}

static void UpdateLuts(reshade::api::command_queue* queue) {
  auto* device = queue->get_device();
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr || internal_work) return;
  const std::unique_lock lock(data->mutex);
  if (data->failed || data->present_generation == 0 || data->updated_generation == data->present_generation
      || (data->capture_queue != nullptr && data->capture_queue != queue)) return;
  data->updated_generation = data->present_generation;
  internal_work = true;
  const auto completed = device->get_completed_fence_value(data->fence);
  std::erase_if(data->retired_tables, [&](const auto& retired) {
    if (retired.fence == 0 || completed < retired.fence) return false;
    device->free_descriptor_table(retired.table);
    return true;
  });
  std::erase_if(data->retired, [&](const auto& entry) {
    if (entry->retire_fence == 0 || completed < entry->retire_fence) return false;
    std::erase_if(data->tables, [&](const auto& pair) {
      if (std::get<1>(pair.first) != entry->cache_uav.handle
          && std::get<1>(pair.first) != entry->output_srv.handle) return false;
      device->free_descriptor_table(pair.second);
      return true;
    });
    entry->Destroy(device);
    return true;
  });
  // Only parameters consumed by the builder. HUD clocks/random values must not dirty the LUT.
  const ShaderInjectData snapshot = data->settings_snapshot;
  const std::array parameters = {snapshot.tone_map_type, snapshot.peak_white_nits, snapshot.diffuse_white_nits,
                                 snapshot.tone_map_exposure, snapshot.tone_map_highlights, snapshot.tone_map_shadows,
                                 snapshot.tone_map_contrast, snapshot.tone_map_saturation, snapshot.tone_map_highlight_saturation,
                                 snapshot.tone_map_dechroma, snapshot.tone_map_flare};
  bool work = false;
  auto* cmd = queue->get_immediate_command_list();
  for (auto& [resource, entry] : data->entries) {
    if (!entry->submitted || !entry->captured) continue;
    uint64_t capture_timestamp = 0;
    if (device->get_api() == reshade::api::device_api::vulkan) {
      // The event prevents querying a pool before its first GPU reset/write.
      // Later timestamp changes also detect repeated builder executions.
      const auto native_device = reinterpret_cast<VkDevice>(device->get_native());
      if (data->get_event_status(native_device, entry->capture_initialized) != VK_EVENT_SET
          || data->get_query_pool_results(native_device, entry->capture_query, 0u, 1u,
                                          sizeof(capture_timestamp), &capture_timestamp, sizeof(capture_timestamp),
                                          VK_QUERY_RESULT_64_BIT) != VK_SUCCESS) continue;
    }
    if (entry->ready && entry->parameters == parameters
        && entry->applied_capture_timestamp == capture_timestamp) continue;
    endfield::performance::Scope performance_scope(endfield::performance::Metric::LUT_REBUILD);
    const std::array resources = {entry->cache, entry->output};
    const std::array before = {reshade::api::resource_usage::unordered_access, reshade::api::resource_usage::shader_resource};
    const std::array after = {reshade::api::resource_usage::shader_resource, reshade::api::resource_usage::unordered_access};
    cmd->barrier(2, resources.data(), before.data(), after.data());
    entry->pass.push_constants[{.slot = 13u, .space = 0u}] =
        std::span<const float>(reinterpret_cast<const float*>(&snapshot), sizeof(snapshot) / sizeof(float));
    const bool ok = entry->pass.Render(cmd);
    entry->pass.push_constants.clear();  // Do not retain the stack snapshot after recording.
    cmd->barrier(entry->output, reshade::api::resource_usage::unordered_access, reshade::api::resource_usage::shader_resource);
    // Make compute reads complete before a later builder overwrites the cache.
    cmd->barrier(entry->cache, reshade::api::resource_usage::shader_resource, reshade::api::resource_usage::unordered_access);
    entry->ready = ok;
    entry->parameters = parameters;
    entry->applied_capture_timestamp = capture_timestamp;
    work = true;
  }
  if (work) queue->flush_immediate_command_list();
  if (std::any_of(data->retired.begin(), data->retired.end(), [](const auto& entry) { return entry->retire_fence == 0; })
      || std::any_of(data->retired_tables.begin(), data->retired_tables.end(), [](const auto& entry) { return entry.fence == 0; })) {
    if (queue->signal(data->fence, ++data->fence_value)) {
      for (auto& entry : data->retired) {
        if (entry->retire_fence == 0) entry->retire_fence = data->fence_value;
      }
      for (auto& entry : data->retired_tables) {
        if (entry.fence == 0) entry.fence = data->fence_value;
      }
    }
  }
  internal_work = false;
}

static void OnPresent(reshade::api::command_queue* queue, reshade::api::swapchain*,
                      const reshade::api::rect*, const reshade::api::rect*, uint32_t, const reshade::api::rect*) {
  auto* device = queue->get_device();
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr || settings == nullptr || internal_work) return;
  std::unique_lock lock(data->mutex);
  data->settings_snapshot = *settings;
  ++data->present_generation;
  lock.unlock();
  if (device->get_api() == reshade::api::device_api::d3d11) UpdateLuts(queue);
}

static void OnExecuteCommandList(reshade::api::command_queue* queue, reshade::api::command_list* cmd) {
  if (internal_work) return;
  // ReShade holds this queue's submission lock. The immediate LUT work is
  // flushed ahead of this batch, after all previously submitted game work.
  if (queue->get_device()->get_api() == reshade::api::device_api::vulkan) UpdateLuts(queue);
  auto* command = cmd->get_private_data<CommandData>();
  auto* data = queue->get_device()->get_private_data<DeviceData>();
  if (data == nullptr || command == nullptr || command->captures.empty()) return;
  const std::unique_lock lock(data->mutex);
  if (data->capture_queue != nullptr && data->capture_queue != queue) {
    data->failed = true;
    reshade::log::message(reshade::log::level::error, "Endfield LUT: multiple builder queues; live regeneration disabled.");
    return;
  }
  data->capture_queue = queue;
  for (const auto& entry : command->captures) {
    if (!entry->retired) {
      entry->submitted = true;
      entry->ready = false;
    }
  }
}

static void OnDestroyDevice(reshade::api::device* device) {
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr) return;
  internal_work = true;
  for (const auto& [key, table] : data->tables) device->free_descriptor_table(table);
  for (const auto& retired : data->retired_tables) device->free_descriptor_table(retired.table);
  for (auto& [resource, entry] : data->entries) entry->Destroy(device);
  for (auto& entry : data->retired) entry->Destroy(device);
  if (data->fallback_uav.handle != 0) device->destroy_resource_view(data->fallback_uav);
  if (data->fallback_cache.handle != 0) device->destroy_resource(data->fallback_cache);
  if (data->fence.handle != 0) device->destroy_fence(data->fence);
  device->destroy_private_data<DeviceData>();
  internal_work = false;
}

static void Configure(renodx::mods::shader::CustomShaders* shaders, ShaderInjectData* injection) {
  settings = injection;
  for (const uint32_t hash : {0xE49A4F8Cu, 0xB0D85D93u}) {
    auto& shader = shaders->at(hash);
    shader.on_replace = [](reshade::api::command_list* cmd) {
      auto* data = cmd->get_device()->get_private_data<DeviceData>();
      if (GetBuilderEntry(cmd) == nullptr && (data == nullptr || data->fallback_uav.handle == 0)) return false;
      if (cmd->get_device()->get_api() == reshade::api::device_api::d3d11) {
        auto* command = GetCommandData(cmd);
        auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd->get_native());
        context->OMGetRenderTargetsAndUnorderedAccessViews(0, nullptr, nullptr, 1, 1,
                                                           command->previous_uav.ReleaseAndGetAddressOf());
        command->restore_uav = true;
      }
      return true;
    };
    shader.views.push_back({
        .type = reshade::api::descriptor_type::texture_unordered_access_view,
        .slot = 1u,
        .space = (hash == 0xE49A4F8Cu ? 4u : 0u),
        .get_view = [](reshade::api::command_list* cmd) {
          const auto entry = GetBuilderEntry(cmd);
          auto* data = cmd->get_device()->get_private_data<DeviceData>();
          if (entry && cmd->get_device()->get_api() == reshade::api::device_api::d3d11) {
            const std::unique_lock lock(data->mutex);
            GetCommandData(cmd)->pending_capture = entry;
          }
          return entry ? entry->cache_uav : (data != nullptr ? data->fallback_uav : reshade::api::resource_view{});
        },
    });
    // Vulkan capture is complete at the render-pass boundary. D3D11 also needs
    // its pixel UAV restored immediately after the builder draw.
    if (hash == 0xB0D85D93u) {
      shader.on_drawn = OnBuilderDrawn;
    }
  }
  struct Binding {
    uint32_t hash, slot, space;
  };
  static constexpr Binding bindings[] = {
#include "lut_bindings.h"
  };
  for (const auto binding : bindings) {
    auto& shader = shaders->at(binding.hash);
    shader.views.push_back({
        .type = reshade::api::descriptor_type::texture_shader_resource_view,
        .slot = 15u,
        .space = (binding.space != 0 ? 4u : 0u),
        .get_view = [binding](reshade::api::command_list* cmd) {
          endfield::performance::Scope performance_scope(endfield::performance::Metric::LUT_BINDINGS);
          // Vulkan LUTs use set 3 (DX11 uses space 0). The shared Endfield
          // texture tracker also resolves regular descriptor sets, while the
          // state utility alone only resolves directly pushed descriptors.
          auto view = (binding.hash == 0x540B0980u
                           ? renodx::utils::state::GetBoundResourceView(
                                 cmd, reshade::api::shader_stage::compute,
                                 reshade::api::descriptor_type::texture_shader_resource_view, binding.slot, 0u)
                           : endfield::hud::GetBoundTexture(cmd, binding.slot));
          const auto clone = renodx::utils::resource::upgrade::GetResourceViewClone(view, {.allow_create = false});
          if (clone.handle != 0) view = clone;
          auto* data = cmd->get_device()->get_private_data<DeviceData>();
          if (data == nullptr || view.handle == 0) return view;
          const auto resource = CanonicalResource(cmd->get_device(), view);
          const std::unique_lock lock(data->mutex);
          const auto it = data->entries.find(resource.handle);
          if (!data->failed && it != data->entries.end() && it->second->ready && !it->second->retired) {
            return it->second->output_srv;
          }
          return view;
        },
    });
  }
  // D3D11's injection layout only contains the constant buffer. Custom views
  // have no descriptor push location there; bind the two LUT slots natively.
  for (auto& [hash, shader] : *shaders) {
    if (shader.views.empty()) continue;
    const auto view = shader.views.back();
    if (view.space != 0u || (hash != 0xB0D85D93u && view.slot != 15u)) continue;
    shader.views.pop_back();
    shader.on_replace = [view, compute = hash == 0x540B0980u,
                         previous = std::move(shader.on_replace)](reshade::api::command_list* cmd) {
      if (previous && !previous(cmd)) return false;
      const auto resource_view = view.get_view(cmd);
      if (resource_view.handle == 0) return false;
      auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd->get_native());
      if (view.type == reshade::api::descriptor_type::texture_unordered_access_view) {
        auto* native_view = reinterpret_cast<ID3D11UnorderedAccessView*>(resource_view.handle);
        context->OMSetRenderTargetsAndUnorderedAccessViews(
            D3D11_KEEP_RENDER_TARGETS_AND_DEPTH_STENCIL, nullptr, nullptr, 1u, 1u, &native_view, nullptr);
      } else {
        auto* command = GetCommandData(cmd);
        auto* native_view = reinterpret_cast<ID3D11ShaderResourceView*>(resource_view.handle);
        if (compute) {
          context->CSGetShaderResources(15u, 1u, command->previous_lut.ReleaseAndGetAddressOf());
          context->CSSetShaderResources(15u, 1u, &native_view);
        } else {
          context->PSGetShaderResources(15u, 1u, command->previous_lut.ReleaseAndGetAddressOf());
          context->PSSetShaderResources(15u, 1u, &native_view);
        }
        command->restore_lut = true;
      }
      return true;
    };
    shader.on_drawn = [compute = hash == 0x540B0980u,
                       previous = std::move(shader.on_drawn)](reshade::api::command_list* cmd) {
      auto* command = cmd->get_private_data<CommandData>();
      if (command != nullptr && command->restore_lut) {
        auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd->get_native());
        auto* view = command->previous_lut.Get();
        if (compute) {
          context->CSSetShaderResources(15u, 1u, &view);
        } else {
          context->PSSetShaderResources(15u, 1u, &view);
        }
        command->previous_lut.Reset();
        command->restore_lut = false;
      }
      if (previous) previous(cmd);
    };
  }
}

static void Use(DWORD reason) {
  if (reason == DLL_PROCESS_ATTACH) {
    reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);
    reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
    reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
    reshade::register_event<reshade::addon_event::init_command_list>(OnInitCommandList);
    reshade::register_event<reshade::addon_event::reset_command_list>(OnResetCommandList);
    reshade::register_event<reshade::addon_event::close_command_list>(OnCloseCommandList);
    reshade::register_event<reshade::addon_event::destroy_command_list>(OnDestroyCommandList);
    reshade::register_event<reshade::addon_event::begin_render_pass>(OnBeginRenderPass);
    reshade::register_event<reshade::addon_event::end_render_pass>(OnBuilderDrawn);
    reshade::register_event<reshade::addon_event::bind_render_targets_and_depth_stencil>(OnBindTargets);
    reshade::register_event<reshade::addon_event::execute_command_list>(OnExecuteCommandList);
    reshade::register_event<reshade::addon_event::execute_secondary_command_list>(OnExecuteSecondary);
    reshade::register_event<reshade::addon_event::destroy_resource>(OnDestroyResource);
    reshade::register_event<reshade::addon_event::destroy_resource_view>(OnDestroyView);
    reshade::register_event<reshade::addon_event::barrier>(OnBarrier);
    reshade::register_event<reshade::addon_event::present>(OnPresent);
  } else if (reason == DLL_PROCESS_DETACH) {
    reshade::unregister_event<reshade::addon_event::present>(OnPresent);
    reshade::unregister_event<reshade::addon_event::barrier>(OnBarrier);
    reshade::unregister_event<reshade::addon_event::destroy_resource_view>(OnDestroyView);
    reshade::unregister_event<reshade::addon_event::destroy_resource>(OnDestroyResource);
    reshade::unregister_event<reshade::addon_event::execute_secondary_command_list>(OnExecuteSecondary);
    reshade::unregister_event<reshade::addon_event::execute_command_list>(OnExecuteCommandList);
    reshade::unregister_event<reshade::addon_event::bind_render_targets_and_depth_stencil>(OnBindTargets);
    reshade::unregister_event<reshade::addon_event::begin_render_pass>(OnBeginRenderPass);
    reshade::unregister_event<reshade::addon_event::end_render_pass>(OnBuilderDrawn);
    reshade::unregister_event<reshade::addon_event::destroy_command_list>(OnDestroyCommandList);
    reshade::unregister_event<reshade::addon_event::reset_command_list>(OnResetCommandList);
    reshade::unregister_event<reshade::addon_event::close_command_list>(OnCloseCommandList);
    reshade::unregister_event<reshade::addon_event::init_command_list>(OnInitCommandList);
    reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
    reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
    reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
  }
}
}  // namespace endfield::owned_lut
