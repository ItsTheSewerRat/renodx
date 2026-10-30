#pragma once

#include <array>
#include <atomic>
#include <bit>
#include <chrono>
#include <cstring>
#include <map>
#include <vector>

#include "../../mods/shader.hpp"

namespace enshrouded::effects {

constexpr std::array<uint32_t, 6> SHADERS = {
    0x50210754, 0xB18C72F1, 0xB9F91456, 0xCA3B7AFA, 0xEB1EF8CF, 0x4BEF2D73};
inline std::atomic<int> requested_percent = 100;

struct __declspec(uuid("c605cb61-80cb-421a-927b-65692ad62e91")) DeviceData {
  std::atomic<int> applied_percent = 100;
  int pending_percent = 100;
  std::chrono::steady_clock::time_point pending_since;
  // Immutable blobs stay alive while shader/pipeline metadata may reference them.
  std::map<int, std::array<std::vector<uint32_t>, SHADERS.size()>> variants;
};

inline void OnInitDevice(reshade::api::device* device) {
  if (device->get_api() == reshade::api::device_api::vulkan) device->create_private_data<DeviceData>();
}

inline void OnDestroyDevice(reshade::api::device* device) {
  if (device->get_api() == reshade::api::device_api::vulkan) device->destroy_private_data<DeviceData>();
}

inline bool SetBrightness(std::vector<uint32_t>* words, float brightness) {
  if (words->size() < 5 || (*words)[0] != 0x07230203u) return false;
  uint32_t constant_id = 0;
  for (size_t i = 5; i < words->size();) {
    const uint32_t count = (*words)[i] >> 16;
    if (count == 0 || count > words->size() - i) return false;
    if (((*words)[i] & 0xFFFFu) == 71u && count == 4
        && (*words)[i + 2] == 1u && (*words)[i + 3] == 7310u) {
      if (constant_id != 0) return false;
      constant_id = (*words)[i + 1];
    }
    i += count;
  }
  if (constant_id == 0) return false;
  for (size_t i = 5; i < words->size(); i += (*words)[i] >> 16) {
    if (((*words)[i] & 0xFFFFu) == 50u && ((*words)[i] >> 16) == 4
        && (*words)[i + 2] == constant_id) {
      (*words)[i + 3] = std::bit_cast<uint32_t>(brightness);
      return true;
    }
  }
  return false;
}

inline void Update(reshade::api::command_queue* queue,
                   const renodx::mods::shader::CustomShaders& shaders) {
  auto* device = queue->get_device();
  if (device->get_api() != reshade::api::device_api::vulkan) return;
  auto* data = device->get_private_data<DeviceData>();
  if (data == nullptr) return;
  const int percent = requested_percent.load(std::memory_order_relaxed);
  if (percent != data->pending_percent) {
    data->pending_percent = percent;
    data->pending_since = std::chrono::steady_clock::now();
  }
  if (percent == data->applied_percent.load(std::memory_order_relaxed)) return;
  // Rebuild only after the slider settles, never on every drag frame.
  if (percent != 100 && std::chrono::steady_clock::now() - data->pending_since < std::chrono::milliseconds(500)) return;
  if (percent == 100) {
    data->applied_percent.store(100, std::memory_order_relaxed);
    return;
  }
  auto [variant, inserted] = data->variants.try_emplace(percent);
  if (inserted) {
    for (size_t i = 0; i < SHADERS.size(); ++i) {
      const auto code = shaders.at(SHADERS[i]).code;
      auto& words = variant->second[i];
      if (code.size() % sizeof(uint32_t) != 0) {
        data->variants.erase(variant);
        return;
      }
      words.resize(code.size() / sizeof(uint32_t));
      std::memcpy(words.data(), code.data(), code.size());
      if (!SetBrightness(&words, percent * 0.01f)) {
        data->variants.erase(variant);
        renodx::utils::log::e("Enshrouded: effect brightness specialization was not found; keeping native particles.");
        data->applied_percent.store(100, std::memory_order_relaxed);
        return;
      }
    }
  }
  // Retire old graphics replacements only after submitted work has completed.
  queue->flush_immediate_command_list();
  queue->wait_idle();
  for (size_t i = 0; i < SHADERS.size(); ++i) {
    const auto& words = variant->second[i];
    renodx::utils::shader::AddRuntimeReplacement(
        device, SHADERS[i], {reinterpret_cast<const uint8_t*>(words.data()), words.size() * sizeof(uint32_t)});
  }
  data->applied_percent.store(percent, std::memory_order_relaxed);
}

}  // namespace enshrouded::effects
