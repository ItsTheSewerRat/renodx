#include <cassert>
#include <iostream>

#include "../frame_generation_state.hpp"

int main() {
  using namespace endfield::frame_generation;
  PresentationState state;
  // Merely recording the next frame must not change the current frame's route.
  state.Record(1u, {10u, 100u, OutputContent::PQ});
  assert(!state.Consume(100u).has_value());
  state.Submit(1u);
  state.Record(2u, {20u, 100u, OutputContent::WORKING_COLOR});
  assert(state.Consume(100u) == OutputContent::PQ);
  assert(!state.Consume(100u).has_value());
  state.Submit(2u);
  assert(state.Consume(100u) == OutputContent::WORKING_COLOR);

  // Submit order, not recording order, owns the last write. Reusable recordings
  // are replayed on each submission, including a later presentation cycle.
  state.Submit(2u);
  state.Submit(1u);
  assert(state.Consume(100u) == OutputContent::PQ);
  state.Submit(2u);
  assert(state.Consume(100u) == OutputContent::WORKING_COLOR);

  // Unknown/partial writes invalidate prior full-copy evidence.
  state.Record(3u, {10u, 100u, OutputContent::PQ});
  state.Record(3u, {30u, 100u, OutputContent::UNKNOWN});
  state.Submit(3u);
  assert(state.Consume(100u) == OutputContent::UNKNOWN);

  // Secondary work is replayed at the point of execution within the primary.
  state.Record(4u, {10u, 101u, OutputContent::PQ});
  state.ExecuteSecondary(5u, 4u);
  state.Record(5u, {20u, 101u, OutputContent::WORKING_COLOR});
  state.Submit(5u);
  assert(state.Consume(101u) == OutputContent::WORKING_COLOR);
  state.recordings.erase(5u);
  state.Submit(5u);
  assert(!state.Consume(101u).has_value());

  // Mode transitions discard both submitted evidence and unsubmitted recordings.
  state.Submit(1u);
  state.SetGeneration(1u);
  state.Submit(1u);
  assert(!state.Consume(100u).has_value());
  state.Record(1u, {10u, 100u, OutputContent::PQ});
  state.SetGeneration(1u);
  state.Submit(1u);
  assert(state.Consume(100u) == OutputContent::PQ);

  // Destruction must not resurrect an older write or authorize a reused handle.
  state.Record(6u, {10u, 100u, OutputContent::PQ});
  state.Record(6u, {20u, 100u, OutputContent::WORKING_COLOR});
  state.ForgetResource(20u);
  state.Submit(6u);
  assert(state.Consume(100u) == OutputContent::UNKNOWN);
  state.Submit(1u);
  state.ForgetResource(100u);
  assert(!state.Consume(100u).has_value());
  state.Submit(1u);
  assert(state.Consume(100u) == OutputContent::UNKNOWN);

  // One transient frame failure is retried at the next successful acquisition.
  ImageFrameState image;
  image.failed = true;
  image.encoded = true;
  image.drawn = true;
  image.BeginFrame();
  assert(!image.failed && !image.encoded && !image.drawn);
  std::cout << "Endfield FG presentation/recovery tests passed\n";
}
