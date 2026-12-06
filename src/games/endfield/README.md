# Arknights: Endfield for Vulkan

The Vulkan addon provides HDR output, live tonemapping and color grading, HUD controls, frame generation support, and optional full-resolution GTAO, SSR and depth of field.

Initialize the recursive submodules and install the repository shader tools. Generate ReShade’s Vulkan headers with the GenerateGladSources target in external/reshade/deps/glad.vcxproj. Configure with cmake --preset clang-x64, then build with cmake --build --preset clang-x64-release --target endfield.
