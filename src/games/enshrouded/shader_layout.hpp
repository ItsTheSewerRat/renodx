#pragma once

#include <array>
#include <span>

#include <include/reshade.hpp>

namespace enshrouded {

// Restrict injection to known layouts to preserve native Vulkan binding flags.
inline bool IsShaderInjectionLayout(std::span<const reshade::api::pipeline_layout_param> params) {
  using enum reshade::api::descriptor_type;
  constexpr auto unused = static_cast<reshade::api::descriptor_type>(~0u);
  std::array<std::array<reshade::api::descriptor_type, 9>, 3> sets;
  for (auto& set : sets) set.fill(unused);
  if (params.empty() || params.size() > sets.size()) return false;

  for (size_t i = 0; i < params.size(); ++i) {
    // None of the six replacement shaders has a native push-constant prefix.
    // ReShade 6.8 reports the native sets through the static-sampler form.
    // Inspect its base ranges without discarding or rewriting sampler metadata.
    std::array<reshade::api::descriptor_range, 9> static_ranges;
    std::span<const reshade::api::descriptor_range> ranges;
    switch (params[i].type) {
      case reshade::api::pipeline_layout_param_type::descriptor_table:
      case reshade::api::pipeline_layout_param_type::push_descriptors_with_ranges:
        if (params[i].descriptor_table.ranges == nullptr) return false;
        ranges = {params[i].descriptor_table.ranges, params[i].descriptor_table.count};
        break;
      case reshade::api::pipeline_layout_param_type::push_descriptors:
        ranges = {&params[i].push_descriptors, 1u};
        break;
      case reshade::api::pipeline_layout_param_type::descriptor_table_with_static_samplers:
      case reshade::api::pipeline_layout_param_type::push_descriptors_with_static_samplers:
        if (params[i].descriptor_table_with_static_samplers.ranges == nullptr
            || params[i].descriptor_table_with_static_samplers.count > static_ranges.size()) return false;
        for (uint32_t j = 0; j < params[i].descriptor_table_with_static_samplers.count; ++j) {
          static_ranges[j] = params[i].descriptor_table_with_static_samplers.ranges[j];
        }
        ranges = {static_ranges.data(), params[i].descriptor_table_with_static_samplers.count};
        break;
      default:
        return false;
    }
    if (ranges.empty() || ranges.size() > sets[i].size()) return false;
    for (const auto& range : ranges) {
      if (range.binding >= sets[i].size() || range.count != 1u || range.array_size != 1u) return false;
      if (sets[i][range.binding] != unused) return false;
      sets[i][range.binding] = range.type;
    }
  }

  if (params.size() == 3u) {
    // 0xC979715F: scene storage, local exposure, and temporal bloom history.
    return sets[0] == std::array{constant_buffer, texture_unordered_access_view, sampler, unused, unused, unused, unused, unused, unused}
           && sets[1] == std::array{constant_buffer, texture_shader_resource_view, unused, unused, unused, unused, unused, unused, unused}
           && sets[2] == std::array{texture_shader_resource_view, texture_unordered_access_view, texture_unordered_access_view, unused, unused, unused, unused, unused, unused};
  }
  if (params.size() != 1u) return false;

  // 0xFF161498 / 0xAE029AD6: bloom filters.
  if (sets[0] == std::array{texture_shader_resource_view, sampler, unused, unused, unused, unused, unused, unused, unused}) return true;
  // 0x73D56D6F / 0xAF3083DD: vertex parameters, pixel parameters, UI texture.
  if (sets[0] == std::array{constant_buffer, constant_buffer, texture_shader_resource_view, sampler, unused, unused, unused, unused, unused}) return true;
  // 0xCC58F899: post-upscale scene composite. The captured native layout also
  // has a storage buffer at binding 6, although the replacement does not use it.
  return sets[0] == std::array{constant_buffer, texture_shader_resource_view, texture_shader_resource_view, texture_shader_resource_view, texture_shader_resource_view, texture_shader_resource_view, shader_storage_buffer, texture_unordered_access_view, sampler};
}

}  // namespace enshrouded
