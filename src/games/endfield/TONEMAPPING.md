# Endfield tone mapping

Modes are Vanilla, Vanilla Extended and PsychoV35. Old V31 slot 2 selects V35;
old V35 slot 3 is migrated to 2.

## Addon-owned LUT

Builders E49A4F8C (Vulkan) and B0D85D93 (DX11) capture graded AP1 into RGBA32F
immediately before the native curve. They also finish the ordinary game LUT.
An addon compute pass finishes the cached entries with current settings. Vulkan
submits this work on the builder's graphics queue during a later submission;
DX11 runs it at presentation. Both paths call EndfieldFinishLut.
The replacement preserves the game's grid and floating-point output format.
Scene shaders sample only the finished LUT. No game-code patch or LUT readback.

Order: native grading -> selected tone curve -> native 0.93 AP1 saturation ->
native AP1/BT.709 conversion -> scene LUT sample -> Scene Grading blend ->
optional color correction and HDR output limiting.

Vanilla retains its fitted ACES curve, bright-color normalization and SDR
clipping. Vanilla Extended retains its curve/MB construction and later Neutwo
shoulder. V35 replaces the native curve and has no second smooth shoulder.

## Controls

V35 Exposure, Highlights, Shadows, Contrast and Saturation use internal
parameters. Highlights uses the full 0..2 internal range. Contrast is direct
above neutral; below neutral it uses 1/(2-control), reaching 0.5 at slider zero
without an inactive slider segment. Lower direct values produced nonfinite
colors in the numeric stress test. Both controls are neutral at slider 50.
Highlight Saturation/Blowout modulate internal purity with brightness masks;
Flare retains the anchored input adapter. Neutral purity remains 1.
Reference: input gray 0.26545990, output gray 0.18, cone 1.35304150, AP1 source,
BT.2020 target, human-gamut conditioning. Shadows guards the logarithmic domain.

Scene Grading replaces the split LUT controls: 100 returns the LUT unchanged;
0 bypasses the combined LUT; intermediate values blend in RGB. This affects
both game grading and the tone curve. Range is clamped to 0..100. Vanilla
always uses the full LUT. Vanilla Extended's other live grading is unchanged.

After initial capture, mode, V35 grading and brightness changes regenerate on
a following frame without relogging. Game LUT rebuilds refresh the cache.
Vulkan uses immutable descriptor sets per view/layout. Presentation snapshots
settings; it may run on a separate FG queue. Regeneration runs under the game
queue's submission lock, after a nonblocking event/timestamp check confirms
initial cache completion. Changed timestamps also detect reused builder
commands. Unchanged cache/settings do not regenerate. DX11 restores the previous
pixel UAV. Cache/output barriers order writes/reads; resources retire behind a
queue fence.
CPU capture adds LUT selection, regeneration and resource tracking counters.

Both correction methods default to 100/75 Hue Shift/Per Channel Blowout for
Vanilla Extended and 100/45 for PsychoV35. Vanilla uses 0/0. Grading preset
buttons and Reset apply those values. Auto Correction Defaults, off by default,
also applies them when changing the tonemapper or correction method. With it
off, selector changes only update reset targets and preserve manual values.
Loading a saved settings slot preserves its stored grade.

## Validation

Build target: endfield, clang-x64-release. Regenerate the 17 native DX11
UberPost payloads after common shader edits; preserve signatures and verify
manifest reconstruction. Validate all SPIR-V modules.
The standalone WARP test compares an independent old DX11 instruction sequence
against regeneration at the AP1 cache boundary: 307,200 samples, all three
modes and control extremes, all finite and identical FP16 output channels.

Runtime acceptance remains pending: both APIs, mode/slider changes, map/grade
changes, menus/cutscenes, FG on/off, steady-state performance and stability.
Math equivalence at the cache boundary is not full in-game validation.

