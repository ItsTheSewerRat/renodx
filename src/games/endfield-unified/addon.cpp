/*
 * Copyright (C) 2024 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#define ImTextureID ImU64

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstring>
#include <cwchar>
#include <deque>
#include <filesystem>
#include <mutex>
#include <shared_mutex>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include <Windows.h>
#include <d3d11.h>

#include <deps/imgui/imgui.h>
#include "./logging.hpp"

#include <embed/shaders.h>

#include "../../mods/shader.hpp"
#include "../../mods/swapchain.hpp"
#include "../../utils/bitwise.hpp"
#include "../../utils/command_action.hpp"
#include "../../utils/data.hpp"
#include "../../utils/hash.hpp"
#include "../../utils/resource.hpp"
#include "../../utils/settings.hpp"
#include "../../utils/state.hpp"
#include "../../utils/swapchain.hpp"
#include "./frame_generation.hpp"
#include "./steam_swapchain.hpp"
#include "./performance.hpp"
#include "./renderer_guard.hpp"
#include "./shared.h"
#include "./owned_lut.hpp"
#include "./full_gtao.hpp"
#include "./full_ssr.hpp"
#include "./full_dof.hpp"
#include "./ui/hud_regions.h"
#include "./ui/hud_notifications.hpp"
#include "./ui/hud_texture_bindings.hpp"
#include "./ui/hud_timer.hpp"
#include "./ui/raster_state.hpp"

namespace {

std::atomic_bool vfx_boost_tracking_enabled = false;
std::atomic_bool vfx_discovery_cache_active = false;
std::atomic_bool vfx_readback_work_pending = false;
std::once_flag vfx_readback_failure_log_once;

constexpr size_t kVfxTextureBindingCount = 3u;
using VfxTextureViews = std::array<uint64_t, kVfxTextureBindingCount>;

std::shared_mutex vulkan_descriptor_mutex;
std::unordered_map<uint64_t, VfxTextureViews> vulkan_descriptor_images;

struct __declspec(uuid("2756ac75-70ce-457c-9cf6-8eff47c84fe1")) VfxCommandListDescriptors {
  std::shared_mutex mutex;
  uint64_t table = 0u;
  VfxTextureViews pushed = {};
};

void OnInitVfxCommandList(reshade::api::command_list* cmd_list) {
  if (cmd_list->get_device()->get_api() != reshade::api::device_api::vulkan) return;
  cmd_list->create_private_data<VfxCommandListDescriptors>();
}

void OnDestroyVfxCommandList(reshade::api::command_list* cmd_list) {
  if (cmd_list->get_device()->get_api() != reshade::api::device_api::vulkan) return;
  cmd_list->destroy_private_data<VfxCommandListDescriptors>();
}

size_t GetTrackedVfxTextureBindingIndex(uint32_t binding) {
  switch (binding) {
    case 2u: return 0u;
    case 4u: return 1u;
    case 8u: return 2u;
    default: return kVfxTextureBindingCount;
  }
}

bool IsTrackedVfxTextureBinding(uint32_t binding) {
  return GetTrackedVfxTextureBindingIndex(binding) != kVfxTextureBindingCount;
}

void UpdateTrackedVfxTextureView(
    std::unordered_map<uint64_t, VfxTextureViews>* texture_views,
    uint64_t owner,
    size_t binding_index,
    uint64_t image_view) {
  if (image_view != 0u) {
    (*texture_views)[owner][binding_index] = image_view;
    return;
  }

  const auto owner_views = texture_views->find(owner);
  if (owner_views == texture_views->end()) return;
  owner_views->second[binding_index] = 0u;
  if (std::ranges::all_of(
          owner_views->second,
          [](uint64_t view) { return view == 0u; })) {
    texture_views->erase(owner_views);
  }
}

bool IsEndfieldProcess() {
  wchar_t process_path[MAX_PATH] = {};
  GetModuleFileNameW(nullptr, process_path, static_cast<DWORD>(std::size(process_path)));
  const wchar_t* process_name = std::wcsrchr(process_path, L'\\');
  return _wcsicmp(
             process_name == nullptr ? process_path : process_name + 1,
             L"Endfield.exe")
         == 0;
}

uint64_t GetCommandListKey(const reshade::api::command_list* cmd_list) {
  return reinterpret_cast<uintptr_t>(cmd_list);
}

void OnBindVfxDescriptorTables(
    reshade::api::command_list* cmd_list,
    reshade::api::shader_stage stages,
    reshade::api::pipeline_layout,
    uint32_t first,
    uint32_t count,
    const reshade::api::descriptor_table* tables) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DESCRIPTORS);
  if (!endfield::renderer::IsSupported(cmd_list->get_device())) return;
  if (stages != reshade::api::shader_stage::all_graphics
      || first > 1u
      || first + count <= 1u) {
    return;
  }

  auto* state = cmd_list->get_private_data<VfxCommandListDescriptors>();
  if (state == nullptr) return;
  const std::lock_guard lock(state->mutex);
  state->table = tables[1u - first].handle;
  state->pushed.fill(0u);
}

void OnPushVfxDescriptors(
    reshade::api::command_list* cmd_list,
    reshade::api::shader_stage stages,
    reshade::api::pipeline_layout,
    uint32_t set,
    const reshade::api::descriptor_table_update& update) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DESCRIPTORS);
  if (!endfield::renderer::IsSupported(cmd_list->get_device())) return;
  if (stages != reshade::api::shader_stage::all_graphics
      || set != 1u
      || !IsTrackedVfxTextureBinding(update.binding)
      || update.array_offset != 0u
      || update.count == 0u
      || update.descriptors == nullptr
      || (update.type != reshade::api::descriptor_type::texture_shader_resource_view
          && update.type
                 != reshade::api::descriptor_type::sampler_with_resource_view)) {
    return;
  }

  auto* state = cmd_list->get_private_data<VfxCommandListDescriptors>();
  if (state == nullptr) return;
  const std::lock_guard lock(state->mutex);
  state->table = 0u;
  const uint64_t image_view = update.type
                                      == reshade::api::descriptor_type::texture_shader_resource_view
                                  ? static_cast<const reshade::api::resource_view*>(update.descriptors)[0].handle
                                  : static_cast<const reshade::api::sampler_with_resource_view*>(
                                        update.descriptors)[0]
                                        .view.handle;
  state->pushed[GetTrackedVfxTextureBindingIndex(update.binding)] = image_view;
}

// Cache bindings while disabled because Vulkan cannot query them later.
bool OnUpdateVfxDescriptorTables(
    reshade::api::device* device,
    uint32_t count,
    const reshade::api::descriptor_table_update* updates) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DESCRIPTORS);
  if (!endfield::renderer::IsSupported(device)) return false;
  std::unique_lock lock(vulkan_descriptor_mutex, std::defer_lock);
  for (uint32_t i = 0u; i < count; ++i) {
    const auto& update = updates[i];
    const size_t binding_index =
        GetTrackedVfxTextureBindingIndex(update.binding);
    if (update.table.handle == 0u
        || update.descriptors == nullptr
        || binding_index == kVfxTextureBindingCount
        || update.array_offset != 0u
        || update.count == 0u
        || (update.type != reshade::api::descriptor_type::texture_shader_resource_view
            && update.type != reshade::api::descriptor_type::sampler_with_resource_view)) {
      continue;
    }

    if (!lock.owns_lock()) lock.lock();
    const uint64_t image_view = update.type
                                        == reshade::api::descriptor_type::texture_shader_resource_view
                                    ? static_cast<const reshade::api::resource_view*>(update.descriptors)[0].handle
                                    : static_cast<const reshade::api::sampler_with_resource_view*>(
                                          update.descriptors)[0]
                                          .view.handle;
    UpdateTrackedVfxTextureView(
        &vulkan_descriptor_images,
        update.table.handle,
        binding_index,
        image_view);
  }
  return false;
}

bool OnCopyVfxDescriptorTables(
    reshade::api::device* device,
    uint32_t count,
    const reshade::api::descriptor_table_copy* copies) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DESCRIPTORS);
  if (!endfield::renderer::IsSupported(device)) return false;
  std::unique_lock lock(vulkan_descriptor_mutex, std::defer_lock);
  for (uint32_t i = 0u; i < count; ++i) {
    const auto& copy = copies[i];
    const size_t dest_binding_index =
        GetTrackedVfxTextureBindingIndex(copy.dest_binding);
    if (dest_binding_index == kVfxTextureBindingCount
        || copy.dest_array_offset != 0u
        || copy.count == 0u
        || copy.source_table.handle == 0u
        || copy.dest_table.handle == 0u) {
      continue;
    }

    if (!lock.owns_lock()) lock.lock();
    uint64_t copied_view = 0u;
    const size_t source_binding_index =
        GetTrackedVfxTextureBindingIndex(copy.source_binding);
    const auto source_set = vulkan_descriptor_images.find(copy.source_table.handle);
    if (source_set != vulkan_descriptor_images.end()
        && source_binding_index != kVfxTextureBindingCount
        && copy.source_array_offset == 0u) {
      copied_view = source_set->second[source_binding_index];
    }

    UpdateTrackedVfxTextureView(
        &vulkan_descriptor_images,
        copy.dest_table.handle,
        dest_binding_index,
        copied_view);
  }
  return false;
}

renodx::mods::shader::CustomShaders custom_shaders;

bool UpgradePostProcessTarget(reshade::api::command_list* cmd_list) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::HDR_TARGET);
  const auto rtvs = renodx::utils::swapchain::GetRenderTargets(cmd_list);
  // These full-screen passes overwrite one color target, without scene depth.
  if (rtvs.size() != 1u) return true;
  if (renodx::mods::swapchain::ActivateCloneHotSwap(cmd_list->get_device(), rtvs[0])) {
    renodx::mods::swapchain::RewriteRenderTargets(cmd_list, 1u, rtvs.data(), {0});
  }
  return true;
}

void RegisterCustomShader(
    uint32_t crc32,
    const std::span<const uint8_t>& bytecode) {
  custom_shaders.emplace(
      crc32, renodx::mods::shader::CreateCustomShader(crc32, bytecode));
}

void InitializeCustomShaders() {
#undef CustomShaderEntry
#define CustomShaderEntry(crc32) RegisterCustomShader(crc32, __##crc32)
  __ALL_CUSTOM_SHADERS;
  // Activate only known HDR post-process outputs. Other RGBA8 resources,
  // including persistent snow data, remain on their original images.
  constexpr uint32_t post_process_shaders[] = {
      // DirectX 11 tone-map variants and the post-process blit.
      0x074841A9u, 0x0F702CB3u, 0x23E7EEC0u, 0x30CF8A9Du,
      0x329E61C7u, 0x37FE23EBu, 0x448B103Eu, 0x491BF8C1u,
      0x55FF5FF1u, 0x56BB70CFu, 0x592886D6u, 0x6D35CF71u,
      0x6F079AD0u, 0x7197FC20u, 0x87E93A5Eu, 0x8814C53Bu,
      0x884546D2u, 0x8F50D717u, 0x99A0C4B5u, 0x9F1888CEu,
      0xA45EA9B0u, 0xBE684C3Eu, 0xC4FFB295u, 0xCD8C71E0u,
      0xD2146CB1u, 0xDA4B8E10u, 0xDC82D652u, 0xE591A75Au,
      0xECDE8E7Fu, 0xF3AFF020u, 0xF660A473u, 0xFA92B3F3u,
      0x7CF14F74u,
      0x071C2528u,
      0x580F67D0u,
      0x046ABF0Eu,
      0xFADF3643u,
      0x554DED63u,
      0x8122C29Cu,
      0x5CCD4219u,
      0xF478CFB0u,
      0x7AA78428u,
      0xA5A4DFC6u,
      0xD7D74BB1u,
      0xE5DCBD02u,
      0x3CCA98C7u,
      0xDD13270Fu,
      0x7198D951u,
      0x9F531831u,
      0x5A9D713Cu,
      0x25384F38u,
      0x7308D06Cu,
      0x8296537Bu,
      0xEE28F633u,
      0x24BC5D5Du,
      0xA71B71C5u,
      0x3D4DA753u,
      0x45099205u,
      0x249C6796u,
      0x8D3E49CCu,
      0x0FDE5322u,
      0x05B6EFDAu,
      0xF89C0AB1u,
      0xE43773D6u,
      0x62ECFD08u,
      0xEF55D954u,
  };
  for (const auto crc : post_process_shaders) {
    custom_shaders.at(crc).on_draw = UpgradePostProcessTarget;
  }
  // This native copy feeds the offscreen HUD target at non-native resolutions.
  // Propagate HDR only from an already upgraded source, not arbitrary blits.
  custom_shaders.emplace(0x105B9793u, renodx::mods::shader::CustomShader{
      .crc32 = 0x105B9793u,
      .on_draw = [](reshade::api::command_list* cmd_list) {
        const auto source = endfield::hud::GetBoundTexture(cmd_list, 2u);
        if (source.handle == 0u) return true;
        bool hdr_source = false;
        renodx::utils::resource::GetResourceInfo(
            cmd_list->get_device()->get_resource_from_view(source),
            [&hdr_source](const renodx::utils::resource::ResourceInfo& info) {
              hdr_source = info.upgraded || info.clone_enabled;
            });
        if (hdr_source) return UpgradePostProcessTarget(cmd_list);
        return true;
      },
  });

#undef CustomShaderEntry
#define CustomShaderEntry(crc32)                                      \
  {                                                                   \
    crc32, renodx::mods::shader::CreateCustomShader(crc32, __##crc32) \
  }
}

ShaderInjectData shader_injection;
static_assert(sizeof(ShaderInjectData) == 64u * sizeof(float));
static_assert(offsetof(ShaderInjectData, color_correction_method) == 22u * sizeof(float));
static_assert(offsetof(ShaderInjectData, color_grade_strength) == 62u * sizeof(float));

// Keep the fullscreen output pass on a compact push-constant payload while
// game shader injection uses RenoDX's official Vulkan push-constant path.
using SwapChainInjectData = endfield::frame_generation::OutputParameters;

static_assert(sizeof(SwapChainInjectData) == 8u * sizeof(float));

SwapChainInjectData swap_chain_injection;
SwapChainInjectData frame_generation_injection;
bool swap_chain_target_sync_pending = true;
bool swap_chain_output_initialized = false;
float requested_swap_chain_encoding = 4.f;
float active_swap_chain_encoding = 4.f;

void SyncSwapChainInjection() {
  swap_chain_injection = {
      .peak_white_nits = shader_injection.peak_white_nits,
      .graphics_white_nits = shader_injection.graphics_white_nits,
      .swap_chain_decoding = shader_injection.swap_chain_decoding,
      .swap_chain_gamma_correction = shader_injection.swap_chain_gamma_correction,
      .swap_chain_custom_color_space = shader_injection.swap_chain_custom_color_space,
      .swap_chain_clamp_color_space = shader_injection.swap_chain_clamp_color_space,
      .swap_chain_encoding = shader_injection.swap_chain_encoding,
      .swap_chain_encoding_color_space = shader_injection.swap_chain_encoding_color_space,
  };
  if (endfield::frame_generation::active_at_startup) frame_generation_injection = swap_chain_injection;
}

reshade::api::color_space GetSwapChainColorSpace(float encoding_value) {
  if (encoding_value == 4.f) return reshade::api::color_space::hdr10_st2084;
  if (encoding_value == 5.f) return reshade::api::color_space::extended_srgb_linear;
  return reshade::api::color_space::srgb_nonlinear;
}

void SetActiveSwapChainEncoding(float encoding_value) {
  active_swap_chain_encoding = encoding_value;
  shader_injection.swap_chain_encoding = encoding_value;
  shader_injection.swap_chain_encoding_color_space = encoding_value == 4.f ? 1.f : 0.f;
  SyncSwapChainInjection();
}

const std::string build_date = __DATE__;
const std::string build_time = __TIME__;

float current_settings_mode = 0;
float current_render_reshade_before_ui = 0;

bool UsingSwapchainUpgrade() {
  return true;
}

bool UsingSwapchainUtil() {
  return (current_render_reshade_before_ui != 0.f
          || UsingSwapchainUpgrade());
}

void ApplySwapChainEncodingTarget(float encoding_value) {
  const bool is_hdr10 = encoding_value == 4.f;
  const bool is_scrgb = encoding_value == 5.f;
  requested_swap_chain_encoding = encoding_value;

  if (is_hdr10) {
    renodx::mods::swapchain::target_format = reshade::api::format::r10g10b10a2_unorm;
  } else if (is_scrgb) {
    renodx::mods::swapchain::target_format = reshade::api::format::r16g16b16a16_float;
  } else {
    renodx::mods::swapchain::target_format = reshade::api::format::r8g8b8a8_unorm;
  }
  renodx::mods::swapchain::target_color_space = GetSwapChainColorSpace(encoding_value);

  // RenoDX/ReShade applies the requested DXGI or Vulkan surface format
  // during swapchain creation; output encoding follows the actual format.
  renodx::mods::swapchain::use_resize_buffer = false;
  renodx::utils::device_proxy::SetTargetFormat(renodx::mods::swapchain::target_format);
  renodx::utils::device_proxy::SetTargetColorSpace(renodx::mods::swapchain::target_color_space);
  SetActiveSwapChainEncoding(
      swap_chain_output_initialized ? active_swap_chain_encoding : encoding_value);
  swap_chain_target_sync_pending = true;
}

enum class ResolutionUniformSource : uint8_t {
  WIDTH,
  HEIGHT,
  RECIPROCAL_WIDTH,
  RECIPROCAL_HEIGHT,
  PIXEL_SIZE,
  SCREEN_SIZE,
};

struct ResolutionUniformBinding {
  reshade::api::effect_uniform_variable variable = {0u};
  ResolutionUniformSource source = ResolutionUniformSource::WIDTH;
};

struct ResolutionUniformCache {
  std::vector<ResolutionUniformBinding> bindings;
  uint32_t width = 0u;
  uint32_t height = 0u;
  bool initialized = false;
};

std::mutex resolution_uniform_cache_mutex;
std::unordered_map<reshade::api::effect_runtime*, ResolutionUniformCache>
    resolution_uniform_caches;

void InvalidateReshadeResolutionUniformCache(
    reshade::api::effect_runtime* runtime) {
  if (!endfield::renderer::IsSupported(runtime->get_device())) return;
  const std::lock_guard lock(resolution_uniform_cache_mutex);
  resolution_uniform_caches.erase(runtime);
}

void UpdateReshadeResolutionUniforms(
    reshade::api::effect_runtime* runtime,
    uint32_t width,
    uint32_t height) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::RESHADE_UNIFORMS);
  if (width == 0u || height == 0u) return;

  const std::lock_guard lock(resolution_uniform_cache_mutex);
  auto& cache = resolution_uniform_caches[runtime];
  if (!cache.initialized) {
    runtime->enumerate_uniform_variables(
        nullptr,
        [&cache](
            reshade::api::effect_runtime* rt,
            reshade::api::effect_uniform_variable variable) {
          char source[64] = {};
          if (!rt->get_annotation_string_from_uniform_variable(
                  variable, "source", source)) {
            return;
          }

          ResolutionUniformSource uniform_source;
          if (std::strcmp(source, "bufwidth") == 0) {
            uniform_source = ResolutionUniformSource::WIDTH;
          } else if (std::strcmp(source, "bufheight") == 0) {
            uniform_source = ResolutionUniformSource::HEIGHT;
          } else if (std::strcmp(source, "rcpwidth") == 0
                     || std::strcmp(source, "bufwidth_rcp") == 0
                     || std::strcmp(source, "buffer_rcp_width") == 0) {
            uniform_source = ResolutionUniformSource::RECIPROCAL_WIDTH;
          } else if (std::strcmp(source, "rcpheight") == 0
                     || std::strcmp(source, "bufheight_rcp") == 0
                     || std::strcmp(source, "buffer_rcp_height") == 0) {
            uniform_source = ResolutionUniformSource::RECIPROCAL_HEIGHT;
          } else if (std::strcmp(source, "pixelsize") == 0) {
            uniform_source = ResolutionUniformSource::PIXEL_SIZE;
          } else if (std::strcmp(source, "screensize") == 0) {
            uniform_source = ResolutionUniformSource::SCREEN_SIZE;
          } else {
            return;
          }
          cache.bindings.push_back({
              .variable = variable,
              .source = uniform_source,
          });
        });
    cache.initialized = true;
  }

  if (cache.width == width && cache.height == height) return;
  cache.width = width;
  cache.height = height;

  const float dimensions[2] = {
      static_cast<float>(width),
      static_cast<float>(height),
  };
  const float reciprocals[2] = {
      1.f / dimensions[0],
      1.f / dimensions[1],
  };
  for (const auto& binding : cache.bindings) {
    switch (binding.source) {
      case ResolutionUniformSource::WIDTH:
        runtime->set_uniform_value_float(binding.variable, dimensions[0]);
        break;
      case ResolutionUniformSource::HEIGHT:
        runtime->set_uniform_value_float(binding.variable, dimensions[1]);
        break;
      case ResolutionUniformSource::RECIPROCAL_WIDTH:
        runtime->set_uniform_value_float(binding.variable, reciprocals[0]);
        break;
      case ResolutionUniformSource::RECIPROCAL_HEIGHT:
        runtime->set_uniform_value_float(binding.variable, reciprocals[1]);
        break;
      case ResolutionUniformSource::PIXEL_SIZE:
        runtime->set_uniform_value_float(binding.variable, reciprocals, 2u);
        break;
      case ResolutionUniformSource::SCREEN_SIZE:
        runtime->set_uniform_value_float(binding.variable, dimensions, 2u);
        break;
    }
  }
}

static bool bypass_render_active = false;

static int pending_grading_preset = -1;
static float active_grading_preset = 3.f;
static float auto_color_correction_defaults = 0.f;


constexpr float VANILLA_HUE_SHIFT = 100.f;
constexpr float VANILLA_PER_CHANNEL_BLOWOUT = 75.f;
constexpr float PSYCHOV_PER_CHANNEL_BLOWOUT = 45.f;

// Applying values requires the settings lock; UI change callbacks already hold it.
void RefreshColorCorrectionDefaults(bool apply = false) {
  const float mode = renodx::utils::settings::FindSetting("ToneMapType")->GetValue();
  renodx::utils::settings::FindSetting("ToneMapHueShift")->default_value =
      (mode == 0.f ? 0.f : VANILLA_HUE_SHIFT);
  renodx::utils::settings::FindSetting("ToneMapPerChannelBlowout")->default_value =
      (mode == 0.f ? 0.f : (mode >= 2.f ? PSYCHOV_PER_CHANNEL_BLOWOUT : VANILLA_PER_CHANNEL_BLOWOUT));
  if (apply) {
    for (const auto* key : {"ToneMapHueShift", "ToneMapPerChannelBlowout"}) {
      auto* setting = renodx::utils::settings::FindSetting(key);
      setting->Set(setting->default_value)->Write();
    }
  }
}

void OnReshadeBeginEffects(reshade::api::effect_runtime* runtime,
                           reshade::api::command_list* cmd_list,
                           reshade::api::resource_view rtv,
                           reshade::api::resource_view rtv_srgb) {
  if (!endfield::renderer::IsSupported(runtime->get_device())) return;
  if (current_render_reshade_before_ui != 0.f && !bypass_render_active) {
    runtime->set_effects_state(false);
  }
}

void OnReshadeFinishEffects(reshade::api::effect_runtime* runtime,
                            reshade::api::command_list* cmd_list,
                            reshade::api::resource_view rtv,
                            reshade::api::resource_view rtv_srgb) {
  if (!endfield::renderer::IsSupported(runtime->get_device())) return;
  if (current_render_reshade_before_ui != 0.f && !bypass_render_active) {
    runtime->set_effects_state(true);
  }
}

bool ExecuteReshadeEffects(reshade::api::command_list* cmd_list) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::RESHADE_EFFECTS);
  if (current_render_reshade_before_ui == 0.f) return true;
  if (!UsingSwapchainUtil()) return true;

  auto* cmd_list_data = renodx::utils::data::Get<renodx::utils::swapchain::CommandListData>(cmd_list);
  if (cmd_list_data == nullptr) return true;
  if (cmd_list_data->current_render_targets.empty()) return true;

  // Render effects at the original pre-upscale target.
  auto rtv0 = cmd_list_data->current_render_targets[0];
  if (rtv0.handle == 0) return true;
  auto* device = cmd_list->get_device();
  auto* data = renodx::utils::data::Get<renodx::utils::swapchain::DeviceData>(device);
  if (data == nullptr) return true;

  auto resource = device->get_resource_from_view(rtv0);
  auto resource_desc = device->get_resource_desc(resource);
  uint32_t rtv_width = resource_desc.texture.width;
  uint32_t rtv_height = resource_desc.texture.height;

  const std::shared_lock lock(data->mutex);
  for (auto* runtime : data->effect_runtimes) {
    UpdateReshadeResolutionUniforms(runtime, rtv_width, rtv_height);
    runtime->set_effects_state(true);
    runtime->enumerate_techniques(
        nullptr,
        [cmd_list, rtv0](
            reshade::api::effect_runtime* rt,
            reshade::api::effect_technique technique) {
          if (!rt->get_technique_state(technique)) return;
          bypass_render_active = true;
          rt->render_technique(technique, cmd_list, rtv0, rtv0);
          bypass_render_active = false;
        });
  }

  return true;
}

bool ui_toggle_key_was_pressed = false;
int ui_toggle_hotkey = 0;
bool hotkey_input_active = false;

struct UiDrawDetectionState {
  bool is_ping_input_candidate = false;
  bool is_ping_drawn = false;
  bool is_uid_input_candidate = false;
  bool is_latency_bar_draw_candidate = false;
  uint32_t draw_call_vertex_count = 0;
  uint64_t hud_target = 0;
};

std::shared_mutex ui_draw_detection_mutex;
std::unordered_map<uint64_t, UiDrawDetectionState> ui_draw_detection_states;

struct HudControl {
  const char* key;
  const char* label;
  float mode = 0.f;
  float delay = 15.f;
  float reveal_hover = 1.f;
  endfield::hud::Timer timer;
};

std::array hud_controls = {
    HudControl{.key = "HudQuest", .label = "Quest Log"},
    HudControl{.key = "HudMinimap", .label = "Minimap"},
    HudControl{.key = "HudMapButtons", .label = "Map Buttons"},
    HudControl{.key = "HudMenuButtons", .label = "Menu Buttons"},
    HudControl{.key = "HudUtility", .label = "Utility Wheel Button"},
};
int hud_hovered = -1;
int hud_button_hovered = -1;
std::array<double, ENDFIELD_HUD_BUTTON_COUNT> hud_button_deadlines = {};
// Mode 0 inherits the group; modes 1-3 are Visible, Hidden and Auto-hide.
std::array<HudControl, ENDFIELD_HUD_BUTTON_COUNT> hud_button_controls = {};
uint32_t hud_revealed_buttons = 0u;
float hud_render_aspect = 16.f / 9.f;
int dialogue_button_hovered = -1;
float hud_individual_reveal = 1.f;
std::array<float, 2> hud_reveal_notification = {};
std::array<float, 7> dialogue_control_hidden = {};
std::array<float, 4> dialogue_reveal_hover = {1.f, 1.f, 1.f, 1.f};
bool hud_input_allowed = false;
bool hud_parameters_dirty = true;
float hud_draw_flags = 0.f;
constexpr std::array<uint32_t, 14> HUD_PIXEL_SHADERS = {
    0x232941F1u,  // Minimap overlay can appear after teleport, between the map and HUD controls.
    // 1.7 material layouts; keep the older permutations registered too.
    0x254D41B3u,
    0x75E6955Eu,
    0xFF6B00AAu,
    0xF5928914u,
    0xF4A6C85Fu,
    0x69A9ACA9u,
    0xDED9BC60u,
    0x6F894992u,
    0xB1DDA12Au,
    0x0BADCCF7u,
    0xAEC2747Bu,
    0x5756A062u,
    0x39F4860Cu,
};

constexpr std::array<uint32_t, 14> DX11_HUD_PIXEL_SHADERS = {
    0x974511A9u, 0x00D12E71u, 0xF06C821Fu, 0xF3506A1Fu, 0x4164EEF8u,
    0xCC7DD71Au, 0x45D804E5u, 0xF16C9B1Fu, 0xECB4AA48u, 0x1A1413EDu,
    0x437C0FE2u, 0x7BA34F42u, 0xEE37CC28u, 0xB59F3BF1u,
};

struct VfxBoostMatch {
  uint32_t shader_crc;
  uint32_t texture_crc;
  uint32_t texture_binding;
};

constexpr std::array vfx_boost_matches = {
    // Match each shader permutation to its primary effect texture.
    VfxBoostMatch{0x6331B129u, 0x512923BCu, 2u},
    VfxBoostMatch{0x0147D594u, 0xF38B0BAAu, 2u},
    VfxBoostMatch{0xD20C403Eu, 0xFA6BD53Au, 4u},
    VfxBoostMatch{0x5F07101Au, 0x1A45F4EBu, 8u},
    VfxBoostMatch{0xEE3730E4u, 0x512923BCu, 0u},
    VfxBoostMatch{0xCF6F8428u, 0xF38B0BAAu, 0u},
    VfxBoostMatch{0x76A95FE1u, 0xFA6BD53Au, 0u},
    VfxBoostMatch{0x77D13009u, 0x1A45F4EBu, 0u},
};

std::shared_mutex dx11_vfx_handle_mutex;
std::unordered_map<uint64_t, uint32_t> dx11_vfx_handle_shaders;

void OnInitDx11VfxResource(
    reshade::api::device* device,
    const reshade::api::resource_desc& desc,
    const reshade::api::subresource_data* initial_data,
    reshade::api::resource_usage /*initial_state*/,
    reshade::api::resource resource) {
  if (device->get_api() != reshade::api::device_api::d3d11) return;
  if (resource.handle == 0u
      || initial_data == nullptr
      || initial_data->data == nullptr
      || desc.type != reshade::api::resource_type::texture_2d
      || desc.texture.format != reshade::api::format::bc7_unorm_srgb
      || desc.texture.width != 256u
      || desc.texture.height != 256u) {
    return;
  }

  const auto source_size = initial_data->slice_pitch != 0u
                               ? initial_data->slice_pitch
                               : reshade::api::format_slice_pitch(
                                     desc.texture.format,
                                     initial_data->row_pitch != 0u
                                         ? initial_data->row_pitch
                                         : reshade::api::format_row_pitch(desc.texture.format, desc.texture.width),
                                     desc.texture.height);
  if (source_size != 65536u) return;

  const auto texture_crc = renodx::utils::hash::ComputeCRC32(
      static_cast<const uint8_t*>(initial_data->data), source_size);
  const auto match = std::ranges::find_if(vfx_boost_matches, [texture_crc](const auto& match) {
    return match.texture_binding == 0u && match.texture_crc == texture_crc;
  });
  if (match == std::end(vfx_boost_matches)) return;

  const std::lock_guard lock(dx11_vfx_handle_mutex);
  dx11_vfx_handle_shaders[resource.handle] = match->shader_crc;
}

