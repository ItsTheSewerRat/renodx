/*
 * Copyright (C) 2026
 * SPDX-License-Identifier: MIT
 */

#define ImTextureID                   ImU64
#define RENODX_MODS_SWAPCHAIN_VERSION 2

#include <embed/shaders.h>

#include <deps/imgui/imgui.h>
#include <include/reshade.hpp>

#include "../../mods/shader.hpp"
#include "../../mods/swapchain.hpp"
#include "../../templates/settings.hpp"
#include "../../utils/date.hpp"
#include "../../utils/settings.hpp"
#include "../../utils/swapchain.hpp"
#include "./shared.h"

namespace {

renodx::mods::shader::CustomShaders custom_shaders = {
    CustomShaderEntry(0xC979715F),
    CustomShaderEntry(0xCC58F899),
    CustomShaderEntry(0xBBC613D6),
    CustomSwapchainShader(0x73D56D6F),
    CustomSwapchainShader(0xAF3083DD),
};
ShaderInjectData shader_injection = {};

// Keep the fullscreen output pass on a compact push-constant payload while
// game shaders receive the scene/grading payload from shared.h.
struct SwapChainInjectData {
  float peak_white_nits;
  float diffuse_white_nits;
  float swap_chain_decoding;
  float swap_chain_gamma_correction;
  float swap_chain_custom_color_space;
  float swap_chain_clamp_color_space;
  float swap_chain_encoding;
  float swap_chain_encoding_color_space;
};

static_assert(sizeof(SwapChainInjectData) == 8u * sizeof(float));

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
      // Enshrouded applies an sRGB OETF before the swapchain proxy input.
      .swap_chain_decoding = 1.0f,
      // UI EOTF is applied to UI draws before composition. Applying it here
      // would reshape the completed scene and break the scene black floor.
      .swap_chain_gamma_correction = 0.0f,
      .swap_chain_custom_color_space = swap_chain_custom_color_space,
      .swap_chain_clamp_color_space = -1.0f,
      .swap_chain_encoding = active_swap_chain_encoding,
      .swap_chain_encoding_color_space = active_swap_chain_encoding == 4.0f ? 1.0f : 0.0f,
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
  if (!renodx::mods::swapchain::IsUpgraded(swapchain)) return;

  swap_chain_output_initialized = false;
  swap_chain_target_sync_pending = true;
  SetActiveSwapChainEncoding(requested_swap_chain_encoding);
}

