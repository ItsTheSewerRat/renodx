#pragma once

#include <array>
#include <cstdint>


#include "../../../utils/state.hpp"

namespace endfield::hud {

struct RasterState {
  uint32_t viewport_count = 0u;
  reshade::api::viewport viewport = {};
  uint32_t scissor_count = 0u;
  reshade::api::rect scissor = {};
};

// Read only the raster values used by HUD guards. GetCurrentState materializes
// pipelines, descriptors and buffers too, which this helper does not use.
static RasterState GetRasterState(reshade::api::command_list* cmd_list, bool include_scissor = false) {
  RasterState result;
  const auto* state = renodx::utils::state::internal::GetTrackedSnapshotData(cmd_list);
  if (state == nullptr) return result;
  if (cmd_list->get_device()->get_api() == reshade::api::device_api::vulkan) {
    result.viewport_count = static_cast<uint32_t>(state->viewports.size());
    if (result.viewport_count != 0u) {
      result.viewport = state->viewports.front();
    }
    if (include_scissor) {
      result.scissor_count = static_cast<uint32_t>(state->scissor_rects.size());
      if (result.scissor_count != 0u) {
        result.scissor = state->scissor_rects.front();
      }
    }
  }
  return result;
}

}  // namespace endfield::hud
