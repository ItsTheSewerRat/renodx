"""Generate a before/after CPU fixture from the actual UI draw callbacks.

Usage: python ui_classification_test.py before.cpp after.cpp output.cpp
Checks classification, HUD batch permission, timers, clipping decisions and lock
counts. GPU draw execution is outside this fixture's scope.
"""
import pathlib
import re
import sys


def extract(source, name):
    start = re.search(r"(?:void|bool|uint32_t) " + name + r"\(", source).start()
    brace = source.index("{", start)
    end, depth = brace + 1, 1
    while depth:
        depth += (source[end] == "{") - (source[end] == "}")
        end += 1
    return source[start:end].replace("std::chrono::steady_clock::now()", "TestClock::now()")


sources = [pathlib.Path(arg).read_text(encoding="utf-8-sig") for arg in sys.argv[1:3]]
prefix = r'''
#include <algorithm>
#include <array>
#include <cassert>
#include <chrono>
#include <cstdint>
#include <iostream>
#include <mutex>
#include <shared_mutex>
#include <unordered_map>
#include <vector>
namespace reshade::api {
enum class device_api { vulkan, d3d11 };
enum class pipeline_stage { pixel_shader, vertex_shader };
struct resource_view { uint64_t handle = 0; };
struct device {
  device_api api = device_api::vulkan;
  uint8_t flags = 0;
  device_api get_api() const { return api; }
  resource_view get_resource_from_view(resource_view view) const { return view; }
  uint8_t get_resource_desc(resource_view) const { return flags; }
};
struct command_list {
  device* owner;
  uint32_t pixel = 0, vertex = 0;
  resource_view target = {1}, texture = {1};
  bool shader_state = true;
  std::vector<int64_t> clips;
  device* get_device() const { return owner; }
};
}
namespace renodx::utils::state {
struct CommandListStateCache {};
uint32_t GetCurrentShaderHash(reshade::api::command_list* command,
                             reshade::api::pipeline_stage stage, CommandListStateCache*) {
  return stage == reshade::api::pipeline_stage::pixel_shader ? command->pixel : command->vertex;
}
auto GetRenderTarget(reshade::api::command_list* command, unsigned, CommandListStateCache*) {
  return command->target;
}
}
namespace renodx::utils::shader {
auto* GetCurrentState(reshade::api::command_list* command) { return command->shader_state ? command : nullptr; }
auto GetCurrentPixelShaderHash(reshade::api::command_list* command) { return command->pixel; }
auto GetCurrentVertexShaderHash(reshade::api::command_list* command) { return command->vertex; }
}
namespace endfield::hud {
constexpr uint8_t MINIMAP_TEXTURE = 1, HUD_SPRITE_TEXTURE = 2;
auto GetBoundTexture(reshade::api::command_list* command, unsigned) { return command->texture; }
uint8_t ClassifyHudTexture(uint8_t flags) { return flags; }
}
namespace endfield::performance {
enum class Metric { HUD_OBSERVE, UI_CLASSIFY };
struct Scope { explicit Scope(Metric) {} };
}
struct TestClock {
  inline static int milliseconds = 100000;
  static auto now() { return std::chrono::steady_clock::time_point(std::chrono::milliseconds(milliseconds)); }
};
struct CountedMutex {
  std::shared_mutex mutex;
  unsigned acquisitions = 0;
  void lock() { mutex.lock(); ++acquisitions; }
  void unlock() { mutex.unlock(); }
};
'''
timer = pathlib.Path(sys.argv[2]).parent / "ui/hud_timer.hpp"
prefix += '\n#include "' + timer.resolve().as_posix() + '"\n'
state = r'''
struct Injection {
  float ui_visibility = 1, latency_bar_draw_opacity = 1;
  float ping_text_opacity = 1, status_text_opacity = 1, latency_text_opacity = 1;
} shader_injection;
CountedMutex ui_draw_detection_mutex;
std::unordered_map<uint64_t, UiDrawDetectionState> ui_draw_detection_states;
uint64_t GetCommandListKey(const reshade::api::command_list* command) { return reinterpret_cast<uint64_t>(command); }
struct Control { float mode = 0, delay = 15, reveal_hover = 1; endfield::hud::Timer timer; };
std::array<Control, 5> hud_controls;
std::array<Control, 20> hud_button_controls;
bool hud_input_allowed = true, hud_parameters_dirty = false;
int hud_hovered = -1, hud_button_hovered = -1;
float hud_individual_reveal = 1;
bool DrawOutsideLatencyBar(reshade::api::command_list* command, uint32_t count,
                          uint32_t instances, uint32_t first, int32_t offset, uint32_t first_instance) {
  command->clips.insert(command->clips.end(), {1, count, instances, first, offset, first_instance});
  return count % 2 == 0;
}
bool DrawTextRegion(reshade::api::command_list* command, uint32_t count,
                    uint32_t instances, uint32_t first, int32_t offset, uint32_t first_instance, bool latency) {
  command->clips.insert(command->clips.end(), {2, count, instances, first, offset, first_instance, latency});
  return count % 2 == 0;
}
'''
body = prefix
for namespace, source in zip(("before", "after"), sources):
    detection = source[source.index("struct UiDrawDetectionState {"):source.index("std::shared_mutex ui_draw_detection_mutex;")]
    constants = source[source.index("constexpr std::array<uint32_t, 13> HUD_PIXEL_SHADERS"):source.index("struct VfxBoostMatch")]
    constants += source[source.index("constexpr uint32_t kVulkanUidPixelShaderHash"):source.index("bool IsVisible(")]
    body += "\nnamespace " + namespace + " {\n" + detection + state + constants
    body += "\n".join(extract(source, name) for name in ("IsVisible", "ObserveHudDraw", "OnDraw", "OnDrawIndexed", "ClearUiDrawDetectionState"))
    body += "\n}\n"
