#pragma once

#include <cstddef>
#include <cstdint>

// Vulkan interfaces used by the optional Streamline patch. No loader is linked.
#define VKAPI_CALL __stdcall
#define VK_NULL_HANDLE nullptr

struct VkDevice_T;
struct VkQueue_T;
struct VkCommandBuffer_T;
struct VkImage_T;
struct VkSwapchainKHR_T;
struct VkSurfaceKHR_T;
struct VkSemaphore_T;
struct VkFence_T;
struct VkDescriptorSet_T;
struct VkPipelineLayout_T;
using VkDevice = VkDevice_T*;
using VkQueue = VkQueue_T*;
using VkCommandBuffer = VkCommandBuffer_T*;
using VkImage = VkImage_T*;
using VkSwapchainKHR = VkSwapchainKHR_T*;
using VkSurfaceKHR = VkSurfaceKHR_T*;
using VkSemaphore = VkSemaphore_T*;
using VkFence = VkFence_T*;
using VkDescriptorSet = VkDescriptorSet_T*;
using VkPipelineLayout = VkPipelineLayout_T*;
using VkResult = int32_t;
using VkImageLayout = int32_t;
using VkPipelineBindPoint = int32_t;
using VkPipelineStageFlags = uint32_t;
using VkDependencyFlags = uint32_t;

inline constexpr VkResult VK_SUCCESS = 0;
inline constexpr VkResult VK_INCOMPLETE = 5;
inline constexpr VkResult VK_SUBOPTIMAL_KHR = 1000001003;
inline constexpr VkResult VK_ERROR_OUT_OF_DATE_KHR = -1000001004;
inline constexpr VkImageLayout VK_IMAGE_LAYOUT_GENERAL = 1;
inline constexpr VkImageLayout VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL = 2;
inline constexpr VkImageLayout VK_IMAGE_LAYOUT_PRESENT_SRC_KHR = 1000001002;
inline constexpr VkPipelineBindPoint VK_PIPELINE_BIND_POINT_GRAPHICS = 0;
inline constexpr uint32_t VK_IMAGE_ASPECT_COLOR_BIT = 1;
inline constexpr uint32_t VK_QUEUE_FAMILY_IGNORED = ~0u;
inline constexpr uint32_t VK_REMAINING_MIP_LEVELS = ~0u;
inline constexpr uint32_t VK_REMAINING_ARRAY_LAYERS = ~0u;
inline constexpr int32_t VK_SHARING_MODE_EXCLUSIVE = 0;
inline constexpr int32_t VK_FORMAT_A2B10G10R10_UNORM_PACK32 = 64;
inline constexpr int32_t VK_COLOR_SPACE_HDR10_ST2084_EXT = 1000104008;
inline constexpr int32_t VK_STRUCTURE_TYPE_DEPENDENCY_INFO = 1000314003;