void OnDestroyDx11VfxResource(reshade::api::device* device, reshade::api::resource resource) {
  if (device->get_api() != reshade::api::device_api::d3d11) return;
  const std::lock_guard lock(dx11_vfx_handle_mutex);
  dx11_vfx_handle_shaders.erase(resource.handle);
}

void OnInitDx11VfxResourceView(
    reshade::api::device* device,
    reshade::api::resource resource,
    reshade::api::resource_usage /*usage*/,
    const reshade::api::resource_view_desc& /*desc*/,
    reshade::api::resource_view view) {
  if (device->get_api() != reshade::api::device_api::d3d11) return;
  const std::lock_guard lock(dx11_vfx_handle_mutex);
  const auto match = dx11_vfx_handle_shaders.find(resource.handle);
  if (match != dx11_vfx_handle_shaders.end()) {
    dx11_vfx_handle_shaders[view.handle] = match->second;
  }
}

void OnDestroyDx11VfxResourceView(reshade::api::device* device, reshade::api::resource_view view) {
  if (device->get_api() != reshade::api::device_api::d3d11) return;
  const std::lock_guard lock(dx11_vfx_handle_mutex);
  dx11_vfx_handle_shaders.erase(view.handle);
}

std::shared_mutex vfx_texture_mutex;
std::unordered_map<uint64_t, uint32_t> vfx_texture_crcs;
std::unordered_map<uint64_t, uint32_t> vfx_resource_crcs;
std::unordered_map<uint64_t, uint64_t> vfx_view_resources;
std::array<uint32_t, vfx_boost_matches.size()> vfx_match_view_counts = {};
std::mutex vfx_readback_mutex;
std::unordered_set<uint64_t> vfx_readback_seen;
struct VfxPendingReadback {
  reshade::api::resource_view view;
  reshade::api::resource resource;
};
std::deque<VfxPendingReadback> vfx_pending_readbacks;

struct VfxReadbackState {
  reshade::api::device* device = nullptr;
  reshade::api::resource intermediate = {0u};
  reshade::api::fence fence = {0u};
  uint64_t fence_value = 0u;
  uint64_t image_view = 0u;
  reshade::api::resource resource = {0u};
  reshade::api::resource_desc desc = {};
  uint32_t row_pitch = 0u;
  uint32_t slice_pitch = 0u;
  bool canceled = false;
  bool failed = false;
};

VfxReadbackState vfx_readback_state;

void SetVfxBoostTrackingEnabled(bool enabled) {
  if (vfx_boost_tracking_enabled.exchange(enabled, std::memory_order_relaxed)
      == enabled) {
    return;
  }
  if (enabled) return;

  {
    const std::lock_guard lock(vfx_readback_mutex);
    for (const auto& pending : vfx_pending_readbacks) {
      vfx_readback_seen.erase(pending.view.handle);
    }
    vfx_pending_readbacks.clear();
    if (vfx_readback_state.image_view == 0u) {
      vfx_readback_work_pending.store(false, std::memory_order_relaxed);
    }
  }
}

void ClearVfxCommandListDescriptors(reshade::api::command_list* cmd_list) {
  if (!endfield::renderer::IsSupported(cmd_list->get_device())) return;
  auto* state = cmd_list->get_private_data<VfxCommandListDescriptors>();
  if (state == nullptr) return;
  const std::lock_guard lock(state->mutex);
  state->table = 0u;
  state->pushed.fill(0u);
}

void ClearUiDrawDetectionState(reshade::api::command_list* cmd_list) {
  if (!endfield::renderer::IsSupported(cmd_list->get_device())) return;
  const std::lock_guard lock(ui_draw_detection_mutex);
  ui_draw_detection_states.erase(GetCommandListKey(cmd_list));
}

bool IsVfxTextureDesc(const reshade::api::resource_desc& desc) {
  return desc.type == reshade::api::resource_type::texture_2d
         && (desc.texture.format == reshade::api::format::bc7_unorm
             || desc.texture.format == reshade::api::format::bc7_unorm_srgb)
         && desc.texture.width == 256u
         && desc.texture.height == 256u
         && desc.texture.depth_or_layers == 1u;
}

bool ComputeVfxTextureCrc(
    const reshade::api::resource_desc& desc,
    const reshade::api::subresource_data& data,
    uint32_t* output_crc) {
  if (!IsVfxTextureDesc(desc) || data.data == nullptr || output_crc == nullptr) return false;

  const uint32_t target_row_pitch = reshade::api::format_row_pitch(
      desc.texture.format, desc.texture.width);
  const uint32_t target_slice_pitch = reshade::api::format_slice_pitch(
      desc.texture.format, target_row_pitch, desc.texture.height);
  const uint32_t source_row_pitch = data.row_pitch != 0u
                                        ? data.row_pitch
                                        : target_row_pitch;
  const uint32_t source_slice_pitch = data.slice_pitch != 0u
                                          ? data.slice_pitch
                                          : reshade::api::format_slice_pitch(
                                                desc.texture.format, source_row_pitch, desc.texture.height);
  if (target_row_pitch == 0u
      || target_slice_pitch == 0u
      || source_row_pitch < target_row_pitch
      || source_slice_pitch < target_slice_pitch) {
    return false;
  }

  uint32_t crc = 0xFFFFFFFFu;
  const auto* source = static_cast<const uint8_t*>(data.data);
  const uint32_t row_count = target_slice_pitch / target_row_pitch;
  for (uint32_t row = 0u; row < row_count; ++row) {
    crc = renodx::utils::hash::UpdateCRC32(
        crc, source + static_cast<size_t>(row) * source_row_pitch, target_row_pitch);
  }
  *output_crc = renodx::utils::hash::FinalizeCRC32(crc);
  return true;
}

void CacheVfxTextureCrc(
    reshade::api::resource_view view,
    reshade::api::resource resource,
    uint32_t texture_crc) {
  if (view.handle == 0u || resource.handle == 0u) return;

  vfx_discovery_cache_active.store(true, std::memory_order_relaxed);
  const std::lock_guard lock(vfx_texture_mutex);
  if (vfx_texture_crcs.contains(view.handle)) return;
  vfx_resource_crcs.try_emplace(resource.handle, texture_crc);
  vfx_view_resources[view.handle] = resource.handle;
  vfx_texture_crcs.emplace(view.handle, texture_crc);
  for (size_t i = 0u; i < vfx_boost_matches.size(); ++i) {
    if (texture_crc == vfx_boost_matches[i].texture_crc) {
      ++vfx_match_view_counts[i];
    }
  }
}

void RemoveCachedVfxTextureViewLocked(uint64_t image_view) {
  const auto cached_crc = vfx_texture_crcs.find(image_view);
  if (cached_crc != vfx_texture_crcs.end()) {
    for (size_t i = 0u; i < vfx_boost_matches.size(); ++i) {
      if (cached_crc->second == vfx_boost_matches[i].texture_crc) {
        if (vfx_match_view_counts[i] != 0u) --vfx_match_view_counts[i];
      }
    }
    vfx_texture_crcs.erase(cached_crc);
  }
  vfx_view_resources.erase(image_view);
}

bool TryCacheVfxTextureCrc(
    reshade::api::device* device,
    reshade::api::resource_view view) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DISCOVERY);
  const auto resource = device->get_resource_from_view(view);
  if (resource.handle == 0u) return false;
  const auto desc = device->get_resource_desc(resource);
  const auto view_desc = device->get_resource_view_desc(view);
  if (!IsVfxTextureDesc(desc)
      || view_desc.texture.first_level != 0u
      || view_desc.texture.first_layer != 0u) {
    return false;
  }

  uint32_t cached_resource_crc = 0u;
  bool has_cached_resource_crc = false;
  {
    const std::shared_lock lock(vfx_texture_mutex);
    if (vfx_texture_crcs.contains(view.handle)) return true;
    const auto cached_resource = vfx_resource_crcs.find(resource.handle);
    if (cached_resource != vfx_resource_crcs.end()) {
      cached_resource_crc = cached_resource->second;
      has_cached_resource_crc = true;
    }
  }
  if (has_cached_resource_crc) {
    CacheVfxTextureCrc(view, resource, cached_resource_crc);
    return true;
  }

  auto upload =
      renodx::utils::resource::GetInitialUploadSignature(resource);
  if (!upload.has_value()) {
    upload = renodx::utils::resource::GetLatestUploadSignature(resource);
  }
  if (!upload.has_value()
      || upload->subresource != 0u
      || upload->width != 256u
      || upload->height != 256u
      || (upload->format != reshade::api::format::bc7_unorm
          && upload->format != reshade::api::format::bc7_unorm_srgb)) {
    return false;
  }
  const uint32_t expected_row_pitch =
      reshade::api::format_row_pitch(upload->format, upload->width);
  const uint32_t expected_slice_pitch = reshade::api::format_slice_pitch(
      upload->format, expected_row_pitch, upload->height);
  if (upload->row_pitch != expected_row_pitch
      || upload->slice_pitch != expected_slice_pitch) {
    return false;
  }

  CacheVfxTextureCrc(view, resource, upload->crc32);
  return true;
}

void OnDestroyVfxResourceView(
    reshade::api::device* device,
    reshade::api::resource_view view) {
  if (!endfield::renderer::IsSupported(device)) return;
  if (!vfx_discovery_cache_active.load(std::memory_order_relaxed)
      && !vfx_readback_work_pending.load(std::memory_order_relaxed)) {
    return;
  }

  {
    const std::lock_guard lock(vfx_readback_mutex);
    if (vfx_readback_state.device == device) {
      vfx_readback_seen.erase(view.handle);
      std::erase_if(vfx_pending_readbacks, [view](const auto& pending) {
        return pending.view.handle == view.handle;
      });
      if (vfx_readback_state.image_view == view.handle) {
        vfx_readback_state.canceled = true;
      }
      if (vfx_pending_readbacks.empty()
          && vfx_readback_state.image_view == 0u) {
        vfx_readback_work_pending.store(false, std::memory_order_relaxed);
      }
    }
  }

  const std::lock_guard lock(vfx_texture_mutex);
  RemoveCachedVfxTextureViewLocked(view.handle);
}

// The caller holds vfx_readback_mutex. Cancellation suppresses CPU consumption;
// only the fence establishes that the GPU no longer references the source.
void WaitForPendingVfxReadback() {
  auto* device = vfx_readback_state.device;
  if (device == nullptr || vfx_readback_state.image_view == 0u) return;
  vfx_readback_state.canceled = true;
  if (device->get_completed_fence_value(vfx_readback_state.fence)
          < vfx_readback_state.fence_value
      && !device->wait(vfx_readback_state.fence, vfx_readback_state.fence_value)) {
    vfx_readback_state.failed = true;
    reshade::log::message(reshade::log::level::error,
                          "Endfield: VFX readback fence wait failed during resource destruction.");
  }
}

void OnDestroyVfxResource(
    reshade::api::device* device,
    reshade::api::resource resource) {
  if (!endfield::renderer::IsSupported(device)) return;
  if (!vfx_discovery_cache_active.load(std::memory_order_relaxed)
      && !vfx_readback_work_pending.load(std::memory_order_relaxed)) {
    return;
  }

  {
    const std::lock_guard lock(vfx_readback_mutex);
    if (vfx_readback_state.device == device) {
      // Vulkan permits a view to outlive its image. Remove pending work by image
      // as well as by view, before any later present can query the dead handle.
      std::erase_if(vfx_pending_readbacks, [resource](const auto& pending) {
        if (pending.resource.handle != resource.handle) return false;
        vfx_readback_seen.erase(pending.view.handle);
        return true;
      });
      if (vfx_readback_state.resource.handle == resource.handle) {
        WaitForPendingVfxReadback();
      }
      if (vfx_pending_readbacks.empty()
          && vfx_readback_state.image_view == 0u) {
        vfx_readback_work_pending.store(false, std::memory_order_relaxed);
      }
    }
  }

  const std::lock_guard lock(vfx_texture_mutex);
  std::vector<uint64_t> destroyed_views;
  for (const auto& [image_view, cached_resource] : vfx_view_resources) {
    if (cached_resource == resource.handle) {
      destroyed_views.push_back(image_view);
    }
  }
  for (const uint64_t image_view : destroyed_views) {
    RemoveCachedVfxTextureViewLocked(image_view);
  }
  vfx_resource_crcs.erase(resource.handle);
  if (vfx_texture_crcs.empty()
      && vfx_resource_crcs.empty()
      && vfx_view_resources.empty()) {
    vfx_discovery_cache_active.store(false, std::memory_order_relaxed);
  }
}

