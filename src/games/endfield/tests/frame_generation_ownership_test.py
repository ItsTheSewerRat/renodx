"""Exercise the actual FG destruction callbacks with colliding device handles."""
import pathlib
import sys

source = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8-sig")
fixture = r'''
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <vector>
namespace reshade::api {
struct device {};
struct resource { uint64_t handle; };
struct pipeline { uint64_t handle; };
}
namespace endfield::performance {
enum class Metric { FG_LIFECYCLE };
struct Scope { explicit Scope(Metric) {} };
}
struct Pass {
 static inline int destroyed = 0;
 void DestroyAll(reshade::api::device*) { ++destroyed; }
};
struct Image { reshade::api::device* device; uint64_t swapchain; Pass pass; };
struct Pipeline { reshade::api::device* device; reshade::api::pipeline fp16; };
struct Presentation { void ForgetResource(uint64_t) {} };
struct Output { Presentation presentation; std::vector<reshade::api::pipeline> retired_pipelines; };
std::recursive_mutex mutex;
std::map<uint64_t, std::unique_ptr<Image>> images;
std::map<uint64_t, int> swapchains;
std::map<uint64_t, Pipeline> graphics;
std::map<reshade::api::device*, Output> outputs;
'''
for start, end in (
    ("inline void OnDestroyPipeline(", "inline void SetCloneActive("),
    ("inline void OnDestroyResource(", "inline void OnDestroyDevice("),
):
    fixture += source[source.index(start):source.index(end, source.index(start))]
fixture += r'''
int main() {
 reshade::api::device game, other;
 images[100] = std::make_unique<Image>(Image{&game, 200, {}});
 swapchains[200] = 1;
 graphics[300] = {&game, {400}};
 OnDestroyResource(&other, {100});
 OnDestroyPipeline(&other, {300});
 if (!images.contains(100) || Pass::destroyed != 0 || !swapchains.contains(200)
     || !graphics.contains(300) || outputs.contains(&other)) {
   std::cerr << "FAIL: another device destroyed/retired the game's objects\n";
   return 1;
 }
 OnDestroyResource(&game, {100});
 OnDestroyPipeline(&game, {300});
 if (images.contains(100) || Pass::destroyed != 1 || swapchains.contains(200)
     || graphics.contains(300) || outputs[&game].retired_pipelines.size() != 1
     || outputs[&game].retired_pipelines[0].handle != 400) return 2;
 // Repeated and unrelated destruction must remain harmless.
 OnDestroyResource(&game, {100});
 OnDestroyPipeline(&game, {300});
 if (Pass::destroyed != 1 || outputs[&game].retired_pipelines.size() != 1) return 3;
 std::cout << "PASS: foreign-device, owner-device and repeated destruction\n";
}
'''
pathlib.Path(sys.argv[2]).write_text(fixture, encoding="utf-8")
