#pragma once

#include <algorithm>
#include <cstdint>
#include <map>
#include <optional>
#include <vector>

namespace endfield::frame_generation {

struct ImageFrameState {
  bool encoded = false;
  bool failed = false;
  bool drawn = false;

  void BeginFrame() {
    encoded = false;
    failed = false;
    drawn = false;
  }
};

enum class OutputContent { UNKNOWN, WORKING_COLOR, PQ };

// Owned by one device and protected by the bridge mutex. Recording a copy is
// not evidence that it executed: only submission updates the presented content.
struct PresentationState {
  struct Write {
    uint64_t source = 0u;
    uint64_t destination = 0u;
    OutputContent content = OutputContent::UNKNOWN;
  };
  uint64_t generation = 0u;
  std::map<uint64_t, std::vector<Write>> recordings;
  std::map<uint64_t, Write> submitted;

  void SetGeneration(uint64_t current) {
    if (generation == current) return;
    generation = current;
    recordings.clear();
    submitted.clear();
  }

  void Record(uint64_t command, const Write& write) {
    recordings[command].push_back(write);
  }

  void ExecuteSecondary(uint64_t primary, uint64_t secondary) {
    if (primary == secondary) return;
    const auto found = recordings.find(secondary);
    if (found == recordings.end()) return;
    auto& writes = recordings[primary];
    writes.insert(writes.end(), found->second.begin(), found->second.end());
  }

  void Submit(uint64_t command) {
    const auto found = recordings.find(command);
    if (found == recordings.end()) return;
    for (const auto& write : found->second) {
      submitted[write.destination] = write;
    }
  }

  std::optional<OutputContent> Consume(uint64_t destination) {
    const auto found = submitted.find(destination);
    if (found == submitted.end()) return std::nullopt;
    const auto content = found->second.content;
    submitted.erase(found);
    return content;
  }

  void ForgetResource(uint64_t resource) {
    // Keep an invalidating write in its original position. Erasing it could
    // expose an earlier PQ write and select the wrong transfer function.
    for (auto& [command, writes] : recordings) {
      for (auto& write : writes) {
        if (write.source == resource || write.destination == resource) {
          write.content = OutputContent::UNKNOWN;
        }
      }
    }
    std::erase_if(submitted, [resource](const auto& entry) {
      return entry.second.source == resource || entry.second.destination == resource;
    });
  }
};

}  // namespace endfield::frame_generation