The first owned-LUT candidate (0.2026.1127.1923) failed in-game with a black
screen and VK_ERROR_DEVICE_LOST. Its DX11 t15/u1 metadata also entered Vulkan
set 0. Excluding that metadata preserves the game's native descriptor layouts;
Vulkan addon views remain in set 4. An isolated real Vulkan/ReShade layout test
reproduced the unwanted bindings in that candidate and verified their absence
after the fix for empty, nonconflicting and conflicting native set-0 layouts.
Set-4 allocation also passes. No GPU draw or game recovery is proven by that
layout-only test; a fresh game launch with the corrected build is still needed.

The layout-only fix (0.2026.1127.1936) still produced black gameplay, without
the previous device-loss errors in the supplied run. Scene LUT selection used
GetBoundResourceView, which does not resolve regular Vulkan descriptor sets.
A null view made the custom binding callback skip the scene draw. LUT selection
now uses Endfield's existing descriptor-aware texture tracker, including LUT
textures that are only sampled. An isolated Vulkan/ReShade test verifies initial
binding, descriptor overwrite and descriptor copy, with the old pushed-only
query returning null in all three cases and the corrected lookup returning the
expected view. Missing views now log once per device in normal Release builds.
This checks binding resolution; gameplay and live regeneration remain unverified.

The next in-game check found the scene LUT entry but no completed capture or
submitted builder command list. Capture now follows the cache view that was
actually bound: Vulkan commits that record at render-pass end, and DX11 commits
it after the draw while restoring its pixel UAV. Neither path re-resolves the
render target after the draw. Command tracking is created lazily when needed.

An isolated Vulkan/ReShade test exercises the production cache-binding plan,
render-pass-end callback, submission and regeneration, then reads GPU output.
Vanilla, Vanilla Extended and V35 produce distinct values. V35 Exposure,
Contrast and Highlights each change those values, and the production scene
texture selector returns the finished LUT. This test supplies known AP1 cache
data. Build 0.2026.1127.2013 logged no captured/submitted builder during startup;
that one-shot warning does not establish the later gameplay capture state.

The standalone test now also draws the original E49A4F8C SPIR-V through native
Vulkan pipeline creation and draw calls, allowing the production replacement
callbacks to capture the cache themselves. Both direct and indexed draws pass
capture, submission, regeneration and GPU readback for the three modes and V35
Exposure/Contrast/Highlights. Temporary pass/callback counters and the startup
stale-LUT warning have been removed from the Release addon. Allocation and
binding failure reporting remains enabled.

The user confirmed live switching/grading works with FG disabled and breaks
again when FG is enabled. The standalone native Vulkan/ReShade test reproduces
this with separate rendering/presentation queues: the old presentation callback
rejects the FG queue and leaves the previous LUT active. ReShade can also choose
the FG queue as its primary queue, so selecting that queue is insufficient.
The fix runs regeneration from the builder queue's submission callback and
polls GPU completion instead of assuming the submitted builder has executed.
Build 0.2026.1127.2056 passes the isolated test covering native builder execution, all three modes, V35
Exposure/Contrast/Highlights, queue switching, deferred initial capture and
builder command reuse. The user confirmed live updates work with in-game FG
enabled on build 0.2026.1127.2056.

DX11 LUT bindings use native draw-scoped PS t15 / OM u1 bindings with restoration.
The shared DX11 injection layout only supplies constants and has no custom-view
push locations; using shader.views for these LUTs caused replacement draws to
be skipped. Extracted production callbacks pass a native D3D11 WARP binding and
restoration test. In-game acceptance: restart in DX11, confirm the login and scene
render, then switch all three tonemappers and adjust V35 grading live. This
runtime check remains pending; Vulkan retains its existing descriptor path.

DX11 inventory blur also consumes the LUT in compute shader 540B0980. It reads
the game's LUT from CS t1 and must receive the selected LUT at CS t15, separately
from the pixel-stage bindings. Omitting this consumer left the 160x90 inventory
blur input entirely black in the captured frame. A native D3D11 WARP dispatch
test reproduces the unbound black result and verifies nonzero output plus CS/PS
binding restoration with the compute binding installed. In-game confirmation of
the fix remains pending.
