#pragma once

#include <bcrypt.h>
#include <detours.h>
#include <intrin.h>
#include <tlhelp32.h>
#include <array>
#include <atomic>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <mutex>
#include <memory>
#include <cmath>
#include <unordered_map>
#include <vector>

#pragma comment(lib, "bcrypt.lib")

namespace enshrouded::native_lut {
using Mapper = float* (*)(float*, const float*, float, float);
using Builder = uintptr_t (*)(const void*);
inline Mapper original = nullptr;
inline Builder original_builder = nullptr;
inline uintptr_t image_base = 0;
inline bool installed = false;
inline std::mutex mutex;
inline constexpr uint32_t kSize = 33;
inline constexpr uint32_t kSlice = kSize * kSize;
inline constexpr uint32_t kCells = kSlice * kSize;

struct Table {
  std::array<std::array<float, 4>, kCells> extended = {};
  std::array<std::array<uint16_t, 4>, kCells> vanilla = {};
  uint64_t started = 0;
  uint64_t finished = 0;
  bool valid = true;
};

struct Job {
  std::shared_ptr<Table> table;
  uint32_t slice = 0;
  uint32_t cell = 0;
};

inline thread_local Job current_job;
inline std::unordered_map<uintptr_t, std::shared_ptr<Table>> building;
inline std::vector<std::shared_ptr<const Table>> completed;

// Keep both grades; the native call and upload remain unchanged.

// Preserve the game's result and record only the LUT-builder call site.
__declspec(noinline) inline float* Observe(float* output, const float* input, float alpha, float threshold) {
  const bool capture = current_job.table != nullptr
      && reinterpret_cast<uintptr_t>(_ReturnAddress()) == image_base + 0x95f8d8;
  std::array<float, 4> sample = {};
  if (capture) {
    std::memcpy(sample.data(), input, 3 * sizeof(float));
  }
  auto* result = original(output, input, alpha, threshold);
  if (capture) {
    if (current_job.cell < kSlice) {
      current_job.table->extended[current_job.slice * kSlice + current_job.cell] = sample;
    }
    ++current_job.cell;
  }
  return result;
}

__declspec(noinline) inline uintptr_t Build(const void* context) {
  const auto* object = *static_cast<const std::byte* const*>(context);
  std::array<uint32_t, 3> dimensions;
  std::memcpy(dimensions.data(), object + 0x20, sizeof(dimensions));
  uint32_t slice;
  std::memcpy(&slice, static_cast<const std::byte*>(context) + 0x10, sizeof(slice));
  if (dimensions != std::array<uint32_t, 3>{kSize, kSize, kSize} || slice >= kSize) {
    return original_builder(context);
  }
  const auto previous = current_job;
  std::shared_ptr<Table> selected;
  try {
    std::lock_guard lock(mutex);
    const auto key = reinterpret_cast<uintptr_t>(object);
    if (!building.contains(key) && building.size() >= 8) {
      for (auto it = building.begin(); it != building.end(); ++it) {
        if (it->second->finished == ((uint64_t{1} << kSize) - 1u)) {
          building.erase(it);
          break;
        }
      }
    }
    if (building.contains(key) || building.size() < 8) {
      auto& table = building[key];
      if (!table || (table->started & (uint64_t{1} << slice))) table = std::make_shared<Table>();
      table->started |= uint64_t{1} << slice;
      selected = table;
    }
  } catch (...) {}
  current_job = {selected, slice, 0};
  if (!selected) {
    const auto result = original_builder(context);
    current_job = previous;
    return result;
  }
  const auto result = original_builder(context);
  const std::byte* pixels;
  uint64_t row_pitch, slice_pitch;
  std::memcpy(&pixels, object + 0x260, sizeof(pixels));
  std::memcpy(&row_pitch, object + 0x270, sizeof(row_pitch));
  std::memcpy(&slice_pitch, object + 0x278, sizeof(slice_pitch));
  bool valid = current_job.cell == kSlice && pixels != nullptr
      && row_pitch >= kSize * 8u && row_pitch <= 65536
      && slice_pitch >= row_pitch * kSize && slice_pitch <= 4u * 1024u * 1024u;
  if (valid) {
    for (uint32_t row = 0; row < kSize; ++row) {
      std::memcpy(current_job.table->vanilla.data() + slice * kSlice + row * kSize,
                  pixels + slice * slice_pitch + row * row_pitch, kSize * 8u);
    }
    for (uint32_t i = 0; i < kSlice; ++i) {
      for (float value : current_job.table->extended[slice * kSlice + i]) {
        valid &= std::isfinite(value);
      }
    }
  }
  {
    std::lock_guard lock(mutex);
    current_job.table->valid &= valid;
    current_job.table->finished |= uint64_t{1} << slice;
    if (current_job.table->finished == ((uint64_t{1} << kSize) - 1u)) {
      if (current_job.table->valid) {
        if (completed.size() == 8) completed.erase(completed.begin());
        completed.push_back(current_job.table);
        reshade::log::message(reshade::log::level::info, "Enshrouded: captured the original and extended CPU LUT.");
      } else {
        reshade::log::message(reshade::log::level::warning, "Enshrouded: unsupported CPU LUT layout; keeping the original LUT.");
      }
    }
  }
  current_job = previous;
  return result;
}

inline bool SupportedImage() {
  wchar_t path[MAX_PATH] = {};
  if (!GetModuleFileNameW(nullptr, path, MAX_PATH)) return false;
  std::ifstream stream(std::filesystem::path(path), std::ios::binary | std::ios::ate);
  if (!stream || stream.tellg() != 34302536) return false;
  std::vector<unsigned char> bytes(34302536);
  stream.seekg(0);
  if (!stream.read(reinterpret_cast<char*>(bytes.data()), bytes.size())) return false;
  BCRYPT_ALG_HANDLE algorithm = nullptr;
  if (BCryptOpenAlgorithmProvider(&algorithm, BCRYPT_SHA256_ALGORITHM, nullptr, 0) < 0) return false;
  std::array<unsigned char, 32> digest = {};
  const auto status = BCryptHash(algorithm, nullptr, 0, bytes.data(), static_cast<ULONG>(bytes.size()),
                                 digest.data(), static_cast<ULONG>(digest.size()));
  BCryptCloseAlgorithmProvider(algorithm, 0);
  constexpr std::array<unsigned char, 32> expected = {
      0xaf,0x2f,0x5a,0x12,0x27,0x91,0x1d,0x8a,0xa0,0x6b,0x39,0x08,0xd6,0xbd,0x02,0x11,
      0x83,0x82,0x11,0xca,0xe1,0x4e,0xa9,0x10,0x99,0xcb,0x57,0xd0,0xdf,0x99,0x07,0x81};
  if (status < 0 || digest != expected) return false;
  image_base = reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr));
  const auto* dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(image_base);
  const auto* pe = reinterpret_cast<const IMAGE_NT_HEADERS64*>(image_base + dos->e_lfanew);
  if (dos->e_magic != IMAGE_DOS_SIGNATURE || pe->Signature != IMAGE_NT_SIGNATURE
      || pe->FileHeader.Machine != IMAGE_FILE_MACHINE_AMD64) return false;
  constexpr unsigned char signature[] = {
      0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x81,0xec,0xe0,0x00,0x00,0x00,0xf2,0x0f,0x10,
      0x22,0x4c,0x8b,0xc2,0xf3,0x0f,0x10,0x42,0x08,0x0f,0x28,0xeb,0x44,0x0f,0x29,0x94};
  constexpr unsigned char call[] = {0xe8,0xd8,0x28,0x00,0x00};
  constexpr unsigned char builder_signature[] = {
      0x40,0x55,0x53,0x56,0x57,0x41,0x54,0x48,0x8d,0xac,0x24,0xe0,0xfe,0xff,0xff,
      0x48,0x81,0xec,0x20,0x02,0x00,0x00,0x48,0x8b,0x19,0x48,0x8b,0xf9,0xf3,0x0f,0x10,0x25};
  if (std::memcmp(reinterpret_cast<void*>(image_base + 0x9621b0), signature, sizeof(signature)) != 0
      || std::memcmp(reinterpret_cast<void*>(image_base + 0x95f8d3), call, sizeof(call)) != 0
      || std::memcmp(reinterpret_cast<void*>(image_base + 0x95eba0), builder_signature, sizeof(builder_signature)) != 0) return false;
  size_t matches = 0;
  size_t builder_matches = 0;
  const auto* section = IMAGE_FIRST_SECTION(pe);
  for (unsigned i = 0; i < pe->FileHeader.NumberOfSections; ++i) {
    if (!(section[i].Characteristics & IMAGE_SCN_MEM_EXECUTE)) continue;
    const auto begin = image_base + section[i].VirtualAddress;
    const auto size = section[i].Misc.VirtualSize;
    if (size < sizeof(signature)) continue;
    for (size_t offset = 0; offset <= size - sizeof(signature); ++offset) {
      if (std::memcmp(reinterpret_cast<void*>(begin + offset), signature, sizeof(signature)) == 0) ++matches;
      if (std::memcmp(reinterpret_cast<void*>(begin + offset), builder_signature, sizeof(builder_signature)) == 0) ++builder_matches;
    }
  }
  return matches == 1 && builder_matches == 1;
}