void OnPresent(reshade::api::command_queue* queue,
               reshade::api::swapchain* swapchain,
               const reshade::api::rect*,
               const reshade::api::rect*,
               uint32_t,
               const reshade::api::rect*) {
  auto* device = queue->get_device();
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

  for (auto* setting : default_settings) {
    if (setting->key == "ColorGradeContrast") {
      setting->parse = [](float value) {
        return value <= 50.0f ? 0.8f + (value * 0.004f) : value * 0.02f;
      };
      break;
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
              .default_value = 0.0f,
              .label = "Scene EOTF",
              .section = "Tone Mapping",
              .tooltip = "Emulates a display EOTF on the HDR scene before UI composition.",
              .labels = {"Off", "2.2", "BT.1886"},
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "UIGammaCorrection",
              .binding = &shader_injection.swap_chain_gamma_correction,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 0.0f,
              .label = "UI EOTF",
              .section = "Tone Mapping",
              .tooltip = "Emulates a display EOTF for UI and HUD elements without applying it twice to the scene.",
              .labels = {"Off", "2.2", "2.4"},
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ToneMapHueShift",
              .binding = &shader_injection.tone_map_hue_shift,
              .default_value = 0.0f,
              .label = "Hue Shift",
              .section = "Tone Mapping",
              .tooltip = "Emulates hue shifts caused by per-channel SDR tone mapping.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
              .parse = [](float value) { return value * 0.01f; },
              .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ToneMapPerChannelBlowout",
              .binding = &shader_injection.per_channel_blowout_restoration,
              .default_value = 0.0f,
              .label = "Per Channel Blowout",
              .section = "Tone Mapping",
              .tooltip = "Restores color lost by the game's per-channel SDR grading.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
              .parse = [](float value) { return value * 0.01f; },
              .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "EyeAdaptationStrength",
              .binding = &shader_injection.eye_adaptation_strength,
              .default_value = 100.0f,
              .label = "Local Exposure Correction Strength",
              .section = "Tone Mapping",
              .tooltip = "Controls Enshrouded's local exposure correction. 0 disables the correction; 100 is vanilla.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "AtmosphericFogStrength",
              .binding = &shader_injection.atmospheric_fog_strength,
              .default_value = 100.0f,
              .label = "Atmospheric Fog Strength",
              .section = "Tone Mapping",
              .tooltip = "Diagnostic control for Enshrouded's full-frame distance-fog contribution. 100 is vanilla; 0 bypasses it.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "PostTextureBlendStrength",
              .binding = &shader_injection.post_texture_blend_strength,
              .default_value = 100.0f,
              .label = "Post Texture Blend",
              .section = "Diagnostics",
              .tooltip = "Controls the late full-frame texture blend before the game's filmic and LUT stages. 100 is vanilla; 0 removes the sampled texture contribution.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "NativeFilmicStrength",
              .binding = &shader_injection.native_filmic_strength,
              .default_value = 100.0f,
              .label = "Native Filmic Processing",
              .section = "Diagnostics",
              .tooltip = "Blends the game's native filmic block with its high-range input. 100 is vanilla; 0 bypasses that block for source testing.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "GameLUTStrength",
              .binding = &shader_injection.game_lut_strength,
              .default_value = 100.0f,
              .label = "Game LUT",
              .section = "Diagnostics",
              .tooltip = "Controls the game's native 3D color-grade LUT. 100 is vanilla; 0 uses the ungraded native filmic result.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "UICompositeStrength",
              .binding = &shader_injection.ui_composite_strength,
              .default_value = 100.0f,
              .label = "UI Composite",
              .section = "Diagnostics",
              .tooltip = "Controls the UI texture composited into the final scene pass. 100 is vanilla; 0 removes this UI contribution.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ScreenOverlayStrength",
              .binding = &shader_injection.screen_overlay_strength,
              .default_value = 100.0f,
              .label = "Screen Overlay",
              .section = "Diagnostics",
              .tooltip = "Controls the mirrored screen-space overlay sampled near the end of the scene pass. 100 is vanilla; 0 removes it.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ColorOverlayStrength",
              .binding = &shader_injection.color_overlay_strength,
              .default_value = 100.0f,
              .label = "Color Overlay",
              .section = "Diagnostics",
              .tooltip = "Controls the late uniform color offset. 100 is vanilla; 0 removes it.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "OutputDitherStrength",
              .binding = &shader_injection.output_dither_strength,
              .default_value = 100.0f,
              .label = "Native Output Dither",
              .section = "Diagnostics",
              .tooltip = "Controls the game's native output dither when that branch is active. 100 is vanilla; 0 disables it.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
          },
      });

  default_settings.push_back(
      new renodx::utils::settings::Setting{
          .key = "ColorGradeScene",
          .binding = &shader_injection.color_grade_strength,
          .default_value = 100.0f,
          .label = "Scene Grading",
          .section = "Color Grading",
          .tooltip = "Controls the strength of the game's scene color grading.",
          .max = 100.0f,
          .is_enabled = []() { return shader_injection.tone_map_type != 0.0f; },
          .parse = [](float value) { return value * 0.01f; },
          .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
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
              .tooltip = "Selects linear SDR, sRGB, gamma 2.2, gamma 2.4, HDR10/PQ, or scRGB output. Vulkan surface-format changes apply after the game recreates its swapchain, normally on restart.",
              .labels = {"None", "sRGB", "Gamma 2.2", "Gamma 2.4", "HDR10", "scRGB"},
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
              .tooltip = "Selects the source display standard: BT.709 D65, BT.709 D93, NTSC-U CRT, or NTSC-J CRT (ARIB TR-B9 D93).",
              .labels = {"BT.709 D65", "BT.709 D93", "NTSC-U CRT", "NTSC-J CRT"},
              .is_global = true,
          },
          new renodx::utils::settings::Setting{
              .value_type = renodx::utils::settings::SettingValueType::TEXT,
              .label = "Experimental Vulkan HDR path with independent scene and UI brightness.",
              .section = "About",
          },
          new renodx::utils::settings::Setting{
              .value_type = renodx::utils::settings::SettingValueType::TEXT,
              .label = std::string("Build: ") + renodx::utils::date::ISO_DATE_TIME,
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
      {"EyeAdaptationStrength", 100.0f},
      {"AtmosphericFogStrength", 100.0f},
      {"PostTextureBlendStrength", 100.0f},
      {"NativeFilmicStrength", 100.0f},
      {"GameLUTStrength", 100.0f},
      {"UICompositeStrength", 100.0f},
      {"ScreenOverlayStrength", 100.0f},
      {"ColorOverlayStrength", 100.0f},
      {"OutputDitherStrength", 100.0f},
  });
}

bool initialized = false;

}  // namespace

extern "C" __declspec(dllexport) constexpr const char* NAME = "RenoDX";
extern "C" __declspec(dllexport) constexpr const char* DESCRIPTION = "RenoDX HDR for Enshrouded";

BOOL APIENTRY DllMain(HMODULE h_module, DWORD fdw_reason, LPVOID) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH:
      if (!reshade::register_addon(h_module)) return FALSE;

      if (!initialized) {
        shader_injection.graphics_white_nits = 203.0f;
        shader_injection.eye_adaptation_strength = 1.0f;
        shader_injection.atmospheric_fog_strength = 1.0f;
        shader_injection.post_texture_blend_strength = 1.0f;
        shader_injection.native_filmic_strength = 1.0f;
        shader_injection.game_lut_strength = 1.0f;
        shader_injection.ui_composite_strength = 1.0f;
        shader_injection.screen_overlay_strength = 1.0f;
        shader_injection.color_overlay_strength = 1.0f;
        shader_injection.output_dither_strength = 1.0f;

        renodx::mods::shader::force_pipeline_cloning = true;
        renodx::mods::shader::allow_multiple_push_constants = true;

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

        initialized = true;
      }
      break;

    case DLL_PROCESS_DETACH:
      reshade::unregister_event<reshade::addon_event::init_swapchain>(
          OnInitSwapChainOutput);
      reshade::unregister_event<reshade::addon_event::present>(OnPresent);
      reshade::unregister_addon(h_module);
      break;
  }

  renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff);
  renodx::utils::swapchain::Use(fdw_reason);
  SyncSwapChainInjection();
  renodx::mods::swapchain::Use(fdw_reason, &swap_chain_injection);
  if (fdw_reason == DLL_PROCESS_ATTACH) {
    // Register after the shared swapchain handler so IsUpgraded is populated.
    reshade::register_event<reshade::addon_event::init_swapchain>(
        OnInitSwapChainOutput);
  }
  renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
  return TRUE;
}