reshade::api::resource_view GetBoundVfxTextureView(
    reshade::api::command_list* cmd_list,
    uint32_t binding) {
  if (cmd_list->get_device()->get_api() == reshade::api::device_api::d3d11) {
    return renodx::utils::state::GetBoundResourceView(
        cmd_list, reshade::api::shader_stage::pixel,
        reshade::api::descriptor_type::texture_shader_resource_view, binding, 0u);
  }
  const size_t binding_index = GetTrackedVfxTextureBindingIndex(binding);
  if (binding_index == kVfxTextureBindingCount) return {0u};

  auto* state = cmd_list->get_private_data<VfxCommandListDescriptors>();
  if (state == nullptr) return {0u};
  uint64_t table = 0u;
  {
    const std::shared_lock lock(state->mutex);
    if (state->pushed[binding_index] != 0u) return {state->pushed[binding_index]};
    table = state->table;
  }
  if (table == 0u) return {0u};
  const std::shared_lock lock(vulkan_descriptor_mutex);
  const auto descriptors = vulkan_descriptor_images.find(table);
  if (descriptors == vulkan_descriptor_images.end()) return {0u};
  return {descriptors->second[binding_index]};
}

bool AreAllVfxBoostTexturesResolved() {
  const std::shared_lock lock(vfx_texture_mutex);
  return std::all_of(
      vfx_match_view_counts.begin(),
      vfx_match_view_counts.end(),
      [](uint32_t count) { return count != 0u; });
}

void QueueVfxTextureReadback(
    reshade::api::device* device,
    reshade::api::resource_view view) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DISCOVERY);
  if (device->get_api() != reshade::api::device_api::vulkan) return;
  if (view.handle == 0u
      || !vfx_boost_tracking_enabled.load(std::memory_order_relaxed)) {
    return;
  }
  const std::lock_guard lock(vfx_readback_mutex);
  if (vfx_readback_state.device != nullptr
      && vfx_readback_state.device != device) return;
  if (TryCacheVfxTextureCrc(device, view)
      || AreAllVfxBoostTexturesResolved()) {
    return;
  }

  const auto resource = device->get_resource_from_view(view);
  if (resource.handle == 0u || !IsVfxTextureDesc(device->get_resource_desc(resource))) return;
  constexpr size_t kMaxPendingReadbacks = 64u;
  if (vfx_pending_readbacks.size() >= kMaxPendingReadbacks) return;
  if (!vfx_readback_seen.emplace(view.handle).second) return;
  vfx_readback_state.device = device;
  vfx_pending_readbacks.push_back({.view = view, .resource = resource});
  vfx_readback_work_pending.store(true, std::memory_order_relaxed);
}

void ProcessPendingVfxTextureReadback(reshade::api::command_queue* queue) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_READBACK);
  if (queue->get_device()->get_api() != reshade::api::device_api::vulkan) return;
  if (!vfx_readback_work_pending.load(std::memory_order_relaxed)) return;

  auto* device = queue->get_device();
  const std::lock_guard lock(vfx_readback_mutex);
  if (vfx_readback_state.device != nullptr
      && vfx_readback_state.device != device) {
    return;
  }
  if (vfx_readback_state.failed) {
    vfx_readback_work_pending.store(false, std::memory_order_relaxed);
    return;
  }

  if (vfx_readback_state.image_view != 0u) {
    if (device->get_completed_fence_value(vfx_readback_state.fence)
        < vfx_readback_state.fence_value) {
      return;
    }

    if (!vfx_readback_state.canceled) {
      void* mapped_data = nullptr;
      if (device->map_buffer_region(
              vfx_readback_state.intermediate,
              0u,
              vfx_readback_state.slice_pitch,
              reshade::api::map_access::read_only,
              &mapped_data)) {
        uint32_t texture_crc = 0u;
        const bool all_zero = std::all_of(
            static_cast<const uint8_t*>(mapped_data),
            static_cast<const uint8_t*>(mapped_data)
                + vfx_readback_state.slice_pitch,
            [](uint8_t value) { return value == 0u; });
        const bool computed = ComputeVfxTextureCrc(
            vfx_readback_state.desc,
            reshade::api::subresource_data{
                .data = mapped_data,
                .row_pitch = vfx_readback_state.row_pitch,
                .slice_pitch = vfx_readback_state.slice_pitch,
            },
            &texture_crc);
        device->unmap_buffer_region(vfx_readback_state.intermediate);

        if (!all_zero && computed) {
          CacheVfxTextureCrc(
              {vfx_readback_state.image_view},
              vfx_readback_state.resource,
              texture_crc);
        }
      }
    }

    vfx_readback_state.image_view = 0u;
    vfx_readback_state.resource = {0u};
    vfx_readback_state.canceled = false;
  }

  if (!vfx_boost_tracking_enabled.load(std::memory_order_relaxed)) {
    vfx_readback_work_pending.store(false, std::memory_order_relaxed);
    return;
  }
  if (AreAllVfxBoostTexturesResolved()) {
    for (const auto& pending : vfx_pending_readbacks) {
      vfx_readback_seen.erase(pending.view.handle);
    }
    vfx_pending_readbacks.clear();
    vfx_readback_work_pending.store(false, std::memory_order_relaxed);
    return;
  }

  while (!vfx_pending_readbacks.empty()) {
    const auto pending = vfx_pending_readbacks.front();
    vfx_pending_readbacks.pop_front();
    const auto view = pending.view;
    const uint64_t image_view = view.handle;
    const auto resource = device->get_resource_from_view(view);
    if (resource.handle == 0u || resource.handle != pending.resource.handle) continue;

    const auto desc = device->get_resource_desc(resource);
    if (!IsVfxTextureDesc(desc)
        || !renodx::utils::bitwise::HasFlag(
            desc.usage, reshade::api::resource_usage::copy_source)) {
      continue;
    }

    const auto view_desc = device->get_resource_view_desc(view);
    if (view_desc.texture.first_level != 0u) continue;
    const uint32_t levels = std::max<uint32_t>(desc.texture.levels, 1u);
    const uint32_t subresource = view_desc.texture.first_layer * levels;
    const uint32_t row_pitch = reshade::api::format_row_pitch(
        desc.texture.format, desc.texture.width);
    const uint32_t slice_pitch = reshade::api::format_slice_pitch(
        desc.texture.format, row_pitch, desc.texture.height);
    if (row_pitch == 0u || slice_pitch == 0u) continue;

    if (vfx_readback_state.fence.handle == 0u) {
      reshade::api::fence fence = {0u};
      if (!device->create_fence(
              0u, reshade::api::fence_flags::none, &fence)) {
        vfx_readback_state.failed = true;
        vfx_readback_work_pending.store(false, std::memory_order_relaxed);
        return;
      }
      vfx_readback_state.device = device;
      vfx_readback_state.fence = fence;
    }
    if (vfx_readback_state.intermediate.handle == 0u
        && !device->create_resource(
            reshade::api::resource_desc(
                static_cast<uint64_t>(slice_pitch),
                reshade::api::memory_heap::gpu_to_cpu,
                reshade::api::resource_usage::copy_dest),
            nullptr,
            reshade::api::resource_usage::copy_dest,
            &vfx_readback_state.intermediate)) {
      vfx_readback_state.failed = true;
      vfx_readback_work_pending.store(false, std::memory_order_relaxed);
      return;
    }

    auto* cmd_list = queue->get_immediate_command_list();
    if (cmd_list == nullptr) {
      vfx_readback_seen.erase(image_view);
      vfx_readback_work_pending.store(false, std::memory_order_relaxed);
      return;
    }
    cmd_list->barrier(
        resource,
        reshade::api::resource_usage::shader_resource,
        reshade::api::resource_usage::copy_source);
    cmd_list->copy_texture_to_buffer(
        resource,
        subresource,
        nullptr,
        vfx_readback_state.intermediate,
        0u,
        desc.texture.width,
        desc.texture.height);
    cmd_list->barrier(
        resource,
        reshade::api::resource_usage::copy_source,
        reshade::api::resource_usage::shader_resource);
    queue->flush_immediate_command_list();

    vfx_readback_state.image_view = image_view;
    vfx_readback_state.resource = resource;
    vfx_readback_state.desc = desc;
    vfx_readback_state.row_pitch = row_pitch;
    vfx_readback_state.slice_pitch = slice_pitch;
    vfx_readback_state.canceled = false;
    ++vfx_readback_state.fence_value;
    if (!queue->signal(
            vfx_readback_state.fence,
            vfx_readback_state.fence_value)) {
      // The copy was submitted before signaling. Drain it before losing the
      // source association; the failed signal cannot protect its lifetime.
      queue->wait_idle();
      vfx_readback_state.image_view = 0u;
      vfx_readback_state.resource = {0u};
      vfx_readback_state.failed = true;
      vfx_readback_work_pending.store(false, std::memory_order_relaxed);
      std::call_once(vfx_readback_failure_log_once, []() {
        reshade::log::message(
            reshade::log::level::error,
            "[Endfield-VK] Failed to signal the asynchronous VFX texture readback; texture discovery is disabled for this device.");
      });
    }
    return;
  }
  vfx_readback_work_pending.store(false, std::memory_order_relaxed);
}

void OnDestroyVfxDevice(reshade::api::device* device) {
  if (!endfield::renderer::IsSupported(device)) return;
  reshade::api::resource intermediate = {0u};
  reshade::api::fence fence = {0u};
  {
    const std::lock_guard lock(vfx_readback_mutex);
    if (vfx_readback_state.device != nullptr
        && vfx_readback_state.device != device) return;
    if (vfx_readback_state.device == device) {
      WaitForPendingVfxReadback();
      intermediate = vfx_readback_state.intermediate;
      fence = vfx_readback_state.fence;
      vfx_readback_state = {};
    }
    vfx_readback_seen.clear();
    vfx_pending_readbacks.clear();
    vfx_readback_work_pending.store(false, std::memory_order_relaxed);
  }
  if (intermediate.handle != 0u) {
    device->destroy_resource(intermediate);
  }
  if (fence.handle != 0u) {
    device->destroy_fence(fence);
  }
  {
    const std::lock_guard lock(vfx_texture_mutex);
    vfx_texture_crcs.clear();
    vfx_resource_crcs.clear();
    vfx_view_resources.clear();
    vfx_match_view_counts.fill(0u);
    vfx_discovery_cache_active.store(false, std::memory_order_relaxed);
  }
  const std::lock_guard lock(vulkan_descriptor_mutex);
  vulkan_descriptor_images.clear();
}

// Endfield 1.6 UI permutations. The shared UID/ping pass is handled
// separately so its controls remain independent of general UI visibility.
constexpr std::array<uint32_t, 125> kVulkanUiVisibilityPixelShaderHashes = {
    0x0CF25D6Fu,
    0xAEC2747Bu,
    0x0BADCCF7u,
    0x6F894992u,
    0xB1DDA12Au,
    0x0579B072u,
    0x05B163CBu,
    0x09B4A4E4u,
    0x0FC51ACBu,
    0x124253CBu,
    0x174DB8DBu,
    0x1E0803CFu,
    0x240BB14Au,
    0x26174B82u,
    0x2E7E1CADu,
    0x2EB2CB10u,
    0x2F405F9Cu,
    0x30C35A72u,
    0x393EF1BFu,
    0x3B225B5Au,
    0x3C63C3C6u,
    0x3CB56109u,
    0x41EBB37Bu,
    0x478BEB6Bu,
    0x4ADD7166u,
    0x50191995u,
    0x5106276Au,
    0x58DFBA22u,
    0x5A1FB570u,
    0x5BC3D18Cu,
    0x5CA3B153u,
    0x61153163u,
    0x6392B8E5u,
    0x6452D0B4u,
    0x64C31822u,
    0x69A9ACA9u,
    0x6BFF49C0u,
    0x6D095BA3u,
    0x6DF4D552u,
    0x6E15A96Bu,
    0x6E213C0Du,
    0x71877F10u,
    0x74445A13u,
    0x7932FFE3u,
    0x7FEBE304u,
    0x87761514u,
    0x87978459u,
    0x8A774BC0u,
    0x909EE636u,
    0x90D34513u,
    0x97090220u,
    0x9CE4BF71u,
    0x9DE2F2CFu,
    0xA145192Du,
    0xA6D7F6F5u,
    0xA6DC2512u,
    0xA6F27FBBu,
    0xAA0F7751u,
    0xAEBFE572u,
    0xB7696AF6u,
    0xBC8570BEu,
    0xCBBB8AA1u,
    0xCBCF3570u,
    0xCDC7598Cu,
    0xD054944Fu,
    0xD182C181u,
    0xD1ECDC21u,
    0xD56051DAu,
    0xD87E5BB0u,
    0xD8979521u,
    0xD9016280u,
    0xDED9BC60u,
    0xE3672F63u,
    0xE69A5D45u,
    0xEE796902u,
    0xEEEF81F2u,
    0xF3D15245u,
    0xF4A6C85Fu,
    0xF528CF9Fu,
    0xFB2A9B01u,
    0xFB5815F4u,
    0x09E9FD55u,
    0xDCE1A4E9u,
    // Native UI effects without the clipped per-draw struct in the pixel stage.
    // Includes the live 0x7AE4A0D3 / 0x5756A062 UI-effect pipeline.
    0x0553711Bu,
    0x0AB1F2BAu,
    0x0FEEEA1Cu,
    0x12356458u,
    0x151A1926u,
    0x198F1971u,
    0x1CC7A16Fu,
    0x33FBB93Eu,
    0x35846E1Bu,
    0x3D36F169u,
    0x419A525Eu,
    0x43B04F4Bu,
    0x47538FCFu,
    0x4B0BCF8Bu,
    0x511CEAA7u,
    0x54D18FFCu,
    0x5756A062u,
    0x59A128D0u,
    0x5E2ABBE4u,
    0x6A6522B0u,
    0x6CD649F6u,
    0x7376AF6Fu,
    0x7BBDF363u,
    0x80DA17F7u,
    0x817F40C0u,
    0x89A55EC1u,
    0x8BD537C1u,
    0x8F8A6E12u,
    0x8FEEACFFu,
    0x977D6EA0u,
    0x990B3A67u,
    0xA27F9628u,
    0xA6D06504u,
    0xADE95EDFu,
    0xBE00E127u,
    0xC160C011u,
    0xC67E53EFu,
    0xC7AC6F81u,
    0xED3C4B8Eu,
    0xF16E213Cu,
    0xFA5B9A36u,
    0xFFFF5869u,
};
constexpr uint32_t kVulkanUidPixelShaderHash = 0xFF43F702u;
constexpr uint32_t kVulkanSharedUidPingPixelShaderHash = 0x39F4860Cu;
constexpr std::array<uint32_t, 1> kVulkanDirectHidePixelShaderHashes = {
    0xAB895B1Fu,
};

struct VulkanPingShaderPair {
  uint32_t vertex_shader_hash;
  uint32_t pixel_shader_hash;
};

constexpr VulkanPingShaderPair kVulkanSharedUidPingShaderPair = {
    0xCC30F7F3u,
    kVulkanSharedUidPingPixelShaderHash,
};
// Live 1.6 sprite draw immediately preceding the shared UID/latency text pass.
constexpr VulkanPingShaderPair kVulkanLatencyBarShaderPair = {
    0xB698614Du,
    0xDED9BC60u,
};
constexpr std::array kVulkanPingShaderPairs = {
    kVulkanSharedUidPingShaderPair,
};

bool IsVisible(float value) {
  return value >= 0.5f;
}

bool DrawTextRegion(
    reshade::api::command_list* cmd_list,
    uint32_t index_count,
    uint32_t instance_count,
    uint32_t first_index,
    int32_t vertex_offset,
    uint32_t first_instance,
    bool keep_latency_text) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::UI_CLIPPING);
  const auto* state = renodx::utils::state::internal::GetTrackedSnapshotData(cmd_list);
  if (state == nullptr) return false;
  std::vector<reshade::api::rect> restore_rects;
  if (state->UsesFixedRasterLists()) {
    for (const auto& rect : state->fixed_scissor_rects.values()) {
      restore_rects.push_back(rect);
    }
  } else {
    restore_rects.assign(state->scissor_rects.begin(), state->scissor_rects.end());
  }
  if (restore_rects.empty()) return false;
  const auto& render_rect = restore_rects.front();
  if (render_rect.right <= render_rect.left
      || render_rect.bottom <= render_rect.top) {
    return false;
  }

  const uint32_t height = static_cast<uint32_t>(render_rect.bottom - render_rect.top);
  constexpr float kTextSplitFromHeight = 192.f / 2160.f;
  const int32_t split_x = std::min(
      render_rect.right,
      render_rect.left
          + static_cast<int32_t>(height * kTextSplitFromHeight + 0.5f));
  const reshade::api::rect clip_rect = keep_latency_text
                                           ? reshade::api::rect{
                                                 .left = render_rect.left,
                                                 .top = render_rect.top,
                                                 .right = split_x,
                                                 .bottom = render_rect.bottom,
                                             }
                                           : reshade::api::rect{
                                                 .left = split_x,
                                                 .top = render_rect.top,
                                                 .right = render_rect.right,
                                                 .bottom = render_rect.bottom,
                                             };

  cmd_list->bind_scissor_rects(0u, 1u, &clip_rect);
  cmd_list->draw_indexed(
      index_count,
      instance_count,
      first_index,
      vertex_offset,
      first_instance);
  cmd_list->bind_scissor_rects(
      0u,
      static_cast<uint32_t>(restore_rects.size()),
      restore_rects.data());
  return true;
}

bool OnPingDraw(reshade::api::command_list* cmd_list) {
  const std::lock_guard lock(ui_draw_detection_mutex);
  auto& state = ui_draw_detection_states[GetCommandListKey(cmd_list)];
  if (state.is_ping_input_candidate) {
    state.is_ping_drawn = true;
  } else {
    state.is_ping_drawn = false;
  }
  return true;
}

// The three-quad text-material draw is also used by menu counters. Remove
// only the latency-bar footprint, preserving every pixel outside that area.
bool DrawOutsideLatencyBar(
    reshade::api::command_list* cmd_list,
    uint32_t index_count, uint32_t instance_count, uint32_t first_index,
    int32_t vertex_offset, uint32_t first_instance) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::UI_CLIPPING);
  const auto raster = endfield::hud::GetRasterState(cmd_list, true);
  if (raster.viewport_count != 1u || raster.scissor_count != 1u) return false;
  const auto viewport = raster.viewport;
  const auto original = raster.scissor;
  const float height = std::abs(viewport.height);
  if (viewport.x != 0.f || std::min(viewport.y, viewport.y + viewport.height) != 0.f
      || viewport.width <= 0.f || height <= 0.f) return false;
  auto* device = cmd_list->get_device();
  const auto target = renodx::utils::state::GetRenderTarget(cmd_list, 0u);
  if (target.handle == 0u) return false;
  const bool flipped = device->get_api() == reshade::api::device_api::vulkan
                       && device->get_resource_desc(device->get_resource_from_view(target)).texture.format
                              == reshade::api::format::r16g16b16a16_float;
  const reshade::api::rect bar = {
      .left = std::max(original.left, static_cast<int32_t>(std::floor(viewport.width * 0.005f))),
      .top = std::max(original.top, static_cast<int32_t>(std::floor(height * (flipped ? 0.005f : 0.95f)))),
      .right = std::min(original.right, static_cast<int32_t>(std::ceil(viewport.width * 0.035f))),
      .bottom = std::min(original.bottom, static_cast<int32_t>(std::ceil(height * (flipped ? 0.05f : 0.995f)))),
  };
  if (bar.right <= bar.left || bar.bottom <= bar.top) return false;
  const std::array regions = {
      reshade::api::rect{original.left, original.top, original.right, bar.top},
      reshade::api::rect{original.left, bar.bottom, original.right, original.bottom},
      reshade::api::rect{original.left, bar.top, bar.left, bar.bottom},
      reshade::api::rect{bar.right, bar.top, original.right, bar.bottom},
  };
  for (const auto& region : regions) {
    if (region.right <= region.left || region.bottom <= region.top) continue;
    cmd_list->bind_scissor_rects(0u, 1u, &region);
    cmd_list->draw_indexed(index_count, instance_count, first_index, vertex_offset, first_instance);
  }
  cmd_list->bind_scissor_rects(0u, 1u, &original);
  return true;
}

bool OnUIDDraw(reshade::api::command_list* cmd_list) {
  bool is_uid_input_candidate = false;
  {
    const std::lock_guard lock(ui_draw_detection_mutex);
    const auto state = ui_draw_detection_states.find(GetCommandListKey(cmd_list));
    is_uid_input_candidate = state != ui_draw_detection_states.end()
                             && state->second.is_uid_input_candidate;
  }
  if (is_uid_input_candidate) {
    if (!IsVisible(shader_injection.status_text_opacity) && !IsVisible(shader_injection.latency_text_opacity)) {
      return false;
    }
  }
  return true;
}

