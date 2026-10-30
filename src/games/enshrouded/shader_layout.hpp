#pragma once

#include <array>
#include <span>

#include <include/reshade.hpp>

namespace enshrouded {

// Match only replacement shaders; rebuilding other layouts can lose Vulkan flags.
inline bool IsShaderInjectionLayout(std::span<const reshade::api::pipeline_layout_param> params) {
  using enum reshade::api::descriptor_type;
  constexpr auto unused = static_cast<reshade::api::descriptor_type>(~0u);
  std::array<std::array<reshade::api::descriptor_type, 10>, 3> sets;
  for (auto& set : sets) set.fill(unused);
  if (params.empty() || params.size() > sets.size()) return false;

  for (size_t i = 0; i < params.size(); ++i) {
    // Read descriptor ranges while preserving ReShade's sampler metadata.
    std::array<reshade::api::descriptor_range, 10> static_ranges;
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
    // 0xD6FA14B2: float scene storage, local exposure, sampled float history.
    return sets[0] == std::array{constant_buffer, texture_unordered_access_view, sampler, unused, unused, unused, unused, unused, unused, unused}
           && sets[1] == std::array{constant_buffer, texture_shader_resource_view, unused, unused, unused, unused, unused, unused, unused, unused}
           && sets[2] == std::array{texture_shader_resource_view, texture_shader_resource_view, texture_unordered_access_view, sampler, unused, unused, unused, unused, unused, unused};
  }
  if (params.size() != 1u) return false;
  // 0x46D6F7FE: native compute bloom accumulation.
  if (sets[0] == std::array{constant_buffer, texture_shader_resource_view, texture_unordered_access_view, sampler, unused, unused, unused, unused, unused, unused}) return true;
  // 0x97B34393: native scene/UI composite and PQ output.
  if (sets[0] == std::array{constant_buffer, texture_shader_resource_view, texture_shader_resource_view, texture_unordered_access_view, sampler, unused, unused, unused, unused, unused}) return true;
  // 0x31AB7B38: binding 8 moved to storage output and binding 9 to sampler.
  sets[0][6] = unused;
  sets[0][7] = unused;
  return sets[0] == std::array{constant_buffer, texture_shader_resource_view, texture_shader_resource_view, texture_shader_resource_view, texture_shader_resource_view, texture_shader_resource_view, unused, unused, texture_unordered_access_view, sampler};
}

}  // namespace enshrouded
