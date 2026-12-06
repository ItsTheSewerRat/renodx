#pragma once

#include <array>
#include <cstdint>
#include <d3d11.h>

#include "../../../utils/state.hpp"

namespace endfield::hud {

struct RasterState {
  uint32_t viewport_count = 0u;
  reshade::api::viewport viewport = {};
  uint32_t scissor_count = 0u;
  reshade::api::rect scissor = {};
};

// Read only the raster values used by HUD guards. GetCurrentState materializes
// pipelines, descriptors and buffers too, including native DX11 queries.
static RasterState GetRasterState(reshade::api::command_list* cmd_list, bool include_scissor = false) {
  RasterState result;
  const auto* state = renodx::utils::state::internal::GetTrackedSnapshotData(cmd_list);
  if (state == nullptr) return result;
  if (cmd_list->get_device()->get_api() == reshade::api::device_api::d3d11) {
    std::array<D3D11_VIEWPORT, D3D11_VIEWPORT_AND_SCISSORRECT_OBJECT_COUNT_PER_PIPELINE> viewports;
    UINT count = static_cast<UINT>(viewports.size());
    reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native())->RSGetViewports(&count, viewports.data());
    result.viewport_count = count;
    if (count != 0u) {
      result.viewport = {viewports[0].TopLeftX, viewports[0].TopLeftY,
                         viewports[0].Width, viewports[0].Height,
                         viewports[0].MinDepth, viewports[0].MaxDepth};
    }
    if (include_scissor) {
      for (const auto& rect : state->fixed_scissor_rects.values()) {
        if (result.scissor_count++ == 0u) {
          result.scissor = rect;
        }
      }
    }
  } else if (cmd_list->get_device()->get_api() == reshade::api::device_api::vulkan) {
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