uint32_t ObserveHudDraw(reshade::api::command_list* cmd_list, uint32_t vertex_count, bool reset_text_candidates) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::HUD_OBSERVE);
  const auto update_draw = [vertex_count, reset_text_candidates](UiDrawDetectionState* state) {
    const auto previous_vertex_count = state->draw_call_vertex_count;
    state->draw_call_vertex_count = vertex_count;
    state->is_latency_bar_draw_candidate = false;
    if (reset_text_candidates) {
      state->is_ping_input_candidate = false;
      state->is_uid_input_candidate = false;
    }
    return previous_vertex_count;
  };
  renodx::utils::state::CommandListStateCache cache;
  const auto hash = renodx::utils::state::GetCurrentShaderHash(cmd_list, reshade::api::pipeline_stage::pixel_shader, &cache);
  const bool hud_pixel_shader = std::ranges::find(HUD_PIXEL_SHADERS, hash) != HUD_PIXEL_SHADERS.end()
                               || std::ranges::find(DX11_HUD_PIXEL_SHADERS, hash) != DX11_HUD_PIXEL_SHADERS.end();
  if (hash != 0x0CF25D6Fu && !hud_pixel_shader) {
    const std::lock_guard lock(ui_draw_detection_mutex);
    auto& state = ui_draw_detection_states[GetCommandListKey(cmd_list)];
    state.hud_target = 0u;
    return update_draw(&state);
  }
  const auto vertex_hash = renodx::utils::state::GetCurrentShaderHash(cmd_list, reshade::api::pipeline_stage::vertex_shader, &cache);
  const auto target = renodx::utils::state::GetRenderTarget(cmd_list, 0u, &cache);
  uint8_t texture_flags = 0u;
  const bool dx11 = cmd_list->get_device()->get_api() == reshade::api::device_api::d3d11;
  const bool minimap_shader = (dx11 ? (hash == 0x00D12E71u && vertex_hash == 0x538A13CBu)
                                          || (hash == 0x437C0FE2u && vertex_hash == 0x69878617u)
                                    : (hash == 0xF4A6C85Fu && vertex_hash == 0x86CC3D8Cu)
                                          || (hash == 0x254D41B3u && vertex_hash == 0xD54EC734u));
  const bool sprite_shader = dx11 ? hash == 0x974511A9u || hash == 0x7BA34F42u
                                 : hash == 0xDED9BC60u || hash == 0xFF6B00AAu;
  if (minimap_shader || sprite_shader) {
    auto* device = cmd_list->get_device();
    const auto view = endfield::hud::GetBoundTexture(cmd_list, dx11 ? 0u : 1u);
    if (view.handle != 0u) {
      texture_flags = endfield::hud::ClassifyHudTexture(device->get_resource_desc(device->get_resource_from_view(view)));
    }
  }
  const bool minimap = minimap_shader
      && (texture_flags & endfield::hud::MINIMAP_TEXTURE) != 0u;
  // Unknown/loading textures end the HUD batch; never inherit region masks.
  const bool non_hud_sprite = sprite_shader
      && (texture_flags & endfield::hud::HUD_SPRITE_TEXTURE) == 0u;
  const std::lock_guard lock(ui_draw_detection_mutex);
  auto& state = ui_draw_detection_states[GetCommandListKey(cmd_list)];
  // The interaction prompt is interleaved with the overworld HUD. Preserve
  // the existing map-qualified batch across this exact observed shader pair.
  const bool interaction_prompt = hash == 0x0CF25D6Fu && vertex_hash == 0x3FDE318Au;
  if (!hud_input_allowed || target.handle == 0u || non_hud_sprite
      || (!interaction_prompt && !hud_pixel_shader)
      || (state.hud_target != 0u && state.hud_target != target.handle)) {
    state.hud_target = 0u;
  } else if (minimap) {
    state.hud_target = target.handle;
    hud_parameters_dirty = true;
    const double now = std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
    // Presentation and shader-compilation stalls must not restart hide timers.
    // Menus stay visible through the per-command-list draw guard.
    for (size_t i = 0; i < hud_controls.size(); ++i) {
      auto& control = hud_controls[i];
      control.timer.Update(now, static_cast<int>(control.mode), control.delay,
                           control.reveal_hover >= 0.5f,
                           hud_hovered == static_cast<int>(i) && (i < 2u || hud_individual_reveal < 0.5f), true);
    }
    for (size_t button = 0; button < hud_button_controls.size(); ++button) {
      auto& control = hud_button_controls[button];
      control.timer.Update(now, std::max(0, static_cast<int>(control.mode) - 1), control.delay,
                           control.reveal_hover >= 0.5f, hud_button_hovered == static_cast<int>(button),
                           control.mode >= 0.5f);
    }
  }
  return update_draw(&state);
}

bool InjectHudVisibility(reshade::api::command_list* cmd_list) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::HUD_VISIBILITY);
  const auto raster = endfield::hud::GetRasterState(cmd_list);
  const auto target = renodx::utils::state::GetRenderTarget(cmd_list, 0u);
  shader_injection.hud_draw_enabled = 0.f;
  shader_injection.hud_viewport_height = 0.f;
  if (raster.viewport_count != 1u) return true;
  const auto& viewport = raster.viewport;
  if (viewport.x != 0.f || std::min(viewport.y, viewport.y + viewport.height) != 0.f
      || viewport.width <= 0.f || viewport.height == 0.f) return true;
  const auto target_resource = cmd_list->get_device()->get_resource_from_view(target);
  const auto target_desc = cmd_list->get_device()->get_resource_desc(target_resource);
  // Native float UI targets need the composite's vertical flip. RGBA8 targets
  // use upright HUD coordinates, including when redirected to an HDR clone.
  if (cmd_list->get_device()->get_api() == reshade::api::device_api::vulkan
      && target_desc.texture.format == reshade::api::format::r16g16b16a16_float) {
    shader_injection.hud_draw_enabled = 32.f;
  }
  const std::lock_guard lock(ui_draw_detection_mutex);
  const auto it = ui_draw_detection_states.find(GetCommandListKey(cmd_list));
  hud_render_aspect = viewport.width / std::abs(viewport.height);
  if (!hud_input_allowed) return true;
  shader_injection.ui_aspect_ratio = std::abs(viewport.height) / viewport.width;
  shader_injection.hud_viewport_height = std::abs(viewport.height);
  if (hud_parameters_dirty) {
    hud_parameters_dirty = false;
    hud_draw_flags = 0.f;
    for (size_t index = 0; index < dialogue_reveal_hover.size(); ++index) {
      if (dialogue_control_hidden[index] >= 0.5f
          && !(dialogue_reveal_hover[index] >= 0.5f
               && dialogue_button_hovered == static_cast<int>(index))) {
        hud_draw_flags += static_cast<float>(2u << index);
      }
    }
    shader_injection.hud_quest_opacity = hud_controls[0].timer.opacity;
    shader_injection.hud_minimap_opacity = hud_controls[1].timer.opacity;
    shader_injection.hud_map_buttons_opacity = hud_controls[2].timer.opacity;
    shader_injection.hud_menu_buttons_opacity = hud_controls[3].timer.opacity;
    shader_injection.hud_utility_opacity = hud_controls[4].timer.opacity;
    uint32_t visible_buttons = 0u;
    uint32_t hidden_buttons = 0u;
    for (size_t button = 0; button < hud_button_controls.size(); ++button) {
      const auto& control = hud_button_controls[button];
      if (control.mode < 0.5f) continue;
      if (control.timer.opacity >= 0.5f) {
        visible_buttons |= 1u << button;
      } else {
        hidden_buttons |= 1u << button;
      }
    }
    shader_injection.hud_button_visible_mask = static_cast<float>(visible_buttons);
    for (size_t index = 4; index < dialogue_control_hidden.size(); ++index) {
      if (dialogue_control_hidden[index] >= 0.5f) hidden_buttons |= 1u << (19u + index - 4u);
    }
    shader_injection.hud_button_hidden_mask = static_cast<float>(hidden_buttons);
    shader_injection.hud_notification_tick = static_cast<float>(
        (std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch()).count()
         * 60 / 1000)
        & 0x1FFFFF);
    shader_injection.hud_notification_tick += static_cast<float>((hud_revealed_buttons >> 16u) << 21u);
    if (hud_reveal_notification[0] >= 0.5f) {
      hud_draw_flags += 4194304.f;
    }
    if (hud_reveal_notification[1] >= 0.5f) {
      hud_draw_flags += 8388608.f;
    }
    hud_draw_flags += static_cast<float>((hud_revealed_buttons & 65535u) << 6u);
  }
  shader_injection.hud_draw_enabled += hud_draw_flags;
  // The atlas-qualified minimap background precedes the minimap marker draw.
  // Supply its dimensions/opacity without authorizing generic region masks.
  if (it == ui_draw_detection_states.end()
      || it->second.hud_target == 0u || it->second.hud_target != target.handle) return true;
  shader_injection.hud_draw_enabled += 1.f;
  return true;
}

bool OnUiVisibilityDraw(reshade::api::command_list* cmd_list) {
  return shader_injection.ui_visibility >= 0.5f;
}

bool OnUidOrUiVisibilityDraw(reshade::api::command_list* cmd_list) {
  if (shader_injection.ui_visibility < 0.5f) return false;
  return OnUIDDraw(cmd_list);
}

bool OnSharedUidPingDraw(reshade::api::command_list* cmd_list) {
  bool is_ping_input_candidate = false;
  {
    const std::lock_guard lock(ui_draw_detection_mutex);
    const auto state = ui_draw_detection_states.find(GetCommandListKey(cmd_list));
    is_ping_input_candidate = state != ui_draw_detection_states.end()
                              && state->second.is_ping_input_candidate;
  }
  OnPingDraw(cmd_list);
  if (shader_injection.ui_visibility < 0.5f) return false;
  if (is_ping_input_candidate) return true;
  return OnUIDDraw(cmd_list);
}

bool InjectLatencyBarDrawOpacity(reshade::api::command_list* cmd_list) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::LATENCY_OPACITY);
  {
    const std::lock_guard lock(ui_draw_detection_mutex);
    const auto state = ui_draw_detection_states.find(GetCommandListKey(cmd_list));
    shader_injection.latency_bar_draw_opacity =
        state != ui_draw_detection_states.end() && state->second.is_latency_bar_draw_candidate
            ? shader_injection.ping_text_opacity
            : 1.f;
  }
  shader_injection.latency_bar_viewport_width = 0.f;
  shader_injection.latency_bar_viewport_height = 0.f;
  const auto raster = endfield::hud::GetRasterState(cmd_list);
  if (raster.viewport_count != 0u) {
    const auto& viewport = raster.viewport;
    if (viewport.x == 0.f && std::min(viewport.y, viewport.y + viewport.height) == 0.f
        && viewport.width > 0.f && viewport.height != 0.f) {
      shader_injection.latency_bar_viewport_width = viewport.width;
      shader_injection.latency_bar_viewport_height = std::abs(viewport.height);
    }
  }
  return true;
}

bool KeepOriginalShader(reshade::api::command_list* cmd_list) {
  return false;
}

void RestoreVFXBoostShader(
    reshade::api::command_list* cmd_list,
    renodx::utils::shader::CommandListData* shader_state) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DRAW);
  if (shader_state == nullptr) return;
  auto* pixel_state = renodx::utils::shader::GetCurrentPixelState(shader_state);
  if (pixel_state->pipeline.handle != 0u) {
    cmd_list->bind_pipeline(pixel_state->applied_stage, pixel_state->pipeline);
  }
}

bool ReplaceVFXBoostShader(
    reshade::api::command_list* cmd_list,
    const VfxBoostMatch& match) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::VFX_DRAW);
  auto* shader_state = renodx::utils::shader::GetCurrentState(cmd_list);
  if (shader_state == nullptr) return false;

  if (cmd_list->get_device()->get_api() == reshade::api::device_api::d3d11) {
    bool should_replace = false;
    if (IsVisible(shader_injection.perchannelblowout)) {
      const auto view = GetBoundVfxTextureView(cmd_list, match.texture_binding);
      const std::shared_lock lock(dx11_vfx_handle_mutex);
      const auto cached = dx11_vfx_handle_shaders.find(view.handle);
      should_replace = cached != dx11_vfx_handle_shaders.end() && cached->second == match.shader_crc;
    }
    if (!should_replace) RestoreVFXBoostShader(cmd_list, shader_state);
    return should_replace;
  }

  if (!IsVisible(shader_injection.perchannelblowout)) {
    SetVfxBoostTrackingEnabled(false);
    RestoreVFXBoostShader(cmd_list, shader_state);
    return false;
  }
  SetVfxBoostTrackingEnabled(true);

  const auto texture_view = GetBoundVfxTextureView(cmd_list, match.texture_binding);
  if (texture_view.handle == 0u) {
    RestoreVFXBoostShader(cmd_list, shader_state);
    return false;
  }

  uint32_t texture_crc = 0u;
  bool has_texture_crc = false;
  {
    const std::shared_lock lock(vfx_texture_mutex);
    const auto cached_crc = vfx_texture_crcs.find(texture_view.handle);
    if (cached_crc != vfx_texture_crcs.end()) {
      texture_crc = cached_crc->second;
      has_texture_crc = true;
    }
  }
  if (!has_texture_crc) {
    QueueVfxTextureReadback(cmd_list->get_device(), texture_view);
    RestoreVFXBoostShader(cmd_list, shader_state);
    return false;
  }
  if (texture_crc != match.texture_crc) {
    RestoreVFXBoostShader(cmd_list, shader_state);
    return false;
  }

  return true;
}

bool ReplaceImprovedGTAOShader(reshade::api::command_list* cmd_list) {
  return shader_injection.improved_gtao >= 0.5f
         || shader_injection.disable_game_ao >= 0.5f;
}

bool ReplaceDisableGTAOShader(reshade::api::command_list* cmd_list) {
  return shader_injection.disable_game_ao >= 0.5f;
}

void RegisterUiVisibilityBypassShader(uint32_t crc) {
  auto it = custom_shaders.find(crc);
  if (it == custom_shaders.end()) {
    renodx::mods::shader::CustomShader cs{};
    cs.crc32 = crc;
    cs.on_draw = OnUiVisibilityDraw;
    cs.on_replace = KeepOriginalShader;
    custom_shaders.emplace(crc, std::move(cs));
    return;
  }

  it->second.on_draw = OnUiVisibilityDraw;
  it->second.on_replace = KeepOriginalShader;
}

void RegisterUidBypassShader(uint32_t crc) {
  auto it = custom_shaders.find(crc);
  if (it == custom_shaders.end()) {
    renodx::mods::shader::CustomShader cs{};
    cs.crc32 = crc;
    cs.on_draw = OnUidOrUiVisibilityDraw;
    cs.on_replace = KeepOriginalShader;
    custom_shaders.emplace(crc, std::move(cs));
    return;
  }

  it->second.on_draw = OnUidOrUiVisibilityDraw;
  it->second.on_replace = KeepOriginalShader;
}

std::string GetKeyName(int keycode) {
  if (keycode == 0 || keycode >= 256) return "";

  static const char* keyboard_keys[256] = {
      "", "Left Mouse", "Right Mouse", "Cancel", "Middle Mouse", "X1 Mouse", "X2 Mouse", "", "Backspace", "Tab", "", "", "Clear", "Enter", "", "",
      "Shift", "Control", "Alt", "Pause", "Caps Lock", "", "", "", "", "", "", "Escape", "", "", "", "",
      "Space", "Page Up", "Page Down", "End", "Home", "Left Arrow", "Up Arrow", "Right Arrow", "Down Arrow", "Select", "", "", "Print Screen", "Insert", "Delete", "Help",
      "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "", "", "", "", "", "",
      "", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O",
      "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "Left Windows", "Right Windows", "Apps", "", "Sleep",
      "Numpad 0", "Numpad 1", "Numpad 2", "Numpad 3", "Numpad 4", "Numpad 5", "Numpad 6", "Numpad 7", "Numpad 8", "Numpad 9", "Numpad *", "Numpad +", "", "Numpad -", "Numpad Decimal", "Numpad /",
      "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12", "F13", "F14", "F15", "F16",
      "F17", "F18", "F19", "F20", "F21", "F22", "F23", "F24", "", "", "", "", "", "", "", "",
      "Num Lock", "Scroll Lock", "", "", "", "", "", "", "", "", "", "", "", "", "", "",
      "Left Shift", "Right Shift", "Left Control", "Right Control", "Left Menu", "Right Menu", "Browser Back", "Browser Forward", "Browser Refresh", "Browser Stop", "Browser Search", "Browser Favorites", "Browser Home", "Volume Mute", "Volume Down", "Volume Up",
      "Next Track", "Previous Track", "Media Stop", "Media Play/Pause", "Mail", "Media Select", "Launch App 1", "Launch App 2", "", "", "OEM ;", "OEM +", "OEM ,", "OEM -", "OEM .", "OEM /",
      "OEM ~", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "",
      "", "", "", "", "", "", "", "", "", "", "", "OEM [", "OEM \\", "OEM ]", "OEM '", "OEM 8",
      "", "", "OEM <", "", "", "", "", "", "", "", "", "", "", "", "", "",
      "", "", "", "", "", "", "Attn", "CrSel", "ExSel", "Erase EOF", "Play", "Zoom", "", "PA1", "OEM Clear", ""};

  return keyboard_keys[keycode];
}

int GetLastKeyPressedImGui() {
  struct KeyMapping {
    ImGuiKey imgui_key;
    int vk_code;
  };

  static const KeyMapping kKeyMappings[] = {
      // Function keys
      {ImGuiKey_F1, VK_F1},
      {ImGuiKey_F2, VK_F2},
      {ImGuiKey_F3, VK_F3},
      {ImGuiKey_F4, VK_F4},
      {ImGuiKey_F5, VK_F5},
      {ImGuiKey_F6, VK_F6},
      {ImGuiKey_F7, VK_F7},
      {ImGuiKey_F8, VK_F8},
      {ImGuiKey_F9, VK_F9},
      {ImGuiKey_F10, VK_F10},
      {ImGuiKey_F11, VK_F11},
      {ImGuiKey_F12, VK_F12},
      // Navigation keys
      {ImGuiKey_Insert, VK_INSERT},
      {ImGuiKey_Delete, VK_DELETE},
      {ImGuiKey_Home, VK_HOME},
      {ImGuiKey_End, VK_END},
      {ImGuiKey_PageUp, VK_PRIOR},
      {ImGuiKey_PageDown, VK_NEXT},
      // Arrow keys
      {ImGuiKey_LeftArrow, VK_LEFT},
      {ImGuiKey_RightArrow, VK_RIGHT},
      {ImGuiKey_UpArrow, VK_UP},
      {ImGuiKey_DownArrow, VK_DOWN},
      // Special keys
      {ImGuiKey_Backspace, VK_BACK},
      {ImGuiKey_Space, VK_SPACE},
      {ImGuiKey_Enter, VK_RETURN},
      {ImGuiKey_Escape, VK_ESCAPE},
      {ImGuiKey_Tab, VK_TAB},
      {ImGuiKey_Pause, VK_PAUSE},
      {ImGuiKey_ScrollLock, VK_SCROLL},
      {ImGuiKey_PrintScreen, VK_SNAPSHOT},
      // Numpad
      {ImGuiKey_Keypad0, VK_NUMPAD0},
      {ImGuiKey_Keypad1, VK_NUMPAD1},
      {ImGuiKey_Keypad2, VK_NUMPAD2},
      {ImGuiKey_Keypad3, VK_NUMPAD3},
      {ImGuiKey_Keypad4, VK_NUMPAD4},
      {ImGuiKey_Keypad5, VK_NUMPAD5},
      {ImGuiKey_Keypad6, VK_NUMPAD6},
      {ImGuiKey_Keypad7, VK_NUMPAD7},
      {ImGuiKey_Keypad8, VK_NUMPAD8},
      {ImGuiKey_Keypad9, VK_NUMPAD9},
      {ImGuiKey_KeypadDecimal, VK_DECIMAL},
      {ImGuiKey_KeypadDivide, VK_DIVIDE},
      {ImGuiKey_KeypadMultiply, VK_MULTIPLY},
      {ImGuiKey_KeypadSubtract, VK_SUBTRACT},
      {ImGuiKey_KeypadAdd, VK_ADD},
      {ImGuiKey_KeypadEnter, VK_RETURN},
      // Letters
      {ImGuiKey_A, 'A'},
      {ImGuiKey_B, 'B'},
      {ImGuiKey_C, 'C'},
      {ImGuiKey_D, 'D'},
      {ImGuiKey_E, 'E'},
      {ImGuiKey_F, 'F'},
      {ImGuiKey_G, 'G'},
      {ImGuiKey_H, 'H'},
      {ImGuiKey_I, 'I'},
      {ImGuiKey_J, 'J'},
      {ImGuiKey_K, 'K'},
      {ImGuiKey_L, 'L'},
      {ImGuiKey_M, 'M'},
      {ImGuiKey_N, 'N'},
      {ImGuiKey_O, 'O'},
      {ImGuiKey_P, 'P'},
      {ImGuiKey_Q, 'Q'},
      {ImGuiKey_R, 'R'},
      {ImGuiKey_S, 'S'},
      {ImGuiKey_T, 'T'},
      {ImGuiKey_U, 'U'},
      {ImGuiKey_V, 'V'},
      {ImGuiKey_W, 'W'},
      {ImGuiKey_X, 'X'},
      {ImGuiKey_Y, 'Y'},
      {ImGuiKey_Z, 'Z'},
      // Numbers
      {ImGuiKey_0, '0'},
      {ImGuiKey_1, '1'},
      {ImGuiKey_2, '2'},
      {ImGuiKey_3, '3'},
      {ImGuiKey_4, '4'},
      {ImGuiKey_5, '5'},
      {ImGuiKey_6, '6'},
      {ImGuiKey_7, '7'},
      {ImGuiKey_8, '8'},
      {ImGuiKey_9, '9'},
      // Punctuation
      {ImGuiKey_GraveAccent, VK_OEM_3},
      {ImGuiKey_Minus, VK_OEM_MINUS},
      {ImGuiKey_Equal, VK_OEM_PLUS},
      {ImGuiKey_LeftBracket, VK_OEM_4},
      {ImGuiKey_RightBracket, VK_OEM_6},
      {ImGuiKey_Backslash, VK_OEM_5},
      {ImGuiKey_Semicolon, VK_OEM_1},
      {ImGuiKey_Apostrophe, VK_OEM_7},
      {ImGuiKey_Comma, VK_OEM_COMMA},
      {ImGuiKey_Period, VK_OEM_PERIOD},
      {ImGuiKey_Slash, VK_OEM_2},
  };

  for (const auto& mapping : kKeyMappings) {
    if (ImGui::IsKeyPressed(mapping.imgui_key, false)) {
      return mapping.vk_code;
    }
  }
  return 0;
}