struct VkAllocationCallbacks;
struct VkMemoryBarrier;
struct VkBufferMemoryBarrier;
struct VkExtent2D { uint32_t width, height; };
struct VkImageSubresourceRange {
  uint32_t aspectMask, baseMipLevel, levelCount, baseArrayLayer, layerCount;
};
struct VkSwapchainCreateInfoKHR {
  int32_t sType;
  const void* pNext;
  uint32_t flags;
  VkSurfaceKHR surface;
  uint32_t minImageCount;
  int32_t imageFormat, imageColorSpace;
  VkExtent2D imageExtent;
  uint32_t imageArrayLayers, imageUsage;
  int32_t imageSharingMode;
  uint32_t queueFamilyIndexCount;
  const uint32_t* pQueueFamilyIndices;
  uint32_t preTransform, compositeAlpha;
  int32_t presentMode;
  uint32_t clipped;
  VkSwapchainKHR oldSwapchain;
};
struct VkPresentInfoKHR {
  int32_t sType;
  const void* pNext;
  uint32_t waitSemaphoreCount;
  const VkSemaphore* pWaitSemaphores;
  uint32_t swapchainCount;
  const VkSwapchainKHR* pSwapchains;
  const uint32_t* pImageIndices;
  VkResult* pResults;
};
struct VkImageMemoryBarrier {
  int32_t sType;
  const void* pNext;
  uint32_t srcAccessMask, dstAccessMask;
  VkImageLayout oldLayout, newLayout;
  uint32_t srcQueueFamilyIndex, dstQueueFamilyIndex;
  VkImage image;
  VkImageSubresourceRange subresourceRange;
};
struct VkImageMemoryBarrier2 {
  int32_t sType;
  const void* pNext;
  uint64_t srcStageMask, srcAccessMask, dstStageMask, dstAccessMask;
  VkImageLayout oldLayout, newLayout;
  uint32_t srcQueueFamilyIndex, dstQueueFamilyIndex;
  VkImage image;
  VkImageSubresourceRange subresourceRange;
};
struct VkDependencyInfo {
  int32_t sType;
  const void* pNext;
  VkDependencyFlags dependencyFlags;
  uint32_t memoryBarrierCount;
  const void* pMemoryBarriers;
  uint32_t bufferMemoryBarrierCount;
  const void* pBufferMemoryBarriers;
  uint32_t imageMemoryBarrierCount;
  const VkImageMemoryBarrier2* pImageMemoryBarriers;
};
using PFN_vkVoidFunction = void(VKAPI_CALL*)();
using PFN_vkGetDeviceProcAddr = PFN_vkVoidFunction(VKAPI_CALL*)(VkDevice, const char*);
using PFN_vkCreateSwapchainKHR = VkResult(VKAPI_CALL*)(VkDevice, const VkSwapchainCreateInfoKHR*, const VkAllocationCallbacks*, VkSwapchainKHR*);
using PFN_vkGetSwapchainImagesKHR = VkResult(VKAPI_CALL*)(VkDevice, VkSwapchainKHR, uint32_t*, VkImage*);
using PFN_vkAcquireNextImageKHR = VkResult(VKAPI_CALL*)(VkDevice, VkSwapchainKHR, uint64_t, VkSemaphore, VkFence, uint32_t*);
using PFN_vkDestroySwapchainKHR = void(VKAPI_CALL*)(VkDevice, VkSwapchainKHR, const VkAllocationCallbacks*);
using PFN_vkQueuePresentKHR = VkResult(VKAPI_CALL*)(VkQueue, const VkPresentInfoKHR*);
using PFN_vkCmdPipelineBarrier = void(VKAPI_CALL*)(VkCommandBuffer, VkPipelineStageFlags, VkPipelineStageFlags, VkDependencyFlags, uint32_t, const VkMemoryBarrier*, uint32_t, const VkBufferMemoryBarrier*, uint32_t, const VkImageMemoryBarrier*);
using PFN_vkCmdPipelineBarrier2 = void(VKAPI_CALL*)(VkCommandBuffer, const VkDependencyInfo*);
using PFN_vkCmdBindDescriptorSets = void(VKAPI_CALL*)(VkCommandBuffer, VkPipelineBindPoint, VkPipelineLayout, uint32_t, uint32_t, const VkDescriptorSet*, uint32_t, const uint32_t*);

static_assert(sizeof(void*) == 8);
static_assert(sizeof(VkSwapchainCreateInfoKHR) == 104 && offsetof(VkSwapchainCreateInfoKHR, imageFormat) == 36);
static_assert(sizeof(VkPresentInfoKHR) == 64 && offsetof(VkPresentInfoKHR, pSwapchains) == 40);
static_assert(sizeof(VkImageMemoryBarrier) == 72 && offsetof(VkImageMemoryBarrier, image) == 40);
static_assert(sizeof(VkImageMemoryBarrier2) == 96 && offsetof(VkImageMemoryBarrier2, image) == 64);
static_assert(sizeof(VkDependencyInfo) == 64 && offsetof(VkDependencyInfo, pImageMemoryBarriers) == 56);
