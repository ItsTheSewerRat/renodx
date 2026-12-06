# Endfield Vulkan HDR frame-generation boundary

Build `endfield` in Release (`cmake --build build --config Release --target endfield`).
Inspect `build/Release/renodx-endfield.addon64` and the generated shader embeds in
`build/endfield.include/embed`. HDR encoding runs before the application's
color-attachment-to-present barrier. The existing RenoDX tracker restores graphics
state; one native graphics descriptor-bind hook preserves the dynamic offsets
missing from ReShade API 18 events. ReShade early loading remains required.

In an x64 developer shell, run the CPU-only descriptor restoration test:

```bat
cl /nologo /std:c++20 /EHsc /O2 /I external/reshade src/games/endfield/tests/frame_generation_bindings_test.cpp /Fe:build/frame_generation_bindings_test.exe /Fo:build/frame_generation_bindings_test.obj
build\frame_generation_bindings_test.exe
```

Compare against the previous build in the same reproducible Vulkan scene with
identical HDR and DLSS FG settings. Check moving edges, UI, camera cuts, menus,
and swapchain recreation, then repeat with FG disabled. Check `ReShade.log` for
`barrier.output_*` or `barrier.graphics_bindings_incomplete` failures.
Build success does not establish artifact removal; this change still needs
in-game comparison on an affected system.
