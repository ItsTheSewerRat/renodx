# Optional full-resolution SSR and DoF

Both settings default off, use Vulkan graphics commands only, and require the
existing Frame Gen Support hooks. In-game frame generation may remain disabled.
Resolution means the effect's scene input resolution, not necessarily the display
resolution when upscaling is enabled. No game code or game settings are patched.

## SSR

`FullResolutionSSR` evaluates surface normals, roughness and initial coverage at
scene resolution, then traces one ray for each eligible scene pixel rather than
one per half-resolution pixel. Both native preparation variants are supported.
The depth input is the game's merged opaque/water depth before its downsample.

The hit-coordinate gather no longer adds the native 2x2 parity offset. Gather,
temporal color history and final resolve use full-resolution hit information.
The existing Improved SSR option still controls tracing/filtering quality.

This is full-resolution **tracing**, not a replacement of every native texture:
the game's coarse roughness mip filters and coverage history remain intact. This
preserves material-dependent reflection strength and diffusion. The native trace
continues to supply those buffers and a valid fallback. RT reflections take
priority when enabled. This does not turn SSR into off-screen ray tracing.

Implementation: `full_ssr.hpp`, `ssr/ssr_full_*.comp.slang`, and compile-time-only
branches in three existing SSR shaders. Private compute passes borrow the exact
native pipeline layout and preserve native dynamic constant-buffer bind batches.
They share GTAO's descriptor tracking and command-buffer resource retention.

## DoF (experimental)

`FullResolutionDoF` replays the desktop near/far split, one-component blur and
hexagonal blur passes into addon-owned scene-resolution color targets. The native
focus distances, circle-of-confusion calculation, sampling radius and color math
are preserved. The final native Apply pass samples the full-resolution composite.

Replays run only at a barrier after a native render pass has ended. They never
split an active pass or run between subpasses. The native chain continues in
parallel so unsupported layouts, missing dependencies or missing replay points
can fall back. The two-component and mobile families explicitly fall back; tiled
CoC statistics are not enlarged. Only the extracted fullscreen vertex program
and known fragment hashes are eligible.

Private descriptor sets preserve native dynamic UBO offsets by replacing set 3
inside the original Vulkan bind batches. Viewports, scissor rectangles, pipeline
and descriptor bindings are restored after replay. Images, descriptor tables and
pipelines remain alive for their recorded command buffers; caches are invalidated
when the corresponding native resources/layouts/pipelines are destroyed.

This path was implemented from extracted game shaders. A live DoF scene has not
yet been captured or visually verified, so it remains explicitly experimental.

## Validation and manual checks

- Build the `endfield` target with the existing **Release** configuration.
- Validate all six `ssr_full_*.spv` files with `spirv-val --target-env vulkan1.2`.
- Compare custom shader descriptor contracts against the native dumps; confirm
  that disabling the option leaves the existing SSR shader bytecode unchanged.
- Standalone GPU pipeline checks cover the six SSR passes and seventeen supported
  DoF fragment variants, including the native dynamic UBO descriptor types.
  Pipeline creation alone does not establish in-game rendering correctness.
- In Vulkan gameplay, enable Full Resolution SSR with RT off. Confirm the status
  reaches active, inspect thin reflected edges, and check both SSR quality modes,
  frame generation on/off, water, resolution changes and option toggling.
- In a blurred dialogue/photo-mode scene, enable Full Resolution DoF. Confirm the
  status reaches active, focus distances and blur radius remain unchanged, and
  foreground/background transitions gain detail without black output. Test menu
  transitions, resolution changes and toggling. Fallback must show native DoF.

Both options increase GPU work and memory use; native fallback passes are retained.
No in-game performance or visual improvement is claimed from the offline checks.

## First-enable hang candidate fix

SSR and DoF private targets are allocated with UNDEFINED initial state. Their
first transition is recorded on the active game command buffer instead of
implicitly submitting to ReShade's immediate queue. Discard transitions also
synchronize earlier readers/writers when cached targets are reused. The SSR
confidence input keeps its contents between preparation and tracing. SSR copies
native descriptor bind batches before taking the resource-tracker mutex, avoiding
nested acquisition of the frame-generation mutex.

This removes a documented immediate-queue deadlock hazard and a lock-order risk.
A reliable game stack was unavailable for the reported freeze; in-game confirmation
of the fix is still required. The allocation/reuse regression fixture exercises
actual extracted allocator/transition code with a simulated blocked immediate
queue, not the live game.
