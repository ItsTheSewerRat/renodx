#pragma once

#include <atomic>
#include <initializer_list>
#include <string_view>

// Include before all RenoDX headers. Rename only the header-only SDK sink so
// this binary can filter its own logs without hooking ReShade or other addons.
#define message EndfieldUnfilteredMessage
#include <include/reshade.hpp>
#undef message

namespace reshade::log {

inline void message(level severity, const char* text) {
#ifndef ENDFIELD_VERBOSE_LOGGING
  const std::string_view entry(text);
  if (severity == level::info || severity == level::debug) {
    for (const auto prefix : {
             "utils::shader::OnInitDevice(Registered runtime replacement:",
             "mods::shader::OnCreatePipelineLayout(will insert",
             "mods::shader::OnInitPipelineLayout(Cloning",
             "mods::shader::OnInitPipelineLayout(0x",
             "utils::resource::upgrade::OnCreateResource(Upgrading",
             "utils::resource::upgrade::OnCreateResourceView(upgrading",
             "utils::resource::upgrade::OnCreateResourceView(logging"}) {
      if (entry.starts_with(prefix)) return;
    }
  }
  if (severity == level::warning) {
    if (entry.starts_with("utils::resource::upgrade::OnCreateResourceView(Unknown format for resource view:")
        && entry.ends_with(", type: buffer)")) {
      static std::atomic_bool reported = false;
      if (reported.exchange(true, std::memory_order_relaxed)) return;
      EndfieldUnfilteredMessage(level::info, "Endfield: repeated untyped-buffer view warnings will be logged once per process.");
    } else if (entry.starts_with("utils::resource::upgrade::OnCreateResourceView(unexpected, reason: invalid typed view/resource format mismatch,")
               && entry.find("view format: a8_unorm => a8_unorm => r8_unorm,") != std::string_view::npos
               && entry.find("resource format: r8_unorm,") != std::string_view::npos
               && entry.ends_with("has_upgrade_target: false, has_clone_target: false)")) {
      static std::atomic_bool reported = false;
      if (reported.exchange(true, std::memory_order_relaxed)) return;
      EndfieldUnfilteredMessage(level::info, "Endfield: repeated native A8/R8 view warnings will be logged once per process.");
    }
  }
#endif
  EndfieldUnfilteredMessage(severity, text);
}

}  // namespace reshade::log
