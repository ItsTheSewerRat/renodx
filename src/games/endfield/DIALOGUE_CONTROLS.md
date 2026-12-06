# Dialogue controls

UI Controls > Dialogue / Story Controls contains independent hide switches for
Top Background, Bottom Background, and Speaker Name and Lines. Defaults preserve
all three. Existing Log/Hide UI/Auto/Skip hover controls are unchanged.

The shared sprite shader matches the dialogue gradient's atlas footprint using
UV derivatives and screen layout instead of fixed atlas coordinates. Name and
side-line masking uses the captured speaker band, gated by a recent GPU dialogue
fade observation in a dedicated slot of the existing HUD observation buffer.
The three settings occupy spare bits 19-21 of hud_button_hidden_mask, preserving
the 256-byte injection ABI. No game-state or executable modification is involved.

Validation: Vulkan DevKit captured Kay dialogue at 2560x1440. Live tests proved
fade removal, speaker/line removal with subtitles intact, and name-only masking
with fades retained. Experimental probes were unloaded and the previous live
shader directory restored. Production uses a separate observation slot; the live
probe used an existing slot because the loaded addon has the old allocation.
Vulkan UI SPIR-V validation and the normal Release endfield target must pass.
DX11 shares the helpers and compiles, but has not been visually tested here.

After restarting with the addon, test each switch independently and together,
close dialogue and open menus, then repeat at another aspect ratio and in DX11.
Check long/localized speaker names, subtitle wrapping, fade-in/out, and story
choices. Alternate dialogue layouts may need additional capture-based matching.

## Teleport HUD regression

A post-teleport capture identified minimap overlay PS 0x232941F1 (VS 0xD921EB87)
interleaved after the recognized 900x900 minimap. It was absent from the HUD shader
list, causing ObserveHudDraw to clear hud_target before subsequent minimap icons,
quest text, and buttons. Register its native-preserving replacement and classify
it as HUD. It cannot authorize HUD by itself; the minimap/target guards remain.
A CPU fixture using the actual before/after ObserveHudDraw functions reproduces
the reset and verifies retention, unknown-shader reset, and target-change reset.
Manual acceptance: hide individual HUD groups, teleport, verify they remain hidden;
open menus and dialogue and check their visibility; repeat with FG on/off.
