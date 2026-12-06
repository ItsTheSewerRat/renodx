#include "../performance.hpp"

#include <iostream>
#include <thread>
#include <vector>

namespace {
struct Clock {
  using time_point = std::chrono::time_point<Clock, std::chrono::nanoseconds>;
  static inline int64_t ticks = 0;
  static inline unsigned reads = 0;
  static inline int64_t read_cost = 0;
  static time_point now() {
    ++reads;
    const auto result = time_point(std::chrono::nanoseconds(ticks));
    ticks += read_cost;
    return result;
  }
};
}  // namespace

int main() {
  using namespace endfield::performance;
  Capture capture;
  {
    Timer<Clock> disabled(Metric::PRESENT);
    disabled.Pause();
    disabled.Resume();
  }
  assert(Clock::reads == 0);

  capture.Reset(true);
  {
    Timer<Clock> parent(Metric::PRESENT);
    Clock::ticks = 10;
    {
      Timer<Clock> child(Metric::HUD_INPUT);
      Clock::ticks = 30;
    }
    Clock::ticks = 50;
    parent.Finish();
    parent.Finish();
  }
  capture.Stop();
  assert(capture.total[0].calls == 1);
  assert(capture.total[0].self_ns == 30);
  assert(capture.total[0].inclusive_ns == 50);
  assert(capture.total[1].calls == 1 && capture.total[1].self_ns == 20);

  capture.Reset(true);
  Clock::ticks = 0;
  {
    Timer<Clock> parent(Metric::PRESENT);
    Clock::ticks = 10;
    parent.Pause();
    {
      Timer<Clock> reentrant(Metric::HUD_INPUT);
      Clock::ticks = 30;
    }
    Clock::ticks = 40;
    parent.Resume();
    Clock::ticks = 50;
  }
  capture.Stop();
  assert(capture.total[0].self_ns == 20 && capture.total[0].inclusive_ns == 20);
  assert(capture.total[1].self_ns == 20);

  // Simulate nonzero timer cost. Collection after a child's end timestamp
  // belongs to profiling, rather than the parent's measured self time.
  capture.Reset(true);
  Clock::ticks = 0;
  Clock::read_cost = 1;
  {
    Timer<Clock> parent(Metric::PRESENT);
    Clock::ticks = 10;
    {
      Timer<Clock> child(Metric::HUD_INPUT);
      Clock::ticks = 20;
    }
    Clock::ticks = 30;
  }
  Clock::read_cost = 0;
  capture.Stop();
  assert(capture.total[0].self_ns == 19);
  assert(capture.total[0].inclusive_ns == 30);
  assert(capture.total[1].self_ns == 10);

  capture.Reset(true);
  {
    Timer<Clock> obsolete(Metric::PRESENT);
    capture.Reset(true);
    {
      Timer<Clock> current(Metric::HUD_INPUT);
      Clock::ticks += 5;
    }
  }
  capture.Stop();
  assert(capture.total[0].calls == 0 && capture.total[1].calls == 1);
  capture.Reset(true);
  {
    Timer<Clock> unfinished(Metric::PRESENT);
    capture.Stop();
  }
  assert(capture.total[0].calls == 0);

  // More workers than shards exercise the shared overflow shard while the UI drains.
  capture.Reset(true);
  std::atomic_uint finished = 0;
  std::vector<std::thread> workers;
  for (unsigned worker = 0; worker < 72; ++worker) {
    workers.emplace_back([&] {
      for (unsigned call = 0; call < 2000; ++call) {
        Scope scope(Metric::UI_CLASSIFY);
      }
      finished.fetch_add(1);
    });
  }
  while (finished.load() < workers.size()) {
    capture.Update(true);
    std::this_thread::yield();
  }
  for (auto& worker : workers) worker.join();
  capture.Stop();
  const auto& sample = capture.total[static_cast<size_t>(Metric::UI_CLASSIFY)];
  assert(sample.calls == 72 * 2000);
  assert(sample.self_ns == sample.inclusive_ns);
  assert(sample.max_self_ns == sample.max_inclusive_ns);
  assert(sample.max_self_ns <= sample.self_ns);
  assert(capture.seconds > 0.);
  const auto stopped_calls = sample.calls;
  { Scope disabled(Metric::UI_CLASSIFY); }
  capture.Update();
  assert(sample.calls == stopped_calls);
  std::cout << "Performance capture: disabled, nesting, forwarded calls, reset, stop and concurrent draining passed.\n";
}