inline bool ChangeHook(bool attach) {
  if (DetourTransactionBegin() != NO_ERROR) return false;
  std::vector<HANDLE> threads;
  bool ok = DetourUpdateThread(GetCurrentThread()) == NO_ERROR;
  const auto snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD, 0);
  THREADENTRY32 entry = {sizeof(entry)};
  if (snapshot == INVALID_HANDLE_VALUE || !Thread32First(snapshot, &entry)) ok = false;
  else do {
    if (entry.th32OwnerProcessID != GetCurrentProcessId() || entry.th32ThreadID == GetCurrentThreadId()) continue;
    const auto thread = OpenThread(THREAD_SUSPEND_RESUME | THREAD_GET_CONTEXT | THREAD_SET_CONTEXT | THREAD_QUERY_INFORMATION,
                                  FALSE, entry.th32ThreadID);
    if (!thread) { ok = false; break; }
    threads.push_back(thread);
    if (DetourUpdateThread(thread) != NO_ERROR) { ok = false; break; }
  } while (Thread32Next(snapshot, &entry));
  if (snapshot != INVALID_HANDLE_VALUE) CloseHandle(snapshot);
  if (ok) ok = (attach ? DetourAttach(reinterpret_cast<void**>(&original), reinterpret_cast<void*>(Observe))
                       : DetourDetach(reinterpret_cast<void**>(&original), reinterpret_cast<void*>(Observe))) == NO_ERROR;
  if (ok) ok = (attach ? DetourAttach(reinterpret_cast<void**>(&original_builder), reinterpret_cast<void*>(Build))
                       : DetourDetach(reinterpret_cast<void**>(&original_builder), reinterpret_cast<void*>(Build))) == NO_ERROR;
  if (ok) ok = DetourTransactionCommit() == NO_ERROR;
  else DetourTransactionAbort();
  for (const auto thread : threads) CloseHandle(thread);
  return ok;
}

inline void Use(DWORD reason) {
  if (reason == DLL_PROCESS_ATTACH && !installed) {
    try {
      if (!SupportedImage()) {
        reshade::log::message(reshade::log::level::warning, "Enshrouded: unsupported executable; keeping the original LUT.");
        return;
      }
      original = reinterpret_cast<Mapper>(image_base + 0x9621b0);
      original_builder = reinterpret_cast<Builder>(image_base + 0x95eba0);
      completed.reserve(8);
      installed = ChangeHook(true);
      reshade::log::message(reshade::log::level::info, installed ? "Enshrouded: CPU LUT capture enabled." : "Enshrouded: CPU LUT hook failed.");
    } catch (...) {
      reshade::log::message(reshade::log::level::warning, "Enshrouded: CPU LUT initialization failed.");
    }
  } else if (reason == DLL_PROCESS_DETACH && installed) {
    if (ChangeHook(false)) installed = false;
  }
}
}  // namespace enshrouded::native_lut
