/*
 * Copyright (C) 2026
 * SPDX-License-Identifier: MIT
 */
#define ImTextureID ImU64
#include <embed/shaders.h>
#include <atomic>
#include <deps/imgui/imgui.h>
#include <include/reshade.hpp>
#include <winver.h>
#include "../../mods/shader.hpp"
#include "../../templates/settings.hpp"
#include "../../utils/settings.hpp"
#include "./shader_layout.hpp"
#include "./shared.h"
#include "./menu.hpp"
#include "./effect_brightness.hpp"
#include "./swapchain_handoff.hpp"

namespace {
ShaderInjectData shader_injection = {};
float effect_brightness_percent = 100.0f;
float auto_correction_defaults = 0.0f;

enum class GradingLook { SDR, Cinematic, HDR, Defaults };

void SetCorrectionDefaults(float mode, bool apply) {
  using renodx::utils::settings::FindSetting;
  auto* hue = FindSetting("ToneMapHueShift");
  auto* blowout = FindSetting("ToneMapPerChannelBlowout");
  hue->default_value = mode == 0.f ? 0.f : 100.f;
  blowout->default_value = mode == 0.f ? 0.f : (mode == 1.f ? 45.f : 75.f);
  if (apply) {
    hue->Set(hue->default_value)->Write();
    blowout->Set(blowout->default_value)->Write();
  }
}

void ApplyGradingLook(GradingLook look) {
  using renodx::utils::settings::FindSetting;
  const std::unique_lock lock(renodx::utils::mutex::global_mutex);
  auto* mapper = FindSetting("ToneMapType");
  if (look == GradingLook::SDR) mapper->Set(0.f)->Write();
  const bool creative = look == GradingLook::Cinematic || look == GradingLook::HDR;
  if (creative && mapper->GetValue() == 0.f)
    mapper->Set(1.f)->Write();
  SetCorrectionDefaults(mapper->GetValue(), true);
  for (auto* setting : *renodx::utils::settings::settings) {
    if (setting->section == "Color Grading" && !setting->key.empty() && setting->HasNumericValue())
      setting->Set(setting->default_value)->Write();
  }
  if (creative) {
    FindSetting("ColorGradeExposure")->Set(0.9f)->Write();
    FindSetting("ColorGradeHighlights")->Set(55.f)->Write();
    FindSetting("ColorGradeContrast")->Set(55.f)->Write();
  }
  if (look == GradingLook::Cinematic) {
    FindSetting("ColorGradeShadows")->Set(80.f)->Write();
    FindSetting("ColorGradeSaturation")->Set(45.f)->Write();
    FindSetting("ColorGradeBlowout")->Set(30.f)->Write();
  }
  FindSetting("SceneGammaCorrection")->Set(look == GradingLook::SDR ? 0.f : 1.f)->Write();
  FindSetting("UIGammaCorrection")->Set(look == GradingLook::SDR ? 0.f : 1.f)->Write();
  FindSetting("FxBloomStrength")->Set(creative ? 60.f : 50.f)->Write();
  FindSetting("GradingPreset")->Set(static_cast<float>(look))->Write();
}

// The game owns HDR output and metadata.
void OnInitSwapchain(reshade::api::swapchain* swapchain, bool) {
  shader_injection.output_encoding = swapchain->get_color_space() == reshade::api::color_space::hdr10_st2084 ? 4.0f : 0.0f;
  enshrouded::menu::native_hdr.store(shader_injection.output_encoding == 4.0f, std::memory_order_relaxed);
}
renodx::mods::shader::CustomShaders custom_shaders = {
    CustomShaderEntry(0xD6FA14B2),
    CustomShaderEntry(0x31AB7B38),
    CustomShaderEntry(0x46D6F7FE),
    CustomShaderEntry(0x97B34393),
    CustomShaderEntry(0xCDFF6C38),
    CustomShaderEntry(0x2C52199D),
    CustomShaderEntry(0xE7AE6A18),
    CustomShaderEntry(0x946C04B4),
    CustomShaderEntry(0x122B4AC1),
    CustomShaderEntry(0xB2DA9F7D),
};

void OnPresent(reshade::api::command_queue* queue, reshade::api::swapchain* swapchain,
               const reshade::api::rect*, const reshade::api::rect*, uint32_t,
               const reshade::api::rect*) {
  OnInitSwapchain(swapchain, false);
  if (!(renodx::utils::settings::preset_index == 0)) {
    enshrouded::effects::Update(queue, custom_shaders);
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
      {"ColorGradeBlowout", &shader_injection.tone_map_dechroma},
      {"ColorGradeFlare", &shader_injection.tone_map_flare},
  });