renodx::utils::settings::Settings settings = {
    new renodx::utils::settings::Setting{
        .key = "SettingsMode",
        .binding = &current_settings_mode,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .can_reset = false,
        .label = "Settings Mode",
        .labels = {"Simple", "Intermediate", "Advanced"},
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapType",
        .binding = &shader_injection.tone_map_type,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .can_reset = false,
        .label = "Tone Mapper",
        .section = "Tone Mapping",
        .tooltip = "Selects the tone mapper. Changes apply live after the initial game LUT is captured.",
        .labels = {"Vanilla", "Vanilla Extended", "PsychoV35 (Experimental)"},
        .on_change_value = [](float, float) { RefreshColorCorrectionDefaults(auto_color_correction_defaults != 0.f); },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapPeakNits",
        .binding = &shader_injection.peak_white_nits,
        .default_value = 1000.f,
        .can_reset = true,
        .label = "Peak Brightness",
        .section = "Tone Mapping",
        .tooltip = "Sets the value of peak white in nits",
        .min = 48.f,
        .max = 4000.f,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapGameNits",
        .binding = &shader_injection.diffuse_white_nits,
        .default_value = 203.f,
        .label = "Game Brightness",
        .section = "Tone Mapping",
        .tooltip = "Sets the value of 100% white in nits",
        .min = 48.f,
        .max = 500.f,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapUINits",
        .binding = &shader_injection.graphics_white_nits,
        .default_value = 203.f,
        .label = "UI Brightness",
        .section = "Tone Mapping",
        .tooltip = "Sets the brightness of UI and HUD elements in nits",
        .min = 48.f,
        .max = 500.f,
    },
    new renodx::utils::settings::Setting{
        .key = "GammaCorrection",
        .binding = &shader_injection.gamma_correction,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Scene Gamma Correction",
        .section = "Tone Mapping",
        .tooltip = "Emulates a display EOTF.",
        .labels = {"Off", "2.2", "BT.1886"},
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "SwapChainGammaCorrection",
        .binding = &shader_injection.swap_chain_gamma_correction,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "UI Gamma Correction",
        .section = "Tone Mapping",
        .labels = {"None", "2.2", "2.4"},
        .is_enabled = []() { return shader_injection.tone_map_type >= 1; },
        .is_visible = []() { return current_settings_mode >= 2; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorCorrectionMethod",
        .binding = &shader_injection.color_correction_method,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Color Correction Method",
        .section = "Tone Mapping",
        .tooltip = "Correction method for Hue Shift and Per Channel Blowout.",
        .labels = {"MacLeod-Boynton", "ICtCp"},
        .on_change_value = [](float, float) { RefreshColorCorrectionDefaults(auto_color_correction_defaults != 0.f); },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapHueShift",
        .binding = &shader_injection.tone_map_hue_shift,
        .default_value = VANILLA_HUE_SHIFT,
        .label = "Hue Shift",
        .section = "Tone Mapping",
        .tooltip = "Hue-shift emulation strength.",
        .min = 0.f,
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapPerChannelBlowout",
        .binding = &shader_injection.tone_map_blowout,
        .default_value = VANILLA_PER_CHANNEL_BLOWOUT,
        .label = "Per Channel Blowout",
        .section = "Tone Mapping",
        .tooltip = "Per Channel Blowout strength.",
        .min = 0.f,
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeExposure",
        .binding = &shader_injection.tone_map_exposure,
        .default_value = 1.f,
        .label = "Exposure",
        .section = "Color Grading",
        .max = 2.f,
        .format = "%.2f",
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeHighlights",
        .binding = &shader_injection.tone_map_highlights,
        .default_value = 50.f,
        .label = "Highlights",
        .section = "Color Grading",
        .max = 100.f,
        .parse = [](float value) { return value * 0.02f; },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeShadows",
        .binding = &shader_injection.tone_map_shadows,
        .default_value = 50.f,
        .label = "Shadows",
        .section = "Color Grading",
        .max = 100.f,
        .parse = [](float value) { return value * 0.02f; },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeContrast",
        .binding = &shader_injection.tone_map_contrast,
        .default_value = 50.f,
        .label = "Contrast",
        .section = "Color Grading",
        .tooltip = "Adjusts scene contrast.",
        .max = 100.f,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeSaturation",
        .binding = &shader_injection.tone_map_saturation,
        .default_value = 50.f,
        .label = "Saturation",
        .section = "Color Grading",
        .max = 100.f,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeHighlightSaturation",
        .binding = &shader_injection.tone_map_highlight_saturation,
        .default_value = 50.f,
        .label = "Highlight Saturation",
        .section = "Color Grading",
        .tooltip = "Adds or removes highlight color.",
        .max = 100.f,
        .is_enabled = []() { return shader_injection.tone_map_type >= 1.f; },
        .parse = [](float value) { return value * 0.02f; },
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeBlowout",
        .binding = &shader_injection.tone_map_dechroma,
        .default_value = 0.f,
        .label = "Blowout",
        .section = "Color Grading",
        .tooltip = "Reduces color saturation in highlights.",
        .max = 100.f,
        .is_enabled = []() { return shader_injection.tone_map_type >= 1.f; },
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeFlare",
        .binding = &shader_injection.tone_map_flare,
        .default_value = 0.f,
        .label = "Flare",
        .section = "Color Grading",
        .tooltip = "Flare/Glare Compensation",
        .max = 100.f,
        .is_enabled = []() { return shader_injection.tone_map_type >= 1.f; },
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeScene",
        .binding = &shader_injection.color_grade_strength,
        .default_value = 100.f,
        .label = "Scene Grading",
        .section = "Color Grading",
        .tooltip = "Strength of the game's combined grading and tone curve.",
        .min = 0.f,
        .max = 100.f,
        .is_enabled = []() { return shader_injection.tone_map_type > 0.f; },
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "UIOpacityStatusText",
        .binding = &shader_injection.status_text_opacity,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "UID Text",
        .section = "User Interface & Video",
        .tooltip = "Toggle UID text visibility",
        .labels = {"Hidden", "Visible"},
    },
    new renodx::utils::settings::Setting{
        .key = "UIOpacityLatencyText",
        .binding = &shader_injection.latency_text_opacity,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Latency Text",
        .section = "User Interface & Video",
        .tooltip = "Toggle latency text visibility",
        .labels = {"Hidden", "Visible"},
    },
    new renodx::utils::settings::Setting{
        .key = "UIOpacityPingText",
        .binding = &shader_injection.ping_text_opacity,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Latency Bar",
        .section = "User Interface & Video",
        .tooltip = "Toggle latency bar visibility",
        .labels = {"Hidden", "Visible"},
    },
    new renodx::utils::settings::Setting{
        .key = "UIVisibility",
        .binding = &shader_injection.ui_visibility,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "UI Visibility",
        .section = "User Interface & Video",
        .tooltip = "Toggle UI visibility for screenshots (use hotkey for quick toggle)",
        .labels = {"Hidden", "Visible"},
    },
    new renodx::utils::settings::Setting{
        .key = "UIVisibilityHotkey",
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .default_value = 0.f,
        .label = "UI Toggle Hotkey",
        .section = "User Interface & Video",
        .tooltip = "Click in the field and press any key to set the hotkey, or press Backspace/Delete to clear",
        .on_draw = []() {
          static bool key_was_pressed = false;
          bool changed = false;

          std::string key_name = ui_toggle_hotkey != 0 ? GetKeyName(ui_toggle_hotkey) : "";
          char buf[64] = {0};
          if (!key_name.empty()) {
            size_t copy_len = (key_name.size() < sizeof(buf) - 1) ? key_name.size() : sizeof(buf) - 1;
            memcpy(buf, key_name.c_str(), copy_len);
          }

          ImGui::SetNextItemWidth(std::max(1.f, ImGui::GetContentRegionAvail().x - endfield::menu::label_width - ImGui::GetFrameHeight() - ImGui::GetStyle().ItemSpacing.x * 2.f));
          ImGui::InputTextWithHint(
              endfield::menu::ControlLabel("UI Toggle Hotkey", endfield::menu::label_width).c_str(),
              "Click to set keyboard shortcut",
              buf,
              sizeof(buf),
              ImGuiInputTextFlags_ReadOnly | ImGuiInputTextFlags_NoUndoRedo | ImGuiInputTextFlags_NoHorizontalScroll);

          if (ImGui::IsItemActive()) {
            hotkey_input_active = true;
            int key_pressed = GetLastKeyPressedImGui();

            if (key_pressed != 0 && !key_was_pressed) {
              if (key_pressed == VK_BACK || key_pressed == VK_DELETE) {
                ui_toggle_hotkey = 0;
                changed = true;
              } else if (key_pressed != VK_ESCAPE) {
                ui_toggle_hotkey = key_pressed;
                changed = true;
              }

              if (changed) {
                reshade::set_config_value(nullptr, renodx::utils::settings::global_name.c_str(), "UIVisibilityHotkey", ui_toggle_hotkey);
              }
              key_was_pressed = true;
            } else if (key_pressed == 0) {
              key_was_pressed = false;
            }
          } else {
            hotkey_input_active = false;
            key_was_pressed = false;
          }

          if (ImGui::IsItemHovered(ImGuiHoveredFlags_ForTooltip)) {
            ImGui::SetTooltip("Click and press any key to set hotkey.\nPress Backspace or Delete to clear.");
          }

          return changed;
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "VideoAutoHDR",
        .binding = &shader_injection.tone_map_hdr_video,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 1.f,
        .label = "Video AutoHDR",
        .section = "User Interface & Video",
        .tooltip = "Upgrades SDR videos to HDR.",
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapVideoNits",
        .binding = &shader_injection.tone_map_video_nits,
        .default_value = 500.f,
        .can_reset = true,
        .label = "Video Brightness",
        .section = "User Interface & Video",
        .tooltip = "Sets the peak brightness for video content in nits",
        .min = 48.f,
        .max = 1000.f,
    },
    new renodx::utils::settings::Setting{
        .key = "fxRCASSharpening",
        .binding = &shader_injection.fx_rcas_sharpening,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "FSR RCAS Sharpening",
        .section = "Effects",
        .tooltip = "Enable Robust Contrast Adaptive Sharpening."
                   "\nProvides better image clarity.",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "fxRCASAmount",
        .binding = &shader_injection.fx_rcas_amount,
        .default_value = 50.f,
        .label = "Sharpening Strength",
        .section = "Effects",
        .tooltip = "Adjusts RCAS sharpening strength.",
        .max = 100.f,
        .is_enabled = []() { return shader_injection.fx_rcas_sharpening >= 1.f; },
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting({
        .key = "FxGrainStrength",
        .binding = &shader_injection.custom_grain_strength,
        .default_value = 0.f,
        .label = "Film Grain",
        .section = "Effects",
        .parse = [](float value) { return value * 0.01f; },
    }),
    new renodx::utils::settings::Setting{
        .key = "VignetteStrength",
        .binding = &shader_injection.vignette_strength,
        .default_value = 50.f,
        .label = "Vignette Strength",
        .section = "Effects",
        .min = 0.f,
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ChromaticAberrationStrength",
        .binding = &shader_injection.chromatic_aberration_strength,
        .default_value = 50.f,
        .label = "Chromatic Aberration",
        .section = "Effects",
        .tooltip = "Controls the intensity of chromatic aberration effect.",
        .min = 0.f,
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "BloomStrength",
        .binding = &shader_injection.bloom_strength,
        .value_type = renodx::utils::settings::SettingValueType::FLOAT,
        .default_value = 50.f,
        .can_reset = true,
        .label = "Bloom Strength",
        .section = "Effects",
        .tooltip = "Adjusts the intensity of bloom effects.",
        .min = 0.f,
        .max = 100.f,
    },
    new renodx::utils::settings::Setting{
        .key = "RenderReshadeBeforeUI",
        .binding = &current_render_reshade_before_ui,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "ReShade Before UI",
        .section = "Effects",
        .tooltip = "Executes ReShade effects before UI is drawn.",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = std::string("Reshade shader bypass, applies on_drawn after game's deferred lighting pass. Only properly works with DLAA/TAAU 100 scaling atm"),
        .section = "Effects",
        .on_draw = []() {
          ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.0f, 0.0f, 1.0f));
          ImGui::TextWrapped("Reshade shader bypass, applies on_drawn after game's deferred lighting pass. Only properly works with DLAA/TAAU 100 scaling atm");
          ImGui::PopStyleColor();
          return false;
        },
    },
    new renodx::utils::settings::Setting{
        .key = "DisableGameAO",
        .binding = &shader_injection.disable_game_ao,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Disable Game GTAO",
        .section = "Effects",
        .tooltip = "Disables the game's built-in GTAO (Ground Truth Ambient Occlusion).\nUseful when using ReShade-based AO instead.",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "VFXBoost",
        .binding = &shader_injection.perchannelblowout,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "VFX Boost",
        .section = "Rendering Improvements",
        .tooltip = "Boosts supported VFX highlights.",
        .labels = {"Original", "Improved"},
        .on_change_value = [](float, float current) {
          SetVfxBoostTrackingEnabled(IsVisible(current));
        },
    },
    new renodx::utils::settings::Setting{
        .key = "HDRSun",
        .binding = &shader_injection.sun_intensity,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "HDR Sun",
        .section = "Rendering Improvements",
        .tooltip = "Reworks the sun to be more HDR-like",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "Godrays",
        .binding = &shader_injection.godrays_intensity,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Godrays",
        .section = "Rendering Improvements",
        .tooltip = "Controls godray intensity",
        .labels = {"Off", "Vanilla", "2x", "3x"},
    },
    new renodx::utils::settings::Setting{
        .key = "SHADOW_HARDENING",
        .binding = &shader_injection.shadow_hardening,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Improved Shadows",
        .section = "Rendering Improvements",
        .tooltip = "Toggle improved shadow occlusion for objects and foliage",
        .labels = {"Off", "On"},
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "FAKE_CLOUD_SHADOWS",
        .binding = &shader_injection.fake_cloud_shadows,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Cloud Shadows",
        .section = "Rendering Improvements",
        .tooltip = "Toggles fake cloud shadows",
        .labels = {"Off", "On / Vanilla"},
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "FogModification",
        .binding = &shader_injection.fog_modification,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Hue-Preserving Fog",
        .section = "Rendering Improvements",
        .tooltip = "Toggles alternative hue-preserving fog",
        .labels = {"Original", "Alt"},
    },
    new renodx::utils::settings::Setting{
        .key = "CubemapAmbientLink",
        .binding = &shader_injection.cubemap_ambient_link,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Cubemap Ambient Link",
        .section = "Rendering Improvements",
        .tooltip = "Modulates cubemap reflections by ambient luminance",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "GlassTransparency",
        .binding = &shader_injection.glass_transparency,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Glass Transparency",
        .section = "Rendering Improvements",
        .tooltip = "Improves glass rendering to look more transparent and less cloudy/glowing",
        .labels = {"Vanilla", "Improved"},
    },
    new renodx::utils::settings::Setting{
        .key = "ImprovedSSR",
        .binding = &shader_injection.improved_ssr,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "SSR Quality",
        .section = "Rendering Improvements",
        .tooltip = "Controls the game's SSR denoiser behavior.\n"
                   "Vanilla: Original denoiser.\n"
                   "Improved: Sharper reflections on smooth surfaces (metals, glass)\n"
                   "  while retaining proper diffusion on rough surfaces (wood, stone).\n"
                   "  Temporal smoothing is preserved to minimize firefly artifacts.",
        .labels = {"Vanilla", "Improved"},
    },
    new renodx::utils::settings::Setting{
        .key = "FullResolutionSSR",
        .binding = &endfield::full_ssr::enabled,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Full Resolution SSR",
        .section = "Rendering Improvements",
        .tooltip = "Sharper screen-space reflections at full scene resolution. Higher GPU cost.\nVulkan; requires Frame Gen Support.",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "FullResolutionDoF",
        .binding = &endfield::full_dof::enabled,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Full Resolution DoF",
        .section = "Rendering Improvements",
        .tooltip = "Full-resolution depth of field. Higher GPU cost.\nExperimental; unsupported passes use native DoF.\nVulkan; requires Frame Gen Support.",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "FullResolutionGTAO",
        .binding = &endfield::full_gtao::enabled,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Full Resolution GTAO",
        .section = "Rendering Improvements",
        .tooltip = "More detailed ambient occlusion at full scene resolution. Higher GPU cost.\nVulkan; requires Frame Gen Support.",
        .labels = {"Off", "On"},
    },
    new renodx::utils::settings::Setting{
        .key = "ImprovedGTAO",
        .binding = &shader_injection.improved_gtao,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "Improved GTAO",
        .section = "Rendering Improvements",
        .tooltip = "Improves vanilla GTAO with visibility bitmask and AO modulation on direct lights (spotlights, point lights).",
        .labels = {"Original", "Improved"},
    },
    new renodx::utils::settings::Setting{
        .key = "SwapChainCustomColorSpace",
        .binding = &shader_injection.swap_chain_custom_color_space,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Custom Color Space",
        .section = "Display Output",
        .tooltip = "Selects output color space"
                   "\nUS Modern for BT.709 D65."
                   "\nJPN Modern for BT.709 D93."
                   "\nUS CRT for BT.601 (NTSC-U)."
                   "\nJPN CRT for BT.601 ARIB-TR-B9 D93 (NTSC-J)."
                   "\nDefault: US CRT",
        .labels = {
            "US Modern",
            "JPN Modern",
            "US CRT",
            "JPN CRT",
        },
        .is_visible = []() { return settings[0]->GetValue() >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "SwapChainEncoding",
        .binding = &shader_injection.swap_chain_encoding,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 4.f,
        .label = "Encoding",
        .section = "Display Output",
        .tooltip = "Selects SDR, HDR10/PQ, or scRGB output. Output format changes apply when the game recreates its swapchain (normally on restart).",
        .labels = {"None", "SRGB", "2.2", "2.4", "HDR10", "scRGB"},
        .on_change_value = [](float previous, float current) { ApplySwapChainEncodingTarget(current); },
        .is_global = true,
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "FrameGenSupportSetup",
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "Enable Frame Gen Support",
        .section = "Display Output",
        .tooltip = "Add this addon to ReShade early loading. Restart the game, then enable DLSS FG support.",
        .on_click = endfield::early_load::Enable,
        .is_visible = [] { return !endfield::early_load::configured; },
    },
    new renodx::utils::settings::Setting{
        .key = "FrameGenSupport",
        .binding = &endfield::frame_generation::enabled,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Frame Gen Support",
        .section = "Display Output",
        .tooltip = "HDR support for DLSS Frame Generation. Restart after changes.",
        .labels = {"Off", "DLSS FG"},
        .on_change_value = [](float, float current) {
          if (current < 0.5f) endfield::frame_generation::stopped.store(true); },
        .is_global = true,
        .is_visible = [] { return endfield::early_load::configured; },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "HDR10 output is required for Frame Gen Support. Select HDR10 and restart the game.",
        .section = "Display Output",
        .tint = 0xE6AD45,
        .is_visible = [] {
          return endfield::frame_generation::requested_at_startup
                 && endfield::early_load::configured_at_startup && !endfield::frame_generation::active_at_startup;
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "Restart game to apply Frame Gen Support changes.",
        .section = "Display Output",
        .tint = 0xE6AD45,
        .is_visible = [] {
          return (endfield::early_load::configured && !endfield::early_load::configured_at_startup)
                 || endfield::frame_generation::stopped.load()
                 || ((endfield::frame_generation::enabled >= 0.5f) != endfield::frame_generation::requested_at_startup);
        },
    },
    new renodx::utils::settings::Setting{
        .key = "IntermediateDecoding",
        .binding = &shader_injection.intermediate_encoding,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Intermediate Encoding",
        .section = "Display Output",
        .labels = {"Auto", "None", "SRGB", "2.2", "2.4"},
        .is_enabled = []() { return shader_injection.tone_map_type >= 1; },
        .parse = [](float value) {
            if (value == 0) return shader_injection.gamma_correction + 1.f;
            return value - 1.f; },
        .is_visible = []() { return false; },
    },
    new renodx::utils::settings::Setting{
        .key = "SwapChainDecoding",
        .binding = &shader_injection.swap_chain_decoding,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Swapchain Decoding",
        .section = "Display Output",
        .labels = {"Auto", "None", "SRGB", "2.2", "2.4"},
        .is_enabled = []() { return shader_injection.tone_map_type >= 1; },
        .parse = [](float value) {
            if (value == 0) return shader_injection.intermediate_encoding;
            return value - 1.f; },
        .is_visible = []() { return false; },
    },
    new renodx::utils::settings::Setting{
        .key = "SwapChainClampColorSpace",
        .binding = &shader_injection.swap_chain_clamp_color_space,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 2.f,
        .label = "Clamp Color Space",
        .section = "Display Output",
        .labels = {"None", "BT709", "BT2020", "AP1"},
        .is_enabled = []() { return shader_injection.tone_map_type >= 1; },
        .parse = [](float value) { return value - 1.f; },
        .is_visible = []() { return false; },
    },
    new renodx::utils::settings::Setting{
        .key = "FPSUnlock",
        .binding = &endfield::frame_rate::unlock,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .can_reset = false,
        .label = "FPS Unlock",
        .section = "FPS Limit",
        .tooltip = "Removes the game's FPS cap and VSync.",
        .labels = {"Off", "On"},
        .on_change_value = [](float, float current) {
          const std::unique_lock lock(endfield::frame_rate::mutex);
          endfield::frame_rate::UpdateUnlock(current >= 0.5f);
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "FPSLimit",
        .binding = &endfield::frame_rate::limit,
        .default_value = 0.f,
        .can_reset = false,
        .label = "FPS Limit",
        .section = "FPS Limit",
        .tooltip = "Limits gameplay FPS.",
        .min = 0.f,
        .max = 480.f,
        .format = "%.0f FPS",
        .parse = [](float value) { return value <= 0.f ? 0.f : std::clamp(value, 15.f, 480.f); },
        .is_global = true,
        .is_visible = [] { return false; },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "FPS Limit",
        .section = "FPS Limit",
        .on_draw = [] { return endfield::menu::DrawFpsLimit("FPSLimit", {60, 120, 180}); },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "FrameGenerationFPSLimit",
        .binding = &endfield::frame_rate::fg_limit,
        .default_value = 0.f,
        .can_reset = false,
        .label = "Framegen FPS Limit",
        .section = "FPS Limit",
        .tooltip = "Limits FPS with Frame Generation.",
        .min = 0.f,
        .max = 480.f,
        .format = "%.0f FPS",
        .parse = [](float value) { return value <= 0.f ? 0.f : std::clamp(value, 15.f, 480.f); },
        .is_global = true,
        .is_visible = [] { return false; },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Framegen FPS Limit",
        .section = "FPS Limit",
        .on_draw = [] { return endfield::menu::DrawFpsLimit("FrameGenerationFPSLimit", {120, 240, 360}); },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "BackgroundFPSLimit",
        .binding = &endfield::frame_rate::background_limit,
        .default_value = 0.f,
        .can_reset = false,
        .label = "Background FPS Limit",
        .section = "FPS Limit",
        .tooltip = "Limits FPS while tabbed out.",
        .min = 0.f,
        .max = 120.f,
        .format = "%.0f FPS",
        .parse = [](float value) { return value <= 0.f ? 0.f : std::clamp(value, 15.f, 120.f); },
        .is_global = true,
        .is_visible = [] { return false; },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Background FPS Limit",
        .section = "FPS Limit",
        .on_draw = [] { return endfield::menu::DrawFpsLimit("BackgroundFPSLimit", {30, 60, 120}); },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "AutoColorCorrectionDefaults",
        .binding = &auto_color_correction_defaults,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Auto Correction Defaults",
        .section = "Grading Presets",
        .tooltip = "Apply correction defaults when changing tone mapper or correction method.",
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "TechTestLook",
        .binding = &shader_injection.tech_test_look,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Tech Test Look",
        .section = "Grading Presets",
        .is_visible = [] { return false; },
    },
    new renodx::utils::settings::Setting{
        .key = "GradingPreset",
        .binding = &active_grading_preset,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 3.f,
        .label = "Grading Preset",
        .section = "Grading Presets",
        .is_visible = [] { return false; },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Reset / SDR / Tech Test Look / HDR Look",
        .section = "Grading Presets",
        .on_draw = [] {
          const char* labels[] = {"SDR", "Tech Test Look", "HDR Look", "Reset"};
          for (int position = 0; position < 4; ++position) {
            const int index = (position + 3) % 4;
            const float width = ImGui::CalcTextSize(labels[index]).x + ImGui::GetStyle().FramePadding.x * 2.f;
            if (position > 0) {
              ImGui::SameLine();
              if (ImGui::GetContentRegionAvail().x < width) {
                ImGui::NewLine();
              }
            }
            if (ImGui::Button(labels[index])) {
              pending_grading_preset = index;
            }
          }
          ImGui::Text("Active preset: %s", shader_injection.tech_test_look >= 1.f ? "Tech Test Look"
                                                                                  : (active_grading_preset == 3.f ? "Defaults" : labels[std::clamp(static_cast<int>(active_grading_preset), 0, 3)]));
          return false;
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "About RenoDX Endfield",
        .section = "About",
        .on_draw = [] {
          endfield::menu::DrawAbout();
          return false;
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "Community",
        .section = "Links",
        .tint = 0x5865F2,
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Discord",
        .section = "Links",
        .group = "community",
        .tooltip = "https://discord.com/invite/renodx",
        .tint = 0x5865F2,
        .on_draw = [] {
          return endfield::menu::DrawLink("Discord", "https://discord.com/invite/", "renodx", 0x5865F2, 1);
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "Mods & Source",
        .section = "Links",
        .tint = 0xA6B1C2,
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "GitHub",
        .section = "Links",
        .group = "mods",
        .tooltip = "https://github.com/ItsTheSewerRat/RenoDX",
        .tint = 0x2B3137,
        .on_draw = [] {
          return endfield::menu::DrawLink("GitHub", "https://github.com/", "ItsTheSewerRat/RenoDX", 0x2B3137, 2);
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "More Mods",
        .section = "Links",
        .group = "mods",
        .tooltip = "https://github.com/clshortfuse/renodx/wiki/Mods",
        .tint = 0x2B3137,
        .on_draw = [] {
          return endfield::menu::DrawLink("More Mods", "https://github.com/", "clshortfuse/renodx/wiki/Mods", 0x2B3137, 1);
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "Support",
        .section = "Links",
        .tint = 0xFF5A16,
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Ko-fi Rat",
        .section = "Links",
        .group = "support",
        .tooltip = "https://ko-fi.com/itsarat",
        .tint = 0xFF5A16,
        .on_draw = [] {
          return endfield::menu::DrawLink("Ko-fi Rat", "https://ko-fi.com/", "itsarat", 0xFF5A16, 3);
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Ko-fi ShortFuse",
        .section = "Links",
        .group = "support",
        .tooltip = "https://ko-fi.com/shortfuse",
        .tint = 0xFF5A16,
        .on_draw = [] {
          return endfield::menu::DrawLink("Ko-fi ShortFuse", "https://ko-fi.com/", "shortfuse", 0xFF5A16, 2);
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .label = "Ko-fi Spiwar",
        .section = "Links",
        .group = "support",
        .tooltip = "https://ko-fi.com/spiwar",
        .tint = 0xFF5A16,
        .on_draw = [] {
          return endfield::menu::DrawLink("Ko-fi Spiwar", "https://ko-fi.com/", "spiwar", 0xFF5A16, 1);
        },
        .is_global = true,
    },
};

void OnPresetOff() {
  renodx::utils::settings::UpdateSetting("ToneMapType", 0.f);
  renodx::utils::settings::UpdateSetting("ColorCorrectionMethod", 0.f);
  renodx::utils::settings::UpdateSetting("ToneMapHueShift", 0.f);
  renodx::utils::settings::UpdateSetting("ToneMapPerChannelBlowout", 0.f);
  renodx::utils::settings::UpdateSetting("ColorGradeScene", 100.f);
  renodx::utils::settings::UpdateSetting("ToneMapPeakNits", 203.f);
  renodx::utils::settings::UpdateSetting("ToneMapGameNits", 203.f);
  renodx::utils::settings::UpdateSetting("ToneMapUINits", 203.f);
  renodx::utils::settings::UpdateSetting("ToneMapGammaCorrection", 1.f);
  renodx::utils::settings::UpdateSetting("GammaCorrection", 1.f);
  renodx::utils::settings::UpdateSetting("SwapChainGammaCorrection", 1.f);
  renodx::utils::settings::UpdateSetting("HDRSun", 0.f);
  renodx::utils::settings::UpdateSetting("Godrays", 1.f);
  renodx::utils::settings::UpdateSetting("SHADOW_HARDENING", 0.f);
  renodx::utils::settings::UpdateSetting("FogModification", 0.f);
  renodx::utils::settings::UpdateSetting("CubemapAmbientLink", 0.f);
  renodx::utils::settings::UpdateSetting("GlassTransparency", 0.f);
  renodx::utils::settings::UpdateSetting("VFXBoost", 0.f);
  SetVfxBoostTrackingEnabled(false);
  renodx::utils::settings::UpdateSetting("ImprovedSSR", 0.f);
  renodx::utils::settings::UpdateSetting("ImprovedGTAO", 0.f);
  renodx::utils::settings::UpdateSetting("FullResolutionGTAO", 0.f);
  renodx::utils::settings::UpdateSetting("FullResolutionSSR", 0.f);
  renodx::utils::settings::UpdateSetting("FullResolutionDoF", 0.f);
  renodx::utils::settings::UpdateSetting("TechTestLook", 0.f);
}

bool OnDraw(
    reshade::api::command_list* cmd_list,
    uint32_t vertex_count,
    uint32_t instance_count,
    uint32_t first_vertex,
    uint32_t first_instance) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::UI_CLASSIFY);
  ObserveHudDraw(cmd_list, vertex_count, false);
  shader_injection.latency_bar_draw_opacity = 1.f;
  return false;
}

bool OnDrawIndexed(
    reshade::api::command_list* cmd_list,
    uint32_t index_count,
    uint32_t instance_count,
    uint32_t first_index,
    int32_t vertex_offset,
    uint32_t first_instance) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::UI_CLASSIFY);
  constexpr uint32_t PING_INDEX_COUNT = 18;
  constexpr uint32_t PING_FIRST_INDEX = 0;
  constexpr int32_t PING_VERTEX_OFFSET = 0;
  constexpr uint32_t UID_FIRST_INDEX = 18;
  constexpr uint32_t UID_MIN_INDEX_COUNT = 100;
  constexpr int32_t UID_VERTEX_OFFSET = 12;

  const bool ui_hidden = !IsVisible(shader_injection.ui_visibility);
  const bool ping_geometry_candidate =
      index_count == PING_INDEX_COUNT
      && first_index == PING_FIRST_INDEX
      && vertex_offset == PING_VERTEX_OFFSET;
  const bool uid_geometry_candidate =
      first_index == UID_FIRST_INDEX
      && index_count > UID_MIN_INDEX_COUNT
      && vertex_offset == UID_VERTEX_OFFSET;
  const bool reset_text_candidates = !ui_hidden && !ping_geometry_candidate && !uid_geometry_candidate;
  // Preserve the preceding non-indexed draw count used to distinguish text batches.
  // Commit the common state changes with HUD observation's existing lock.
  const auto previous_vertex_count = ObserveHudDraw(cmd_list, 0u, reset_text_candidates);
  shader_injection.latency_bar_draw_opacity = 1.f;
  if (reset_text_candidates) return false;
  const uint64_t command_list_key = GetCommandListKey(cmd_list);

  auto* shader_state = renodx::utils::shader::GetCurrentState(cmd_list);
  const uint32_t vertex_shader_hash =
      shader_state != nullptr && ping_geometry_candidate
          ? renodx::utils::shader::GetCurrentVertexShaderHash(shader_state)
          : 0u;
  const uint32_t pixel_shader_hash = shader_state != nullptr
                                         ? renodx::utils::shader::GetCurrentPixelShaderHash(shader_state)
                                         : 0u;

  if (ui_hidden
      && (std::ranges::find(kVulkanDirectHidePixelShaderHashes, pixel_shader_hash)
              != kVulkanDirectHidePixelShaderHashes.end()
          || (cmd_list->get_device()->get_api() == reshade::api::device_api::d3d11
              && pixel_shader_hash == 0x1529ADE6u))) {
    return true;
  }

  const bool is_latency_bar_draw_candidate =
      ping_geometry_candidate
      && ((vertex_shader_hash == kVulkanLatencyBarShaderPair.vertex_shader_hash
           && pixel_shader_hash == kVulkanLatencyBarShaderPair.pixel_shader_hash)
          || (vertex_shader_hash == 0x780B88C8u && pixel_shader_hash == 0xFF6B00AAu)
          || (vertex_shader_hash == 0x8DE17797u && pixel_shader_hash == 0x7BA34F42u)
          || (vertex_shader_hash == 0xF4EF16E9u && pixel_shader_hash == 0x974511A9u));
  const bool is_shared_uid_ping_draw_candidate =
      ping_geometry_candidate
      && ((vertex_shader_hash == kVulkanSharedUidPingShaderPair.vertex_shader_hash
           && pixel_shader_hash == kVulkanSharedUidPingShaderPair.pixel_shader_hash)
          || (vertex_shader_hash == 0x5239B70Eu && pixel_shader_hash == 0xECB4AA48u));
  if (is_latency_bar_draw_candidate || is_shared_uid_ping_draw_candidate) {
    bool is_ping_input_candidate = false;
    {
      const std::lock_guard lock(ui_draw_detection_mutex);
      auto& state = ui_draw_detection_states[command_list_key];
      state.is_latency_bar_draw_candidate = is_latency_bar_draw_candidate;
      state.is_ping_input_candidate = previous_vertex_count == 0;
      is_ping_input_candidate = state.is_ping_input_candidate;
      if (state.is_ping_input_candidate) {
        state.is_ping_drawn = true;
      }
    }
    if (!is_shared_uid_ping_draw_candidate || !is_ping_input_candidate) return false;
    if (ui_hidden) return true;
    if (IsVisible(shader_injection.ping_text_opacity)) return false;
    return DrawOutsideLatencyBar(cmd_list, index_count, instance_count, first_index,
                                 vertex_offset, first_instance);
  }

  bool is_uid_input_candidate = false;
  {
    const std::lock_guard lock(ui_draw_detection_mutex);
    auto& state = ui_draw_detection_states[command_list_key];
    // A preceding latency draw cannot identify later sprite draws as text.
    // Dialogue artwork can reuse these index offsets and must not be clipped.
    state.is_uid_input_candidate = uid_geometry_candidate
                                   && (pixel_shader_hash == kVulkanUidPixelShaderHash
                                       || pixel_shader_hash == kVulkanSharedUidPingPixelShaderHash
                                       || pixel_shader_hash == 0xECB4AA48u
                                       || pixel_shader_hash == 0xC2B8AB6Bu);
    is_uid_input_candidate = state.is_uid_input_candidate;
  }

  if (!is_uid_input_candidate) {
    return false;
  }
  if (!IsVisible(shader_injection.ui_visibility)) return true;

  const bool show_uid_text = IsVisible(shader_injection.status_text_opacity);
  const bool show_latency_text = IsVisible(shader_injection.latency_text_opacity);
  if (show_uid_text && show_latency_text) return false;
  if (!show_uid_text && !show_latency_text) return true;

  return DrawTextRegion(
      cmd_list,
      index_count,
      instance_count,
      first_index,
      vertex_offset,
      first_instance,
      show_latency_text);
}

// Classify or consume UI draws before shader callbacks can inject or replay them.
// Separate ReShade draw handlers can run after the cross-addon dispatcher.
inline constexpr auto OnUiCommand = []<typename Arguments>(
                                        renodx::utils::command_action::CommandContext<Arguments>& context)
    -> renodx::utils::command_action::CallbackResult<
        renodx::utils::command_action::CommandContext<Arguments>> {
  if (!endfield::renderer::IsSupported(context.cmd_list->get_device())) return {};
  if constexpr (std::is_same_v<Arguments, renodx::utils::command_action::DrawIndexedArguments>) {
    return {.bypass = OnDrawIndexed(
                context.cmd_list, context.arguments.index_count,
                context.arguments.instance_count, context.arguments.first_index,
                context.arguments.vertex_offset, context.arguments.first_instance)};
  } else if constexpr (std::is_same_v<Arguments, renodx::utils::command_action::DrawArguments>) {
    return {.bypass = OnDraw(
                context.cmd_list, context.arguments.vertex_count,
                context.arguments.instance_count, context.arguments.first_vertex,
                context.arguments.first_instance)};
  }
  return {};
};

void OnInitSwapChainOutput(reshade::api::swapchain* swapchain, bool) {
  if (!endfield::renderer::IsSupported(swapchain->get_device())) return;
  if (!renodx::mods::swapchain::IsUpgraded(swapchain)) return;

  swap_chain_output_initialized = false;
  swap_chain_target_sync_pending = true;
  SetActiveSwapChainEncoding(requested_swap_chain_encoding);
}

void OnPresent(reshade::api::command_queue* queue,
               reshade::api::swapchain* swapchain,
               const reshade::api::rect* source_rect,
               const reshade::api::rect* dest_rect,
               uint32_t dirty_rect_count,
               const reshade::api::rect* dirty_rects) {
  if (!endfield::renderer::IsSupported(queue->get_device())) return;
  endfield::performance::Scope performance_scope(endfield::performance::Metric::PRESENT);
  if ((endfield::frame_generation::enabled < 0.5f || endfield::frame_generation::stopped.load())
      && endfield::frame_generation::installed.load()) {
    endfield::frame_generation::stopped.store(true);
    endfield::frame_generation::StopHooks();
  }
  endfield::frame_rate::OnPresent(swapchain, endfield::frame_generation::installed.load());
  static uint32_t random_state = 0x9E3779B9u;
  random_state = random_state * 1664525u + 1013904223u;
  shader_injection.custom_random = static_cast<float>(random_state >> 8u) / 16777216.f;

  ProcessPendingVfxTextureReadback(queue);

  auto* device = queue->get_device();
  const auto back_buffer = swapchain->get_current_back_buffer();
  const auto bb = device->get_resource_desc(back_buffer);

  {
    endfield::performance::Scope input_scope(endfield::performance::Metric::HUD_INPUT);
    const auto window = static_cast<HWND>(swapchain->get_hwnd());
    POINT mouse = {};
    RECT client = {};
    CURSORINFO cursor = {.cbSize = sizeof(CURSORINFO)};
    const bool foreground = window != nullptr && GetForegroundWindow() == window;
    const bool has_cursor = foreground && GetCursorInfo(&cursor)
                            && (cursor.flags & CURSOR_SHOWING) != 0u && GetCursorPos(&mouse)
                            && ScreenToClient(window, &mouse) && GetClientRect(window, &client)
                            && client.right > 0 && client.bottom > 0;
    int hovered = -1;
    int button_hovered = -1;
    int dialogue_hovered = -1;
    const std::lock_guard lock(ui_draw_detection_mutex);
    if (has_cursor) {
      // Map the cursor through the aspect-preserving presentation rectangle.
      // Client coordinates include bars when the selected resolution has a different aspect.
      float image_width = static_cast<float>(client.right);
      float image_height = image_width / hud_render_aspect;
      if (image_height > client.bottom) {
        image_height = static_cast<float>(client.bottom);
        image_width = image_height * hud_render_aspect;
      }
      float left = (client.right - image_width) * 0.5f;
      float top = (client.bottom - image_height) * 0.5f;
      if (dest_rect != nullptr && dest_rect->right > dest_rect->left && dest_rect->bottom > dest_rect->top) {
        left = static_cast<float>(dest_rect->left);
        top = static_cast<float>(dest_rect->top);
        image_width = static_cast<float>(dest_rect->right - dest_rect->left);
        image_height = static_cast<float>(dest_rect->bottom - dest_rect->top);
      }
      const float x = static_cast<float>(mouse.x) - left;
      const float y = static_cast<float>(mouse.y) - top;
      if (x >= 0.f && y >= 0.f && x < image_width && y < image_height) {
        const float scale = EndfieldHudScale(image_height, 1.f / hud_render_aspect);
        hovered = EndfieldHudRegion(x * scale, y * scale, image_width * scale, image_height * scale);
        button_hovered = EndfieldHudButton(x * scale, y * scale, image_width * scale, image_height * scale);
        dialogue_hovered = EndfieldDialogueButton(x * scale, y * scale, image_width * scale);
      }
    }
    const double now = std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
    hud_revealed_buttons = 0u;
    for (int button = 0; button < ENDFIELD_HUD_BUTTON_COUNT; ++button) {
      const int group = (button < 6 || button == ENDFIELD_HUD_DIJIANG_BUTTON ? 2 : (button == 17 ? 4 : 3));
      const auto& control = hud_controls[group];
      if (hud_button_controls[button].mode >= 0.5f || hud_individual_reveal < 0.5f
          || control.reveal_hover < 0.5f || control.mode < 0.5f || hotkey_input_active) {
        hud_button_deadlines[button] = 0.;
        continue;
      }
      if (button_hovered == button) {
        hud_button_deadlines[button] = now + (control.mode >= 1.5f ? std::clamp(control.delay, 3.f, 300.f) : 0.);
      }
      if (button_hovered == button || now < hud_button_deadlines[button]) {
        hud_revealed_buttons |= 1u << button;
      }
    }
    // Command-list reset and the draw sequence delimit HUD permission. Present
    // can overlap recording another frame and must not clear that frame's state.
    hud_hovered = hovered;
    hud_button_hovered = button_hovered;
    dialogue_button_hovered = dialogue_hovered;
    // Focus gates cursor input only. Alt-tabbing must not reveal a hidden HUD.
    hud_input_allowed = !hotkey_input_active;
    hud_parameters_dirty = true;
  }

  // Keep proxy encoding matched to the active native surface format.
  if (bb.type != reshade::api::resource_type::unknown) {
    const auto format = reshade::api::format_to_default_typed(
        bb.texture.format, 0);
    const auto is_format_compatible = [format](float encoding_value) {
      if (encoding_value == 4.f) {
        return format == reshade::api::format::r10g10b10a2_unorm;
      }
      if (encoding_value == 5.f) {
        return format == reshade::api::format::r16g16b16a16_float;
      }
      return format == reshade::api::format::r8g8b8a8_unorm
             || format == reshade::api::format::r8g8b8a8_unorm_srgb
             || format == reshade::api::format::b8g8r8a8_unorm
             || format == reshade::api::format::b8g8r8a8_unorm_srgb;
    };

    if (is_format_compatible(requested_swap_chain_encoding)) {
      SetActiveSwapChainEncoding(requested_swap_chain_encoding);
    } else {
      if (!swap_chain_output_initialized
          || !is_format_compatible(active_swap_chain_encoding)) {
        if (format == reshade::api::format::r10g10b10a2_unorm) {
          SetActiveSwapChainEncoding(4.f);
        } else if (format == reshade::api::format::r16g16b16a16_float) {
          SetActiveSwapChainEncoding(5.f);
        } else {
          SetActiveSwapChainEncoding(
              requested_swap_chain_encoding < 4.f ? requested_swap_chain_encoding : 1.f);
        }
      } else {
        SetActiveSwapChainEncoding(active_swap_chain_encoding);
      }
    }

    if (swap_chain_target_sync_pending) {
      renodx::utils::swapchain::ChangeColorSpace(
          swapchain, GetSwapChainColorSpace(active_swap_chain_encoding));
      swap_chain_target_sync_pending = false;
    }
    swap_chain_output_initialized = true;
  } else {
    // This callback is registered before the shared swapchain callback, so the
    // compact output payload is current before the proxy pass is submitted.
    SyncSwapChainInjection();
  }

  if (endfield::frame_generation::active_at_startup && !endfield::frame_generation::stopped.load()) {
    static uint32_t retry_frame = 0u;
    if (retry_frame++ % 120u == 0u) {
      endfield::frame_generation::OnInitSwapchain(swapchain, false);
    }
  }
  if (endfield::frame_generation::installed.load()) {
    endfield::frame_generation::OnPresent(swapchain, back_buffer, &swap_chain_injection);
  }

  if (bb.type != reshade::api::resource_type::unknown) {
    shader_injection.ui_aspect_ratio = static_cast<float>(bb.texture.height) / static_cast<float>(bb.texture.width);
  }

  shader_injection.latency_bar_draw_opacity = 1.f;

  if (pending_grading_preset == 3) {
    renodx::utils::settings::UpdateSetting("GammaCorrection", shader_injection.tone_map_type == 0.f ? 0.f : 1.f);
    renodx::utils::settings::UpdateSetting("SwapChainGammaCorrection", 1.f);
  } else if (pending_grading_preset == 0) {
    renodx::utils::settings::UpdateSetting("ToneMapType", 0.f);
  } else if ((pending_grading_preset == 1 || pending_grading_preset == 2)
             && shader_injection.tone_map_type == 0.f) {
    renodx::utils::settings::UpdateSetting("ToneMapType", 2.f);
  }

  if (pending_grading_preset >= 0) {
    {
      const std::unique_lock lock(renodx::utils::mutex::global_mutex);
      RefreshColorCorrectionDefaults(true);
    }
    const bool hdr_improvements = pending_grading_preset == 1 || pending_grading_preset == 2
                                  || (pending_grading_preset == 3 && shader_injection.tone_map_type > 0.f);
    renodx::utils::settings::UpdateSetting("HDRSun", hdr_improvements ? 1.f : 0.f);
    renodx::utils::settings::UpdateSetting("VFXBoost", hdr_improvements ? 1.f : 0.f);
    SetVfxBoostTrackingEnabled(hdr_improvements);
    renodx::utils::settings::UpdateSetting("TechTestLook", pending_grading_preset == 1 ? 1.f : 0.f);
    renodx::utils::settings::UpdateSetting("GradingPreset", static_cast<float>(pending_grading_preset));
    if (pending_grading_preset != 3) {
      renodx::utils::settings::UpdateSetting("SwapChainEncoding", pending_grading_preset == 0 ? 1.f : 4.f);
      ApplySwapChainEncodingTarget(pending_grading_preset == 0 ? 1.f : 4.f);
    }
    for (auto* setting : settings) {
      if (setting->section == "Color Grading" && !setting->key.empty() && setting->HasNumericValue()) {
        renodx::utils::settings::UpdateSetting(setting->key, setting->default_value);
      }
    }
  }
  if (pending_grading_preset == 0) {
    renodx::utils::settings::UpdateSetting("GammaCorrection", 0.f);
    renodx::utils::settings::UpdateSetting("SwapChainGammaCorrection", 0.f);
    renodx::utils::settings::UpdateSetting("ToneMapHueShift", 0.f);
    renodx::utils::settings::UpdateSetting("ToneMapPerChannelBlowout", 0.f);
    renodx::utils::settings::UpdateSetting("BloomStrength", 50.f);
  } else if (pending_grading_preset == 1) {
    renodx::utils::settings::UpdateSetting("GammaCorrection", 2.f);
    renodx::utils::settings::UpdateSetting("SwapChainGammaCorrection", 2.f);
    renodx::utils::settings::UpdateSetting("BloomStrength", 60.f);
    renodx::utils::settings::UpdateSetting("ColorGradeExposure", 0.75f);
    renodx::utils::settings::UpdateSetting("ColorGradeHighlights", 55.f);
    renodx::utils::settings::UpdateSetting("ColorGradeShadows", 80.f);
    renodx::utils::settings::UpdateSetting("ColorGradeContrast", 55.f);
    renodx::utils::settings::UpdateSetting("ColorGradeSaturation", 45.f);
    renodx::utils::settings::UpdateSetting("ColorGradeHighlightSaturation", 50.f);
    renodx::utils::settings::UpdateSetting("ColorGradeBlowout", 30.f);
    renodx::utils::settings::UpdateSetting("ColorGradeFlare", 0.f);
    renodx::utils::settings::UpdateSetting("ColorGradeScene", 100.f);
  } else if (pending_grading_preset == 2) {
    renodx::utils::settings::UpdateSetting("GammaCorrection", 1.f);
    renodx::utils::settings::UpdateSetting("SwapChainGammaCorrection", 1.f);
    renodx::utils::settings::UpdateSetting("ColorGradeExposure", 0.8f);
    renodx::utils::settings::UpdateSetting("ColorGradeHighlights", 55.f);
    renodx::utils::settings::UpdateSetting("ColorGradeShadows", 50.f);
    renodx::utils::settings::UpdateSetting("ColorGradeContrast", 55.f);
    renodx::utils::settings::UpdateSetting("ColorGradeSaturation", 50.f);
    renodx::utils::settings::UpdateSetting("ColorGradeHighlightSaturation", 50.f);
    renodx::utils::settings::UpdateSetting("ColorGradeBlowout", 0.f);
    renodx::utils::settings::UpdateSetting("ColorGradeFlare", 0.f);
    renodx::utils::settings::UpdateSetting("ColorGradeScene", 100.f);
    renodx::utils::settings::UpdateSetting("BloomStrength", 60.f);
  }
  if (pending_grading_preset >= 0 && !renodx::utils::settings::IsPresetOff()) {
    // These buttons apply on present, after the overlay's automatic save.
    renodx::utils::settings::SaveSettings();
    renodx::utils::settings::SaveGlobalSettings();
  }
  pending_grading_preset = -1;

  if (ui_toggle_hotkey != 0 && !hotkey_input_active) {
    bool key_down = (GetAsyncKeyState(ui_toggle_hotkey) & 0x8000) != 0;
    if (key_down && !ui_toggle_key_was_pressed) {
      shader_injection.ui_visibility = (shader_injection.ui_visibility == 0.f) ? 1.f : 0.f;
      renodx::utils::settings::UpdateSetting("UIVisibility", shader_injection.ui_visibility);
    }
    ui_toggle_key_was_pressed = key_down;
  }
}

bool initialized = false;
bool renodx_runtime_attached = false;
bool frame_generation_runtime_attached = false;

void UseRenoDXRuntime(DWORD fdw_reason) {
  renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff, [] {
    // Loading a saved slot is not a manual tone-mapper change. Preserve its grade.
    if (shader_injection.tone_map_type >= 3.f) {
      renodx::utils::settings::UpdateSetting("ToneMapType", 2.f);
    }
    RefreshColorCorrectionDefaults();
    pending_grading_preset = -1;
    reshade::set_config_value(nullptr, "renodx", "SelectedPreset", renodx::utils::settings::preset_index);
  });
  if (fdw_reason == DLL_PROCESS_ATTACH) {
    int selected = 1;
    reshade::get_config_value(nullptr, "renodx", "SelectedPreset", selected);
    renodx::utils::settings::preset_index = std::clamp(selected, 0, 3);
    if (renodx::utils::settings::preset_index == 0) {
      OnPresetOff();
    } else if (renodx::utils::settings::preset_index != 1) {
      renodx::utils::settings::LoadSettings(renodx::utils::settings::GetCurrentPresetName());
    }
    RefreshColorCorrectionDefaults();
  }
  endfield::renderer::UseOverlay(fdw_reason);
  if (fdw_reason == DLL_PROCESS_ATTACH) {
    if (shader_injection.tone_map_type >= 3.f) {
      renodx::utils::settings::UpdateSetting("ToneMapType", 2.f);
    }
    SetVfxBoostTrackingEnabled(IsVisible(shader_injection.perchannelblowout));
    // UID/ping clipping needs the current UI scissor state.
    renodx::utils::state::use_snapshot = true;
  }
  SyncSwapChainInjection();
  renodx::mods::swapchain::Use(fdw_reason, &swap_chain_injection);
  if (fdw_reason == DLL_PROCESS_ATTACH) {
    renodx::utils::command_action::Register(
        OnUiCommand, {.command_types = renodx::utils::command_action::COMMAND_TYPE_DIRECT_DRAW});
    reshade::register_event<reshade::addon_event::init_device>(endfield::hud::OnInitNotificationDevice);
    reshade::register_event<reshade::addon_event::reset_command_list>(endfield::hud::RestoreDx11Notifications);
    reshade::register_event<reshade::addon_event::destroy_command_list>(endfield::hud::OnDestroyNotificationCommandList);
    reshade::register_event<reshade::addon_event::init_command_list>(endfield::hud::OnInitNotificationCommandList);
    reshade::register_event<reshade::addon_event::copy_descriptor_tables>(endfield::hud::OnCopyHudTextureTables);
    reshade::register_event<reshade::addon_event::update_descriptor_tables>(endfield::hud::OnUpdateHudTextureTables);
    reshade::register_event<reshade::addon_event::destroy_resource_view>(endfield::hud::OnDestroyHudTextureView);
    reshade::register_event<reshade::addon_event::init_resource_view>(endfield::hud::OnInitHudTextureView);
    reshade::register_event<reshade::addon_event::destroy_device>(endfield::hud::OnDestroyHudTextureDevice);
    reshade::register_event<reshade::addon_event::init_device>(endfield::hud::OnInitHudTextureDevice);
    reshade::register_event<reshade::addon_event::init_swapchain>(endfield::hud::OnInitNotificationSwapchain);
    reshade::register_event<reshade::addon_event::destroy_device>(endfield::hud::OnDestroyNotificationDevice);
  } else if (fdw_reason == DLL_PROCESS_DETACH) {
    renodx::utils::command_action::Unregister(OnUiCommand);
    reshade::unregister_event<reshade::addon_event::init_device>(endfield::hud::OnInitNotificationDevice);
    reshade::unregister_event<reshade::addon_event::reset_command_list>(endfield::hud::RestoreDx11Notifications);
    reshade::unregister_event<reshade::addon_event::destroy_command_list>(endfield::hud::OnDestroyNotificationCommandList);
    reshade::unregister_event<reshade::addon_event::init_command_list>(endfield::hud::OnInitNotificationCommandList);
    reshade::unregister_event<reshade::addon_event::copy_descriptor_tables>(endfield::hud::OnCopyHudTextureTables);
    reshade::unregister_event<reshade::addon_event::update_descriptor_tables>(endfield::hud::OnUpdateHudTextureTables);
    reshade::unregister_event<reshade::addon_event::destroy_resource_view>(endfield::hud::OnDestroyHudTextureView);
    reshade::unregister_event<reshade::addon_event::init_resource_view>(endfield::hud::OnInitHudTextureView);
    reshade::unregister_event<reshade::addon_event::destroy_device>(endfield::hud::OnDestroyHudTextureDevice);
    reshade::unregister_event<reshade::addon_event::init_device>(endfield::hud::OnInitHudTextureDevice);
    reshade::unregister_event<reshade::addon_event::init_swapchain>(endfield::hud::OnInitNotificationSwapchain);
    reshade::unregister_event<reshade::addon_event::destroy_device>(endfield::hud::OnDestroyNotificationDevice);
  }
  renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
  renodx::utils::state::Use(fdw_reason);
  endfield::renderer::UseRuntimeEvents(fdw_reason);
  endfield::owned_lut::Use(fdw_reason);
  endfield::full_gtao::Use(fdw_reason);
  endfield::full_ssr::Use(fdw_reason);
  endfield::full_dof::Use(fdw_reason);
}

bool OnCreateGameDevice(reshade::api::device_api api, uint32_t& api_version) {
  (void)api_version;
  if (api != reshade::api::device_api::vulkan && api != reshade::api::device_api::d3d11) return false;
  if (api == reshade::api::device_api::vulkan) endfield::steam_swapchain::TryInstall();

  if (!renodx_runtime_attached) {
    renodx_runtime_attached = true;
    reshade::log::message(reshade::log::level::info, "Initializing shared Endfield runtime for Vulkan/DX11.");
    if (endfield::frame_generation::active_at_startup) renodx::utils::pipeline::cache_subobjects = true;
    UseRenoDXRuntime(DLL_PROCESS_ATTACH);
    reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapChainOutput);
    reshade::register_event<reshade::addon_event::init_swapchain>(endfield::frame_rate::OnSwapchainReset);
    reshade::register_event<reshade::addon_event::destroy_swapchain>(endfield::frame_rate::OnSwapchainReset);
  }
  if (endfield::frame_generation::active_at_startup
      && !frame_generation_runtime_attached) {
    frame_generation_runtime_attached = true;
    endfield::frame_generation::output_parameters = &frame_generation_injection;
    endfield::frame_generation::Use(DLL_PROCESS_ATTACH);
  }
  return false;
}

}  // namespace

extern "C" __declspec(dllexport) constexpr const char* NAME = "RenoDX: Arknights Endfield";
extern "C" __declspec(dllexport) constexpr const char* DESCRIPTION = "RenoDX Vulkan and DirectX 11 support for Arknights: Endfield";

// Expose HDR frame-generation ownership before device callbacks run.
extern "C" __declspec(dllexport) BOOL RenoDXEndfieldOwnsHDRFrameGeneration() {
  return endfield::frame_generation::active_at_startup;
}

extern "C" __declspec(dllexport) void AddonUninit(HMODULE, HMODULE) {
  if (!renodx_runtime_attached) return;
  endfield::frame_rate::Shutdown();
  reshade::unregister_event<reshade::addon_event::init_swapchain>(endfield::frame_rate::OnSwapchainReset);
  reshade::unregister_event<reshade::addon_event::destroy_swapchain>(endfield::frame_rate::OnSwapchainReset);
  endfield::frame_generation::Use(DLL_PROCESS_DETACH);
  endfield::steam_swapchain::Stop();
  frame_generation_runtime_attached = false;
  reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapChainOutput);
  UseRenoDXRuntime(DLL_PROCESS_DETACH);
  renodx_runtime_attached = false;
}

BOOL APIENTRY DllMain(HMODULE h_module, DWORD fdw_reason, LPVOID lpv_reserved) {
  if (fdw_reason == DLL_THREAD_ATTACH || fdw_reason == DLL_THREAD_DETACH) return TRUE;
  if (!IsEndfieldProcess()) return TRUE;

  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH:
      if (!reshade::register_addon(h_module)) return FALSE;

      {
        int prevent_unloading = 0;
        reshade::get_config_value(nullptr, "INSTALL", "PreventUnloading", prevent_unloading);
        if (prevent_unloading != 1) {
          reshade::set_config_value(nullptr, "INSTALL", "PreventUnloading", 1);
        }
        size_t base_path_size = 0;
        reshade::get_reshade_base_path(nullptr, &base_path_size);
        std::vector<char> base_path(base_path_size + 1, '\0');
        reshade::get_reshade_base_path(base_path.data(), &base_path_size);
        if (base_path[0] == '\0') {
          reshade::log::message(reshade::log::level::error, "Endfield: cannot locate ReShade.ini to save PreventUnloading.");
        } else {
          const auto config_path = std::filesystem::u8path(base_path.data()) / L"ReShade.ini";
          if (GetPrivateProfileIntW(L"INSTALL", L"PreventUnloading", 0, config_path.c_str()) != 1) {
            bool saved = WritePrivateProfileStringW(L"INSTALL", L"PreventUnloading", L"1", config_path.c_str()) != FALSE;
            if (saved) {
              WritePrivateProfileStringW(nullptr, nullptr, nullptr, config_path.c_str());
              const auto file = CreateFileW(config_path.c_str(), GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                                            nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
              saved = file != INVALID_HANDLE_VALUE;
              if (saved) {
                saved = FlushFileBuffers(file) != FALSE;
                CloseHandle(file);
              }
              saved = saved && GetPrivateProfileIntW(L"INSTALL", L"PreventUnloading", 0, config_path.c_str()) == 1;
            }
            reshade::log::message(saved ? reshade::log::level::info : reshade::log::level::error,
                                  saved ? "Endfield: saved PreventUnloading=1 to ReShade.ini before unload. Takes effect on the next game launch."
                                        : "Endfield: failed to save and flush PreventUnloading=1 to ReShade.ini.");
          }
        }
        endfield::early_load::addon_module = h_module;
        reshade::get_config_value(nullptr, "renodx", "FrameGenSupport", endfield::frame_generation::enabled);
        endfield::frame_generation::requested_at_startup = endfield::frame_generation::enabled >= 0.5f;
        float encoding = 4.f;
        if (endfield::frame_generation::requested_at_startup) {
          endfield::early_load::Refresh();
          endfield::early_load::configured_at_startup = endfield::early_load::configured;
          reshade::get_config_value(nullptr, "renodx", "SwapChainEncoding", encoding);
        }
        reshade::register_event<reshade::addon_event::init_effect_runtime>(endfield::early_load::OnInitEffectRuntime);
        endfield::frame_generation::active_at_startup = endfield::frame_generation::requested_at_startup
                                                        && endfield::early_load::configured_at_startup && encoding == 4.f;
        reshade::log::message(reshade::log::level::info,
                              endfield::frame_generation::active_at_startup
                                  ? "Endfield: frame generation requested with early loading and HDR10."
                                  : "Endfield: frame generation inactive; no frame-generation hooks or callbacks registered.");
      }
      if (!initialized) {
        InitializeCustomShaders();
        endfield::owned_lut::Configure(&custom_shaders, &shader_injection);
        endfield::full_gtao::settings = &shader_injection;
        for (const auto& [hash, phase] : std::array<std::pair<uint32_t, uint32_t>, 7>{{
                 {0xEC406FCEu, 0}, {0x902C57D5u, 1}, {0x02D76FA7u, 1}, {0xAC758574u, 2},
                 {0xA7971E21u, 3}, {0x55164654u, 4}, {0x364E63F8u, 5}}}) {
          auto& shader = custom_shaders[hash];
          shader.crc32 = hash;
          shader.on_draw = [hash, phase](reshade::api::command_list* cmd) {
            return endfield::full_gtao::OnPass(cmd, phase, hash == 0x02D76FA7u);
          };
        }
        for (const uint32_t hash : {0x940B4A4Cu, 0x9579B7EEu, 0x2A79586Au, 0xDF77B714u,
                                    0x09411DC1u, 0x6DABE597u, 0x102BAE1Fu}) {
          auto& shader = custom_shaders[hash];
          shader.crc32 = hash;
          auto previous = shader.on_draw;
          shader.on_draw = [hash, previous](reshade::api::command_list* cmd) {
            if (previous && !previous(cmd)) return false;
            return endfield::full_ssr::OnPass(cmd, hash);
          };
        }
        for (const uint32_t hash : {0xAD355C5Du, 0x90ACB85Fu, 0xE841D9B6u, 0xF99F7ADCu, 0xFCD0EF11u, 0xA1A223DCu, 0xAFFF0E94u, 0xFC688838u, 0x9E863264u, 0xDA5DBD74u, 0xEDB1F4E6u, 0x439BEA70u, 0x18FEB1CAu, 0x4DE271E2u, 0xDC0F333Du, 0xC7DED937u, 0x1BEEE39Cu}) {
          auto& shader = custom_shaders[hash];
          shader.crc32 = hash;
          shader.on_draw = [hash](reshade::api::command_list* cmd) { return endfield::full_dof::OnDraw(cmd, hash); };
          if (hash == 0xFC688838u || hash == 0x9E863264u) shader.on_drawn = endfield::full_dof::OnDrawn;
        }
        for (const uint32_t hash : {0x2D67A0EAu, 0x5CA4254Du, 0xE2020004u, 0xAD149EE7u, 0x507F5C75u, 0x54CFBF1Fu, 0xF94E911Fu, 0xA7294F21u, 0x2328E4A0u, 0x9400B955u, 0xD66CB6D1u, 0xFAC0229Bu, 0xDBA0E54Cu, 0xECC22237u, 0x8C58F202u, 0x8A77879Au, 0x89435374u, 0x6FD4F09Au, 0x9C29C607u, 0x49D99D14u}) {
          auto& shader = custom_shaders[hash]; shader.crc32 = hash;
          shader.on_draw = [](reshade::api::command_list* cmd) {
            if (endfield::full_dof::enabled >= .5f) {
              if (auto* state = cmd->get_private_data<endfield::full_dof::CommandData>()) {
                state->pending = {}; state->images.clear();
              }
              endfield::full_dof::status = "Native DoF fallback: unsupported blur variant";
            }
            return true;
          };
        }
        renodx::mods::shader::expected_constant_buffer_index = 13;
        renodx::mods::shader::expected_constant_buffer_space = 0;
        renodx::mods::swapchain::expected_constant_buffer_index = 13;
        renodx::mods::swapchain::expected_constant_buffer_space = 0;
        // D3D11's emulated pipeline layout includes the game's constant buffers.
        // The renderer guard separately rejects native Vulkan push constants.
        renodx::mods::shader::allow_multiple_push_constants = true;
        renodx::mods::shader::minimum_constant_buffer_stages =
            reshade::api::shader_stage::vertex
            | reshade::api::shader_stage::pixel
            | reshade::api::shader_stage::compute;
        renodx::mods::swapchain::use_resource_cloning = true;
        renodx::mods::swapchain::ignored_device_apis = {
            reshade::api::device_api::d3d9,
            reshade::api::device_api::d3d10,
            reshade::api::device_api::d3d12,
            reshade::api::device_api::opengl,
        };
        renodx::mods::swapchain::swap_chain_proxy_shaders = {
            {
                reshade::api::device_api::d3d11,
                {
                    .vertex_shader = __swap_chain_dx11_vertex_shader,
                    .pixel_shader = __swap_chain_dx11_pixel_shader,
                },
            },
            {
                reshade::api::device_api::vulkan,
                {
                    .vertex_shader = __swap_chain_proxy_vertex_shader,
                    .pixel_shader = __swap_chain_proxy_pixel_shader,
                },
            },
        };

        renodx::mods::swapchain::force_borderless = false;

        {
          auto* setting = new renodx::utils::settings::Setting{
              .key = "SwapChainPreventFullscreen",
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 1.f,
              .label = "Prevent Fullscreen",
              .section = "Display Output",
              .tooltip = "Prevent exclusive fullscreen for proper HDR",
              .labels = {
                  "Disabled",
                  "Enabled",
              },
              .on_change_value = [](float previous, float current) { renodx::mods::swapchain::prevent_full_screen = (current == 1.f); },
              .is_global = true,
              .is_visible = []() { return false; },
          };
          renodx::utils::settings::LoadSetting(renodx::utils::settings::global_name, setting);
          renodx::mods::swapchain::prevent_full_screen = (setting->GetValue() == 1.f);
          settings.push_back(setting);
        }

        {
          float encoding_value = 4.f;  // default
          reshade::get_config_value(nullptr, renodx::utils::settings::global_name.c_str(), "SwapChainEncoding", encoding_value);
          ApplySwapChainEncodingTarget(encoding_value);
        }

        renodx::mods::swapchain::use_device_proxy = false;
        renodx::mods::swapchain::set_color_space = true;
        renodx::mods::swapchain::device_proxy_wait_idle_source = false;
        renodx::mods::swapchain::device_proxy_wait_idle_destination = false;
        reshade::register_event<reshade::addon_event::present>(OnPresent);
        reshade::register_event<reshade::addon_event::reshade_begin_effects>(OnReshadeBeginEffects);
        reshade::register_event<reshade::addon_event::reshade_finish_effects>(OnReshadeFinishEffects);
        reshade::register_event<reshade::addon_event::reshade_reloaded_effects>(
            InvalidateReshadeResolutionUniformCache);
        reshade::register_event<reshade::addon_event::destroy_effect_runtime>(
            InvalidateReshadeResolutionUniformCache);

        {
          int saved_hotkey = 0;
          if (reshade::get_config_value(nullptr, renodx::utils::settings::global_name.c_str(), "UIVisibilityHotkey", saved_hotkey)) {
            ui_toggle_hotkey = saved_hotkey;
          }
        }

        for (const auto format : {reshade::api::format::r8g8b8a8_unorm,
                                  reshade::api::format::r8g8b8a8_typeless}) {
          renodx::mods::swapchain::swap_chain_upgrade_targets.push_back({
              .old_format = format,
              .new_format = reshade::api::format::r16g16b16a16_float,
              // Patch 1.5 uses RGBA8 render targets for internal render-resolution
              // data. Do not upgrade those alongside the final linear intermediate;
              // keep the HDR upgrade limited to swapchain-sized resources.
              .ignore_size = false,
              .view_upgrades = renodx::utils::resource::VIEW_UPGRADES_RGBA16F,
              .usage_include = reshade::api::resource_usage::render_target,
              .name = "Endfield swapchain-size linear intermediate upgrade",
          });
          // Non-native render sizes need the same HDR range. Eligibility alone
          // does not activate a clone: the post-process callback selects it.
          renodx::mods::swapchain::swap_chain_upgrade_targets.push_back({
              .old_format = format,
              .new_format = reshade::api::format::r16g16b16a16_float,
              .ignore_size = true,
              .use_resource_view_cloning = true,
              .use_resource_view_hot_swap = true,
              .view_upgrades = renodx::utils::resource::VIEW_UPGRADES_RGBA16F,
              .usage_include = reshade::api::resource_usage::render_target,
              .name = "Endfield shader-selected HDR post-process intermediate",
          });
        }
        constexpr std::array<uint32_t, 8> reshade_before_ui_crcs = {
            0x4E327CFCu,
            0x3AEAD136u,
            0x2B455E28u,
            0x1B28B6CCu,
            0x1A15886Au,
            0x133D5009u,
            0xB0D5D8CDu,
            0x223180CFu,
        };
        for (const uint32_t crc : reshade_before_ui_crcs) {
          auto it = custom_shaders.find(crc);
          if (it == custom_shaders.end()) {
            renodx::mods::shader::CustomShader cs{};
            cs.crc32 = crc;
            cs.on_drawn = ExecuteReshadeEffects;
            custom_shaders.emplace(crc, std::move(cs));
          } else {
            it->second.on_drawn = ExecuteReshadeEffects;
          }
        }
        // DX11 foliage/deferred variants occupy the same pre-UI boundary.
        for (const uint32_t crc : {0x0AD61C5Fu, 0xB9399300u, 0xB5FA1D5Bu, 0x07645E88u,
                                   0xB12D19E4u, 0x725DBE7Cu}) {
          auto& shader = custom_shaders[crc];
          shader.crc32 = crc;
          shader.code_by_device[reshade::api::device_api::d3d11] = shader.code;
          shader.on_drawn = ExecuteReshadeEffects;
        }
        const uint32_t improved_gtao_crcs[] = {
            0x43A0000Bu,
            0xDC56DC61u,
            0xDD16F0F8u,
            0x902C57D5u,
            0xAC758574u,
            0x02D76FA7u,
        };
        for (uint32_t crc : improved_gtao_crcs) {
          auto it = custom_shaders.find(crc);
          if (it != custom_shaders.end()) {
            it->second.on_replace = ReplaceImprovedGTAOShader;
          }
        }

        {
          auto it = custom_shaders.find(0x364E63F8u);  // GTAO spatial average
          if (it != custom_shaders.end()) {
            it->second.on_replace = ReplaceDisableGTAOShader;
          }
        }
        custom_shaders.at(0xA683B186u).on_replace = ReplaceDisableGTAOShader;

        for (const uint32_t crc : kVulkanUiVisibilityPixelShaderHashes) {
          RegisterUiVisibilityBypassShader(crc);
        }
        // These native DX11 UI paths need draw filtering, not shader replacement.
        for (const uint32_t crc : {0xC954C30Bu, 0x1529ADE6u}) {
          RegisterUiVisibilityBypassShader(crc);
          custom_shaders.at(crc).code_by_device[reshade::api::device_api::d3d11] = {};
        }
        RegisterUidBypassShader(0xC2B8AB6Bu);
        custom_shaders.at(0xC2B8AB6Bu).code_by_device[reshade::api::device_api::d3d11] = {};

        for (const auto& match : vfx_boost_matches) {
          auto it = custom_shaders.find(match.shader_crc);
          if (it != custom_shaders.end()) {
            it->second.on_replace = [match](reshade::api::command_list* cmd_list) {
              return ReplaceVFXBoostShader(cmd_list, match);
            };
          }
        }
        reshade::register_event<reshade::addon_event::init_command_list>(OnInitVfxCommandList);
        reshade::register_event<reshade::addon_event::reset_command_list>(
            ClearVfxCommandListDescriptors);
        reshade::register_event<reshade::addon_event::destroy_command_list>(
            OnDestroyVfxCommandList);
        reshade::register_event<reshade::addon_event::reset_command_list>(
            ClearUiDrawDetectionState);
        reshade::register_event<reshade::addon_event::destroy_command_list>(
            ClearUiDrawDetectionState);
        reshade::register_event<reshade::addon_event::init_resource>(OnInitDx11VfxResource);
        reshade::register_event<reshade::addon_event::destroy_resource>(OnDestroyDx11VfxResource);
        reshade::register_event<reshade::addon_event::init_resource_view>(OnInitDx11VfxResourceView);
        reshade::register_event<reshade::addon_event::destroy_resource_view>(OnDestroyDx11VfxResourceView);
        reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyVfxDevice);
        reshade::register_event<reshade::addon_event::destroy_resource>(OnDestroyVfxResource);
        reshade::register_event<reshade::addon_event::destroy_resource_view>(OnDestroyVfxResourceView);
        reshade::register_event<reshade::addon_event::update_descriptor_tables>(OnUpdateVfxDescriptorTables);
        reshade::register_event<reshade::addon_event::copy_descriptor_tables>(OnCopyVfxDescriptorTables);
        reshade::register_event<reshade::addon_event::bind_descriptor_tables>(OnBindVfxDescriptorTables);
        reshade::register_event<reshade::addon_event::push_descriptors>(OnPushVfxDescriptors);
        for (const uint32_t crc : kVulkanDirectHidePixelShaderHashes) {
          RegisterUiVisibilityBypassShader(crc);
        }
        RegisterUidBypassShader(kVulkanUidPixelShaderHash);
        custom_shaders.at(kVulkanLatencyBarShaderPair.pixel_shader_hash).on_replace =
            [](reshade::api::command_list* cmd_list) {
              if (IsVisible(shader_injection.ping_text_opacity)) return false;
              const std::lock_guard lock(ui_draw_detection_mutex);
              const auto state = ui_draw_detection_states.find(GetCommandListKey(cmd_list));
              return state != ui_draw_detection_states.end()
                     && state->second.is_latency_bar_draw_candidate;
            };
        custom_shaders.at(kVulkanLatencyBarShaderPair.pixel_shader_hash).on_inject =
            InjectLatencyBarDrawOpacity;

        for (const auto& pair : kVulkanPingShaderPairs) {
          auto pixel_it = custom_shaders.find(pair.pixel_shader_hash);
          const auto on_draw =
              pair.pixel_shader_hash == kVulkanSharedUidPingPixelShaderHash
                  ? OnSharedUidPingDraw
                  : OnPingDraw;
          if (pixel_it == custom_shaders.end()) {
            renodx::mods::shader::CustomShader cs{};
            cs.crc32 = pair.pixel_shader_hash;
            cs.on_draw = on_draw;
            custom_shaders.emplace(pair.pixel_shader_hash, std::move(cs));
          } else {
            pixel_it->second.on_draw = on_draw;
          }
        }

        for (auto& control : hud_controls) {
          settings.push_back(new renodx::utils::settings::Setting{
              .key = std::string(control.key) + "Mode",
              .binding = &control.mode,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 0.f,
              .label = "Visibility",
              .section = std::string("HUD: ") + control.label,
              .tooltip = "Gameplay HUD only. Unknown UI layouts remain visible. Auto-hide can reveal this group on hover.",
              .labels = {"Visible", "Hidden", "Auto-hide"},
          });
          settings.push_back(new renodx::utils::settings::Setting{
              .key = std::string(control.key) + "Delay",
              .binding = &control.delay,
              .default_value = 15.f,
              .label = "Hide after",
              .section = std::string("HUD: ") + control.label,
              .tooltip = "Seconds before hiding this group after it appears or the cursor leaves it.",
              .min = 3.f,
              .max = 300.f,
              .is_visible = [control = &control] { return control->mode >= 1.5f; },
          });
          settings.push_back(new renodx::utils::settings::Setting{
              .key = std::string(control.key) + "Hover",
              .binding = &control.reveal_hover,
              .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
              .default_value = 1.f,
              .label = "Reveal on hover",
              .section = std::string("HUD: ") + control.label,
              .tooltip = "Reveal an auto-hidden group with the visible mouse cursor. Move out and back in after returning from a menu.",
              .is_visible = [control = &control] { return control->mode >= 0.5f; },
          });
        }
        for (const auto buttons : {std::span<const EndfieldHudButtonEntry>(ENDFIELD_MAP_BUTTONS),
                                   std::span<const EndfieldHudButtonEntry>(ENDFIELD_MENU_BUTTONS)}) {
          for (const auto& button : buttons) {
            auto& control = hud_button_controls[button.index];
            settings.push_back(new renodx::utils::settings::Setting{
                .key = "HudButton" + std::to_string(button.index) + "Mode",
                .binding = &control.mode,
                .value_type = renodx::utils::settings::SettingValueType::INTEGER,
                .default_value = 0.f,
                .label = button.label,
                .section = "HUD: Individual Buttons",
                .labels = {"Group defaults", "Visible", "Hidden", "Auto-hide"},
            });
            settings.push_back(new renodx::utils::settings::Setting{
                .key = "HudButton" + std::to_string(button.index) + "Delay",
                .binding = &control.delay,
                .default_value = 15.f,
                .label = "Auto-hide delay",
                .section = "HUD: Individual Buttons",
                .min = 3.f,
                .max = 300.f,
            });
            settings.push_back(new renodx::utils::settings::Setting{
                .key = "HudButton" + std::to_string(button.index) + "Hover",
                .binding = &control.reveal_hover,
                .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
                .default_value = 1.f,
                .label = "Reappear on hover",
                .section = "HUD: Individual Buttons",
            });
          }
        }
        constexpr std::array dialogue_labels = {"Log", "Hide UI", "Auto", "Skip", "Top Background", "Bottom Background", "Speaker Name and Lines"};
        for (size_t index = 0; index < hud_reveal_notification.size(); ++index) {
          settings.push_back(new renodx::utils::settings::Setting{
              .key = std::string(hud_controls[index + 2].key) + "Notification",
              .binding = &hud_reveal_notification[index],
              .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
              .default_value = 0.f,
              .label = "Reveal on notification",
              .section = std::string("HUD: ") + hud_controls[index + 2].label,
              .tooltip = "Experimental: reveal only the button with an orange notification effect. Keeps it visible for one second after the last pulse.",
          });
        }
        settings.push_back(new renodx::utils::settings::Setting{
            .key = "HudIndividualReveal",
            .binding = &hud_individual_reveal,
            .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
            .default_value = 1.f,
            .label = "Reveal buttons individually",
            .section = "HUD: Reveal Behavior",
            .tooltip = "Hover reveals only the pointed-at map/menu button. Turn off to reveal the whole group. Uses each group's Reveal on hover setting.",
        });
        for (size_t index = 0; index < dialogue_control_hidden.size(); ++index) {
          settings.push_back(new renodx::utils::settings::Setting{
              .key = std::string("HudDialogueHide") + std::to_string(index),
              .binding = &dialogue_control_hidden[index],
              .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
              .default_value = 0.f,
              .label = std::string("Hide ") + dialogue_labels[index],
              .section = "HUD: Dialogue Controls",
              .tooltip = "Hide this dialogue element. Subtitles and dialogue choices remain visible.",
          });
          if (index >= dialogue_reveal_hover.size()) continue;
          settings.push_back(new renodx::utils::settings::Setting{
              .key = std::string("HudDialogueHover") + std::to_string(index),
              .binding = &dialogue_reveal_hover[index],
              .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
              .default_value = 1.f,
              .label = std::string("Reveal ") + dialogue_labels[index] + " on hover",
              .section = "HUD: Dialogue Controls",
              .tooltip = "Reveal this dialogue control and its key hint while the visible cursor is over it.",
              .is_visible = [index] { return dialogue_control_hidden[index] >= 0.5f; },
          });
        }
        for (const uint32_t hash : HUD_PIXEL_SHADERS) {
          auto& shader = custom_shaders.at(hash);
          shader.views.push_back({
              .type = reshade::api::descriptor_type::buffer_unordered_access_view,
              .slot = 0u,
              .space = 4u,
              .get_view = [](reshade::api::command_list* cmd_list) {
                const auto* data = cmd_list->get_device()->get_private_data<endfield::hud::NotificationData>();
                return data != nullptr ? data->view : reshade::api::resource_view{};
              },
          });
          if (hash != kVulkanSharedUidPingPixelShaderHash) {
            shader.on_draw = OnUiVisibilityDraw;
          }
          shader.on_replace = [](reshade::api::command_list* cmd_list) {
            const auto* notification_data = cmd_list->get_device()->get_private_data<endfield::hud::NotificationData>();
            // Keep the injected layout and notification descriptor active when the last
            // HUD option is disabled. Visibility changes through opacity constants only.
            return notification_data != nullptr && notification_data->view.handle != 0u;
          };
          shader.on_inject = [hash](reshade::api::command_list* cmd_list) {
            if (hash == kVulkanLatencyBarShaderPair.pixel_shader_hash || hash == 0xFF6B00AAu) {
              InjectLatencyBarDrawOpacity(cmd_list);
            }
            return InjectHudVisibility(cmd_list);
          };
        }
        for (const uint32_t hash : DX11_HUD_PIXEL_SHADERS) {
          auto& shader = custom_shaders.at(hash);
          shader.on_draw = (hash == 0xECB4AA48u ? OnSharedUidPingDraw : OnUiVisibilityDraw);
          shader.on_replace = [](reshade::api::command_list* cmd_list) {
            const auto* data = cmd_list->get_device()->get_private_data<endfield::hud::NotificationData>();
            return data != nullptr && data->view.handle != 0u
                   && reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native())->GetType() == D3D11_DEVICE_CONTEXT_IMMEDIATE
                   && renodx::utils::state::GetRenderTarget(cmd_list, 1u).handle == 0u;
          };
          shader.on_inject = [hash](reshade::api::command_list* cmd_list) {
            if (hash == 0x974511A9u || hash == 0x7BA34F42u) {
              InjectLatencyBarDrawOpacity(cmd_list);
            }
            InjectHudVisibility(cmd_list);
            const auto* data = cmd_list->get_device()->get_private_data<endfield::hud::NotificationData>();
            auto* binding = cmd_list->get_private_data<endfield::hud::NotificationBinding>();
            if (data == nullptr || data->view.handle == 0u || binding == nullptr) return false;
            auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native());
            context->OMGetRenderTargetsAndUnorderedAccessViews(
                0u, nullptr, nullptr, 1u, 1u, binding->previous.ReleaseAndGetAddressOf());
            auto* view = reinterpret_cast<ID3D11UnorderedAccessView*>(data->view.handle);
            context->OMSetRenderTargetsAndUnorderedAccessViews(
                D3D11_KEEP_RENDER_TARGETS_AND_DEPTH_STENCIL, nullptr, nullptr, 1u, 1u, &view, nullptr);
            binding->active = true;
            return true;
          };
          shader.on_drawn = endfield::hud::RestoreDx11Notifications;
        }
        endfield::menu::Configure(&settings);
        endfield::renderer::Configure(&custom_shaders);
        initialized = true;
      }

      reshade::register_event<reshade::addon_event::create_device>(OnCreateGameDevice);

      break;
    case DLL_PROCESS_DETACH:
      if (lpv_reserved == nullptr) endfield::frame_rate::Shutdown();
      reshade::unregister_event<reshade::addon_event::init_swapchain>(endfield::frame_rate::OnSwapchainReset);
      reshade::unregister_event<reshade::addon_event::destroy_swapchain>(endfield::frame_rate::OnSwapchainReset);
      reshade::unregister_event<reshade::addon_event::init_effect_runtime>(endfield::early_load::OnInitEffectRuntime);
      endfield::frame_generation::Use(DLL_PROCESS_DETACH);
      endfield::steam_swapchain::Stop();
      reshade::unregister_event<reshade::addon_event::create_device>(OnCreateGameDevice);
      reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapChainOutput);
      reshade::unregister_event<reshade::addon_event::init_command_list>(OnInitVfxCommandList);
      reshade::unregister_event<reshade::addon_event::reset_command_list>(
          ClearVfxCommandListDescriptors);
      reshade::unregister_event<reshade::addon_event::destroy_command_list>(
          OnDestroyVfxCommandList);
      reshade::unregister_event<reshade::addon_event::reset_command_list>(
          ClearUiDrawDetectionState);
      reshade::unregister_event<reshade::addon_event::destroy_command_list>(
          ClearUiDrawDetectionState);
      reshade::unregister_event<reshade::addon_event::init_resource>(OnInitDx11VfxResource);
      reshade::unregister_event<reshade::addon_event::destroy_resource>(OnDestroyDx11VfxResource);
      reshade::unregister_event<reshade::addon_event::init_resource_view>(OnInitDx11VfxResourceView);
      reshade::unregister_event<reshade::addon_event::destroy_resource_view>(OnDestroyDx11VfxResourceView);
      reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyVfxDevice);
      reshade::unregister_event<reshade::addon_event::destroy_resource>(OnDestroyVfxResource);
      reshade::unregister_event<reshade::addon_event::destroy_resource_view>(OnDestroyVfxResourceView);
      reshade::unregister_event<reshade::addon_event::update_descriptor_tables>(OnUpdateVfxDescriptorTables);
      reshade::unregister_event<reshade::addon_event::copy_descriptor_tables>(OnCopyVfxDescriptorTables);
      reshade::unregister_event<reshade::addon_event::bind_descriptor_tables>(OnBindVfxDescriptorTables);
      reshade::unregister_event<reshade::addon_event::push_descriptors>(OnPushVfxDescriptors);
      reshade::unregister_event<reshade::addon_event::present>(OnPresent);
      reshade::unregister_event<reshade::addon_event::reshade_begin_effects>(OnReshadeBeginEffects);
      reshade::unregister_event<reshade::addon_event::reshade_finish_effects>(OnReshadeFinishEffects);
      reshade::unregister_event<reshade::addon_event::reshade_reloaded_effects>(
          InvalidateReshadeResolutionUniformCache);
      reshade::unregister_event<reshade::addon_event::destroy_effect_runtime>(
          InvalidateReshadeResolutionUniformCache);
      break;
  }

  if (fdw_reason == DLL_PROCESS_DETACH && renodx_runtime_attached) {
    UseRenoDXRuntime(DLL_PROCESS_DETACH);
    renodx_runtime_attached = false;
  }

  if (fdw_reason == DLL_PROCESS_DETACH) {
    reshade::unregister_addon(h_module);
  }

  return TRUE;
}