# The reset callback uses the game's API gate.
body = body.replace("struct TestClock {", "namespace endfield::renderer { bool IsSupported(reshade::api::device*) { return true; } }\nstruct TestClock {")
body += r'''
int main() {
  using namespace reshade::api;
  device gpu;
  command_list commands[] = {{&gpu}, {&gpu}};
  constexpr uint32_t pairs[][2] = {
    {0, 0}, {0xF4A6C85F, 0x86CC3D8C}, {0x254D41B3, 0xD54EC734},
    {0x00D12E71, 0x538A13CB}, {0x437C0FE2, 0x69878617},
    {0xDED9BC60, 0xB698614D}, {0xFF6B00AA, 0x780B88C8},
    {0x7BA34F42, 0x8DE17797}, {0x974511A9, 0xF4EF16E9},
    {0x39F4860C, 0xCC30F7F3}, {0xECB4AA48, 0x5239B70E},
    {0x0CF25D6F, 0x3FDE318A}, {0x0CF25D6F, 0},
    {0xFF43F702, 0}, {0xC2B8AB6B, 0}, {0xAB895B1F, 0}, {0x1529ADE6, 0}, {0xF5928914, 0},
  };
  uint32_t seed = 0xBA1234;
  auto random = [&] { seed = seed * 1664525u + 1013904223u; return seed; };
  unsigned clipping = 0, minimaps = 0, skipped = 0;
  for (unsigned i = 0; i < 100000; ++i) {
    const auto r = random();
    auto* command = &commands[(r >> 8) % 2];
    const auto key = reinterpret_cast<uint64_t>(command);
    gpu.api = ((r >> 9) % 2 ? device_api::vulkan : device_api::d3d11);
    gpu.flags = (r >> 10) % 4;
    const auto& pair = pairs[(r >> 14) % std::size(pairs)];
    command->pixel = pair[0];
    command->vertex = pair[1];
    command->shader_state = (r >> 11) % 13 != 0;
    command->texture.handle = (r >> 12) % 5;
    command->target.handle = (r >> 17) % 3;
    before::hud_input_allowed = after::hud_input_allowed = (r >> 19) % 11 != 0;
    before::hud_hovered = after::hud_hovered = static_cast<int>((r >> 4) % 6) - 1;
    before::hud_button_hovered = after::hud_button_hovered = static_cast<int>((r >> 5) % 21) - 1;
    before::hud_individual_reveal = after::hud_individual_reveal = (r >> 7) % 2;
    before::hud_parameters_dirty = after::hud_parameters_dirty = false;
    for (unsigned j = 0; j < 5; ++j) before::hud_controls[j].mode = after::hud_controls[j].mode = (i / 50 + j) % 3;
    for (unsigned j = 0; j < 20; ++j) before::hud_button_controls[j].mode = after::hud_button_controls[j].mode = (i / 75 + j) % 4;
    before::shader_injection.ui_visibility = after::shader_injection.ui_visibility = (r >> 20) % 3 != 0;
    before::shader_injection.ping_text_opacity = after::shader_injection.ping_text_opacity = (r >> 21) % 2;
    before::shader_injection.status_text_opacity = after::shader_injection.status_text_opacity = (r >> 22) % 2;
    before::shader_injection.latency_text_opacity = after::shader_injection.latency_text_opacity = (r >> 23) % 2;
    TestClock::milliseconds += 17;
    if (i % 37 == 0) {
      before::ClearUiDrawDetectionState(command);
      after::ClearUiDrawDetectionState(command);
    }
    bool expected, actual;
    std::vector<int64_t> clips;
    command->clips.clear();
    if (r % 4 == 0) {
      expected = before::OnDraw(command, (r >> 24) % 3 * 4, 1, 0, 0);
      clips = std::move(command->clips);
      actual = after::OnDraw(command, (r >> 24) % 3 * 4, 1, 0, 0);
    } else {
      const unsigned geometry = (r >> 2) % 3;
      const unsigned count = geometry == 0 ? 18 : (geometry == 1 ? 101 + (r >> 25) : 60);
      const unsigned first = geometry == 1 ? 18 : (geometry == 0 ? 0 : 9);
      const int offset = geometry == 1 ? 12 : (geometry == 0 ? 0 : 7);
      expected = before::OnDrawIndexed(command, count, 1, first, offset, 0);
      clips = std::move(command->clips);
      actual = after::OnDrawIndexed(command, count, 1, first, offset, 0);
    }
    assert(expected == actual);
    assert(command->clips == clips);
    clipping += !clips.empty();
    skipped += actual;
    assert(before::shader_injection.latency_bar_draw_opacity == after::shader_injection.latency_bar_draw_opacity);
    const auto& old_state = before::ui_draw_detection_states.at(key);
    const auto& new_state = after::ui_draw_detection_states.at(key);
    assert(old_state.is_ping_input_candidate == new_state.is_ping_input_candidate);
    assert(old_state.is_uid_input_candidate == new_state.is_uid_input_candidate);
    assert(old_state.is_ping_drawn == new_state.is_ping_drawn);
    assert(old_state.is_latency_bar_draw_candidate == new_state.is_latency_bar_draw_candidate);
    assert(old_state.draw_call_vertex_count == new_state.draw_call_vertex_count);
    assert(old_state.hud_target == new_state.hud_target);
    assert(before::hud_parameters_dirty == after::hud_parameters_dirty);
    minimaps += after::hud_parameters_dirty;
    const auto check_timer = [](const endfield::hud::Timer& first, const endfield::hud::Timer& second) {
      assert(first.last_interaction == second.last_interaction && first.last_update == second.last_update);
      assert(first.opacity == second.opacity && first.previous_mode == second.previous_mode);
      assert(first.active == second.active && first.hover_armed == second.hover_armed);
    };
    for (unsigned j = 0; j < 5; ++j) check_timer(before::hud_controls[j].timer, after::hud_controls[j].timer);
    for (unsigned j = 0; j < 20; ++j) check_timer(before::hud_button_controls[j].timer, after::hud_button_controls[j].timer);
  }
  assert(clipping > 100 && minimaps > 100 && skipped > 100);
  auto* command = &commands[0];
  command->pixel = command->vertex = 0;
  before::shader_injection.ui_visibility = after::shader_injection.ui_visibility = 1;
  before::ui_draw_detection_mutex.acquisitions = after::ui_draw_detection_mutex.acquisitions = 0;
  before::OnDrawIndexed(command, 60, 1, 9, 7, 0);
  after::OnDrawIndexed(command, 60, 1, 9, 7, 0);
  assert(before::ui_draw_detection_mutex.acquisitions == 3);
  assert(after::ui_draw_detection_mutex.acquisitions == 1);
  std::cout << "100000 before/after draw comparisons passed; " << clipping << " clipping decisions, "
            << minimaps << " minimap updates; common indexed path locks reduced 3 -> 1\n";
}
'''
pathlib.Path(sys.argv[3]).write_text(body, encoding="utf-8")
