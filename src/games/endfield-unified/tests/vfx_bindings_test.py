"""Extract actual VFX callbacks into a CPU descriptor/lifecycle regression test.

Usage: python vfx_bindings_test.py addon.cpp generated_test.cpp
Compile generated_test.cpp with an x64 C++20 compiler and run it.
"""
import pathlib
import re
import sys

source = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8-sig")


def function(name):
    match = re.search(r"^\S[^\n]*\b" + name + r"\(", source, re.MULTILINE)
    start = match.start()
    brace = source.index("{", start)
    depth = 1
    end = brace + 1
    while depth:
        depth += (source[end] == "{") - (source[end] == "}")
        end += 1
    return source[start:end]


prefix = r'''
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <mutex>
#include <shared_mutex>
#include <unordered_map>
namespace reshade::api {
enum class device_api { vulkan, d3d11, d3d12 };
enum class shader_stage { pixel, all_graphics, all_compute };
enum class descriptor_type { texture_shader_resource_view, sampler_with_resource_view, constant_buffer };
struct resource_view { uint64_t handle = 0; };
struct sampler_with_resource_view { uint64_t sampler = 0; resource_view view; };
struct pipeline_layout { uint64_t handle = 0; };
struct descriptor_table { uint64_t handle = 0; };
struct descriptor_table_update {
  descriptor_table table;
  uint32_t binding = 0, array_offset = 0, count = 0;
  descriptor_type type = descriptor_type::texture_shader_resource_view;
  const void* descriptors = nullptr;
};
struct descriptor_table_copy {
  descriptor_table source_table;
  uint32_t source_binding = 0, source_array_offset = 0;
  descriptor_table dest_table;
  uint32_t dest_binding = 0, dest_array_offset = 0, count = 0;
};
struct device {
  device_api api = device_api::vulkan;
  device_api get_api() const { return api; }
};
struct command_list {
  device* owner;
  void* data = nullptr;
  device* get_device() const { return owner; }
  template<class T> T* get_private_data() const { return static_cast<T*>(data); }
  template<class T> void create_private_data() { assert(data == nullptr); data = new T; }
  template<class T> void destroy_private_data() { delete static_cast<T*>(data); data = nullptr; }
};
}
namespace endfield::performance {
enum class Metric { VFX_DESCRIPTORS };
struct Scope { explicit Scope(Metric) {} };
}
namespace endfield::renderer {
bool IsSupported(reshade::api::device* device) { return device->get_api() != reshade::api::device_api::d3d12; }
}
namespace renodx::utils::state {
reshade::api::resource_view GetBoundResourceView(reshade::api::command_list*, reshade::api::shader_stage,
                                               reshade::api::descriptor_type, uint32_t, uint32_t) { return {777}; }
}
'''
state = source[source.index("constexpr size_t kVfxTextureBindingCount"):
               source.index("size_t GetTrackedVfxTextureBindingIndex(")]
callbacks = "\n".join(function(name) for name in (
    "GetTrackedVfxTextureBindingIndex", "IsTrackedVfxTextureBinding",
    "UpdateTrackedVfxTextureView", "GetCommandListKey", "OnBindVfxDescriptorTables",
    "OnPushVfxDescriptors", "OnUpdateVfxDescriptorTables", "OnCopyVfxDescriptorTables",
    "ClearVfxCommandListDescriptors", "GetBoundVfxTextureView"))
tests = r'''
int main() {
  using namespace reshade::api;
  device gpu;
  command_list a{&gpu}, b{&gpu};
  INIT
  resource_view first{100}, second{200}, pushed{300};
  descriptor_table_update update{.table = {10}, .binding = 2, .count = 1, .descriptors = &first};
  OnUpdateVfxDescriptorTables(&gpu, 1, &update);
  update.binding = 4;
  update.descriptors = &second;
  OnUpdateVfxDescriptorTables(&gpu, 1, &update);
  const descriptor_table tables[] = {{0}, {10}};
  OnBindVfxDescriptorTables(&a, shader_stage::all_graphics, {}, 0, 2, tables);
  assert(GetBoundVfxTextureView(&a, 2).handle == 100);
  assert(GetBoundVfxTextureView(&a, 4).handle == 200);
  assert(GetBoundVfxTextureView(&b, 2).handle == 0);
  update.binding = 8;
  update.descriptors = &pushed;
  OnPushVfxDescriptors(&a, shader_stage::all_graphics, {}, 1, update);
  assert(GetBoundVfxTextureView(&a, 8).handle == 300);
  assert(GetBoundVfxTextureView(&a, 2).handle == 0);
  pushed.handle = 0;
  OnPushVfxDescriptors(&a, shader_stage::all_graphics, {}, 1, update);
  assert(GetBoundVfxTextureView(&a, 8).handle == 0);
  OnBindVfxDescriptorTables(&a, shader_stage::all_graphics, {}, 1, 1, tables + 1);
  assert(GetBoundVfxTextureView(&a, 2).handle == 100);
  assert(GetBoundVfxTextureView(&a, 8).handle == 0);
  descriptor_table_copy copy{.source_table = {10}, .source_binding = 4,
                             .dest_table = {20}, .dest_binding = 2, .count = 1};
  OnCopyVfxDescriptorTables(&gpu, 1, &copy);
  const descriptor_table copied{20};
  OnBindVfxDescriptorTables(&b, shader_stage::all_graphics, {}, 1, 1, &copied);
  assert(GetBoundVfxTextureView(&b, 2).handle == 200);
  ClearVfxCommandListDescriptors(&a);
  assert(GetBoundVfxTextureView(&a, 2).handle == 0);
  assert(GetBoundVfxTextureView(&b, 2).handle == 200);
  const sampler_with_resource_view combined{.view = {500}};
  update = {.table = {20}, .binding = 2, .count = 1,
            .type = descriptor_type::sampler_with_resource_view, .descriptors = &combined};
  OnUpdateVfxDescriptorTables(&gpu, 1, &update);
  assert(GetBoundVfxTextureView(&b, 2).handle == 500);
  OnBindVfxDescriptorTables(&b, shader_stage::all_compute, {}, 1, 1, tables + 1);
  assert(GetBoundVfxTextureView(&b, 2).handle == 500);
  assert(GetBoundVfxTextureView(&b, 99).handle == 0);
  device dx{device_api::d3d11};
  command_list dx_command{&dx};
  assert(GetBoundVfxTextureView(&dx_command, 2).handle == 777);
  DESTROY
  std::cout << "VFX table/push/copy/reset/isolation/lifecycle checks passed.\n";
}
'''
if "struct __declspec(uuid" in state:
    tests = tests.replace("INIT", "OnInitVfxCommandList(&a); OnInitVfxCommandList(&b);")
    tests = tests.replace("DESTROY", "OnDestroyVfxCommandList(&a); OnDestroyVfxCommandList(&b); assert(a.data == nullptr && b.data == nullptr);")
else:
    tests = tests.replace("INIT", "").replace("DESTROY", "")
pathlib.Path(sys.argv[2]).write_text(prefix + state + callbacks + tests, encoding="utf-8")
