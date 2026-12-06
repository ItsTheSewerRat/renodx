#pragma once

#include <Windows.h>
#include <algorithm>
#include <array>
#include <cctype>
#include <cstdio>
#include <cstring>
#include <iomanip>
#include <locale>
#include <mutex>
#include <shared_mutex>
#include <span>
#include <sstream>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "../../utils/platform.hpp"
#include "../../utils/settings.hpp"
#include "./frame_generation.hpp"
#include "./performance.hpp"
#include "./full_gtao.hpp"
#include "./full_ssr.hpp"
#include "./full_dof.hpp"
#include "./ui/hud_regions.h"

namespace endfield::menu {

static int page = 1;
static bool rendering_vulkan = false;
static bool drawing_header = false;
static float label_width = 0.f;
static renodx::utils::settings::Settings aligned_controls;
static constexpr uint32_t PAGE_COLORS[] = {0xA6B1C2, 0xF2C14E, 0xE63946, 0x4EA8DE, 0x2A9D8F, 0xF4A261, 0xB6A0DB};
static char search[128] = {};

static std::string LoadedVersion(HMODULE module) {
  if (module == nullptr) return "Not loaded";
  const auto resource = FindResourceW(module, MAKEINTRESOURCEW(VS_VERSION_INFO), MAKEINTRESOURCEW(16));
  if (resource == nullptr) return "Unavailable";
  const auto size = SizeofResource(module, resource);
  const auto* bytes = static_cast<const unsigned char*>(LockResource(LoadResource(module, resource)));
  constexpr wchar_t key[] = L"VS_VERSION_INFO";
  constexpr size_t offset = (6 + sizeof(key) + 3) & ~size_t(3);
  if (bytes == nullptr || size < offset + sizeof(VS_FIXEDFILEINFO)
      || std::memcmp(bytes + 6, key, sizeof(key)) != 0) return "Unavailable";
  VS_FIXEDFILEINFO version;
  std::memcpy(&version, bytes + offset, sizeof(version));
  if (version.dwSignature != VS_FFI_SIGNATURE) return "Unavailable";
  return std::to_string(HIWORD(version.dwFileVersionMS)) + "."
         + std::to_string(LOWORD(version.dwFileVersionMS)) + "."
         + std::to_string(HIWORD(version.dwFileVersionLS)) + "."
         + std::to_string(LOWORD(version.dwFileVersionLS));
}

static void DrawRuntimeInfoRow(const char* label, const std::string& value) {
  static std::string copied_value;
  static double copied_until = 0.;
  ImGui::TableNextRow();
  for (const char* text : {label, value.c_str()}) {
    ImGui::TableNextColumn();
    ImGui::TextWrapped("%s", text);
    if (ImGui::IsItemHovered()) {
      ImGui::SetMouseCursor(ImGuiMouseCursor_Hand);
      if (ImGui::IsItemClicked(ImGuiMouseButton_Left)) {
        ImGui::SetClipboardText(value.c_str());
        copied_value = value;
        copied_until = ImGui::GetTime() + 1.5;
      }
      ImGui::SetTooltip("%s", (copied_value == value && ImGui::GetTime() < copied_until ? "Copied" : "Click to copy"));
    }
  }
}

static void DrawAbout() {
  ImGui::TextUnformatted("RenoDX for Arknights: Endfield 1.7");
  ImGui::TextWrapped("Maintained and extended by ItsTheSewerRat (Rat).");
  ImGui::SeparatorText("Credits & thanks");
  if (ImGui::BeginTable("credits", 2, ImGuiTableFlags_SizingStretchProp | ImGuiTableFlags_RowBg | ImGuiTableFlags_NoSavedSettings)) {
    ImGui::TableSetupColumn("Contributor", ImGuiTableColumnFlags_WidthStretch, 0.55f);
    ImGui::TableSetupColumn("Contribution", ImGuiTableColumnFlags_WidthStretch, 0.45f);
    constexpr const char* credits[][2] = {
        {"Spiwar & Forge", "Creators of the Endfield RenoDX Add-on"},
        {"ShortFuse", "RenoDX"},
        {"Musa & Miru", "Help with the addon"},
        {"RankFTW", "ReLimiter"},
        {"EightySixK", "FPS Unlocker & Graphics Enhancements"},
    };
    for (const auto& credit : credits) {
      ImGui::TableNextRow();
      ImGui::TableNextColumn();
      ImGui::TextWrapped("%s", credit[0]);
      ImGui::TableNextColumn();
      ImGui::TextWrapped("%s", credit[1]);
    }
    ImGui::EndTable();
  }
  ImGui::Spacing();
  ImGui::Separator();
  ImGui::TextWrapped("Addon version: %s", LoadedVersion(early_load::addon_module).c_str());
  ImGui::TextWrapped("Built %s at %s", __DATE__, __TIME__);
}

static ImVec4 TintColor(ImGuiCol style, uint32_t tint) {
  const auto accent = renodx::utils::settings::ImVec4FromHex(tint);
  auto color = ImGui::GetStyleColorVec4(style);
  float hue, saturation, value, accent_hue, accent_saturation, accent_value;
  ImGui::ColorConvertRGBtoHSV(accent.x, accent.y, accent.z, accent_hue, accent_saturation, accent_value);
  ImGui::ColorConvertRGBtoHSV(color.x, color.y, color.z, hue, saturation, value);
  ImGui::ColorConvertHSVtoRGB(accent_hue, saturation, value, color.x, color.y, color.z);
  return color;
}

static bool DrawLink(const char* label, const char* base, const char* path, uint32_t color, int remaining) {
  ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 5.f);
  ImGui::PushStyleVar(ImGuiStyleVar_FrameBorderSize, 1.f);
  ImGui::PushStyleColor(ImGuiCol_Border, TintColor(ImGuiCol_SliderGrab, color));
  const float width = std::max(1.f, (ImGui::GetContentRegionAvail().x - ImGui::GetStyle().ItemSpacing.x * (remaining - 1)) / remaining);
  if (ImGui::Button(label, ImVec2(width, ImGui::GetFrameHeight() + 12.f))) {
    renodx::utils::platform::LaunchURL(base, path);
  }
  ImGui::PopStyleColor();
  ImGui::PopStyleVar(2);
  return false;
}

