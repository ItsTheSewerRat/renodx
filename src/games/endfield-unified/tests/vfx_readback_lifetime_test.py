"""Extract Endfield's destruction callbacks into a pending-GPU C++ fixture.

This is a CPU lifetime regression test, not evidence of an in-game crash fix.
Usage: python vfx_readback_lifetime_test.py addon.cpp generated_test.cpp
Compile and run generated_test.cpp with an x64 C++20 compiler.
"""
import pathlib
import sys

source = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8-sig")
output = pathlib.Path(sys.argv[2])

def function(name):
    start = source.index("void " + name + "(")
    brace = source.index("{", start)
    depth = 1
    end = brace + 1
    while depth:
        depth += (source[end] == "{") - (source[end] == "}")
        end += 1
    return source[start:end]

state = source[source.index("std::shared_mutex vfx_texture_mutex;"):
               source.index("void SetVfxBoostTrackingEnabled(")]
wait = function("WaitForPendingVfxReadback") if "void WaitForPendingVfxReadback(" in source else ""
prefix = r'''
#include <algorithm>
#include <array>
#include <atomic>
#include <cstdint>
#include <deque>
#include <iostream>
#include <mutex>
#include <shared_mutex>
#include <unordered_map>
#include <unordered_set>
#include <vector>
namespace reshade::api {
enum class device_api { vulkan, d3d11, d3d12 };
struct resource { uint64_t handle = 0; };
struct resource_view { uint64_t handle = 0; };
struct fence { uint64_t handle = 0; };
struct resource_desc {};
struct device {
  device_api api = device_api::vulkan;
  uint64_t completed = 0;
  uint64_t pending = 7;
  int waits = 0;
  int destroys = 0;
  bool unsafe_destroy = false;
  bool wait_success = true;
  device_api get_api() { return api; }
  uint64_t get_completed_fence_value(fence) { return completed; }
  bool wait(fence, uint64_t value) {
    ++waits;
    if (wait_success) completed = value;
    return wait_success;
  }
  void destroy_resource(resource) { ++destroys; unsafe_destroy |= completed < pending; }
  void destroy_fence(fence) { ++destroys; unsafe_destroy |= completed < pending; }
};
}
namespace reshade::log {
enum class level { error };
void message(level, const char*) {}
}
namespace endfield::renderer {
bool IsSupported(reshade::api::device* device) {
  return device->get_api() != reshade::api::device_api::d3d12;
}
}
std::array<int, 4> vfx_boost_matches;
std::atomic_bool vfx_discovery_cache_active = false;
std::atomic_bool vfx_readback_work_pending = false;
std::atomic_bool vfx_boost_tracking_enabled = true;
std::mutex vulkan_descriptor_mutex;
std::unordered_map<uint64_t, int> vulkan_descriptor_images;
std::unordered_map<uint64_t, int> vulkan_graphics_descriptor_set_1;
std::unordered_map<uint64_t, int> vulkan_graphics_push_images_set_1;
'''
cleanup = r'''
void RemoveCachedVfxTextureViewLocked(uint64_t view) {
  vfx_texture_crcs.erase(view);
  vfx_view_resources.erase(view);
}
'''
tests = r'''
int failures = 0;
void Check(bool condition, const char* name) {
  std::cout << (condition ? "PASS " : "FAIL ") << name << '\n';
  failures += !condition;
}
void Reset(reshade::api::device* device) {
  *device = {};
  vfx_readback_state = {};
  vfx_readback_state.device = device;
  vfx_readback_state.intermediate = {300};
  vfx_readback_state.fence = {400};
  vfx_readback_state.fence_value = 7;
  vfx_readback_state.image_view = 100;
  vfx_readback_state.resource = {200};
  vfx_readback_work_pending = true;
  vfx_boost_tracking_enabled = true;
  vfx_discovery_cache_active = false;
  vfx_pending_readbacks.clear();
  vfx_readback_seen.clear();
  vfx_texture_crcs.clear();
  vfx_resource_crcs.clear();
  vfx_view_resources.clear();
}
int main() {
  reshade::api::device device;
  reshade::api::device auxiliary;
  auxiliary.api = reshade::api::device_api::d3d11;
  Reset(&device);
  OnDestroyVfxResource(&device, {200});
  Check(device.completed == 7 && device.waits == 1, "image destruction waits for its submitted GPU copy");
  Check(vfx_readback_state.canceled, "destroyed image is not CRC-cached");
  Reset(&device);
  OnDestroyVfxResourceView(&device, {100});
  Check(device.waits == 0 && vfx_readback_state.canceled, "view destruction cancels without an unnecessary image wait");
  OnDestroyVfxResource(&device, {200});
  Check(device.completed == 7, "cancellation does not remove the source lifetime obligation");
  Reset(&device);
  SetVfxBoostTrackingEnabled(false);
  Check(vfx_readback_work_pending && vfx_readback_state.resource.handle == 200,
        "disabling the feature retains its submitted copy until completion");
  OnDestroyVfxResource(&device, {200});
  Check(device.completed == 7, "disabled readbacks still protect source destruction");
  Reset(&device);
  device.completed = 7;
  OnDestroyVfxResource(&device, {200});
  Check(device.waits == 0, "completed readbacks do not block destruction");
  Reset(&device);
  OnDestroyVfxResource(&device, {999});
  Check(device.waits == 0 && !vfx_readback_state.canceled, "unrelated images do not wait");
  OnDestroyVfxResource(&auxiliary, {200});
  Check(auxiliary.waits == 0 && !vfx_readback_state.canceled, "foreign devices cannot cancel an owned readback");
  Reset(&device);
  OnDestroyVfxDevice(&auxiliary);
  Check(vfx_readback_work_pending && vfx_readback_state.device == &device,
        "auxiliary DX11 teardown retains Vulkan readback tracking");
  OnDestroyVfxResource(&device, {200});
  Check(device.completed == 7, "source destruction is still protected after auxiliary teardown");
  Reset(&device);
  OnDestroyVfxDevice(&device);
  Check(!device.unsafe_destroy && device.destroys == 2, "device cleanup waits before freeing readback buffer and fence");
  Reset(&device);
  device.wait_success = false;
  OnDestroyVfxResource(&device, {200});
  Check(vfx_readback_state.failed && vfx_readback_state.canceled, "failed waits stop further readback submissions");
'''
if "struct VfxPendingReadback" in state:
    enqueue = "vfx_pending_readbacks.push_back({.view = {100}, .resource = {200}});"
else:
    enqueue = "vfx_pending_readbacks.push_back(100);"
tests += r'''
  Reset(&device);
  vfx_readback_state.image_view = 0;
  vfx_readback_state.resource = {};
''' + enqueue + r'''
  vfx_readback_seen.insert(100);
  OnDestroyVfxResource(&device, {200});
  Check(vfx_pending_readbacks.empty() && vfx_readback_seen.empty(),
        "destroying an image removes queued reads even if its view survives");
  Check(!vfx_readback_work_pending, "empty readback queues stop polling");
  return failures != 0;
}
'''
output.write_text(prefix + state + cleanup + wait + "\n" +
                  function("SetVfxBoostTrackingEnabled") + "\n" +
                  function("OnDestroyVfxResourceView") + "\n" +
                  function("OnDestroyVfxResource") + "\n" +
                  function("OnDestroyVfxDevice") + tests, encoding="utf-8")
