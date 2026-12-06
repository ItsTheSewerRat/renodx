#pragma once

#include <algorithm>
#include <array>
#include <atomic>
#include <cassert>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <mutex>
#include <shared_mutex>

namespace endfield::performance {

enum class Metric : size_t {
  PRESENT,
  HUD_INPUT,
  UI_CLASSIFY,
  HUD_OBSERVE,
  HUD_VISIBILITY,
  UI_CLIPPING,
  LATENCY_OPACITY,
  HUD_TEXTURES,
  HUD_NOTIFICATIONS,
  VFX_DESCRIPTORS,
  VFX_DISCOVERY,
  VFX_READBACK,
  VFX_DRAW,
  HDR_TARGET,
  RESHADE_UNIFORMS,
  RESHADE_EFFECTS,
  FPS_CONTROL,
  FPS_UNLOCK,
  FG_DESCRIPTORS,
  FG_TAGS,
  FG_DRAW,
  FG_PIPELINE,
  FG_ACQUIRE,
  FG_BARRIERS,
  FG_ENCODE,
  FG_COPY,
  FG_COMMANDS,
  FG_RENDER_PASS,
  FG_PRESENT,
  FG_LIFECYCLE,
  OVERLAY,
  LUT_BINDINGS,
  LUT_REBUILD,
  LUT_TRACKING,
  RT_CAPTURE,
  RT_DECODE,
  RT_SCENE,
  RT_TRACE,
  RT_DENOISE,
  RT_RESOLVE,
  RT_BUILD,
  RT_RETIRE,
  RT_CACHE,
  RT_LOCK_WAIT,
  RT_BINDINGS,
  RT_BUILD_SUBMIT,
  RT_CAPTURE_RELEASE,
  RT_CAPTURE_IMAGES,
  RT_READBACK_UNMAP,
  RT_READBACK_DESTROY,
  RT_READBACK_FREE,
  RT_CAPTURE_QUEUE,
  RT_CAPTURE_STATE,
  RT_CAPTURE_INPUTS,
  RT_CAPTURE_CONSTANTS,
  RT_CAPTURE_DEDUP,
  RT_CONSTANT_READ,
  COUNT,
};

static constexpr std::array<const char*, static_cast<size_t>(Metric::COUNT)> NAMES = {
    "Present / settings", "HUD input / hover", "UI draw classification",
    "HUD draw detection", "HUD visibility", "UID / latency clipping",
    "Latency bar opacity", "HUD texture tracking", "HUD notification bindings",
    "VFX descriptor tracking", "VFX texture discovery", "VFX readback",
    "VFX draw replacement", "HDR target selection", "ReShade resolution uniforms",
    "ReShade effects submission", "FPS controls", "FPS unlock / game settings",
    "FG descriptor tracking", "FG tag adaptation", "FG draw preparation",
    "FG pipeline creation", "FG image acquisition", "FG barrier handling",
    "FG HDR encoding submission", "FG copy classification", "FG command tracking",
    "FG render-pass tracking", "FG presentation routing", "FG setup / cleanup",
    "Addon overlay",
    "LUT texture selection", "LUT regeneration", "LUT resource tracking",
    "RT geometry capture", "RT mesh decoding", "RT scene maintenance",
    "RT trace submission", "REBLUR submission", "RT reflection resolve",
    "RT acceleration structure build", "RT resource retirement", "RT geometry cache lookup",
    "RT lock waits", "RT native binding snapshot", "RT build queue submission", "RT capture release",
    "RT capture image destruction", "RT readback unmapping", "RT readback buffer destruction", "RT readback memory release",
    "RT capture allocation / reuse", "RT capture pipeline state", "RT capture input bindings",
    "RT capture constant snapshots", "RT capture duplicate lookup",
    "RT mapped constant reads",
};

struct Sample {
  uint64_t calls = 0;
  uint64_t self_ns = 0;
  uint64_t inclusive_ns = 0;
  uint64_t max_self_ns = 0;
  uint64_t max_inclusive_ns = 0;

  void Add(const Sample& other) {
    calls += other.calls;
    self_ns += other.self_ns;
    inclusive_ns += other.inclusive_ns;
    max_self_ns = std::max(max_self_ns, other.max_self_ns);
    max_inclusive_ns = std::max(max_inclusive_ns, other.max_inclusive_ns);
  }
};

using Samples = std::array<Sample, NAMES.size()>;

struct alignas(64) ThreadSamples {
  std::shared_mutex mutex;
  uint64_t epoch = 0;
  Samples samples = {};
};

// Fixed storage avoids allocations in render callbacks. Unusually large thread
// counts share the final shard safely; normal render threads have separate locks.
static std::array<ThreadSamples, 64> threads;
static std::atomic_size_t next_thread = 0;
static std::atomic_uint64_t next_epoch = 1;
static std::atomic_uint64_t active_epoch = 0;

template <typename Clock = std::chrono::steady_clock>
class Timer {
 public:
  explicit Timer(Metric metric) : metric_(metric), epoch_(active_epoch.load(std::memory_order_relaxed)) {
    if (epoch_ == 0) return;
    start_ = Clock::now();
    parent_ = current_;
    account_to_parent_ = parent_ != nullptr && !parent_->paused_;
    current_ = this;
  }

