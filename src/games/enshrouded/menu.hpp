#pragma once

#include <Windows.h>
#include <algorithm>
#include <array>
#include <atomic>
#include <cctype>
#include <cstring>
#include <mutex>
#include <string>
#include <utility>
#include <vector>
#include <winver.h>

#include "../../utils/platform.hpp"
#include "../../utils/settings.hpp"

namespace enshrouded::menu {

static int page = 1;
static std::atomic<bool> native_hdr = false;
static bool drawing_header = false;
static float label_width = 0.f;
static renodx::utils::settings::Settings aligned_controls;
static constexpr uint32_t PAGE_COLORS[] = {0xA6B1C2, 0xF2C14E, 0xE63946};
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

static void DrawAbout() {
  ImGui::TextUnformatted("RenoDX for Enshrouded 1.0");
  ImGui::TextWrapped("Game mod by ItsTheSewerRat (Rat).");
  ImGui::SeparatorText("Credits & thanks");
  if (ImGui::BeginTable("credits", 2, ImGuiTableFlags_SizingStretchProp | ImGuiTableFlags_RowBg | ImGuiTableFlags_NoSavedSettings)) {
    ImGui::TableSetupColumn("Contributor", ImGuiTableColumnFlags_WidthStretch, 0.55f);
    ImGui::TableSetupColumn("Contribution", ImGuiTableColumnFlags_WidthStretch, 0.45f);
    constexpr const char* credits[][2] = {
        {"Marat", "Help and hints creating the addon"},
        {"ShortFuse", "RenoDX"},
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
  ImGui::TextWrapped("Addon version: %s", LoadedVersion(reshade::internal::get_current_module_handle()).c_str());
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
  ImGui::PushStyleColor(ImGuiCol_Button, TintColor(ImGuiCol_Button, color));
  ImGui::PushStyleColor(ImGuiCol_ButtonHovered, TintColor(ImGuiCol_ButtonHovered, color));
  ImGui::PushStyleColor(ImGuiCol_ButtonActive, TintColor(ImGuiCol_ButtonActive, color));
  const float width = std::max(1.f, (ImGui::GetContentRegionAvail().x - ImGui::GetStyle().ItemSpacing.x * (remaining - 1)) / remaining);
  if (ImGui::Button(label, ImVec2(width, ImGui::GetFrameHeight() + 12.f))) {
    renodx::utils::platform::LaunchURL(base, path);
  }
  ImGui::PopStyleColor(4);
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

static void Configure(renodx::utils::settings::Settings* settings) {
  static bool configured = false;
  if (configured) return;
  configured = true;
  renodx::utils::settings::Settings controls;
  controls.reserve(settings->size() * 2);
  for (auto* setting : *settings) {
    controls.push_back(setting);
    if (!setting->HasNumericValue() || setting->key == "SettingsMode") continue;
    auto* control = new renodx::utils::settings::Setting(*setting);
    control->key.clear();
    control->binding = nullptr;
    control->value_type = renodx::utils::settings::SettingValueType::CUSTOM;
    control->can_reset = false;
    control->on_change = [] {};
    control->on_draw = [setting] {
      using renodx::utils::settings::SettingValueType;
      const float previous = setting->GetValue();
      const float reset_width = ImGui::GetFrameHeight();
      const float reset_x = ImGui::GetCursorPosX() + ImGui::GetContentRegionAvail().x - reset_width;
      ImGui::SetNextItemWidth(std::max(1.f, ImGui::GetContentRegionAvail().x - label_width - reset_width - ImGui::GetStyle().ItemSpacing.x * 2.f));
      const auto control_label = ControlLabel(setting->label, label_width);
      bool changed = false;
      if (setting->value_type == SettingValueType::FLOAT) {
        changed = ImGui::SliderFloat(control_label.c_str(), &setting->value, setting->min, setting->max, setting->format.c_str(),
                                     setting->is_logarithmic ? ImGuiSliderFlags_Logarithmic : ImGuiSliderFlags_None);
      } else {
        const auto* format = setting->format.c_str();
        if (!setting->labels.empty()) {
          format = setting->labels[std::clamp(setting->value_as_int, 0, static_cast<int>(setting->labels.size()) - 1)].c_str();
        } else if (setting->value_type == SettingValueType::BOOLEAN) {
          format = (setting->value_as_int == 0 ? "Off" : "On");
        }
        // Slider positions differ from the saved ToneMapType IDs.
        constexpr std::array<int, 3> tone_map_order = {0, 2, 1};
        const bool tone_mapper = setting->key == "ToneMapType";
        int position = tone_mapper ? tone_map_order[std::clamp(setting->value_as_int, 0, 2)] : setting->value_as_int;
        changed = ImGui::SliderInt(control_label.c_str(), &position, static_cast<int>(setting->min),
                                   static_cast<int>(setting->GetMax()), format, ImGuiSliderFlags_NoInput);
        if (changed) setting->value_as_int = tone_mapper ? tone_map_order[position] : position;
      }
      if (ImGui::CalcTextSize(setting->label.c_str()).x > label_width) {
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
  *settings = std::move(controls);
  for (auto* setting : *settings) {
    int setting_page = 1;
    if (setting->section == "Effects") setting_page = 2;
    else if (setting->section == "About" || setting->section == "Links") setting_page = 0;
    if (!setting->tint.has_value() && setting->key != "SettingsMode") {
      setting->tint = PAGE_COLORS[setting_page];
      if (setting->section == "Color Grading")
        setting->tint = 0x2A9D8F;
    }
    setting->is_visible = [setting, setting_page, visible = std::move(setting->is_visible)] {
      if (visible && !visible()) return false;
      if (setting->key == "SettingsMode") return drawing_header;
      if (drawing_header) return false;
      if (search[0] == '\0') return page == setting_page;
      const auto text = setting->label + " " + setting->section + " " + setting->tooltip + " " + setting->key;
      return std::search(text.begin(), text.end(), search, search + std::strlen(search),
                         [](unsigned char first, unsigned char second) { return std::tolower(first) == std::tolower(second); })
             != text.end();
    };
  }
}

static void Draw(reshade::api::effect_runtime* runtime) {
  if (runtime->get_device()->get_api() != reshade::api::device_api::vulkan) return;
  ImGui::PushID("EnshroudedRenoDXMenu");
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
  constexpr const char* pages[] = {"System & About", "HDR & Color", "Graphics"};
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
      "Bloom, sharpening and visual effects.",
  };
  if (search[0] == '\0') ImGui::TextWrapped("%s", descriptions[page]);
  ImGui::Spacing();

  if (page == 0 && search[0] == '\0') {
    ImGui::SeparatorText("Runtime Information");
    if (ImGui::BeginTable("runtime", 2, ImGuiTableFlags_SizingStretchProp | ImGuiTableFlags_NoSavedSettings)) {
      ImGui::TableSetupColumn("Property", ImGuiTableColumnFlags_WidthStretch, 0.55f);
      ImGui::TableSetupColumn("Value", ImGuiTableColumnFlags_WidthStretch, 0.45f);
      const auto draw_info = [](const char* label, const std::string& value) {
        ImGui::TableNextRow();
        ImGui::TableNextColumn();
        ImGui::TextWrapped("%s", label);
        ImGui::TableNextColumn();
        ImGui::TextWrapped("%s", value.c_str());
      };
      std::array<char, 256> gpu = {};
      auto* device = runtime->get_device();
      if (device->get_property(reshade::api::device_properties::description, gpu.data())) {
        gpu.back() = '\0';
        draw_info("GPU", gpu.data());
      }
      uint32_t vendor = 0;
      uint32_t driver = 0;
      device->get_property(reshade::api::device_properties::vendor_id, &vendor);
      if (vendor == 0x10de && device->get_property(reshade::api::device_properties::driver_version, &driver) && driver != 0) {
        draw_info("NVIDIA Driver", std::to_string(driver / 100) + "." + (driver % 100 < 10 ? "0" : "") + std::to_string(driver % 100));
      }
      uint32_t width = 0, height = 0;
      runtime->get_screenshot_width_and_height(&width, &height);
      draw_info("Renderer", "Vulkan");
      draw_info("Resolution", std::to_string(width) + " x " + std::to_string(height));
      draw_info("Output Format", native_hdr.load(std::memory_order_relaxed) ? "HDR10" : "SDR");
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
          {"RenoDX Enshrouded", reshade::internal::get_current_module_handle()},
          {"ReShade", reshade::internal::get_reshade_module_handle()},
      };
      for (const auto& [name, module] : modules) {
        ImGui::TableNextRow();
        ImGui::TableNextColumn();
        ImGui::TextWrapped("%s", name);
        ImGui::TableNextColumn();
        ImGui::TextWrapped("%s", LoadedVersion(module).c_str());
      }
      ImGui::EndTable();
    }
  }
  if (page == 0 && search[0] == '\0') {
    ImGui::Spacing();
    DrawAbout();
    ImGui::SeparatorText("Links");
    DrawLink("Discord", "https://discord.com/invite/", "renodx", 0x5865F2, 3);
    ImGui::SameLine();
    DrawLink("GitHub", "https://github.com/", "ItsTheSewerRat/RenoDX/tree/enshrouded/src/games/enshrouded", 0x2B3137, 2);
    ImGui::SameLine();
    DrawLink("More Mods", "https://github.com/", "clshortfuse/renodx/wiki/Mods", 0x2B3137, 1);
    DrawLink("Ko-fi Rat", "https://ko-fi.com/", "itsarat", 0xFF5A16, 2);
    ImGui::SameLine();
    DrawLink("Ko-fi ShortFuse", "https://ko-fi.com/", "shortfuse", 0xFF5A16, 1);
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

}  // namespace enshrouded::menu
