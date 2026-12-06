"""Extract the actual render-pass callback and exercise presentation ordering."""
import pathlib
import sys

source = pathlib.Path(sys.argv[1])
text = source.read_text(encoding="utf-8-sig")
start = text.index("inline void OnBeginRenderPass(")
end = text.index("inline void OnEndRenderPass(", start)
header = source.with_name("frame_generation_state.hpp").resolve().as_posix()
fixture = r'''
#include <cassert>
#include <mutex>
#include <map>
#include <atomic>
#include <iostream>
namespace reshade::api {
struct resource { uint64_t handle; };
struct resource_view { uint64_t handle; };
enum class render_pass_load_op { load, clear, discard };
enum class render_pass_store_op { store, discard };
struct render_pass_render_target_desc {
 resource_view view;
 render_pass_load_op load_op;
 render_pass_store_op store_op;
};
struct render_pass_depth_stencil_desc {};
struct device { resource get_resource_from_view(resource_view v) { return {v.handle}; } };
struct command_list {
 device* gpu;
 uint64_t handle;
 device* get_device() { return gpu; }
 uint64_t get_native() { return handle; }
};
}
namespace endfield::performance {
enum class Metric { FG_RENDER_PASS };
struct Scope { explicit Scope(Metric) {} };
}
namespace renodx::utils::resource {
struct Info { bool is_clone = false; reshade::api::resource fallback{};
 bool destroyed = false; bool is_swap_chain = true; };
template<class F> void GetResourceInfo(reshade::api::resource, F callback) { callback(Info{}); }
}
'''
fixture += '\n#include "' + header + '"\n'
fixture += r'''
using namespace endfield::frame_generation;
namespace frame_rate { std::atomic_uint64_t fg_generation = 1; }
std::recursive_mutex mutex;
bool forwarding = false;
struct Command { bool in_render_pass = false; uint64_t output_image = 0; };
struct Output { PresentationState presentation; };
std::map<uint64_t, Command> commands;
std::map<uint64_t, bool> images;
std::map<reshade::api::device*, Output> outputs;
'''
fixture += text[start:end]
fixture += r'''
int main() {
 using namespace reshade::api;
 device gpu;
 command_list overlay{&gpu, 2};
 commands[2] = {};
 auto& state = outputs[&gpu].presentation;
 render_pass_render_target_desc target{{100}, render_pass_load_op::load, render_pass_store_op::store};
 for (auto content : {OutputContent::PQ, OutputContent::WORKING_COLOR, OutputContent::UNKNOWN}) {
  state = {}; state.SetGeneration(1);
  state.Record(1, {10, 100, content});
  // The overlay can be recorded before the scene's copy is submitted.
  OnBeginRenderPass(&overlay, 1, &target, nullptr);
  state.Submit(1); state.Submit(2);
  assert(state.Consume(100) == content);
 }
 state = {}; state.SetGeneration(1);
 OnBeginRenderPass(&overlay, 1, &target, nullptr);
 state.Submit(2);
 assert(!state.Consume(100).has_value()); // Overlay alone cannot prove PQ.
 for (auto load : {render_pass_load_op::clear, render_pass_load_op::discard}) {
  state = {}; state.SetGeneration(1);
  state.Record(1, {10, 100, OutputContent::PQ}); state.Submit(1);
  target.load_op = load;
  OnBeginRenderPass(&overlay, 1, &target, nullptr); state.Submit(2);
  assert(state.Consume(100) == OutputContent::UNKNOWN);
 }
 state = {}; state.SetGeneration(1);
 state.Record(1, {10, 100, OutputContent::PQ}); state.Submit(1);
 target.load_op = render_pass_load_op::load;
 target.store_op = render_pass_store_op::discard;
 OnBeginRenderPass(&overlay, 1, &target, nullptr); state.Submit(2);
 assert(state.Consume(100) == OutputContent::UNKNOWN);
 state.SetGeneration(2);
 state.Submit(1); state.Submit(2);
 assert(!state.Consume(100).has_value());
 std::cout << "Overlay composition preserves encoding; replacement and reset guards pass\n";
}
'''
pathlib.Path(sys.argv[2]).write_text(fixture, encoding="utf-8")
