/*
 * Copyright (C) 2026
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <vector>

#include <include/reshade.hpp>

namespace enshrouded {

// Cache backbuffers to avoid repeated image enumeration and Steam overlay allocations.
struct __declspec(uuid("e63db4ef-9bd3-49de-ad4f-f8873d3c086c")) CachedSwapchain final : reshade::api::swapchain {
  reshade::api::swapchain* original;
  std::vector<reshade::api::resource> back_buffers;

  explicit CachedSwapchain(reshade::api::swapchain* swapchain)
      : original(swapchain), back_buffers(swapchain->get_back_buffer_count()) {
    for (uint32_t index = 0; index < back_buffers.size(); ++index) {
      back_buffers[index] = swapchain->get_back_buffer(index);
    }
  }

  uint64_t get_native() const override { return original->get_native(); }
  void get_private_data(const uint8_t guid[16], uint64_t* data) const override {
    original->get_private_data(guid, data);
  }
  void set_private_data(const uint8_t guid[16], uint64_t data) override {
    original->set_private_data(guid, data);
  }
  reshade::api::device* get_device() override { return original->get_device(); }
  void* get_hwnd() const override { return original->get_hwnd(); }
  reshade::api::resource get_back_buffer(uint32_t index) override {
    return index < back_buffers.size() ? back_buffers[index] : reshade::api::resource{0};
  }
  uint32_t get_back_buffer_count() const override { return static_cast<uint32_t>(back_buffers.size()); }
  uint32_t get_current_back_buffer_index() const override { return original->get_current_back_buffer_index(); }
  bool check_color_space_support(reshade::api::color_space color_space) const override {
    return original->check_color_space_support(color_space);
  }
  reshade::api::color_space get_color_space() const override { return original->get_color_space(); }
};

}  // namespace enshrouded