static std::string ControlLabel(const std::string& label, float width) {
  std::string visible = label;
  if (ImGui::CalcTextSize(label.c_str()).x > width) {
    while (!visible.empty() && ImGui::CalcTextSize((visible + "...").c_str()).x > width) {
      visible.pop_back();
    }
    visible += "...";
  }
  return visible + "###" + label;
}

static float DrawFpsLabel(const std::string& label) {
  const float button_width = std::max(ImGui::CalcTextSize("360").x, ImGui::CalcTextSize("Off").x) + ImGui::GetStyle().FramePadding.x * 2.f;
  const float suggestions_width = (button_width + ImGui::GetStyle().ItemSpacing.x) * 4.f;
  const float name_width = std::min(label_width, std::max(1.f, ImGui::GetContentRegionAvail().x - suggestions_width - ImGui::GetStyle().ItemSpacing.x) * 0.4f);
  const float control_x = ImGui::GetCursorPosX() + name_width + ImGui::GetStyle().ItemSpacing.x;
  const auto display = ControlLabel(label, name_width);
  ImGui::AlignTextToFramePadding();
  ImGui::TextUnformatted(display.c_str(), display.c_str() + display.find("###"));
  ImGui::SetItemTooltip("%s", label.c_str());
  ImGui::SameLine();
  ImGui::SetCursorPosX(control_x);
  ImGui::SetNextItemWidth(std::max(1.f, ImGui::GetContentRegionAvail().x - suggestions_width));
  return button_width;
}

static bool DrawFpsLimit(const char* key, const std::array<int, 3>& suggestions) {
  auto* setting = renodx::utils::settings::FindSetting(key);
  if (setting == nullptr) return false;
  const int limit = (setting->GetValue() <= 0.f ? 0 : std::clamp(static_cast<int>(setting->GetValue()), 15, static_cast<int>(setting->max)));
  int position = (limit == 0 ? 0 : limit - 14);
  const auto display = (limit == 0 ? std::string("Off") : std::to_string(limit) + " FPS");
  const float button_width = DrawFpsLabel(setting->label);
  bool changed = ImGui::SliderInt("##limit", &position, 0, static_cast<int>(setting->max) - 14, display.c_str(), ImGuiSliderFlags_NoInput);
  ImGui::SetItemTooltip("%s", setting->tooltip.c_str());
  int selected = (position == 0 ? 0 : position + 14);
  ImGui::SameLine();
  if (ImGui::Button("Off", ImVec2(button_width, 0.f))) {
    selected = 0;
    changed = true;
  }
  for (const int suggested : suggestions) {
    ImGui::SameLine();
    if (ImGui::Button(std::to_string(suggested).c_str(), ImVec2(button_width, 0.f))) {
      selected = suggested;
      changed = true;
    }
  }
  if (changed) setting->Set(static_cast<float>(selected))->Write();
  return changed;
}

