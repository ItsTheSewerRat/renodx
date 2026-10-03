/*
 * Copyright (C) 2026
 * SPDX-License-Identifier: MIT
 */

#define ImTextureID                   ImU64
#define RENODX_MODS_SWAPCHAIN_VERSION 2

#include <embed/shaders.h>
#include <atomic>

#include <deps/imgui/imgui.h>
#include <include/reshade.hpp>

#include "../../mods/shader.hpp"
#include "../../mods/swapchain.hpp"
#include "../../templates/settings.hpp"
#include <winver.h>
#include "../../utils/settings.hpp"
#include "../../utils/swapchain.hpp"
#include "./shader_layout.hpp"
#include "./shared.h"
#include "./swapchain.hpp"
#include "./native_lut.hpp"
#include "./lut_transport.hpp"
#include "./framegen.hpp"

namespace {

ShaderInjectData shader_injection = {};
uint32_t bloom_base_width = 0u;
uint32_t bloom_base_height = 0u;

bool OnBloomDownsampleReplace(reshade::api::command_list* cmd_list) {
  if (shader_injection.fx_bloom_mode < 2.0f) return true;
  shader_injection.fx_bloom_mode = 2.0f;

  auto* state = renodx::utils::swapchain::GetCurrentState(cmd_list);
  if (state == nullptr || state->current_render_targets.empty()) return true;

  auto* device = cmd_list->get_device();
  const auto target_view = state->current_render_targets.front();
  const auto target = device->get_resource_from_view(target_view);
  if (target.handle == 0u) return true;

  const auto desc = device->get_resource_desc(target);
  if (desc.type == reshade::api::resource_type::unknown
      || desc.texture.width == 0u
      || desc.texture.height == 0u) {
    return true;
  }

  const auto view_desc = device->get_resource_view_desc(target_view);
  const uint32_t mip_level = std::min(view_desc.texture.first_level, 31u);
  uint32_t target_width = std::max(desc.texture.width >> mip_level, 1u);
  uint32_t target_height = std::max(desc.texture.height >> mip_level, 1u);

  auto* command_state = renodx::utils::state::GetCurrentState(cmd_list);
  if (command_state != nullptr && !command_state->viewports.empty()) {
    const auto& viewport = command_state->viewports.front();
    const float viewport_width = viewport.width < 0.0f ? -viewport.width : viewport.width;
    const float viewport_height = viewport.height < 0.0f ? -viewport.height : viewport.height;
    target_width = std::max(static_cast<uint32_t>(viewport_width), 1u);
    target_height = std::max(static_cast<uint32_t>(viewport_height), 1u);
  }

  bloom_base_width = std::max(bloom_base_width, target_width);
  bloom_base_height = std::max(bloom_base_height, target_height);
  if (target_width * 3u >= bloom_base_width * 2u
      && target_height * 3u >= bloom_base_height * 2u) {
    shader_injection.fx_bloom_mode = 3.0f;
  }
  return true;
}

renodx::mods::shader::CustomShaders custom_shaders = {
    CustomShaderEntry(0xAE029AD6),
    CustomShaderEntryCallback(0xFF161498, OnBloomDownsampleReplace),
    CustomShaderEntry(0xC979715F),
    CustomShaderEntryCallback(0xCC58F899, enshrouded::lut_transport::Prepare),
    CustomSwapchainShader(0x73D56D6F),
    CustomSwapchainShader(0xAF3083DD),
};

// The output pass uses fewer settings than the scene shaders.
struct SwapChainInjectData {
  float peak_white_nits;
  float diffuse_white_nits;
  float swap_chain_decoding;
  float swap_chain_gamma_correction;
  float swap_chain_custom_color_space;
  float swap_chain_clamp_color_space;
  float swap_chain_encoding;
  float swap_chain_encoding_color_space;
  float graphics_white_nits;
};

static_assert(sizeof(SwapChainInjectData) == 9u * sizeof(float));

SwapChainInjectData swap_chain_injection = {};
bool swap_chain_target_sync_pending = true;
bool swap_chain_output_initialized = false;
float requested_swap_chain_encoding = 4.0f;
float active_swap_chain_encoding = 4.0f;
float swap_chain_custom_color_space = 0.0f;

void SyncSwapChainInjection() {
  swap_chain_injection = {
      .peak_white_nits = shader_injection.peak_white_nits,
      .diffuse_white_nits = shader_injection.diffuse_white_nits,
      // The game sends sRGB-encoded color to the output pass.
      .swap_chain_decoding = 1.0f,
      // UI gamma is already applied before composition.
      .swap_chain_gamma_correction = 0.0f,
      .swap_chain_custom_color_space = swap_chain_custom_color_space,
      .swap_chain_clamp_color_space = -1.0f,
      .swap_chain_encoding = active_swap_chain_encoding,
      .swap_chain_encoding_color_space = active_swap_chain_encoding == 4.0f ? 1.0f : 0.0f,
      .graphics_white_nits = shader_injection.graphics_white_nits,
  };
}

reshade::api::color_space GetSwapChainColorSpace(float encoding_value) {
  if (encoding_value == 4.0f) return reshade::api::color_space::hdr10_st2084;
  if (encoding_value == 5.0f) return reshade::api::color_space::extended_srgb_linear;
  return reshade::api::color_space::srgb_nonlinear;
}

void SetActiveSwapChainEncoding(float encoding_value) {
  active_swap_chain_encoding = encoding_value;
  shader_injection.output_encoding = encoding_value;
  SyncSwapChainInjection();
}

void ApplySwapChainEncodingTarget(float encoding_value) {
  requested_swap_chain_encoding = encoding_value;

  if (encoding_value == 4.0f) {
    renodx::mods::swapchain::target_format = reshade::api::format::r10g10b10a2_unorm;
  } else if (encoding_value == 5.0f) {
    renodx::mods::swapchain::target_format = reshade::api::format::r16g16b16a16_float;
  } else {
    renodx::mods::swapchain::target_format = reshade::api::format::r8g8b8a8_unorm;
  }

  renodx::mods::swapchain::target_color_space = GetSwapChainColorSpace(encoding_value);
  renodx::mods::swapchain::use_resize_buffer = false;
  renodx::utils::device_proxy::SetTargetFormat(renodx::mods::swapchain::target_format);
  renodx::utils::device_proxy::SetTargetColorSpace(renodx::mods::swapchain::target_color_space);
  SetActiveSwapChainEncoding(
      swap_chain_output_initialized ? active_swap_chain_encoding : encoding_value);
  swap_chain_target_sync_pending = true;
}

void OnInitSwapChainOutput(reshade::api::swapchain* swapchain, bool) {
  if (swapchain->get_device()->get_api() == reshade::api::device_api::vulkan) {
    renodx::utils::data::Delete<enshrouded::CachedSwapchain>(swapchain);
    renodx::utils::data::Create<enshrouded::CachedSwapchain>(swapchain, swapchain);
  }
  if (!renodx::mods::swapchain::IsUpgraded(swapchain)) return;

  swap_chain_output_initialized = false;
  swap_chain_target_sync_pending = true;
  SetActiveSwapChainEncoding(requested_swap_chain_encoding);
}

void OnDestroySwapChainOutput(reshade::api::swapchain* swapchain, bool) {
  renodx::utils::data::Delete<enshrouded::CachedSwapchain>(swapchain);
  auto* device = swapchain->get_device();
  if (device->get_api() != reshade::api::device_api::vulkan) return;
  auto* data = renodx::utils::data::Get<renodx::mods::swapchain::DeviceData>(device);
  if (data == nullptr) return;

  const std::unique_lock lock(data->mutex);
  for (uint32_t index = 0; index < swapchain->get_back_buffer_count(); ++index) {
    const auto found = data->swapchain_proxy_passes.find(swapchain->get_back_buffer(index).handle);
    if (found == data->swapchain_proxy_passes.end()) continue;
    // Release output views before the shared callback frees their images.
    found->second->Destroy(device);
    delete found->second;
    data->swapchain_proxy_passes.erase(found);
  }
  renodx::utils::log::i("Enshrouded: presentation views released before swapchain clones.");
}

void OnPresent(reshade::api::command_queue* queue,
               reshade::api::swapchain* swapchain,
               const reshade::api::rect*,
               const reshade::api::rect*,
               uint32_t,
               const reshade::api::rect*) {
  swapchain = renodx::utils::data::Get<enshrouded::CachedSwapchain>(swapchain);
  if (swapchain == nullptr) return;
  bloom_base_width = 0u;
  bloom_base_height = 0u;

  auto* device = queue->get_device();
  // Track image-view allocations to diagnose corruption.
  static ULONGLONG next_allocation_report = 0;
  if (GetTickCount64() >= next_allocation_report) {
    next_allocation_report = GetTickCount64() + 10000;
    size_t resources = 0, live_resources = 0, clones = 0;
    size_t views = 0, live_views = 0, clone_views = 0;
    uint64_t clone_bytes = 0;
    renodx::utils::resource::ForEachResourceInfo([&](const auto& info) {
      if (info.device != device) return;
      ++resources;
      if (info.destroyed) return;
      ++live_resources;
      if (info.is_clone) {
        ++clones;
        clone_bytes += info.extra_vram;
      }
    });
    renodx::utils::resource::ForEachResourceViewInfo([&](const auto& info) {
      if (info.device != device) return;
      ++views;
      if (info.destroyed) return;
      ++live_views;
      if (info.is_clone) ++clone_views;
    });
    size_t passes = 0, generated_views = 0;
    if (auto* data = renodx::utils::data::Get<renodx::mods::swapchain::DeviceData>(device)) {
      const std::shared_lock lock(data->mutex);
      passes = data->swapchain_proxy_passes.size();
      for (const auto& [handle, proxy] : data->swapchain_proxy_passes) {
        generated_views += proxy->pass.render_target_slots.generated_views.size()
                           + proxy->pass.shader_resource_slots.generated_views.size();
      }
    }
    renodx::utils::log::i("Enshrouded allocations: resources=", resources, " live=", live_resources,
                        " clones=", clones, " clone_bytes=", clone_bytes,
                        " views=", views, " live_views=", live_views, " clone_views=", clone_views,
                        " presentation_passes=", passes, " presentation_views=", generated_views);
  }
  const auto back_buffer = device->get_resource_desc(
      swapchain->get_current_back_buffer());

  if (back_buffer.type == reshade::api::resource_type::unknown) {
    SyncSwapChainInjection();
    return;
  }

  const auto format = reshade::api::format_to_default_typed(
      back_buffer.texture.format,
      0);
  const auto is_format_compatible = [format](float encoding_value) {
    if (encoding_value == 4.0f) {
      return format == reshade::api::format::r10g10b10a2_unorm;
    }
    if (encoding_value == 5.0f) {
      return format == reshade::api::format::r16g16b16a16_float;
    }
    return format == reshade::api::format::r8g8b8a8_unorm
        || format == reshade::api::format::r8g8b8a8_unorm_srgb
        || format == reshade::api::format::b8g8r8a8_unorm
        || format == reshade::api::format::b8g8r8a8_unorm_srgb;
  };

  if (is_format_compatible(requested_swap_chain_encoding)) {
    SetActiveSwapChainEncoding(requested_swap_chain_encoding);
  } else if (!swap_chain_output_initialized
             || !is_format_compatible(active_swap_chain_encoding)) {
    if (format == reshade::api::format::r10g10b10a2_unorm) {
      SetActiveSwapChainEncoding(4.0f);
    } else if (format == reshade::api::format::r16g16b16a16_float) {
      SetActiveSwapChainEncoding(5.0f);
    } else {
      SetActiveSwapChainEncoding(
          requested_swap_chain_encoding < 4.0f
              ? requested_swap_chain_encoding
              : 1.0f);
    }
  } else {
    SetActiveSwapChainEncoding(active_swap_chain_encoding);
  }

  if (swap_chain_target_sync_pending) {
    renodx::utils::swapchain::ChangeColorSpace(
        swapchain,
        GetSwapChainColorSpace(active_swap_chain_encoding));
    swap_chain_target_sync_pending = false;
  }
  swap_chain_output_initialized = true;
}

void OnPresentOutput(reshade::api::command_queue* queue,
                     reshade::api::swapchain* swapchain,
                     const reshade::api::rect* source_rect,
                     const reshade::api::rect* dest_rect,
                     uint32_t dirty_rect_count,
                     const reshade::api::rect* dirty_rects) {
  if (auto* cached = renodx::utils::data::Get<enshrouded::CachedSwapchain>(swapchain)) {
    enshrouded::framegen_output::OnPresent(cached);
    renodx::mods::swapchain::OnPresent(queue, cached, source_rect, dest_rect, dirty_rect_count, dirty_rects);
  }
}

renodx::utils::settings::Settings settings = [] {
  auto default_settings = renodx::templates::settings::CreateDefaultSettings({
      {"ToneMapType", &shader_injection.tone_map_type},
      {"ToneMapPeakNits", &shader_injection.peak_white_nits},
      {"ToneMapGameNits", &shader_injection.diffuse_white_nits},
      {"ToneMapUINits", &shader_injection.graphics_white_nits},
      {"ColorGradeExposure", &shader_injection.tone_map_exposure},
      {"ColorGradeHighlights", &shader_injection.tone_map_highlights},
      {"ColorGradeShadows", &shader_injection.tone_map_shadows},
      {"ColorGradeContrast", &shader_injection.tone_map_contrast},
      {"ColorGradeSaturation", &shader_injection.tone_map_saturation},
      {"ColorGradeHighlightSaturation", &shader_injection.tone_map_highlight_saturation},
      {"ColorGradeBlowout", &shader_injection.tone_map_blowout},
      {"ColorGradeFlare", &shader_injection.tone_map_flare},
  });

  default_settings.push_back(new renodx::utils::settings::Setting{
      .key = "DLSSGHDRPatch",
      .binding = &enshrouded::framegen::enabled,
      .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
      .default_value = 0.0f,
      .label = "Frame Generation HDR Fix",
      .section = "Compatibility",
      .tooltip = "Corrects HDR output with the Enshrouded DLSS Frame Generation mod. Requires HDR10 output and a game restart.",
      .is_global = true,
  });

  for (auto* setting : default_settings) {
    if (setting->key == "ToneMapType") {
      setting->labels = {"Vanilla", "PsychoV30"};
      setting->default_value = 1.0f;
      setting->parse = [](float value) { return value == 0.0f ? 0.0f : 1.0f; };
      setting->is_visible = []() { return true; };
      setting->tooltip = "Controls how scene brightness and color are mapped to the display.";
    } else if (setting->key == "ToneMapPeakNits") {
      setting->default_value = 1000.0f;
      setting->can_reset = true;
    } else if (setting->key == "ColorGradeContrast") {
      setting->parse = [](float value) {
        return value <= 50.0f ? 0.8f + (value * 0.004f) : value * 0.02f;
      };
    } else if (setting->key == "ColorGradeHighlightSaturation"
               || setting->key == "ColorGradeBlowout"
               || setting->key == "ColorGradeFlare") {
      setting->is_enabled = []() { return shader_injection.tone_map_type != 0.0f; };
    }
  }

  auto color_grading_start = default_settings.begin();
  while (color_grading_start != default_settings.end()
         && (*color_grading_start)->section != "Color Grading") {
    ++color_grading_start;
  }

  default_settings.insert(
      color_grading_start,
      {
          new renodx::utils::settings::Setting{
              .key = "SceneGammaCorrection",
              .binding = &shader_injection.gamma_correction,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 1.0f,
              .label = "Scene EOTF",
              .section = "Tone Mapping",
              .tooltip = "Adjusts the scene's gamma response.",
              .labels = {"Off", "2.2", "BT.1886"},
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "UIGammaCorrection",
              .binding = &shader_injection.swap_chain_gamma_correction,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 1.0f,
              .label = "UI EOTF",
              .section = "Tone Mapping",
              .tooltip = "Adjusts gamma for menus and HUD elements.",
              .labels = {"Off", "2.2", "2.4"},
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ToneMapHueShift",
              .binding = &shader_injection.tone_map_hue_shift,
              .default_value = 80.0f,
              .label = "Hue Shift",
              .section = "Tone Mapping",
              .tooltip = "Shifts colors toward the game's original SDR look. 0 disables the effect.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
              .parse = [](float value) { return value * 0.01f; },
              .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ToneMapPerChannelBlowout",
              .binding = &shader_injection.per_channel_blowout_restoration,
              .default_value = 30.0f,
              .label = "Per Channel Blowout",
              .section = "Tone Mapping",
              .tooltip = "Fades bright colors toward white, matching the original SDR look. 0 disables the effect.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
              .parse = [](float value) { return value * 0.01f; },
              .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
          },
      });

  default_settings.push_back(
      new renodx::utils::settings::Setting{
          .key = "ColorGradeScene",
          .binding = &shader_injection.color_grade_strength,
          .default_value = 100.0f,
          .label = "Scene Grading",
          .section = "Color Grading",
          .tooltip = "Adjusts the strength of the game's color grading.",
          .max = 100.0f,
          .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
          .parse = [](float value) { return value * 0.01f; },
          .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
      });

  default_settings.insert(
      default_settings.end(),
      {
          new renodx::utils::settings::Setting{
              .key = "FxRCASSharpening",
              .binding = &shader_injection.fx_rcas_sharpening,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 0.0f,
              .label = "FSR RCAS Sharpening",
              .section = "Effects",
              .tooltip = "Sharpens scene details.",
              .labels = {"Off", "On"},
          },
          new renodx::utils::settings::Setting{
              .key = "FxRCASAmount",
              .binding = &shader_injection.fx_rcas_amount,
              .default_value = 50.0f,
              .label = "RCAS Sharpening Amount",
              .section = "Effects",
              .tooltip = "Adjusts RCAS sharpening strength.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.fx_rcas_sharpening >= 1.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxGrainStrength",
              .binding = &shader_injection.fx_grain_strength,
              .default_value = 0.0f,
              .label = "Perceptual Grain Strength",
              .section = "Effects",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxVignetteStrength",
              .binding = &shader_injection.fx_vignette_strength,
              .default_value = 0.0f,
              .label = "Vignette Strength",
              .section = "Effects",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxChromaticAberration",
              .binding = &shader_injection.fx_chromatic_aberration,
              .default_value = 0.0f,
              .label = "Chromatic Aberration",
              .section = "Effects",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxBloomMode",
              .binding = &shader_injection.fx_bloom_mode,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 1.0f,
              .label = "Bloom Mode",
              .section = "Effects",
              .tooltip = "Controls glow around bright areas and how much it affects dark pixels.",
              .labels = {"Vanilla", "Vanilla + Black Suppression", "Custom"},
          },
          new renodx::utils::settings::Setting{
              .key = "FxBloomStrength",
              .binding = &shader_injection.fx_bloom_strength,
              .default_value = 50.0f,
              .label = "Bloom Strength",
              .section = "Effects",
              .tooltip = "Adjusts glow intensity. 0 turns it off; 50 is the default strength.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.02f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxBloomSpread",
              .binding = &shader_injection.fx_bloom_spread,
              .default_value = 35.0f,
              .label = "Bloom Spread",
              .section = "Effects",
              .tooltip = "Adjusts how far the glow spreads.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.fx_bloom_mode >= 2.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxBloomSaturation",
              .binding = &shader_injection.fx_bloom_saturation,
              .default_value = 150.0f,
              .label = "Bloom Saturation",
              .section = "Effects",
              .tooltip = "Adjusts the glow's color intensity.",
              .max = 300.0f,
              .is_enabled = []() { return shader_injection.fx_bloom_mode >= 2.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
      });

  return renodx::templates::settings::JoinSettings({
      default_settings,
      {
          new renodx::utils::settings::Setting{
              .key = "SwapChainEncoding",
              .binding = &requested_swap_chain_encoding,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 4.0f,
              .label = "Encoding",
              .section = "Display Output",
              .tooltip = "Sets how the image is encoded for SDR or HDR output. Restart after changing it.",
              .labels = {"None", "sRGB", "Gamma 2.2", "Gamma 2.4", "HDR10", "scRGB"},
              .is_enabled = []() { return !enshrouded::framegen::active; },
              .on_change_value = [](float, float current) {
                ApplySwapChainEncodingTarget(current);
              },
              .is_global = true,
          },
          new renodx::utils::settings::Setting{
              .key = "SwapChainCustomColorSpace",
              .binding = &swap_chain_custom_color_space,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 0.0f,
              .label = "Display Standard",
              .section = "Display Output",
              .tooltip = "Sets the color space used to interpret the image. BT.709 D65 is the default.",
              .labels = {"BT.709 D65", "BT.709 D93", "NTSC-U CRT", "NTSC-J CRT"},
              .is_global = true,
          },
          new renodx::utils::settings::Setting{
              .value_type = renodx::utils::settings::SettingValueType::TEXT,
              .label = "Mod by ItsTheSewerRat. RenoDX by ShortFuse.",
              .section = "About",
          },
          new renodx::utils::settings::Setting{
              .key = "BuildVersion",
              .value_type = renodx::utils::settings::SettingValueType::TEXT,
              .label = "Build: Unknown",
              .section = "About",
          },
      },
  });
}();

void OnPresetOff() {
  renodx::utils::settings::UpdateSettings({
      {"ToneMapType", 0.0f},
      {"ToneMapPeakNits", 1000.0f},
      {"ToneMapGameNits", 203.0f},
      {"ToneMapUINits", 203.0f},
      {"ColorGradeExposure", 1.0f},
      {"ColorGradeHighlights", 50.0f},
      {"ColorGradeShadows", 50.0f},
      {"ColorGradeContrast", 50.0f},
      {"ColorGradeSaturation", 50.0f},
      {"ColorGradeHighlightSaturation", 50.0f},
      {"ColorGradeBlowout", 0.0f},
      {"ColorGradeFlare", 0.0f},
      {"ColorGradeScene", 100.0f},
      {"ToneMapHueShift", 0.0f},
      {"ToneMapPerChannelBlowout", 0.0f},
      {"SceneGammaCorrection", 0.0f},
      {"UIGammaCorrection", 0.0f},
      {"FxRCASSharpening", 0.0f},
      {"FxRCASAmount", 50.0f},
      {"FxGrainStrength", 0.0f},
      {"FxVignetteStrength", 0.0f},
      {"FxChromaticAberration", 0.0f},
      {"FxBloomMode", 0.0f},
      {"FxBloomStrength", 50.0f},
      {"FxBloomSaturation", 150.0f},
  });
}

bool initialized = false;

}  // namespace

extern "C" __declspec(dllexport) constexpr const char* NAME = "RenoDX Enshrouded";
extern "C" __declspec(dllexport) constexpr const char* DESCRIPTION = "RenoDX for Enshrouded";

BOOL InitializeAddon(HMODULE h_module, DWORD fdw_reason) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH:
      if (!reshade::register_addon(h_module)) return FALSE;
      enshrouded::native_lut::Use(fdw_reason);
      enshrouded::lut_transport::Use(fdw_reason);

      if (!initialized) {
        if (auto resource = FindResourceW(h_module, MAKEINTRESOURCEW(1), MAKEINTRESOURCEW(16))) {
          auto bytes = static_cast<const std::byte*>(LockResource(LoadResource(h_module, resource)));
          constexpr size_t value_offset = (3 * sizeof(WORD) + sizeof(L"VS_VERSION_INFO") + 3) & ~size_t(3);
          if (bytes != nullptr && SizeofResource(h_module, resource) >= value_offset + sizeof(VS_FIXEDFILEINFO)) {
            auto version = reinterpret_cast<const VS_FIXEDFILEINFO*>(bytes + value_offset);
            if (version->dwSignature == VS_FFI_SIGNATURE) {
              for (auto* setting : settings) {
                if (setting->key == "BuildVersion") {
                  setting->label = "Build: " + std::to_string(HIWORD(version->dwFileVersionMS)) + "."
                      + std::to_string(LOWORD(version->dwFileVersionMS)) + "."
                      + std::to_string(HIWORD(version->dwFileVersionLS)) + "."
                      + std::to_string(LOWORD(version->dwFileVersionLS));
                  break;
                }
              }
            }
          }
        }
        shader_injection.graphics_white_nits = 203.0f;
        shader_injection.eye_adaptation_strength = 1.0f;
        shader_injection.gamma_correction = 1.0f;
        shader_injection.swap_chain_gamma_correction = 1.0f;
        shader_injection.bloom_composite_strength = 1.0f;
        shader_injection.fx_rcas_amount = 0.5f;
        shader_injection.fx_bloom_mode = 1.0f;
        shader_injection.fx_bloom_strength = 1.0f;
        shader_injection.fx_bloom_spread = 0.35f;
        shader_injection.fx_bloom_saturation = 1.5f;

        renodx::mods::shader::force_pipeline_cloning = true;
        renodx::mods::shader::allow_multiple_push_constants = true;
        renodx::mods::shader::on_create_pipeline_layout = [](reshade::api::device* device, auto params) {
          return device->get_api() == reshade::api::device_api::vulkan
                 && enshrouded::IsShaderInjectionLayout(params);
        };
        renodx::mods::shader::on_init_pipeline_layout = [](reshade::api::device* device, auto, auto params) {
          if (device->get_api() != reshade::api::device_api::vulkan || params.empty()) return false;
          const auto& injection = params.back();
          return injection.type == reshade::api::pipeline_layout_param_type::push_constants
                 && injection.push_constants.binding == 0u
                 && injection.push_constants.count == sizeof(ShaderInjectData) / sizeof(float)
                 && enshrouded::IsShaderInjectionLayout(params.first(params.size() - 1u));
        };
        custom_shaders.at(0xCC58F899).on_drawn = enshrouded::lut_transport::Restore;
        custom_shaders.at(0xCC58F899).on_inject = [](reshade::api::command_list* commands) {
          auto values = shader_injection;
          const auto* data = renodx::utils::data::Get<enshrouded::lut_transport::CommandData>(commands);
          values.extended_lut_available = data != nullptr && data->available ? 1.0f : 0.0f;
          const auto* state = renodx::utils::shader::GetCurrentState(commands);
          const auto* pipeline = state->stage_states[renodx::utils::shader::COMPUTE_INDEX].pipeline_details;
          commands->push_constants(pipeline->injection_visibility, pipeline->injection_layout,
              static_cast<uint32_t>(pipeline->injection_index), pipeline->injection_constant_buffer_offset,
              sizeof(values) / sizeof(float), &values);
          return false;
        };
        for (auto& [hash, shader] : custom_shaders) {
          shader.on_replace = [hash,
                               stage = (hash == 0xC979715F || hash == 0xCC58F899)
                                           ? renodx::utils::shader::COMPUTE_INDEX
                                           : renodx::utils::shader::PIXEL_INDEX,
                               on_replace = std::move(shader.on_replace)](reshade::api::command_list* cmd_list) {
            auto* state = renodx::utils::shader::GetCurrentState(cmd_list);
            if (state == nullptr) return false;
            const auto* pipeline = state->stage_states[stage].pipeline_details;
            if (pipeline == nullptr || pipeline->injection_layout.handle == 0u || pipeline->injection_index == -1) {
              static std::atomic_flag reported = {};
              if (!reported.test_and_set(std::memory_order_relaxed)) {
                renodx::utils::log::e("Enshrouded: native shader retained because its injection layout was not recognized; shader ",
                                      renodx::utils::log::AsHex(hash));
              }
              return false;
            }
            return on_replace == nullptr || on_replace(cmd_list);
          };
        }

        float encoding_value = 4.0f;
        reshade::get_config_value(
            nullptr,
            renodx::utils::settings::global_name.c_str(),
            "SwapChainEncoding",
            encoding_value);
        ApplySwapChainEncodingTarget(encoding_value);

        renodx::mods::swapchain::use_resource_cloning = true;
        renodx::mods::swapchain::use_device_proxy = false;
        renodx::mods::swapchain::set_color_space = true;
        renodx::mods::swapchain::device_proxy_wait_idle_source = false;
        renodx::mods::swapchain::device_proxy_wait_idle_destination = false;
        renodx::mods::swapchain::swapchain_proxy_compatibility_mode = false;
        renodx::mods::swapchain::swapchain_proxy_revert_state = true;
        renodx::mods::swapchain::swap_chain_proxy_shaders = {
            {
                reshade::api::device_api::vulkan,
                {
                    .vertex_shader = __swap_chain_proxy_vertex_shader,
                    .pixel_shader = __swap_chain_proxy_pixel_shader,
                },
            },
        };

        reshade::register_event<reshade::addon_event::present>(OnPresent);
        // Register before the shared resource utility's destroy_swapchain hook.
        reshade::register_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapChainOutput);

        initialized = true;
      }
      break;

