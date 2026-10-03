#pragma once

#include <TlHelp32.h>
#include <sl.h>
#include <sl_dlss_g.h>

#include "./framegen_output.hpp"

namespace enshrouded::framegen {

inline float enabled = 0.0f;
inline bool active = false;
inline bool installed = false;
inline const float* output_parameters = nullptr;
inline std::mutex install_mutex;
inline std::atomic<PFun_slDLSSGSetOptions*> set_options = nullptr;
inline PFun_slGetFeatureFunction* get_feature = nullptr;
inline PFun_slSetTag* set_tags = nullptr;
inline PFun_slSetTagForFrame* set_tags_for_frame = nullptr;
inline PFN_vkCreateSwapchainKHR create_swapchain = nullptr;

// Copy only the fields supplied by the caller, including its extension chain.
inline bool CopyOptions(sl::DLSSGOptions* output, const sl::DLSSGOptions& input) {
  size_t size;
  switch (input.structVersion) {
    case 1: size = offsetof(sl::DLSSGOptions, bReserved15); break;
    case 2: size = offsetof(sl::DLSSGOptions, bReserved15) + sizeof(sl::Boolean); break;
    case 3: size = offsetof(sl::DLSSGOptions, enableUserInterfaceRecomposition); break;
    case 4: size = offsetof(sl::DLSSGOptions, dynamicTargetFrameRate); break;
    case 5: size = sizeof(sl::DLSSGOptions); break;
    default: return false;
  }
  std::memcpy(static_cast<void*>(output), &input, size);
  output->colorBufferFormat = VK_FORMAT_A2B10G10R10_UNORM_PACK32;
  return true;
}

static_assert(sizeof(sl::DLSSGOptions) == 120);
static_assert(offsetof(sl::DLSSGOptions, enableUserInterfaceRecomposition) == 112);
static_assert(offsetof(sl::DLSSGOptions, dynamicTargetFrameRate) == 116);

inline sl::Result SetOptions(const sl::ViewportHandle& viewport, const sl::DLSSGOptions& options) {
  sl::DLSSGOptions forwarded;
  if (!CopyOptions(&forwarded, options)) {
    renodx::utils::log::e("Enshrouded frame generation: unsupported DLSS-G options version.");
    return sl::Result::eErrorInvalidParameter;
  }
  const auto original = set_options.load(std::memory_order_acquire);
  return original == nullptr ? sl::Result::eErrorInvalidState : original(viewport, forwarded);
}

// The mod requests this interface after Streamline finishes setting up Vulkan.
inline sl::Result GetFeatureFunction(sl::Feature feature, const char* name, void*& function) {
  const auto result = get_feature(feature, name, function);
  if (result == sl::Result::eOk && feature == sl::kFeatureDLSS_G && name != nullptr
      && std::strcmp(name, "slDLSSGSetOptions") == 0 && function != nullptr) {
    set_options.store(reinterpret_cast<PFun_slDLSSGSetOptions*>(function), std::memory_order_release);
    function = reinterpret_cast<void*>(SetOptions);
    renodx::utils::log::i("Enshrouded frame generation: DLSS-G HDR options interface connected.");
  }
  return result;
}

// The game's pre-tonemap DLSS output cannot be used alongside the HDR backbuffer.
inline const sl::ResourceTag* FilterTags(const sl::ResourceTag* tags, uint32_t count) {
  if (tags == nullptr || count == 0u) return tags;
  bool filter = false;
  for (uint32_t i = 0; i < count; ++i) {
    filter |= tags[i].type == sl::kBufferTypeHUDLessColor && tags[i].resource != nullptr;
  }
  if (!filter) return tags;
  thread_local std::vector<sl::ResourceTag> forwarded;
  forwarded.assign(tags, tags + count);
  for (auto& tag : forwarded) {
    if (tag.type == sl::kBufferTypeHUDLessColor) tag.resource = nullptr;
  }
  return forwarded.data();
}

inline sl::Result SetTags(const sl::ViewportHandle& viewport, const sl::ResourceTag* tags,
                          uint32_t count, sl::CommandBuffer* command) {
  return set_tags(viewport, FilterTags(tags, count), count, command);
}

inline sl::Result SetTagsForFrame(const sl::FrameToken& frame, const sl::ViewportHandle& viewport,
                                  const sl::ResourceTag* tags, uint32_t count, sl::CommandBuffer* command) {
  return set_tags_for_frame(frame, viewport, FilterTags(tags, count), count, command);
}

inline VkResult VKAPI_CALL CreateSwapchain(VkDevice device, const VkSwapchainCreateInfoKHR* info,
                                           const VkAllocationCallbacks* allocator, VkSwapchainKHR* swapchain) {
  if (info == nullptr) return create_swapchain(device, info, allocator, swapchain);
  auto hdr = *info;
  hdr.imageFormat = VK_FORMAT_A2B10G10R10_UNORM_PACK32;
  hdr.imageColorSpace = VK_COLOR_SPACE_HDR10_ST2084_EXT;
  const auto result = create_swapchain(device, &hdr, allocator, swapchain);
  if (result == VK_SUCCESS && swapchain != nullptr) {
    framegen_output::TrackSwapchain(*swapchain, hdr);
    renodx::utils::log::i("Enshrouded frame generation: HDR10 input swapchain created (",
                        hdr.imageExtent.width, "x", hdr.imageExtent.height, ").");
  }
  return result;
}

// Install all hooks together; a failed operation leaves the original path intact.
inline bool ChangeHooks(bool attach, HMODULE interposer, VkDevice device) {
  if (DetourTransactionBegin() != NO_ERROR) return false;
  std::vector<HANDLE> threads;
  bool ok = DetourUpdateThread(GetCurrentThread()) == NO_ERROR;
  const auto snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD, 0);
  THREADENTRY32 entry = {sizeof(entry)};
  if (snapshot == INVALID_HANDLE_VALUE || !Thread32First(snapshot, &entry)) ok = false;
  else do {
    if (entry.th32OwnerProcessID != GetCurrentProcessId() || entry.th32ThreadID == GetCurrentThreadId()) continue;
    const auto thread = OpenThread(THREAD_SUSPEND_RESUME | THREAD_GET_CONTEXT | THREAD_SET_CONTEXT
                                      | THREAD_QUERY_INFORMATION | SYNCHRONIZE,
                                  FALSE, entry.th32ThreadID);
    if (thread == nullptr) {
      if (GetLastError() == ERROR_INVALID_PARAMETER) continue;
      ok = false;
      break;
    }
    threads.push_back(thread);
    if (WaitForSingleObject(thread, 0) == WAIT_OBJECT_0) continue;
    if (DetourUpdateThread(thread) != NO_ERROR) { ok = false; break; }
  } while (Thread32Next(snapshot, &entry));
  if (snapshot != INVALID_HANDLE_VALUE) CloseHandle(snapshot);
  if (ok) ok = (attach ? DetourAttach(&get_feature, GetFeatureFunction) : DetourDetach(&get_feature, GetFeatureFunction)) == NO_ERROR;
  if (ok) ok = (attach ? DetourAttach(&set_tags, SetTags) : DetourDetach(&set_tags, SetTags)) == NO_ERROR;
  if (ok) ok = (attach ? DetourAttach(&set_tags_for_frame, SetTagsForFrame) : DetourDetach(&set_tags_for_frame, SetTagsForFrame)) == NO_ERROR;
  if (ok) ok = (attach ? DetourAttach(&create_swapchain, CreateSwapchain) : DetourDetach(&create_swapchain, CreateSwapchain)) == NO_ERROR;
  if (ok) ok = attach ? framegen_output::AttachHooks(interposer, device) : framegen_output::DetachHooks();
  if (ok) ok = DetourTransactionCommit() == NO_ERROR;
  else DetourTransactionAbort();
  for (auto thread : threads) CloseHandle(thread);
  return ok;
}