  Timer(const Timer&) = delete;
  Timer& operator=(const Timer&) = delete;
  ~Timer() { Finish(); }

  void Pause() {
    if (epoch_ == 0 || paused_) return;
    pause_start_ = Clock::now();
    paused_ = true;
  }

  void Resume() {
    if (epoch_ == 0 || !paused_) return;
    excluded_ns_ += std::chrono::duration_cast<std::chrono::nanoseconds>(Clock::now() - pause_start_).count();
    paused_ = false;
  }

  void Finish() {
    if (epoch_ == 0) return;
    const auto end = Clock::now();
    assert(current_ == this);
    current_ = parent_;
    const auto elapsed = static_cast<uint64_t>(std::chrono::duration_cast<std::chrono::nanoseconds>(end - start_).count());
    if (paused_) {
      excluded_ns_ += std::chrono::duration_cast<std::chrono::nanoseconds>(end - pause_start_).count();
    }
    const auto epoch = epoch_;
    epoch_ = 0;
    if (active_epoch.load(std::memory_order_relaxed) == epoch) {
      const auto inclusive = elapsed - std::min(elapsed, excluded_ns_);
      const auto self = inclusive - std::min(inclusive, children_ns_);
      static thread_local const size_t thread_index = std::min(
          next_thread.fetch_add(1, std::memory_order_relaxed), threads.size() - 1);
      auto& thread = threads[thread_index];
      const std::unique_lock lock(thread.mutex);
      // Reset/stop must also discard callbacks that were already in flight.
      if (active_epoch.load(std::memory_order_relaxed) == epoch) {
        if (thread.epoch != epoch) {
          thread.epoch = epoch;
          thread.samples = {};
        }
        thread.samples[static_cast<size_t>(metric_)].Add({
            .calls = 1,
            .self_ns = self,
            .inclusive_ns = inclusive,
            .max_self_ns = self,
            .max_inclusive_ns = inclusive,
        });
      }
    }
    if (account_to_parent_) {
      // The parent's self time must also exclude the child's collection/lock
      // cost. Taking this timestamp after releasing the shard avoids charging
      // profiler bookkeeping to the caller being measured.
      parent_->children_ns_ += static_cast<uint64_t>(
          std::chrono::duration_cast<std::chrono::nanoseconds>(Clock::now() - start_).count());
    }
  }

 private:
  inline static thread_local Timer* current_ = nullptr;
  Metric metric_;
  uint64_t epoch_ = 0;
  Timer* parent_ = nullptr;
  typename Clock::time_point start_;
  typename Clock::time_point pause_start_;
  uint64_t children_ns_ = 0;
  uint64_t excluded_ns_ = 0;
  bool account_to_parent_ = false;
  bool paused_ = false;
};

using Scope = Timer<>;

// UI-thread owner. Capturing continues while the overlay is closed; draining
// happens only on the UI thread, at most once per second unless stopped.
struct Capture {
  bool running = false;
  uint64_t epoch = 0;
  Samples total = {};
  Samples recent = {};
  double seconds = 0.;
  double recent_seconds = 0.;
  std::chrono::steady_clock::time_point start;
  std::chrono::steady_clock::time_point last_update;

  void Reset(bool enable) {
    active_epoch.store(0, std::memory_order_relaxed);
    running = enable;
    total = {};
    recent = {};
    seconds = recent_seconds = 0.;
    start = last_update = std::chrono::steady_clock::now();
    epoch = next_epoch.fetch_add(1, std::memory_order_relaxed);
    if (enable) {
      active_epoch.store(epoch, std::memory_order_relaxed);
    }
  }

  void Update(bool force = false) {
    if (epoch == 0 || (!running && !force)) return;
    const auto now = std::chrono::steady_clock::now();
    const auto interval = std::chrono::duration<double>(now - last_update).count();
    if (!force && interval < 1.) return;
    recent = {};
    for (auto& thread : threads) {
      const std::unique_lock lock(thread.mutex);
      if (thread.epoch != epoch) continue;
      for (size_t index = 0; index < recent.size(); ++index) {
        recent[index].Add(thread.samples[index]);
      }
      thread.samples = {};
    }
    for (size_t index = 0; index < total.size(); ++index) {
      total[index].Add(recent[index]);
    }
    seconds = std::chrono::duration<double>(now - start).count();
    recent_seconds = interval;
    last_update = now;
  }

  void Stop() {
    active_epoch.store(0, std::memory_order_relaxed);
    Update(true);
    running = false;
  }
};

}  // namespace endfield::performance