static void Configure(renodx::utils::settings::Settings* settings) {
  renodx::utils::settings::Settings controls;
  controls.reserve(settings->size() * 2);
  for (auto* setting : *settings) {
    controls.push_back(setting);
    // Keep the existing settings as storage; the grouped HUD editor owns their UI.
    if ((setting->key.starts_with("Hud") && setting->key != "HudIndividualReveal")
        || setting->key == "UIOpacityStatusText" || setting->key == "UIOpacityLatencyText"
        || setting->key == "UIOpacityPingText") {
      setting->is_visible = [] { return false; };
      continue;
    }
    if (setting->value_type == renodx::utils::settings::SettingValueType::CUSTOM
        && (setting->section == "FPS Limit" || setting->label == "UI Toggle Hotkey")) {
      aligned_controls.push_back(setting);
    }
    if (!setting->HasNumericValue() || setting->key == "SettingsMode"
        || setting->key == "FPSLimit" || setting->key == "FrameGenerationFPSLimit" || setting->key == "BackgroundFPSLimit") continue;
    auto* control = new renodx::utils::settings::Setting(*setting);
    control->key.clear();
    control->binding = nullptr;
    control->value_type = renodx::utils::settings::SettingValueType::CUSTOM;
    control->can_reset = false;
    control->tooltip.clear();
    control->on_change = [] {};
    if (setting->key == "FullResolutionSSR" || setting->key == "FullResolutionDoF"
        || setting->key == "FullResolutionGTAO") {
      control->is_enabled = [enabled = setting->is_enabled] {
        return rendering_vulkan && (!enabled || enabled());
      };
    }
    control->on_draw = [setting, fps_control = setting->section == "FPS Limit"] {
      using renodx::utils::settings::SettingValueType;
      const float previous = setting->GetValue();
      const float reset_width = ImGui::GetFrameHeight();
      const float reset_x = ImGui::GetCursorPosX() + ImGui::GetContentRegionAvail().x - reset_width;
      if (fps_control) {
        DrawFpsLabel(setting->label);
      } else {
        ImGui::SetNextItemWidth(std::max(1.f, ImGui::GetContentRegionAvail().x - label_width - reset_width - ImGui::GetStyle().ItemSpacing.x * 2.f));
      }
      const auto control_label = (fps_control ? std::string("##value") : ControlLabel(setting->label, label_width));
      const char* effect_status = nullptr;
      uint64_t effect_last_active = 0;
      if (setting->key == "FullResolutionSSR") {
        effect_status = full_ssr::status.load();
        effect_last_active = full_ssr::last_active_ms.load();
      } else if (setting->key == "FullResolutionDoF") {
        effect_status = full_dof::status.load();
        effect_last_active = full_dof::last_active_ms.load();
      } else if (setting->key == "FullResolutionGTAO") {
        effect_status = full_gtao::status.load();
        effect_last_active = full_gtao::last_active_ms.load();
      }
      if (effect_status != nullptr && std::string_view(effect_status).starts_with("Full internal")
          && GetTickCount64() - effect_last_active > 1000) {
        effect_status = "Waiting for a supported scene";
      }
      bool changed = false;
      if (setting->key.starts_with("Hud") && !setting->labels.empty()) {
        if (ImGui::BeginCombo(control_label.c_str(), setting->labels[std::clamp(setting->value_as_int, 0, static_cast<int>(setting->labels.size()) - 1)].c_str())) {
          for (int index = 0; index < static_cast<int>(setting->labels.size()); ++index) {
            if (ImGui::Selectable(setting->labels[index].c_str(), setting->value_as_int == index)) {
              setting->value_as_int = index;
              changed = true;
            }
          }
          ImGui::EndCombo();
        }
      } else if (setting->key.starts_with("Hud") && setting->value_type == SettingValueType::BOOLEAN) {
        bool enabled = setting->value_as_int != 0;
        changed = ImGui::Checkbox(control_label.c_str(), &enabled);
        setting->value_as_int = enabled ? 1 : 0;
      } else if (setting->value_type == SettingValueType::FLOAT) {
        changed = ImGui::SliderFloat(control_label.c_str(), &setting->value, setting->min, setting->max, setting->format.c_str(),
                                     setting->is_logarithmic ? ImGuiSliderFlags_Logarithmic : ImGuiSliderFlags_None);
      } else {
        const auto* format = setting->format.c_str();
        if (!setting->labels.empty()) {
          format = setting->labels[std::clamp(setting->value_as_int, 0, static_cast<int>(setting->labels.size()) - 1)].c_str();
        } else if (setting->value_type == SettingValueType::BOOLEAN) {
          format = (setting->value_as_int == 0 ? "Off" : "On");
        }
        if (effect_status != nullptr && !rendering_vulkan) {
          format = "Requires Vulkan";
        } else if (effect_status != nullptr && setting->value_as_int != 0) {
          const std::string_view state(effect_status);
          if (state.starts_with("Full internal")) {
            format = "On (Active)";
          } else if (state.starts_with("Unavailable")) {
            format = "On (Unavailable)";
          } else if (state.find("fallback") != std::string_view::npos || state == "AO disabled") {
            format = "On (Fallback)";
          } else {
            format = "On (Waiting)";
          }
        }
        changed = ImGui::SliderInt(control_label.c_str(), &setting->value_as_int, static_cast<int>(setting->min),
                                   static_cast<int>(setting->GetMax()), format, ImGuiSliderFlags_NoInput);
      }
      if (effect_status != nullptr) {
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_ForTooltip | ImGuiHoveredFlags_AllowWhenDisabled)) {
          ImGui::BeginTooltip();
          ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.f);
          ImGui::TextUnformatted(setting->tooltip.c_str());
          ImGui::Spacing();
          ImGui::TextWrapped("Status: %s", !rendering_vulkan ? "Requires Vulkan" : (setting->value_as_int == 0 ? "Off" : effect_status));
          ImGui::PopTextWrapPos();
          ImGui::EndTooltip();
        }
      } else if (ImGui::CalcTextSize(setting->label.c_str()).x > label_width) {
        ImGui::SetItemTooltip("%s", setting->label.c_str());
      } else if (!setting->tooltip.empty()) {
        ImGui::SetItemTooltip("%s", setting->tooltip.c_str());
      }
      if (setting->can_reset) {
        ImGui::SameLine();
        ImGui::SetCursorPosX(reset_x);
        ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, ImVec2(0.f, 0.f));
        ImGui::PushStyleVar(ImGuiStyleVar_ButtonTextAlign, ImVec2(0.5f, 0.5f));
        ImGui::BeginDisabled(setting->IsUsingDefault());
        if (ImGui::Button(renodx::utils::icons::View(renodx::utils::icons::UNDO), ImVec2(reset_width, reset_width))) {
          setting->Set(setting->default_value);
          changed = true;
        }
        ImGui::EndDisabled();
        ImGui::PopStyleVar(2);
      }
      if (changed) {
        setting->on_change();
        const std::unique_lock lock(renodx::utils::mutex::global_mutex);
        setting->Write();
        setting->on_change_value(previous, setting->GetValue());
      }
      return changed;
    };
    setting->is_visible = [] { return false; };
    controls.push_back(control);
    aligned_controls.push_back(control);
  }
  controls.push_back(new renodx::utils::settings::Setting{
      .key = "HudVisibilityEditor",
      .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
      .can_reset = false,
      .label = "HUD hiding and reveal",
      .section = "HUD: Hide UI (Experimental)",
      .tooltip = "Quest Log Minimap Map Buttons Menu Buttons Utility Wheel Dialogue Log Hide UI Auto Skip auto-hide delay hover notification",
      .on_draw = [] {
        bool changed = false;
        const auto checkbox = [&changed](const std::string& key, const char* label) {
          auto* setting = renodx::utils::settings::FindSetting(key);
          if (setting == nullptr) return;
          bool enabled = setting->GetValue() >= 0.5f;
          if (ImGui::Checkbox(label, &enabled)) {
            const std::unique_lock lock(renodx::utils::mutex::global_mutex);
            setting->Set(enabled ? 1.f : 0.f)->Write();
            changed = true;
          }
          if (!setting->tooltip.empty()) ImGui::SetItemTooltip("%s", setting->tooltip.c_str());
        };
        constexpr const char* groups[][2] = {
            {"Quest Log", "HudQuest"},
            {"Minimap", "HudMinimap"},
            {"Map Buttons", "HudMapButtons"},
            {"Menu Buttons", "HudMenuButtons"},
            {"Utility Wheel Button", "HudUtility"},
            {"Dialogue / Story Controls", "HudDialogue"},
            {"Connection / Account", "HudStatus"},
        };
        constexpr const char* dialogue_labels[] = {"Log", "Hide UI", "Auto", "Skip", "Top Background", "Bottom Background", "Speaker Name and Lines"};
        constexpr const char* status_labels[] = {"UID Text", "Latency Text", "Latency Bar"};
        constexpr const char* status_keys[] = {"UIOpacityStatusText", "UIOpacityLatencyText", "UIOpacityPingText"};
        constexpr const char* modes[] = {"Visible", "Hidden", "Auto-hide"};
        static int selected_group = 0;
        static int selected_element = 0;
        static char filter[128] = {};
        ImGui::PushID("HudVisibilityEditor");
        ImGui::TextWrapped("Choose a HUD group, then select the rule to configure.");
        ImGui::SetNextItemWidth(-1.f);
        if (ImGui::BeginCombo("##HudGroup", groups[selected_group][0])) {
          for (int index = 0; index < static_cast<int>(std::size(groups)); ++index) {
            if (ImGui::Selectable(groups[index][0], selected_group == index)) {
              selected_group = index;
              selected_element = 0;
              filter[0] = '\0';
            }
          }
          ImGui::EndCombo();
        }
        ImGui::SetNextItemWidth(-1.f);
        ImGui::InputTextWithHint("##HudFilter", "Filter elements", filter, sizeof(filter));
        const bool dialogue = selected_group == 5;
        const bool status = selected_group == 6;
        const auto buttons = selected_group == 2 ? std::span<const EndfieldHudButtonEntry>(ENDFIELD_MAP_BUTTONS)
                             : selected_group == 3 ? std::span<const EndfieldHudButtonEntry>(ENDFIELD_MENU_BUTTONS)
                                                   : std::span<const EndfieldHudButtonEntry>();
        std::string prefix = groups[selected_group][1];
        auto* mode = renodx::utils::settings::FindSetting(prefix + "Mode");
        if (ImGui::BeginTable("HudElements", 2,
                              ImGuiTableFlags_RowBg | ImGuiTableFlags_BordersInnerH | ImGuiTableFlags_ScrollY,
                              ImVec2(0.f, ImGui::GetTextLineHeightWithSpacing() * 6.f))) {
          ImGui::TableSetupColumn("Element", ImGuiTableColumnFlags_WidthStretch);
          ImGui::TableSetupColumn("Rule", ImGuiTableColumnFlags_WidthFixed, ImGui::GetFontSize() * 9.f);
          ImGui::TableHeadersRow();
          for (int index = 0; index < (dialogue ? 7 : (status ? 3 : 1 + static_cast<int>(buttons.size()))); ++index) {
            const char* label = dialogue ? dialogue_labels[index] : status ? status_labels[index]
                                       : index == 0 ? "Group defaults" : buttons[index - 1].label;
            if (filter[0] != '\0' && std::search(label, label + std::strlen(label), filter, filter + std::strlen(filter), [](unsigned char first, unsigned char second) { return std::tolower(first) == std::tolower(second); }) == label + std::strlen(label)) continue;
            ImGui::TableNextRow();
            ImGui::TableNextColumn();
            if (ImGui::Selectable(label, selected_element == index, ImGuiSelectableFlags_SpanAllColumns)) selected_element = index;
            ImGui::TableNextColumn();
            if (dialogue) {
              auto* hidden = renodx::utils::settings::FindSetting("HudDialogueHide" + std::to_string(index));
              ImGui::TextUnformatted(hidden != nullptr && hidden->GetValue() >= 0.5f ? "Hidden" : "Visible");
            } else if (status) {
              auto* visibility = renodx::utils::settings::FindSetting(status_keys[index]);
              ImGui::TextUnformatted(visibility != nullptr && visibility->GetValue() >= 0.5f ? "Visible" : "Hidden");
            } else if (!buttons.empty() && index > 0) {
              auto* rule = renodx::utils::settings::FindSetting("HudButton" + std::to_string(buttons[index - 1].index) + "Mode");
              const int value = rule == nullptr ? 0 : static_cast<int>(rule->GetValue());
              ImGui::TextUnformatted(value == 0 ? "Group defaults" : modes[std::clamp(value - 1, 0, 2)]);
            } else if (mode != nullptr) {
              ImGui::TextUnformatted(modes[std::clamp(static_cast<int>(mode->GetValue()), 0, 2)]);
            }
          }
          ImGui::EndTable();
        }
        const bool individual = !buttons.empty() && selected_element > 0;
        if (individual) {
          prefix = "HudButton" + std::to_string(buttons[selected_element - 1].index);
          mode = renodx::utils::settings::FindSetting(prefix + "Mode");
        }
        ImGui::SeparatorText(dialogue ? dialogue_labels[selected_element] : status ? status_labels[selected_element]
                             : individual ? buttons[selected_element - 1].label : "Group defaults");
        ImGui::PushID(prefix.c_str());
        if (dialogue) {
          checkbox("HudDialogueHide" + std::to_string(selected_element), "Hide this element");
          if (selected_element < 4) checkbox("HudDialogueHover" + std::to_string(selected_element), "Reappear on hover");
          ImGui::TextDisabled("Subtitles and dialogue choices remain visible.");
        } else if (status) {
          if (auto* visibility = renodx::utils::settings::FindSetting(status_keys[selected_element])) {
            constexpr const char* labels[] = {"Hidden", "Visible"};
            int selected = std::clamp(static_cast<int>(visibility->GetValue()), 0, 1);
            ImGui::SetNextItemWidth(std::max(120.f, ImGui::GetContentRegionAvail().x * 0.55f));
            if (ImGui::Combo("Visibility", &selected, labels, 2)) {
              const std::unique_lock lock(renodx::utils::mutex::global_mutex);
              visibility->Set(static_cast<float>(selected))->Write();
              changed = true;
            }
          }
        } else if (mode != nullptr) {
          ImGui::SetNextItemWidth(std::max(120.f, ImGui::GetContentRegionAvail().x * 0.55f));
          constexpr const char* individual_modes[] = {"Group defaults", "Visible", "Hidden", "Auto-hide"};
          int selected_mode = std::clamp(static_cast<int>(mode->GetValue()), 0, individual ? 3 : 2);
          if (ImGui::Combo("Visibility", &selected_mode, individual ? individual_modes : modes, individual ? 4 : 3)) {
            const std::unique_lock lock(renodx::utils::mutex::global_mutex);
            mode->Set(static_cast<float>(selected_mode))->Write();
            changed = true;
          }
          if (selected_mode == (individual ? 3 : 2)) {
            if (auto* delay = renodx::utils::settings::FindSetting(prefix + "Delay")) {
              ImGui::SetNextItemWidth(std::max(120.f, ImGui::GetContentRegionAvail().x * 0.55f));
              float seconds = delay->GetValue();
              if (ImGui::SliderFloat("Auto-hide delay", &seconds, delay->min, delay->max, "%.0f seconds", ImGuiSliderFlags_AlwaysClamp)) {
                const std::unique_lock lock(renodx::utils::mutex::global_mutex);
                delay->Set(seconds)->Write();
                changed = true;
              }
            }
          }
          if (selected_mode >= (individual ? 2 : 1)) {
            checkbox(prefix + "Hover", "Reappear on hover");
            if (individual) {
              ImGui::TextDisabled("Uses the group's notification setting.");
            } else {
              checkbox(prefix + "Notification", "Reveal while a notification is pending");
            }
          }
        }
        ImGui::PopID();
        ImGui::PopID();
        return changed;
      },
  });
  *settings = std::move(controls);
  for (auto* setting : *settings) {
    int setting_page = 1;
    if (setting->section == "Effects" || setting->section == "Rendering Improvements")
      setting_page = 2;
    else if (setting->section == "User Interface & Video" || setting->section.starts_with("HUD:"))
      setting_page = 3;
    else if (setting->section == "Display Output")
      setting_page = 4;
    else if (setting->section == "FPS Limit")
      setting_page = 5;
    else if (setting->section == "About" || setting->section == "Links")
      setting_page = 0;
    if (!setting->tint.has_value() && setting->key != "SettingsMode") {
      setting->tint = PAGE_COLORS[setting_page];
      if (setting->section == "Rendering Improvements")
        setting->tint = 0x57B881;
      else if (setting->section == "Color Grading")
        setting->tint = 0x2A9D8F;
      else if (setting->section == "Grading Presets")
        setting->tint = 0xF4A261;
    }
    setting->is_visible = [setting, section = setting->section, setting_page, visible = std::move(setting->is_visible)] {
      if (visible && !visible()) return false;
      if (setting->key == "SettingsMode") return drawing_header;
      if (drawing_header) return false;
      if (search[0] == '\0') return page == setting_page;
      const auto text = setting->label + " " + section + " " + setting->tooltip + " " + setting->key;
      return std::search(text.begin(), text.end(), search, search + std::strlen(search),
                         [](unsigned char first, unsigned char second) { return std::tolower(first) == std::tolower(second); })
             != text.end();
    };
  }

  // Draw flat headings using ordinary custom settings. Upstream renders the
  // controls, handles reset and persists presets for the original settings.
  renodx::utils::settings::Settings rows;
  for (size_t first = 0; first < settings->size();) {
    const auto section = (*settings)[first]->section;
    size_t end = first + 1;
    while (end < settings->size() && (*settings)[end]->section == section) ++end;
    const renodx::utils::settings::Settings members(settings->begin() + first, settings->begin() + end);
    if (!section.empty()) {
      rows.push_back(new renodx::utils::settings::Setting{
          .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
          .can_reset = false,
          .label = section,
          .on_draw = [section] {
            ImGui::SeparatorText(section.c_str());
            return false;
          },
      });
      rows.back()->is_sticky = members.front()->is_sticky;
      rows.back()->is_visible = [members] {
        return std::ranges::any_of(members, [](const auto* setting) {
          return !setting->is_visible || setting->is_visible();
        });
      };
    }
    for (auto* setting : members) {
      setting->section.clear();
      rows.push_back(setting);
    }
    first = end;
  }
  *settings = std::move(rows);
}

