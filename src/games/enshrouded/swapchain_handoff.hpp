/*
 * Copyright (C) 2026
 * SPDX-License-Identifier: MIT
 */
#pragma once

#include <windows.h>
#include <intrin.h>
#include <cstdint>
#include <cstring>

namespace enshrouded::swapchain {

inline const char* SetFormatChangeHandoff(HMODULE game, bool enable) {
  static bool installed = false;
  if (enable == installed) return nullptr;
  if (game == nullptr) return "Enshrouded executable not found";

  auto* base = reinterpret_cast<std::uint8_t*>(game);
  const auto* dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(base);
  if (dos->e_magic != IMAGE_DOS_SIGNATURE) return "unrecognized executable";
  const auto* nt = reinterpret_cast<const IMAGE_NT_HEADERS64*>(base + dos->e_lfanew);
  if (nt->Signature != IMAGE_NT_SIGNATURE || nt->FileHeader.Machine != IMAGE_FILE_MACHINE_AMD64
      || nt->FileHeader.TimeDateStamp != 0x6B10442D || nt->OptionalHeader.SizeOfImage != 0x2A7B000)
    return "unsupported game build";

  constexpr std::uint8_t build_id[] = {0x52, 0x53, 0x44, 0x53, 0xBE, 0xD1, 0x05, 0xB1, 0xB3, 0x58, 0x58, 0x4A,
                                       0xA4, 0x06, 0x8A, 0x7C, 0x9B, 0x90, 0x5D, 0x19, 0xC7, 0x01, 0x00, 0x00};
  if (std::memcmp(base + 0x1EBD994, build_id, sizeof(build_id)) != 0) return "unsupported game build";

  // Only the native Vulkan recreation call. The initial creation and DXGI paths use other call sites.
  constexpr std::uint8_t original[] = {0x44, 0x38, 0xB6, 0xE5, 0x00, 0x00, 0x00, 0x48, 0x8D, 0x4D, 0x6F, 0x0F,
                                       0x94, 0xC0, 0x88, 0x44, 0x24, 0x28, 0x48, 0x8D, 0x45, 0xEF, 0x48, 0x89,
                                       0x44, 0x24, 0x20, 0xE8, 0xCC, 0xCA, 0xFD, 0xFF};
  constexpr size_t condition = 12;
  // SETAE after an unsigned comparison against zero also retains the old chain on format changes.
  const std::uint8_t before = enable ? original[condition] : 0x93;
  const std::uint8_t after = enable ? 0x93 : original[condition];
  auto* site = base + 0x10292B4;
  if (std::memcmp(site, original, condition) != 0 || site[condition] != before
      || std::memcmp(site + condition + 1, original + condition + 1, sizeof(original) - condition - 1) != 0)
    return "swapchain call site differs from the expected code";

  DWORD protection, unused;
  auto* byte = site + condition;
  if (!VirtualProtect(byte, 1, PAGE_EXECUTE_READWRITE, &protection)) return "could not change page protection";
  auto* opcode = reinterpret_cast<volatile char*>(byte);
  const bool changed = static_cast<std::uint8_t>(_InterlockedCompareExchange8(opcode, after, before)) == before;
  const bool flushed = changed && FlushInstructionCache(GetCurrentProcess(), byte, 1);
  if (flushed && VirtualProtect(byte, 1, protection, &unused)) {
    installed = enable;
    return nullptr;
  }
  if (changed) {
    _InterlockedCompareExchange8(opcode, before, after);
    FlushInstructionCache(GetCurrentProcess(), byte, 1);
  }
  if (!VirtualProtect(byte, 1, protection, &unused)) return "could not restore page protection";
  return "swapchain change was not applied";
}

}  // namespace enshrouded::swapchain
