#ifndef SRC_ENSHROUDED_COMMON_HLSL_
#define SRC_ENSHROUDED_COMMON_HLSL_

#include "./shared.h"

// Reconstruct the native grade in scene-linear space before display mapping.
float3 HDRGRADE(float3 untonemapped, float3 graded_sdr, float3 neutral_sdr) {
  renodx::draw::Config config = renodx::draw::BuildConfig();
  float3 untonemapped_graded = renodx::draw::ComputeUntonemappedGraded(
      untonemapped,
      graded_sdr,
      neutral_sdr,
      config);
  return renodx::draw::ToneMapPass(untonemapped_graded, config);
}

#endif  // SRC_ENSHROUDED_COMMON_HLSL_
