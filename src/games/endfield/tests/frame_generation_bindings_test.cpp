#include <cassert>
#include <iostream>

#include "../frame_generation_bindings.hpp"

namespace {
std::vector<endfield::frame_generation::GraphicsBindings::Batch> replayed;

void VKAPI_CALL Bind(VkCommandBuffer, VkPipelineBindPoint point, VkPipelineLayout,
                    uint32_t first, uint32_t count, const VkDescriptorSet* sets,
                    uint32_t offset_count, const uint32_t* offsets) {
  assert(point == VK_PIPELINE_BIND_POINT_GRAPHICS);
  auto& batch = replayed.emplace_back();
  batch.first = first;
  batch.sets.assign(sets, sets + count);
  if (offset_count != 0u) {
    batch.offsets.assign(offsets, offsets + offset_count);
  }
}
}  // namespace

int main() {
  using endfield::frame_generation::GraphicsBindings;
  GraphicsBindings bindings;
  const auto layout = reinterpret_cast<VkPipelineLayout>(0x100u);
  const VkDescriptorSet sets[] = {
      reinterpret_cast<VkDescriptorSet>(0x10u),
      reinterpret_cast<VkDescriptorSet>(0x20u)};
  const VkDescriptorSet replacement = reinterpret_cast<VkDescriptorSet>(0x30u);
  const uint32_t offsets[] = {256u, 512u, 768u};
  const uint32_t replacement_offset = 1024u;

  // A partial overwrite must retain the original batch's dynamic offsets and
  // replay the newer bind afterward. Splitting offsets by set is not required.
  bindings.Record(layout, 0u, 2u, sets, 3u, offsets);
  bindings.Record(layout, 1u, 1u, &replacement, 1u, &replacement_offset);
  const uint64_t expected[] = {0x10u, 0x30u};
  assert(bindings.Matches(0x100u, expected));
  bindings.Restore(VK_NULL_HANDLE, Bind);
  assert(replayed.size() == 2u);
  assert(replayed[0].first == 0u);
  assert(replayed[0].sets == std::vector<VkDescriptorSet>(std::begin(sets), std::end(sets)));
  assert(replayed[0].offsets == std::vector<uint32_t>(std::begin(offsets), std::end(offsets)));
  assert(replayed[1].first == 1u);
  assert(replayed[1].sets == std::vector<VkDescriptorSet>{replacement});
  assert(replayed[1].offsets == std::vector<uint32_t>{replacement_offset});

  // A full replacement must discard stale offsets and obsolete history.
  bindings.Record(layout, 0u, 2u, sets, 0u, nullptr);
  replayed.clear();
  bindings.Restore(VK_NULL_HANDLE, Bind);
  assert(replayed.size() == 1u && replayed[0].offsets.empty());
  assert(!bindings.Matches(0x100u, expected));
  assert(!bindings.Matches(0x200u, expected));

  // Invalid input fails closed; a new layout starts a new binding contract.
  bindings.Record(layout, 0u, 1u, sets, 1u, nullptr);
  const uint64_t original[] = {0x10u, 0x20u};
  assert(!bindings.Matches(0x100u, original));
  bindings.Record(reinterpret_cast<VkPipelineLayout>(0x200u), 0u, 2u, sets, 3u, offsets);
  assert(bindings.Matches(0x200u, original));
  bindings = {};
  assert(bindings.Matches(0u, {}));
  assert(!bindings.Matches(0x200u, original));

  // Repeated binds and command-list/layout resets retain storage, but never
  // replay inactive batches or offsets from a preceding recording.
  bindings.Record(layout, 0u, 2u, sets, 3u, offsets);
  const auto* set_storage = bindings.batches[0].sets.data();
  const auto* offset_storage = bindings.batches[0].offsets.data();
  for (unsigned i = 0u; i < 10000u; ++i) {
    bindings.Record(layout, 0u, 2u, sets, 3u, offsets);
    assert(bindings.batches[0].sets.data() == set_storage);
    assert(bindings.batches[0].offsets.data() == offset_storage);
  }
  bindings.Reset();
  assert(bindings.Matches(0u, {}));
  replayed.clear();
  bindings.Restore(VK_NULL_HANDLE, Bind);
  assert(replayed.empty());
  bindings.Record(layout, 0u, 2u, sets, 0u, nullptr);
  assert(bindings.batches[0].sets.data() == set_storage);
  assert(bindings.batches[0].offsets.empty());
  bindings.Record(reinterpret_cast<VkPipelineLayout>(0x200u), 0u, 2u, sets, 3u, offsets);
  assert(bindings.batches[0].sets.data() == set_storage);
  assert(bindings.batches[0].offsets.data() == offset_storage);

  std::cout << "Graphics descriptor restoration tests passed.\n";
}