  for (auto* setting : default_settings) {
    if (setting->key != "SettingsMode") setting->is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); };
    if (setting->key == "ToneMapType") {
      setting->labels = {"Vanilla", "PsychoV35", "Vanilla+"};
      setting->default_value = 1.0f;
      setting->parse = [](float value) {
        SetCorrectionDefaults(value, false);
        return value;
      };
      setting->on_change_value = [](float, float mode) { SetCorrectionDefaults(mode, auto_correction_defaults != 0.f); };
      setting->is_visible = []() { return true; };
      setting->tooltip = "Vanilla+ reduces excess scene saturation and preserves highlight hues.";
    } else if (setting->key == "ToneMapPeakNits") {
      setting->default_value = 1000.0f;
      setting->can_reset = true;
      setting->tooltip = "Sets the value of peak white in nits.";
    } else if (setting->key == "ColorGradeBlowout") {
      setting->is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); };
      setting->label = "Dechroma";
      setting->tooltip = "Controls highlight desaturation due to overexposure.";
    } else if (setting->key == "ColorGradeContrast") {
      setting->parse = [](float value) {
        return value * 0.02f;
      };
    } else if (setting->key == "ColorGradeHighlightSaturation") {
      setting->is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); };
      setting->tooltip = "Adds or removes highlight color.";
    } else if (setting->key == "ColorGradeFlare") {
      setting->is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); };
    }
    if (setting->key == "ToneMapPeakNits" || setting->key == "ToneMapGameNits" || setting->key == "ToneMapUINits") {
      setting->is_visible = []() { return enshrouded::menu::native_hdr.load(std::memory_order_relaxed); };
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
              .tooltip = "Applies 2.2 below paper white.",
              .labels = {"Off", "2.2"},
              .is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); },
          },
          new renodx::utils::settings::Setting{
              .key = "SceneShadowProtection",
              .binding = &shader_injection.scene_shadow_protection,
              .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
              .default_value = 1.0f,
              .label = "Shadow Protection",
              .section = "Tone Mapping",
              .tooltip = "Keeps a little more detail in the darkest shadows.",
              .is_enabled = [] { return renodx::utils::settings::preset_index != 0 && shader_injection.gamma_correction != 0.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "UIGammaCorrection",
              .binding = &shader_injection.swap_chain_gamma_correction,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 1.0f,
              .label = "UI EOTF",
              .section = "Tone Mapping",
              .tooltip = "Adjusts gamma for menus and HUD elements.",
              .labels = {"Off", "2.2"},
              .is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); },
          },
          new renodx::utils::settings::Setting{
              .key = "ColorCorrectionMethod",
              .binding = &shader_injection.color_correction_method,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 1.f,
              .label = "Color Correction Method",
              .section = "Tone Mapping",
              .tooltip = "Method for Hue Shift and Per Channel Blowout.",
              .labels = {"MacLeod-Boynton", "ICtCp"},
              .on_change_value = [](float, float) { SetCorrectionDefaults(shader_injection.tone_map_type, auto_correction_defaults != 0.f); },
              .is_visible = [] { return renodx::templates::settings::current_settings_mode >= 1.f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ToneMapHueShift",
              .binding = &shader_injection.tone_map_hue_shift,
              .default_value = 100.0f,
              .label = "Hue Shift",
              .section = "Tone Mapping",
              .tooltip = "Hue-shift emulation strength.",
              .max = 100.0f,
              .is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); },
              .parse = [](float value) { return value * 0.01f; },
              .is_visible = []() { return renodx::templates::settings::current_settings_mode >= 1.0f; },
          },
          new renodx::utils::settings::Setting{
              .key = "ToneMapPerChannelBlowout",
              .binding = &shader_injection.per_channel_blowout_restoration,
              .default_value = 45.0f,
              .label = "Per Channel Blowout",
              .section = "Tone Mapping",
              .tooltip = "Per Channel Blowout strength.",
              .max = 100.0f,
              .is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); },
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
          .max = 100.0f,
          .is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); },
          .parse = [](float value) { return value * 0.01f; },
      });

  default_settings.insert(
      default_settings.end(),
      {
          new renodx::utils::settings::Setting{
              .key = "GradingPreset",
              .binding = &shader_injection.grading_preset,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = static_cast<float>(GradingLook::Defaults),
              .section = "Grading Presets",
              .max = 3.f,
              .is_visible = [] { return false; },
          },
          new renodx::utils::settings::Setting{
              .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
              .label = "Grading Looks",
              .section = "Grading Presets",
              .tooltip = "Apply a starting look to the current preset slot.",
              .on_draw = [] {
                constexpr const char* labels[] = {"SDR Look", "Cinematic Look", "HDR Look", "Reset"};
                bool changed = false;
                for (auto look : {GradingLook::Defaults, GradingLook::SDR, GradingLook::Cinematic, GradingLook::HDR}) {
                  const auto* label = labels[static_cast<int>(look)];
                  if (look != GradingLook::Defaults) {
                    ImGui::SameLine();
                    if (ImGui::GetContentRegionAvail().x < ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2.f)
                      ImGui::NewLine();
                  }
                  if (ImGui::Button(label)) {
                    ApplyGradingLook(look);
                    changed = true;
                  }
                }
                const int base = std::clamp(static_cast<int>(shader_injection.grading_preset), 0, 3);
                ImGui::Text("Base look: %s", base == 3 ? "Defaults" : labels[base]);
                return changed;
              },
          },
          new renodx::utils::settings::Setting{
              .key = "AutoColorCorrectionDefaults",
              .binding = &auto_correction_defaults,
              .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
              .label = "Auto Correction Defaults",
              .section = "Grading Presets",
              .tooltip = "Apply correction defaults when changing the tonemapper or correction method.",
              .is_global = true,
              .is_visible = [] { return renodx::templates::settings::current_settings_mode >= 1.f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxEffectBrightness",
              .binding = &effect_brightness_percent,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 100.0f,
              .label = "Effect Brightness (Experimental)",
              .section = "Effects",
              .tooltip = "Brightens supported unlit particles. 100% is native.",
              .min = 100.0f,
              .max = 400.0f,
              .format = "%d%%",
              .is_enabled = []() { return !(renodx::utils::settings::preset_index == 0); },
              .parse = [](float value) {
                enshrouded::effects::requested_percent.store(static_cast<int>(std::clamp(value, 100.0f, 400.0f)), std::memory_order_relaxed);
                return value;
              },
          },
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
              .label = "Sharpening Strength",
              .section = "Effects",
              .tooltip = "Adjusts RCAS sharpening strength.",
              .max = 100.0f,
              .is_enabled = []() { return shader_injection.fx_rcas_sharpening >= 1.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxSkipNativeDither",
              .binding = &shader_injection.fx_skip_native_dither,
              .value_type = renodx::utils::settings::SettingValueType::INTEGER,
              .default_value = 0.0f,
              .label = "Bypass Dither",
              .section = "Effects",
              .tooltip = "Removes native dither noise.",
              .labels = {"Off", "On"},
          },
          new renodx::utils::settings::Setting{
              .key = "FxGrainStrength",
              .binding = &shader_injection.fx_grain_strength,
              .default_value = 0.0f,
              .label = "Film Grain",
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
              .default_value = 0.0f,
              .label = "Bloom Mode",
              .section = "Effects",
              .tooltip = "Selects bloom and black suppression.",
              .labels = {"Vanilla", "Vanilla + Black Suppression", "Custom"},
          },
          new renodx::utils::settings::Setting{
              .key = "FxBloomBlackRetention",
              .binding = &shader_injection.fx_bloom_black_retention,
              .default_value = 0.0f,
              .label = "Black Bloom Retention",
              .section = "Effects",
              .tooltip = "Bloom retained on black pixels.",
              .min = 0.0f,
              .max = 100.0f,
              .format = "%.0f%%",
              .is_enabled = []() { return shader_injection.fx_bloom_mode == 1.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
          new renodx::utils::settings::Setting{
              .key = "FxBloomStrength",
              .binding = &shader_injection.fx_bloom_strength,
              .default_value = 50.0f,
              .label = "Bloom Strength",
              .section = "Effects",
              .tooltip = "Adjusts bloom intensity.",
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
              .default_value = 100.0f,
              .label = "Bloom Saturation",
              .section = "Effects",
              .tooltip = "Adjusts the glow's color intensity.",
              .max = 300.0f,
              .is_enabled = []() { return shader_injection.fx_bloom_mode >= 2.0f; },
              .parse = [](float value) { return value * 0.01f; },
          },
      });

  return default_settings;
}();

void OnPresetOff() {
  renodx::utils::settings::UpdateSettings({
      {"ToneMapType", 0.0f},
      {"GradingPreset", static_cast<float>(GradingLook::Defaults)},
      {"ColorCorrectionMethod", 0.0f},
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
      {"SceneShadowProtection", 0.0f},
      {"UIGammaCorrection", 0.0f},
      {"FxRCASSharpening", 0.0f},
      {"FxEffectBrightness", 100.0f},
      {"FxRCASAmount", 50.0f},
      {"FxGrainStrength", 0.0f},
      {"FxSkipNativeDither", 0.0f},
      {"FxVignetteStrength", 0.0f},
      {"FxChromaticAberration", 0.0f},
      {"FxBloomMode", 0.0f},
      {"FxBloomBlackRetention", 0.0f},
      {"FxBloomStrength", 50.0f},
      {"FxBloomSpread", 35.0f},
      {"FxBloomSaturation", 100.0f},
  });
}

void OnPresetChanged() {
  reshade::set_config_value(nullptr, renodx::utils::settings::global_name.c_str(),
                            "SelectedPreset", renodx::utils::settings::preset_index);
}

bool initialized = false;

}  // namespace

extern "C" __declspec(dllexport) constexpr const char* NAME = "RenoDX Enshrouded";
extern "C" __declspec(dllexport) constexpr const char* DESCRIPTION = "RenoDX for Enshrouded";

BOOL InitializeAddon(HMODULE h_module, DWORD fdw_reason) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH:
      if (!reshade::register_addon(h_module)) return FALSE;

      if (!initialized) {
        if (const char* reason = enshrouded::swapchain::SetFormatChangeHandoff(GetModuleHandleW(L"enshrouded.exe"), true))
          renodx::utils::log::w("Enshrouded: Vulkan swapchain handoff skipped: ", reason);
        shader_injection.graphics_white_nits = 203.0f;
        shader_injection.gamma_correction = 1.0f;
        shader_injection.scene_shadow_protection = 1.0f;
        shader_injection.swap_chain_gamma_correction = 1.0f;
        shader_injection.fx_rcas_amount = 0.5f;
        shader_injection.fx_bloom_mode = 0.0f;
        shader_injection.fx_bloom_strength = 1.0f;
        shader_injection.fx_bloom_spread = 0.35f;
        shader_injection.fx_bloom_saturation = 1.0f;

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
        for (auto& [hash, shader] : custom_shaders) {
          if (std::find(enshrouded::effects::SHADERS.begin(), enshrouded::effects::SHADERS.end(), hash)
              != enshrouded::effects::SHADERS.end()) {
            shader.on_inject = [](reshade::api::command_list*) { return false; };
            shader.on_replace = [](reshade::api::command_list* cmd_list) {
              if ((renodx::utils::settings::preset_index == 0)
                  || enshrouded::effects::requested_percent.load(std::memory_order_relaxed) == 100) return false;
              const auto* data = cmd_list->get_device()->get_private_data<enshrouded::effects::DeviceData>();
              return data != nullptr && data->applied_percent.load(std::memory_order_relaxed) != 100;
            };
            continue;
          }
          shader.on_replace = [hash](reshade::api::command_list* cmd_list) {
            if (renodx::utils::settings::preset_index == 0) return false;
            const auto pipeline = renodx::utils::state::GetBoundShaderPipeline(cmd_list, reshade::api::pipeline_stage::compute_shader);
            bool can_inject = false;
            renodx::utils::pipeline::GetPipelineInfo(pipeline, [&](const auto& info) {
              can_inject = info.details.injection_layout.handle != 0u && info.details.injection_index != -1;
            });
            if (!can_inject) {
              static std::atomic_flag reported = {};
              if (!reported.test_and_set(std::memory_order_relaxed)) {
                renodx::utils::log::e("Enshrouded: native shader retained because its injection layout was not recognized; shader ",
                                      renodx::utils::log::AsHex(hash));
              }
              return false;
            }
            return true;
          };
        }

        reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
        reshade::register_event<reshade::addon_event::init_device>(enshrouded::effects::OnInitDevice);
        reshade::register_event<reshade::addon_event::destroy_device>(enshrouded::effects::OnDestroyDevice);
        reshade::register_event<reshade::addon_event::present>(OnPresent);

        enshrouded::menu::Configure(&settings);
        initialized = true;
      }
      break;

    case DLL_PROCESS_DETACH:
      if (const char* reason = enshrouded::swapchain::SetFormatChangeHandoff(GetModuleHandleW(L"enshrouded.exe"), false))
        renodx::utils::log::w("Enshrouded: Vulkan swapchain handoff restore failed: ", reason);
      reshade::unregister_overlay(renodx::utils::settings::overlay_title.c_str(), enshrouded::menu::Draw);
      reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::unregister_event<reshade::addon_event::init_device>(enshrouded::effects::OnInitDevice);
      reshade::unregister_event<reshade::addon_event::destroy_device>(enshrouded::effects::OnDestroyDevice);
      reshade::unregister_event<reshade::addon_event::present>(OnPresent);
      renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
      renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff);

      reshade::unregister_addon(h_module);
      initialized = false;
      return TRUE;
  }

  renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff, &OnPresetChanged);
  if (fdw_reason == DLL_PROCESS_ATTACH) {
    // Restore the selected preset after the shared loader initializes slot 1.
    int selected_preset = 1;
    reshade::get_config_value(nullptr, renodx::utils::settings::global_name.c_str(),
                              "SelectedPreset", selected_preset);
    if (selected_preset < 0 || selected_preset > 3) selected_preset = 1;
    renodx::utils::settings::preset_index = selected_preset;
    if (selected_preset == 0) {
      OnPresetOff();
    } else if (selected_preset != 1) {
      renodx::utils::settings::LoadSettings(renodx::utils::settings::GetCurrentPresetName());
    }
    reshade::unregister_overlay(renodx::utils::settings::overlay_title.c_str(), renodx::utils::settings::OnRegisterOverlay);
    reshade::register_overlay(renodx::utils::settings::overlay_title.c_str(), enshrouded::menu::Draw);
  }
  renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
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