inline void OnInitDevice(reshade::api::device* device) {
  if (!active || device->get_api() != reshade::api::device_api::vulkan) return;
  const std::lock_guard lock(install_mutex);
  if (installed) return;
  if (output_parameters == nullptr || output_parameters[6] != 4.0f) {
    renodx::utils::log::w("Enshrouded frame generation: HDR10 output is required. Restart after changing output.");
    return;
  }
  const auto interposer = GetModuleHandleW(L"sl.interposer.dll");
  if (interposer == nullptr) {
    renodx::utils::log::w("Enshrouded frame generation: Streamline is not loaded; patch inactive.");
    return;
  }
  get_feature = reinterpret_cast<PFun_slGetFeatureFunction*>(GetProcAddress(interposer, "slGetFeatureFunction"));
  set_tags = reinterpret_cast<PFun_slSetTag*>(GetProcAddress(interposer, "slSetTag"));
  set_tags_for_frame = reinterpret_cast<PFun_slSetTagForFrame*>(GetProcAddress(interposer, "slSetTagForFrame"));
  create_swapchain = reinterpret_cast<PFN_vkCreateSwapchainKHR>(GetProcAddress(interposer, "vkCreateSwapchainKHR"));
  if (get_feature == nullptr || set_tags == nullptr || set_tags_for_frame == nullptr || create_swapchain == nullptr) return;
  if (!ChangeHooks(true, interposer, reinterpret_cast<VkDevice>(device->get_native()))) {
    renodx::utils::log::e("Enshrouded frame generation: hook transaction failed; patch inactive.");
    return;
  }
  {
    const std::lock_guard output_lock(framegen_output::mutex);
    auto& output = framegen_output::outputs[device];
    output.parameters = output_parameters;
  }
  installed = true;
  framegen_output::capture_graphics.store(true, std::memory_order_relaxed);
  framegen_output::RegisterDrawCallbacks();
  renodx::utils::log::i("Enshrouded frame generation: HDR patch installed.");
}

inline void Use(DWORD reason, const float* parameters) {
  if (reason == DLL_PROCESS_ATTACH) {
    active = enabled != 0.0f;
    output_parameters = parameters;
    if (!active) return;
    // Hook callbacks must remain valid until the Vulkan device shuts down.
    HMODULE module = nullptr;
    if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_PIN,
                            reinterpret_cast<LPCWSTR>(&enabled), &module)) { active = false; return; }
    framegen_output::UseEvents(reason);
    reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);
  } else if (reason == DLL_PROCESS_DETACH && active) {
    reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
    framegen_output::capture_graphics.store(false, std::memory_order_relaxed);
    if (installed && !ChangeHooks(false, nullptr, VK_NULL_HANDLE)) {
      renodx::utils::log::e("Enshrouded frame generation: hook removal failed; module remains pinned.");
      return;
    }
    installed = false;
    framegen_output::UseEvents(reason);
  }
}

}  // namespace enshrouded::framegen
