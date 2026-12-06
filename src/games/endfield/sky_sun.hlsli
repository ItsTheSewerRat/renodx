#ifndef ENDFIELD_SKY_SUN_HLSLI
#define ENDFIELD_SKY_SUN_HLSLI

#include "./shared.h"

float3 ApplyHDRSun(float3 sun) {
  if (SUN_INTENSITY <= 0.5f) return min(sun, 3.f.xxx);
  // Follow the native sun profile instead of imposing a fixed angular disk.
  // Restore the full old 50x gain in the bright sun, with a soft transition
  // over two stops above the native cap. Both ends have continuous slope.
  // One RGB scale preserves the native hue; dim sky/glow stays unchanged.
  float peak = max(sun.r, max(sun.g, sun.b));
  float shoulder = smoothstep(3.f, 12.f, peak);
  return sun * (1.f + 49.f * shoulder);
}

#endif
