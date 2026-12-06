"""Compare actual pre/post-optimization HUD injection with simulated raster state.

Usage: python hud_parameters_test.py before.cpp after.cpp raster_state.hpp output.cpp
This CPU fixture checks parameters and raster guards, not in-game rendering.
"""
import pathlib
import re
import sys


def extract(source, name):
    start = source.index("bool " + name + "(")
    brace = source.index("{", start)
    end, depth = brace + 1, 1
    while depth:
        depth += (source[end] == "{") - (source[end] == "}")
        end += 1
    return source[start:end].replace("std::chrono::steady_clock::now()", "TestClock::now()")


names = ("InjectHudVisibility", "DrawTextRegion", "DrawOutsideLatencyBar")
before = "\n".join(extract(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8-sig"), name) for name in names)
after = "\n".join(extract(pathlib.Path(sys.argv[2]).read_text(encoding="utf-8-sig"), name) for name in names)
raster = pathlib.Path(sys.argv[3]).read_text(encoding="utf-8-sig")
raster = raster[raster.index("namespace endfield::hud"):]
fields = sorted(set(re.findall(r"shader_injection\.(\w+)", before + after)))
prefix = r'''
#include <algorithm>
#include <array>
#include <cassert>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <mutex>
#include <shared_mutex>
#include <unordered_map>
#include <vector>
using UINT = unsigned;
constexpr unsigned D3D11_VIEWPORT_AND_SCISSORRECT_OBJECT_COUNT_PER_PIPELINE = 16;
struct D3D11_VIEWPORT { float TopLeftX, TopLeftY, Width, Height, MinDepth, MaxDepth; };
struct ID3D11DeviceContext {
  std::vector<D3D11_VIEWPORT> viewports;
  void RSGetViewports(UINT* count, D3D11_VIEWPORT* output) {
    const auto copied = std::min<size_t>(*count, viewports.size());
    std::copy_n(viewports.begin(), copied, output);
    *count = static_cast<UINT>(viewports.size());
  }
};
namespace reshade::api {
enum class device_api { vulkan, d3d11 };
enum class format { r8g8b8a8_unorm, r16g16b16a16_float };
struct resource { uint64_t handle; };
struct resource_view { uint64_t handle; };
struct viewport { float x, y, width, height, min_depth, max_depth; };
struct rect { int32_t left, top, right, bottom; };
struct resource_desc { struct { api::format format; } texture; };
struct device {
  device_api api = device_api::vulkan;
  api::format format = format::r8g8b8a8_unorm;
  device_api get_api() const { return api; }
  resource get_resource_from_view(resource_view view) { return {view.handle}; }
  resource_desc get_resource_desc(resource) { return {{format}}; }
};
struct Raster {
  bool fixed = false;
  bool UsesFixedRasterLists() const { return fixed; }
  std::vector<viewport> viewports;
  std::vector<rect> scissor_rects;
  struct Fixed { std::vector<rect> entries; const auto& values() const { return entries; } } fixed_scissor_rects;
};
struct command_list {
  device* owner;
  Raster* raster;
  ID3D11DeviceContext* native;
  resource_view target = {10};
  std::vector<int64_t> recording;
  device* get_device() const { return owner; }
  uint64_t get_native() const { return reinterpret_cast<uint64_t>(native); }
  void bind_scissor_rects(uint32_t first, uint32_t count, const rect* rects) {
    recording.insert(recording.end(), {-1, first, count});
    for (uint32_t i = 0; i < count; ++i) {
      recording.insert(recording.end(), {rects[i].left, rects[i].top, rects[i].right, rects[i].bottom});
    }
  }
  void draw_indexed(uint32_t count, uint32_t instances, uint32_t first, int32_t offset, uint32_t first_instance) {
    recording.insert(recording.end(), {-2, count, instances, first, offset, first_instance});
  }
};
}
namespace renodx::utils::state {
const reshade::api::Raster* GetCurrentState(reshade::api::command_list* command) { return command->raster; }
reshade::api::resource_view GetRenderTarget(reshade::api::command_list* command, unsigned) { return command->target; }
namespace internal {
const reshade::api::Raster* GetTrackedSnapshotData(reshade::api::command_list* command) { return command->raster; }
}
}
namespace endfield::performance {
enum class Metric { HUD_VISIBILITY, UI_CLIPPING };
struct Scope { explicit Scope(Metric) {} };
}
struct TestClock {
  static auto now() { return std::chrono::steady_clock::time_point(std::chrono::seconds(100)); }
};
'''
state = "struct Injection {\n" + "\n".join("float " + field + " = 0.f;" for field in fields) + "\n} shader_injection;\n"
state += r'''
struct Control { float mode = 0.f; struct { float opacity = 1.f; } timer; };
std::array<Control, 5> hud_controls;
std::array<Control, 20> hud_button_controls;
std::array<float, 4> dialogue_control_hidden, dialogue_reveal_hover;
std::array<float, 2> hud_reveal_notification;
int dialogue_button_hovered = -1;
uint32_t hud_revealed_buttons = 0;
bool hud_input_allowed = true;
bool hud_parameters_dirty = true;
float hud_draw_flags = 0;
float hud_render_aspect = 1;
std::shared_mutex ui_draw_detection_mutex;
struct Detection { uint64_t hud_target; };
std::unordered_map<uint64_t, Detection> ui_draw_detection_states;
uint64_t GetCommandListKey(const reshade::api::command_list* command) { return reinterpret_cast<uint64_t>(command); }
'''
tests = r'''
int main() {
  using namespace reshade::api;
  device gpu;
  Raster state;
  ID3D11DeviceContext native;
  command_list command{&gpu, &state, &native};
  state.viewports = {{0, 1600, 3840, -1600, 0, 1}};
  state.scissor_rects = {{1, 2, 3840, 1600}, {3, 4, 5, 6}};
  const auto vk_raster = endfield::hud::GetRasterState(&command, true);
  assert(vk_raster.viewport.height == -1600 && vk_raster.scissor_count == 2);
  assert(vk_raster.scissor.left == 1 && vk_raster.scissor.top == 2);
  gpu.api = device_api::d3d11;
  native.viewports = {{7, 8, 1920, 1080, 0, 1}};
  state.fixed_scissor_rects.entries = {{5, 6, 1920, 1080}};
  const auto dx_raster = endfield::hud::GetRasterState(&command, true);
  assert(dx_raster.viewport.x == 7 && dx_raster.viewport_count == 1);
  assert(dx_raster.scissor.left == 5 && dx_raster.scissor_count == 1);
  for (unsigned i = 0; i < 3000; ++i) {
    gpu.api = ((i / 4) % 2 == 0 ? device_api::vulkan : device_api::d3d11);
    state.fixed = gpu.api == device_api::d3d11;
    command.raster = (i % 17 == 0 ? nullptr : &state);
    state.scissor_rects.assign((i / 3) % 3, {0, 0, 3840, 1600});
    state.fixed_scissor_rects.entries = state.scissor_rects;
    state.viewports.assign(i % 4, {0, 0, 3840, 1600, 0, 1});
    if (!state.viewports.empty() && i % 7 == 0) {
      state.viewports[0].y = 1600;
      state.viewports[0].height = -1600;
    }
    native.viewports.clear();
    for (auto value : state.viewports) native.viewports.push_back({value.x, value.y, value.width, value.height, value.min_depth, value.max_depth});
    before::shader_injection = {};
    after::shader_injection = {};
    before::hud_input_allowed = after::hud_input_allowed = i % 9 != 0;
    before::dialogue_button_hovered = after::dialogue_button_hovered = static_cast<int>(i % 5) - 1;
    before::hud_revealed_buttons = after::hud_revealed_buttons = (i * 3151u) & 0xFFFFFu;
    for (unsigned j = 0; j < 4; ++j) {
      before::dialogue_control_hidden[j] = after::dialogue_control_hidden[j] = (i + j) % 2;
      before::dialogue_reveal_hover[j] = after::dialogue_reveal_hover[j] = (i + j) % 3 == 0;
    }
    for (unsigned j = 0; j < 2; ++j) before::hud_reveal_notification[j] = after::hud_reveal_notification[j] = (i + j) % 2;
    for (unsigned j = 0; j < 5; ++j) before::hud_controls[j].timer.opacity = after::hud_controls[j].timer.opacity = ((i + j) % 101) / 100.f;
    for (unsigned j = 0; j < 20; ++j) {
      before::hud_button_controls[j].mode = after::hud_button_controls[j].mode = (i + j) % 4;
      before::hud_button_controls[j].timer.opacity = after::hud_button_controls[j].timer.opacity = ((i + j) % 101) / 100.f;
    }
    after::hud_parameters_dirty = true;
    for (unsigned repeat = 0; repeat < 3; ++repeat) {
      // Target orientation and batch authorization must remain per-draw even
      // while the settings-derived masks are cached.
      gpu.format = (repeat == 0 ? format::r8g8b8a8_unorm : format::r16g16b16a16_float);
      before::ui_draw_detection_states[before::GetCommandListKey(&command)].hud_target = repeat % 2 == 0 ? 10 : 11;
      after::ui_draw_detection_states[after::GetCommandListKey(&command)].hud_target = repeat % 2 == 0 ? 10 : 11;
      assert(before::InjectHudVisibility(&command) == after::InjectHudVisibility(&command));
      FIELD_CHECKS
      for (unsigned clip = 0; clip < 3; ++clip) {
        command.recording.clear();
        const bool original = (clip == 2
            ? before::DrawOutsideLatencyBar(&command, 18, 1, 0, 0, 0)
            : before::DrawTextRegion(&command, 18, 1, 0, 0, 0, clip == 1));
        const auto expected = command.recording;
        command.recording.clear();
        const bool optimized = (clip == 2
            ? after::DrawOutsideLatencyBar(&command, 18, 1, 0, 0, 0)
            : after::DrawTextRegion(&command, 18, 1, 0, 0, 0, clip == 1));
        assert(original == optimized && expected == command.recording);
      }
    }
  }
  std::cout << "9,000 HUD parameter and 27,000 clipping comparisons; Vulkan/DX11 raster guards passed.\n";
}
'''
tests = tests.replace("FIELD_CHECKS", "\n".join(
    f"assert(before::shader_injection.{field} == after::shader_injection.{field});" for field in fields))
output = prefix + raster + "\nnamespace before {\n" + state + before + "\n}\nnamespace after {\n" + state + after + "\n}\n" + tests
pathlib.Path(sys.argv[4]).write_text(output, encoding="utf-8")