    case DLL_PROCESS_DETACH:
      enshrouded::framegen::Use(fdw_reason, nullptr);
      enshrouded::native_lut::Use(fdw_reason);
      enshrouded::lut_transport::Use(fdw_reason);
      reshade::unregister_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapChainOutput);
      reshade::unregister_event<reshade::addon_event::init_swapchain>(
          OnInitSwapChainOutput);
      reshade::unregister_event<reshade::addon_event::present>(OnPresent);
      reshade::unregister_event<reshade::addon_event::present>(OnPresentOutput);

      renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
      renodx::mods::swapchain::Use(fdw_reason, &swap_chain_injection);
      renodx::utils::swapchain::Use(fdw_reason);
      renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff);

      reshade::unregister_addon(h_module);
      initialized = false;
      return TRUE;
  }

  renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff);
  renodx::utils::swapchain::Use(fdw_reason);
  SyncSwapChainInjection();
  renodx::mods::swapchain::Use(fdw_reason, &swap_chain_injection);
  if (fdw_reason == DLL_PROCESS_ATTACH) {
    reshade::unregister_event<reshade::addon_event::present>(renodx::mods::swapchain::OnPresent);
    reshade::register_event<reshade::addon_event::present>(OnPresentOutput);
    // Register after the shared swapchain handler so IsUpgraded is populated.
    reshade::register_event<reshade::addon_event::init_swapchain>(
        OnInitSwapChainOutput);
  }
  renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
  enshrouded::framegen::Use(fdw_reason, reinterpret_cast<const float*>(&swap_chain_injection));
  return TRUE;
}

