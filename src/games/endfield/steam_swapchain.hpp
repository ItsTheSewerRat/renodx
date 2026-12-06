#pragma once

#include <algorithm>
#include <cstdint>
#include <map>
#include <mutex>
#include <new>
#include <utility>
#include <vector>

#include "./native_hooks.hpp"

// Vulkan declarations are shared with frame_generation.hpp.
namespace endfield::steam_swapchain {

class ImageCache {
  std::recursive_mutex mutex;
  std::map<std::pair<uint64_t, uint64_t>, std::vector<VkImage>> images;
  bool enabled = true;

 public:
  void SetEnabled(bool value) {
    const std::lock_guard lock(mutex);
    images.clear();
    enabled = value;
  }

  VkResult Enumerate(PFN_vkGetSwapchainImagesKHR original, VkDevice device,
                     VkSwapchainKHR swapchain, uint32_t* count, VkImage* destination) {
    if (count == nullptr) return original(device, swapchain, count, destination);
    const std::lock_guard lock(mutex);
    if (!enabled) return original(device, swapchain, count, destination);
    const auto key = std::pair{reinterpret_cast<uint64_t>(device), reinterpret_cast<uint64_t>(swapchain)};
    auto found = images.find(key);
    if (found == images.end()) {
      if (destination == nullptr) return original(device, swapchain, count, nullptr);
      uint32_t total = 0;
      const auto result = original(device, swapchain, &total, nullptr);
      if (result != VK_SUCCESS) return result;
      if (total == 0u) {
        *count = 0u;
        return VK_SUCCESS;
      }
      // Allocate the cache entry before calling Steam. Its data-query path creates
      // views/framebuffers/semaphores on EVERY call, even for the same images.
      // Cache the complete immutable list, including when the caller asks for less.
      try {
        found = images.emplace(key, std::vector<VkImage>(total)).first;
      } catch (const std::bad_alloc&) {
        return VK_ERROR_OUT_OF_HOST_MEMORY;
      }
      const auto filled = original(device, swapchain, &total, found->second.data());
      if (filled != VK_SUCCESS || total > found->second.size()) {
        if (filled == VK_INCOMPLETE && total <= found->second.size()) {
          // Preserve the API's partial-result contract if a downstream layer
          // unexpectedly changes the count between the two queries. Do not
          // publish an incomplete list as the permanent swapchain cache.
          *count = std::min(*count, total);
          std::copy_n(found->second.begin(), *count, destination);
        }
        images.erase(found);
        return filled == VK_SUCCESS ? VK_ERROR_INITIALIZATION_FAILED : filled;
      }
      found->second.resize(total);
    }
    if (destination == nullptr) {
      *count = static_cast<uint32_t>(found->second.size());
      return VK_SUCCESS;
    }
    const auto written = std::min(*count, static_cast<uint32_t>(found->second.size()));
    std::copy_n(found->second.begin(), written, destination);
    *count = written;
    return written < found->second.size() ? VK_INCOMPLETE : VK_SUCCESS;
  }

  template <typename Destroy>
  void DestroySwapchain(VkDevice device, VkSwapchainKHR swapchain, Destroy&& destroy) {
    const std::lock_guard lock(mutex);
    images.erase({reinterpret_cast<uint64_t>(device), reinterpret_cast<uint64_t>(swapchain)});
    destroy();
  }

  template <typename Destroy>
  void DestroyDevice(VkDevice device, Destroy&& destroy) {
    const std::lock_guard lock(mutex);
    std::erase_if(images, [device](const auto& entry) { return entry.first.first == reinterpret_cast<uint64_t>(device); });
    destroy();
  }
};

static ImageCache cache;
static std::mutex install_mutex;
static bool installed = false;
static std::vector<native_hooks::Function> hooks;
static PFN_vkGetSwapchainImagesKHR get_images = nullptr;
static PFN_vkDestroySwapchainKHR destroy_swapchain = nullptr;
static PFN_vkDestroyDevice destroy_device = nullptr;

inline VkResult VKAPI_CALL HookGetImages(VkDevice device, VkSwapchainKHR swapchain, uint32_t* count, VkImage* images) {
  return cache.Enumerate(get_images, device, swapchain, count, images);
}

inline void VKAPI_CALL HookDestroySwapchain(VkDevice device, VkSwapchainKHR swapchain, const VkAllocationCallbacks* allocator) {
  cache.DestroySwapchain(device, swapchain, [&] { destroy_swapchain(device, swapchain, allocator); });
}

inline void VKAPI_CALL HookDestroyDevice(VkDevice device, const VkAllocationCallbacks* allocator) {
  cache.DestroyDevice(device, [&] { destroy_device(device, allocator); });
}

inline void TryInstall() {
  const std::lock_guard lock(install_mutex);
  if (installed) return;
  HMODULE module = nullptr;
  // Disabled trampolines can still be used by callbacks already in flight.
  // Keep their target module alive across Vulkan instance teardown/recreation.
  if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN, L"SteamOverlayVulkanLayer64.dll", &module)) return;
  get_images = reinterpret_cast<PFN_vkGetSwapchainImagesKHR>(GetProcAddress(module, "vkGetSwapchainImagesKHR"));
  destroy_swapchain = reinterpret_cast<PFN_vkDestroySwapchainKHR>(GetProcAddress(module, "vkDestroySwapchainKHR"));
  destroy_device = reinterpret_cast<PFN_vkDestroyDevice>(GetProcAddress(module, "vkDestroyDevice"));
  if (get_images == nullptr || destroy_swapchain == nullptr || destroy_device == nullptr) return;
  hooks = {{get_images, HookGetImages, &get_images},
           {destroy_swapchain, HookDestroySwapchain, &destroy_swapchain},
           {destroy_device, HookDestroyDevice, &destroy_device}};
  try {
    cache.SetEnabled(true);
    native_hooks::Apply(hooks, true);
    installed = true;
    reshade::log::message(reshade::log::level::info, "Endfield: Steam Vulkan swapchain image cache installed.");
  } catch (const std::exception& error) {
    cache.SetEnabled(false);
    reshade::log::message(reshade::log::level::error, error.what());
  }
}

inline void Stop() {
  const std::lock_guard lock(install_mutex);
  if (!installed) return;
  try {
    native_hooks::Apply(hooks, false);
    installed = false;
    // Also make callbacks that were already in flight bypass the cache.
    cache.SetEnabled(false);
  } catch (const std::exception& error) {
    reshade::log::message(reshade::log::level::error, error.what());
  }
}

}  // namespace endfield::steam_swapchain
