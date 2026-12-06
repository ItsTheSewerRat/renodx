#pragma once

#include <array>
#include <cstdint>

#include <include/reshade.hpp>
#include "../performance.hpp"
#include <d3d11.h>
#include <wrl/client.h>

#include "./hud_regions.h"

namespace endfield::hud {

struct __declspec(uuid("09db8427-ea07-4c9b-a650-054eebf76f04")) NotificationData {
  reshade::api::resource buffer = {};
  reshade::api::resource_view view = {};
};

struct __declspec(uuid("5689e605-efb0-4f9f-84cb-4c7bd54439b8")) NotificationBinding {
  Microsoft::WRL::ComPtr<ID3D11UnorderedAccessView> previous;
  bool active = false;
};

static void OnInitNotificationCommandList(reshade::api::command_list* cmd_list) {
  if (cmd_list->get_device()->get_api() != reshade::api::device_api::d3d11) return;
  cmd_list->create_private_data<NotificationBinding>();
}

static void OnDestroyNotificationCommandList(reshade::api::command_list* cmd_list) {
  if (cmd_list->get_device()->get_api() != reshade::api::device_api::d3d11) return;
  cmd_list->destroy_private_data<NotificationBinding>();
}

static void RestoreDx11Notifications(reshade::api::command_list* cmd_list) {
  endfield::performance::Scope performance_scope(endfield::performance::Metric::HUD_NOTIFICATIONS);
  auto* binding = cmd_list->get_private_data<NotificationBinding>();
  if (binding == nullptr || !binding->active) return;
  auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native());
  auto* previous = binding->previous.Get();
  context->OMSetRenderTargetsAndUnorderedAccessViews(D3D11_KEEP_RENDER_TARGETS_AND_DEPTH_STENCIL,
                                                    nullptr, nullptr, 1u, 1u, &previous, nullptr);
  binding->previous.Reset();
  binding->active = false;
}

static void OnInitNotificationDevice(reshade::api::device* device) {
  if (device->get_api() != reshade::api::device_api::vulkan
      && device->get_api() != reshade::api::device_api::d3d11) return;
  device->create_private_data<NotificationData>();
}

static void OnInitNotificationSwapchain(reshade::api::swapchain* swapchain, bool) {
  auto* device = swapchain->get_device();
  if (device->get_api() != reshade::api::device_api::vulkan
      && device->get_api() != reshade::api::device_api::d3d11) return;
  auto* data = device->get_private_data<NotificationData>();
  if (data == nullptr || data->view.handle != 0u) return;
  // Vulkan initial-data uploads require an immediate command list. Device
  // initialization runs before its queues exist; swapchain creation does not.
  // One additional GPU observation slot guards the dialogue speaker-name mask.
  std::array<uint32_t, ENDFIELD_HUD_BUTTON_COUNT + 1> initial = {};
  reshade::api::subresource_data upload = {.data = initial.data()};
  if (!device->create_resource(
          reshade::api::resource_desc(sizeof(initial), reshade::api::memory_heap::gpu_only,
                                      reshade::api::resource_usage::unordered_access),
          &upload, reshade::api::resource_usage::unordered_access, &data->buffer)) {
    reshade::log::message(reshade::log::level::error, "Endfield HUD: notification buffer allocation failed.");
    return;
  }
  if (!device->create_resource_view(
          data->buffer, reshade::api::resource_usage::unordered_access,
          // D3D11 maps the view range directly to NumElements; Vulkan uses bytes.
          reshade::api::resource_view_desc(reshade::api::format::r32_uint, 0u,
                                          device->get_api() == reshade::api::device_api::d3d11
                                              ? initial.size() : sizeof(initial)), &data->view)) {
    device->destroy_resource(data->buffer);
    data->buffer = {};
    reshade::log::message(reshade::log::level::error, "Endfield HUD: notification buffer view creation failed.");
    return;
  }
}

static void OnDestroyNotificationDevice(reshade::api::device* device) {
  if (device->get_api() != reshade::api::device_api::vulkan
      && device->get_api() != reshade::api::device_api::d3d11) return;
  auto* data = device->get_private_data<NotificationData>();
  if (data == nullptr) return;
  if (data->view.handle != 0u) {
    device->destroy_resource_view(data->view);
  }
  if (data->buffer.handle != 0u) {
    device->destroy_resource(data->buffer);
  }
  device->destroy_private_data<NotificationData>();
}

}  // namespace endfield::hud
