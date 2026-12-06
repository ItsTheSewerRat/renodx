# Full-resolution GTAO (experimental Vulkan path)

Enable **Rendering Improvements > Full Resolution GTAO (Vulkan)**. Off by default and independent of Original/Improved GTAO. Requires RenoDX Frame Gen Support hooks; in-game frame generation may be off. DX11 is unchanged.

The native EC406FCE depth preparation, 902C57D5/02D76FA7 main, AC758574 temporal, A7971E21/55164654 blur, and 364E63F8 resolve identify the supported chain. Full scene depth drives an addon-owned five-level linear-depth pyramid. AO, visibility edges, temporal history and blur targets use scene resolution. The final output goes into the game's existing full-resolution AO target without its half-resolution upscale filter.

Resources and pipelines are cached. Descriptor sets are immutable until their command list resets; recorded commands retain referenced textures. Native constant-buffer sets and their Vulkan dynamic offsets are replayed unchanged. Shader texture dimensions supply the new sampling scale; game temporal reset controls remain in use. Recreated native histories and toggle changes invalidate addon histories. Unknown/missing inputs retain the native chain. The half-resolution chain remains available as fallback, so the first implementation also pays its GPU cost.

The custom pipelines borrow the actual RenoDX-augmented native pipeline layout and its existing settings push-constant range, including the range's stage visibility. They do not reconstruct dynamic constant-buffer descriptor types through the generic API. Extra injected descriptor sets are supported. If a stage cannot run, the overlay retains the original failure reason and the log names that stage; later stages no longer overwrite it with an incomplete-chain message.

Validation: Release target endfield; seven new SPIR-V modules validated for Vulkan 1.2 and accepted as compute pipelines by the RTX 5080 driver. Five existing shader binaries are byte-identical with full-resolution specialization disabled. No game memory/code patches, CPU image readback, or changes to the RT prototype.

Runtime acceptance still required after restart: enable the toggle in gameplay, verify ReShade.log reports `Endfield GTAO: full-resolution chain active at WxH`, compare on/off at a stationary camera, pan, teleport and change render resolution. Check both Original and Improved GTAO and the Disable AO control. Measure GPU frame time; four times the AO pixels does not imply four times total frame cost.
