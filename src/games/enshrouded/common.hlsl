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

// Compensate scene color for the final UI EOTF before encoded UI composition.
float3 PrepareSceneForUIComposite(float3 color) {
  if (RENODX_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_2) {
    color = renodx::color::correct::GammaSafe(color, false, 2.2f);
  } else if (RENODX_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_4) {
    color = renodx::color::correct::GammaSafe(color, false, 2.4f);
  }

  if (RENODX_SWAP_CHAIN_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_2) {
    color = renodx::color::correct::GammaSafe(color, true, 2.2f);
  } else if (RENODX_SWAP_CHAIN_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_4) {
    color = renodx::color::correct::GammaSafe(color, true, 2.4f);
  }

  return color;
}

#endif  // SRC_ENSHROUDED_COMMON_HLSL_
