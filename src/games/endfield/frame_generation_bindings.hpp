#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#pragma include_alias("vk_platform.h", "deps/glad/target/include/vk_platform.h")
#include <deps/glad/target/include/glad/vulkan.h>
#pragma include_alias("vk_platform.h", "vk_platform.h")

namespace endfield::frame_generation {

// Preserve native bind batches: API 18 does not expose Vulkan dynamic offsets.
struct GraphicsBindings {
  struct Batch {
    uint32_t first = 0;
    std::vector<VkDescriptorSet> sets;
    std::vector<uint32_t> offsets;
  };
  VkPipelineLayout layout = VK_NULL_HANDLE;
  std::vector<Batch> batches;
  size_t batch_count = 0u;
  bool valid = true;

  void Reset(VkPipelineLayout next_layout = VK_NULL_HANDLE) {
    layout = next_layout;
    batch_count = 0u;
    valid = true;
  }

  void Record(VkPipelineLayout next_layout, uint32_t first, uint32_t count,
              const VkDescriptorSet* sets, uint32_t offset_count, const uint32_t* offsets) {
    if (layout != next_layout) {
      Reset(next_layout);
    }
    if (!valid || count == 0) return;
    if (layout == VK_NULL_HANDLE || sets == nullptr || first >= 64 || count > 64 - first
        || offset_count > 256 || (offset_count != 0 && offsets == nullptr)) {
      valid = false;
      return;
    }
    for (uint32_t i = 0; i < count; ++i) {
      if (sets[i] == VK_NULL_HANDLE) {
        valid = false;
        return;
      }
    }
    // Keep replay order and recycle superseded batches' allocations. Erasing
    // them used to free descriptor/offset vectors on every repeated bind.
    size_t retained = 0u;
    for (size_t index = 0u; index < batch_count; ++index) {
      if (first <= batches[index].first
          && first + count >= batches[index].first + batches[index].sets.size()) continue;
      if (retained != index) {
        std::swap(batches[retained], batches[index]);
      }
      ++retained;
    }
    batch_count = retained;
    if (batch_count >= 32u) {
      valid = false;
      return;
    }
    if (batch_count == batches.size()) {
      batches.emplace_back();
    }
    auto& batch = batches[batch_count++];
    batch.first = first;
    batch.sets.assign(sets, sets + count);
    if (offset_count != 0) {
      batch.offsets.assign(offsets, offsets + offset_count);
    } else {
      batch.offsets.clear();
    }
  }

  bool Matches(uint64_t expected_layout, std::span<const uint64_t> expected_sets) const {
    if (!valid || expected_sets.size() > 64) return false;
    if (expected_layout == 0) return layout == VK_NULL_HANDLE && batch_count == 0u && expected_sets.empty();
    if (reinterpret_cast<uint64_t>(layout) != expected_layout || batch_count == 0u) return false;
    uint64_t sets[64] = {};
    for (size_t index = 0u; index < batch_count; ++index) {
      const auto& batch = batches[index];
      if (batch.first + batch.sets.size() > expected_sets.size()) return false;
      for (size_t i = 0; i < batch.sets.size(); ++i) {
        sets[batch.first + i] = reinterpret_cast<uint64_t>(batch.sets[i]);
      }
    }
    return std::equal(expected_sets.begin(), expected_sets.end(), sets);
  }

  void Restore(VkCommandBuffer command, PFN_vkCmdBindDescriptorSets bind,
               VkPipelineBindPoint point = VK_PIPELINE_BIND_POINT_GRAPHICS) const {
    for (size_t index = 0u; index < batch_count; ++index) {
      const auto& batch = batches[index];
      bind(command, point, layout, batch.first,
           static_cast<uint32_t>(batch.sets.size()), batch.sets.data(),
           static_cast<uint32_t>(batch.offsets.size()), (batch.offsets.empty() ? nullptr : batch.offsets.data()));
    }
  }
};

}  // namespace endfield::frame_generation
