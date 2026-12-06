"""Compare actual 1.6, pre-fix 1.7 and candidate presentation callbacks.

Usage: python frame_generation_presentation_test.py v16.hpp before.hpp after.hpp output.cpp
Uses CPU shims to test routing, not Vulkan execution or the affected user's frame.
"""
import pathlib
import sys


def extract(source):
    start = source.index("inline void OnPresent(")
    brace = source.index("{", start)
    end, depth = brace + 1, 1
    while depth:
        depth += (source[end] == "{") - (source[end] == "}")
        end += 1
    return source[start:end]


sources = [pathlib.Path(arg).read_text(encoding="utf-8-sig") for arg in sys.argv[1:4]]
header = pathlib.Path(sys.argv[3]).parent / "frame_generation_state.hpp"
body = r'''
#include <algorithm>
#include <atomic>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <shared_mutex>
#include <unordered_map>
namespace reshade::api {
enum class format { r10g10b10a2_unorm, r8g8b8a8_unorm, r16g16b16a16_float };
struct resource { uint64_t handle = 0; };
struct resource_desc { struct { api::format format; } texture; };
struct device {
  format output_format = format::r10g10b10a2_unorm;
  resource_desc get_resource_desc(resource) const { return {{output_format}}; }
};
struct swapchain {
  device* device_ptr;
  device* get_device() const { return device_ptr; }
  resource get_current_back_buffer() const { return {100u}; }
};
}
namespace renodx::mods::swapchain::v2 {
struct Proxy { bool use_compatibility_mode = false; };
struct DeviceData {
  std::shared_mutex mutex;
  std::map<uint64_t, Proxy*> swapchain_proxy_passes;
};
}
renodx::mods::swapchain::v2::DeviceData test_data;
namespace renodx::utils::data {
template <typename T> T* Get(reshade::api::device*) { return &test_data; }
}
namespace endfield::performance {
enum class Metric { FG_PRESENT };
struct Scope { explicit Scope(Metric) {} };
}
struct OutputParameters {
  float peak_white_nits = 1000, graphics_white_nits = 203;
  float swap_chain_decoding = 1, swap_chain_gamma_correction = 1;
  float swap_chain_custom_color_space = 0, swap_chain_clamp_color_space = 0;
  float swap_chain_encoding = 4, swap_chain_encoding_color_space = 1;
};
'''
body += '\n#include "' + header.resolve().as_posix() + '"\n'
state = r'''
using namespace endfield::frame_generation;
namespace performance = endfield::performance;
namespace frame_rate {
std::atomic_uint64_t fg_generation = 1;
std::atomic_bool fg_enabled = true;
}
std::recursive_mutex mutex;
std::atomic_bool installed = true;
struct OutputState {
  PresentationState presentation;
  bool want_copy_only = true;
  std::unordered_map<uint64_t, uint64_t> working_copies;
};
struct ImageState : ImageFrameState { reshade::api::device* device = nullptr; };
std::unordered_map<reshade::api::device*, OutputState> outputs;
std::unordered_map<uint64_t, std::unique_ptr<ImageState>> images;
'''
for namespace, source in zip(("v16", "before", "after"), sources):
    body += "\nnamespace " + namespace + " {\n" + state + extract(source) + "\n}\n"
body += r'''
int main() {
  using namespace endfield::frame_generation;
  reshade::api::device gpu, other_gpu;
  reshade::api::swapchain swapchain{&gpu};
  v16::outputs[&gpu] = {};
  before::outputs[&gpu] = {};
  after::outputs[&gpu] = {};
  auto& presentation = after::outputs[&gpu].presentation;
  presentation.SetGeneration(1u);
  auto& image = after::images[10u];
  image = std::make_unique<after::ImageState>();
  image->device = &gpu;
  image->encoded = true;
  presentation.Record(7u, {11u, 10u, OutputContent::PQ});
  presentation.Submit(7u);

  // No destination write was observed. Unlike 1.6, encoding another image
  // must not authorize pass-through for this backbuffer.
  OutputParameters old_output, prior_output, output;
  v16::OnPresent(&swapchain, &old_output);
  before::OnPresent(&swapchain, {100u}, &prior_output);
  after::OnPresent(&swapchain, {100u}, &output);
  assert(old_output.swap_chain_encoding == 0.f);
  assert(prior_output.swap_chain_encoding == 4.f);
  assert(output.swap_chain_encoding == 4.f);

  const auto present = [&] {
    OutputParameters parameters;
    after::OnPresent(&swapchain, {100u}, &parameters);
    return parameters.swap_chain_encoding;
  };
  // FG off, SDR/scRGB, another device, old generation, missing/failed/unencoded
  // input and image destruction cannot authorize unobserved pass-through.
  after::frame_rate::fg_enabled = false;
  assert(present() == 4.f);
  after::frame_rate::fg_enabled = true;
  for (float encoding : {1.f, 5.f}) {
    OutputParameters parameters;
    parameters.swap_chain_encoding = encoding;
    after::OnPresent(&swapchain, {100u}, &parameters);
    assert(parameters.swap_chain_encoding == encoding);
  }
  gpu.output_format = reshade::api::format::r8g8b8a8_unorm;
  assert(present() == 4.f);
  gpu.output_format = reshade::api::format::r10g10b10a2_unorm;
  image->device = &other_gpu;
  assert(present() == 4.f);
  image->device = &gpu;
  image->failed = true;
  assert(present() == 4.f);
  image->failed = false;
  image->encoded = false;
  assert(present() == 4.f);
  image->encoded = true;
  after::frame_rate::fg_generation = 2u;
  assert(present() == 4.f);
  presentation.Record(7u, {11u, 10u, OutputContent::PQ});
  assert(present() == 4.f);  // A recorded but unsubmitted encoding is insufficient.
  presentation.Submit(7u);
  assert(present() == 4.f);

  // Positive copy evidence and explicit invalidations take priority. A lack
  // of a callback must remain distinguishable from an observed unknown write.
  presentation.Record(1u, {10u, 100u, OutputContent::WORKING_COLOR});
  presentation.Submit(1u);
  assert(present() == 4.f);
  presentation.Record(2u, {10u, 100u, OutputContent::UNKNOWN});
  presentation.Submit(2u);
  assert(present() == 4.f);
  presentation.Record(3u, {10u, 100u, OutputContent::PQ});
  presentation.Submit(3u);
  assert(present() == 0.f);
  renodx::mods::swapchain::v2::Proxy proxy{true};
  test_data.swapchain_proxy_passes[100u] = &proxy;
  presentation.Submit(1u);
  assert(present() == 0.f);
  test_data.swapchain_proxy_passes.clear();
  presentation.submitted.erase(10u);  // Reacquisition retires the previous frame.
  assert(present() == 4.f);
  presentation.Submit(7u);
  assert(present() == 4.f);
  after::images.erase(10u);
  assert(present() == 4.f);
  std::cout << "Removed fallback stays disabled; known presentation routes and guards pass\n";
}
'''
pathlib.Path(sys.argv[4]).write_text(body, encoding="utf-8")