static void Draw(reshade::api::effect_runtime* runtime) {
  rendering_vulkan = runtime->get_device()->get_api() == reshade::api::device_api::vulkan;
  endfield::performance::Scope performance_scope(endfield::performance::Metric::OVERLAY);
  ImGui::PushID("EndfieldRenoDXMenu");
  ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 2.f);
  ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, ImVec2(6.f, 2.f));
  drawing_header = true;
  renodx::utils::settings::OnRegisterOverlay(runtime);
  drawing_header = false;
  ImGui::Spacing();
  ImGui::SetNextItemWidth(-1.f);
  ImGui::InputTextWithHint("##search", "Search settings...", search, sizeof(search));
  ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 6.f);
  ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, ImVec2(8.f, 3.f));
  ImGui::PushStyleVar(ImGuiStyleVar_ButtonTextAlign, ImVec2(0.5f, 0.5f));
  constexpr const char* pages[] = {"System & About", "HDR & Color", "Graphics", "UI & Video", "Display", "FPS", "Performance"};
  std::array<float, std::size(pages)> widths;
  const float spacing = ImGui::GetStyle().ItemInnerSpacing.x;
  const float available_width = ImGui::GetContentRegionAvail().x;
  float minimum_width = spacing * (std::size(pages) - 1);
  for (size_t index = 0; index < std::size(pages); ++index) {
    widths[index] = ImGui::CalcTextSize(pages[index]).x + ImGui::GetStyle().FramePadding.x * 2.f;
    minimum_width += widths[index];
  }
  if (search[0] != '\0') {
    if (ImGui::SmallButton("Clear search")) search[0] = '\0';
  } else {
    const bool overflow = minimum_width > available_width;
    const float extra_width = std::max(0.f, available_width - minimum_width) / std::size(pages);
    const float height = ImGui::GetFrameHeight() + (overflow ? ImGui::GetStyle().ScrollbarSize : 0.f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.f, 0.f));
    ImGui::PushStyleVar(ImGuiStyleVar_ChildBorderSize, 0.f);
    ImGui::SetNextWindowContentSize(ImVec2(std::max(minimum_width, available_width), ImGui::GetFrameHeight()));
    if (ImGui::BeginChild("Pages", ImVec2(available_width, height), ImGuiChildFlags_None,
                          ImGuiWindowFlags_NoBackground | (overflow ? ImGuiWindowFlags_HorizontalScrollbar | ImGuiWindowFlags_AlwaysHorizontalScrollbar : ImGuiWindowFlags_NoScrollbar))) {
      if (!overflow) ImGui::SetScrollX(0.f);
      for (int index = 0; index < static_cast<int>(std::size(pages)); ++index) {
        if (index != 0) ImGui::SameLine(0.f, spacing);
        ImGui::PushStyleColor(ImGuiCol_Button, TintColor(page == index ? ImGuiCol_TabSelected : ImGuiCol_Tab, PAGE_COLORS[index]));
        ImGui::PushStyleColor(ImGuiCol_ButtonHovered, TintColor(ImGuiCol_TabHovered, PAGE_COLORS[index]));
        ImGui::PushStyleColor(ImGuiCol_ButtonActive, TintColor(ImGuiCol_TabSelected, PAGE_COLORS[index]));
        if (ImGui::Button(pages[index], ImVec2(widths[index] + extra_width, ImGui::GetFrameHeight()))) page = index;
        ImGui::PopStyleColor(3);
      }
    }
    ImGui::EndChild();
    ImGui::PopStyleVar(2);
  }
  ImGui::PopStyleVar(3);
  constexpr const char* descriptions[] = {
      "Runtime information, credits and useful links.",
      "Tone mapping, HDR brightness and color grading.",
      "Rendering improvements and visual effects.",
      "HUD hiding and reveal, general UI visibility, keyboard shortcut and video brightness.",
      "Output encoding, color space and HDR frame generation.",
      "FPS Unlock and Limiter",
      "Measure CPU time spent in Endfield addon features.",
  };
  if (search[0] == '\0') ImGui::TextWrapped("%s", descriptions[page]);
  ImGui::Spacing();

  if (page == 0 && search[0] == '\0') {
    ImGui::SeparatorText("Runtime Information");
    if (ImGui::BeginTable("runtime", 2, ImGuiTableFlags_SizingStretchProp | ImGuiTableFlags_NoSavedSettings)) {
      ImGui::TableSetupColumn("Property", ImGuiTableColumnFlags_WidthStretch, 0.55f);
      ImGui::TableSetupColumn("Value", ImGuiTableColumnFlags_WidthStretch, 0.45f);
      std::array<char, 256> gpu = {};
      auto* device = runtime->get_device();
      if (device->get_property(reshade::api::device_properties::description, gpu.data())) {
        gpu.back() = '\0';
        DrawRuntimeInfoRow("GPU", gpu.data());
      }
      uint32_t vendor = 0;
      uint32_t driver = 0;
      device->get_property(reshade::api::device_properties::vendor_id, &vendor);
      if (vendor == 0x10de && device->get_property(reshade::api::device_properties::driver_version, &driver) && driver != 0) {
        DrawRuntimeInfoRow("NVIDIA Driver", std::to_string(driver / 100) + "." + (driver % 100 < 10 ? "0" : "") + std::to_string(driver % 100));
      }
      uint32_t width = 0, height = 0;
      runtime->get_screenshot_width_and_height(&width, &height);
      DrawRuntimeInfoRow("Renderer", device->get_api() == reshade::api::device_api::d3d11 ? "DirectX 11" : "Vulkan");
      DrawRuntimeInfoRow("Resolution", std::to_string(width) + " x " + std::to_string(height));
      DrawRuntimeInfoRow("ReShade Early Loading", early_load::configured ? "Configured" : "Not configured");
      DrawRuntimeInfoRow("HDR Framegen Hooks", frame_generation::installed.load() ? "Active" : "Inactive");
      {
        const std::shared_lock lock(frame_rate::mutex);
        DrawRuntimeInfoRow("FPS Unlock", frame_rate::applied ? "Applied" : "Inactive");
      }
      if (const auto* encoding = renodx::utils::settings::FindSetting("SwapChainEncoding")) {
        DrawRuntimeInfoRow("Requested Output", encoding->labels[std::clamp(encoding->value_as_int, 0, static_cast<int>(encoding->labels.size()) - 1)]);
      }
      ImGui::EndTable();
    }
    if (ImGui::BeginTable("modules", 2, ImGuiTableFlags_RowBg | ImGuiTableFlags_SizingStretchProp | ImGuiTableFlags_NoSavedSettings)) {
      ImGui::TableSetupColumn("Component", ImGuiTableColumnFlags_WidthStretch, 0.55f);
      ImGui::TableSetupColumn("Version", ImGuiTableColumnFlags_WidthStretch, 0.45f);
      ImGui::TableNextRow(ImGuiTableRowFlags_Headers);
      ImGui::TableNextColumn();
      ImGui::TableHeader("Component");
      ImGui::TableNextColumn();
      ImGui::TableHeader("Version");
      const std::pair<const char*, HMODULE> modules[] = {
          {"RenoDX Endfield", early_load::addon_module},
          {"ReShade", reshade::internal::get_reshade_module_handle()},
          {"Streamline", GetModuleHandleW(L"sl.interposer.dll")},
          {"DLSS SR / DLAA", GetModuleHandleW(L"nvngx_dlss.dll")},
          {"DLSS FG", GetModuleHandleW(L"nvngx_dlssg.dll")},
      };
      for (const auto& [name, module] : modules) {
        DrawRuntimeInfoRow(name, LoadedVersion(module));
      }
      ImGui::EndTable();
    }
  }
  if (page == 6 && search[0] == '\0') {
    static performance::Capture capture;
    static bool recent_window = false;
    static double copied_until = 0.;
    bool measuring = capture.running;
    if (ImGui::Checkbox("Measure CPU performance", &measuring)) {
      if (measuring) {
        capture.Reset(true);
      } else {
        capture.Stop();
      }
    }
    ImGui::SameLine();
    if (ImGui::Button("Reset")) {
      capture.Reset(capture.running);
    }
    capture.Update();
    ImGui::TextWrapped("Start a capture, close the overlay, then return here to stop and review. Compare the same scene with one feature changed.");
    ImGui::Checkbox("Recent interval", &recent_window);
    const auto& samples = (recent_window ? capture.recent : capture.total);
    const double seconds = (recent_window ? capture.recent_seconds : capture.seconds);
    const double divisor = std::max(seconds, 0.000001);
    static std::array<size_t, performance::NAMES.size()> order;
    static std::array<std::array<std::array<char, 32>, 5>, performance::NAMES.size()> rows;
    static uint64_t self_ns = 0;
    static int row_count = 0;
    static uint64_t displayed_epoch = 0;
    static double displayed_seconds = -1.;
    static bool displayed_recent = false;
    if (displayed_epoch != capture.epoch || displayed_seconds != capture.seconds
        || displayed_recent != recent_window) {
      displayed_epoch = capture.epoch;
      displayed_seconds = capture.seconds;
      displayed_recent = recent_window;
      self_ns = 0;
      row_count = 0;
      for (size_t index = 0; index < order.size(); ++index) {
        order[index] = index;
        const auto& sample = samples[index];
        self_ns += sample.self_ns;
        if (sample.calls == 0u) continue;
        ++row_count;
        const double values[] = {sample.self_ns / divisor / 1e6, sample.inclusive_ns / divisor / 1e6,
                                 sample.calls / divisor, sample.self_ns / static_cast<double>(sample.calls) / 1e3,
                                 sample.max_self_ns / 1e3};
        constexpr int precision[] = {3, 3, 1, 2, 2};
        for (size_t column = 0u; column < rows[index].size(); ++column) {
          std::snprintf(rows[index][column].data(), rows[index][column].size(),
                        "%.*f", precision[column], values[column]);
        }
      }
      std::stable_sort(order.begin(), order.end(), [&](size_t first, size_t second) {
        if ((samples[first].calls != 0u) != (samples[second].calls != 0u)) {
          return samples[first].calls != 0u;
        }
        return samples[first].self_ns > samples[second].self_ns;
      });
    }
    const auto presents = samples[static_cast<size_t>(performance::Metric::PRESENT)].calls;
    ImGui::Text("%.1f s | %llu presents | %.1f presents/s", seconds,
                static_cast<unsigned long long>(presents), presents / divisor);
    ImGui::Text("Measured self time: %.3f ms/s", self_ns / divisor / 1e6);
    if (presents != 0) {
      ImGui::SameLine();
      ImGui::Text("| %.3f ms/present", self_ns / static_cast<double>(presents) / 1e6);
    }
    if (ImGui::Button("Copy results")) {
      std::ostringstream report;
      report.imbue(std::locale::classic());
      report << std::fixed << std::setprecision(3)
             << "RenoDX Endfield CPU capture\nBuild: " << LoadedVersion(early_load::addon_module)
             << "\nRenderer: " << (runtime->get_device()->get_api() == reshade::api::device_api::d3d11 ? "DX11" : "Vulkan")
             << "\nFG HDR hooks: " << (frame_generation::installed.load() ? "Active" : "Inactive")
             << "\nWindow: " << (recent_window ? "Recent interval" : "Whole capture")
             << "\nSeconds: " << seconds << "\nPresents: " << presents
             << "\nMeasured self ms/s: " << self_ns / divisor / 1e6
             << "\nSelf timing excludes nested profiler collection."
             << "\nCPU elapsed time only; includes waits and driver submission. Not GPU time or total addon overhead."
             << "\nFeature,Self ms/s,Inclusive ms/s,Calls/s,Average self us,Max self us,Max inclusive us,Calls\n";
      for (const auto index : order) {
        const auto& sample = samples[index];
        if (sample.calls == 0) continue;
        report << performance::NAMES[index] << ',' << sample.self_ns / divisor / 1e6
               << ',' << sample.inclusive_ns / divisor / 1e6 << ',' << sample.calls / divisor
               << ',' << sample.self_ns / static_cast<double>(sample.calls) / 1e3
               << ',' << sample.max_self_ns / 1e3 << ',' << sample.max_inclusive_ns / 1e3
               << ',' << sample.calls << '\n';
      }
      ImGui::SetClipboardText(report.str().c_str());
      copied_until = ImGui::GetTime() + 1.5;
    }
    if (ImGui::GetTime() < copied_until) {
      ImGui::SameLine();
      ImGui::TextUnformatted("Copied");
    }
    if (ImGui::BeginTable("cpu_timings", 6, ImGuiTableFlags_RowBg | ImGuiTableFlags_BordersInnerV
                                              | ImGuiTableFlags_Resizable | ImGuiTableFlags_NoSavedSettings)) {
      ImGui::TableSetupColumn("Feature", ImGuiTableColumnFlags_WidthStretch, 2.3f);
      ImGui::TableSetupColumn("Self ms/s");
      ImGui::TableSetupColumn("Incl. ms/s");
      ImGui::TableSetupColumn("Calls/s");
      ImGui::TableSetupColumn("Avg us");
      ImGui::TableSetupColumn("Max us");
      ImGui::TableHeadersRow();
      ImGuiListClipper clipper;
      clipper.Begin(row_count);
      while (clipper.Step()) {
        for (int row = clipper.DisplayStart; row < clipper.DisplayEnd; ++row) {
          const auto index = order[row];
          ImGui::TableNextRow();
          ImGui::TableNextColumn();
          ImGui::TextUnformatted(performance::NAMES[index]);
          for (const auto& value : rows[index]) {
            ImGui::TableNextColumn();
            ImGui::TextUnformatted(value.data());
          }
        }
      }
      ImGui::EndTable();
    }
    ImGui::TextWrapped("Sorted by self time. Self excludes nested measurements; inclusive includes them. Average and maximum are self time per call.");
    ImGui::TextWrapped("CPU elapsed time includes waits and driver submission. GPU shader cost and uninstrumented shared RenoDX work are not measured. Presents can include generated frames. Measuring adds overhead.");
  }
  label_width = 0.f;
  for (const auto* setting : aligned_controls) {
    if (setting->is_visible && !setting->is_visible()) continue;
    label_width = std::max(label_width, ImGui::CalcTextSize(setting->label.c_str()).x);
  }
  label_width = std::min(label_width, std::max(1.f, ImGui::GetContentRegionAvail().x - ImGui::GetFrameHeight() - ImGui::GetStyle().ItemSpacing.x * 2.f) * 0.35f);
  const bool use_presets = renodx::utils::settings::use_presets;
  renodx::utils::settings::use_presets = false;
  renodx::utils::settings::OnRegisterOverlay(runtime);
  renodx::utils::settings::use_presets = use_presets;
  ImGui::PopStyleVar(2);
  ImGui::PopID();
}

}  // namespace endfield::menu
