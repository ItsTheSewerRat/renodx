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
    CustomSwapchainShader(0x73D56D6F),
    CustomSwapchainShader(0xAF3083DD),
};
ShaderInjectData shader_injection = {};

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

  return renodx::templates::settings::JoinSettings({
      default_settings,
      {
          new renodx::utils::settings::Setting{
              .key = "EyeAdaptationStrength",
              .binding = &shader_injection.eye_adaptation_strength,
              .default_value = 100.0f,
              .label = "Eye Adaptation Strength",
              .section = "Tone Mapping",
              .tooltip = "Controls Enshrouded's local exposure correction. 0 disables the correction; 100 is vanilla.",
              .max = 100.0f,
              .parse = [](float value) { return value * 0.01f; },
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
      {"EyeAdaptationStrength", 100.0f},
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
        shader_injection.swap_chain_output_preset = 1.0f;

        shader_injection.eye_adaptation_strength = 1.0f;
        renodx::mods::shader::force_pipeline_cloning = true;
        renodx::mods::shader::allow_multiple_push_constants = true;

        renodx::mods::swapchain::SetUseHDR10(true);
        renodx::mods::swapchain::use_resource_cloning = true;
        renodx::mods::swapchain::swapchain_proxy_compatibility_mode = false;
        renodx::mods::swapchain::swapchain_proxy_revert_state = true;
        renodx::mods::swapchain::swap_chain_proxy_vertex_shader = __swap_chain_proxy_vertex_shader;
        renodx::mods::swapchain::swap_chain_proxy_pixel_shader = __swap_chain_proxy_pixel_shader;

        initialized = true;
      }
      break;

    case DLL_PROCESS_DETACH:
      reshade::unregister_addon(h_module);
      break;
  }

  renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff);
  renodx::utils::swapchain::Use(fdw_reason);
  renodx::mods::swapchain::Use(fdw_reason, &shader_injection);
  renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
  return TRUE;
}