extern "C" __declspec(dllexport) bool AddonInit(HMODULE addon_module, HMODULE reshade_module) {
  if (initialized) return true;
  // Seed both SDK handles before registration and any other ReShade calls.
  if (reshade::internal::get_current_module_handle(addon_module) != addon_module
      || reshade::internal::get_reshade_module_handle(reshade_module) != reshade_module) {
    const auto log = reinterpret_cast<void (*)(void*, int, const char*)>(GetProcAddress(reshade_module, "ReShadeLogMessage"));
    if (log != nullptr) log(addon_module, 1, "Enshrouded: ReShade SDK module handles do not match the initialization handles.");
    return false;
  }
  return InitializeAddon(addon_module, DLL_PROCESS_ATTACH) != FALSE;
}

extern "C" __declspec(dllexport) void AddonUninit(HMODULE addon_module, HMODULE) {
  if (initialized) InitializeAddon(addon_module, DLL_PROCESS_DETACH);
}

BOOL APIENTRY DllMain(HMODULE h_module, DWORD reason, LPVOID) {
  if (reason == DLL_PROCESS_ATTACH) reshade::internal::get_current_module_handle(h_module);
  if (reason == DLL_PROCESS_DETACH && initialized) InitializeAddon(h_module, reason);
  return TRUE;
}
