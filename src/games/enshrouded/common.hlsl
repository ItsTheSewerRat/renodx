#ifndef SRC_ENSHROUDED_COMMON_HLSL_
#define SRC_ENSHROUDED_COMMON_HLSL_

#include "./shared.h"
#include "../../shaders/tonemap/psychov/test30.hlsl"

// Reduce bloom on dark pixels. Inputs are exposed linear BT.709.
float GetBloomDarkPixelScale(float3 render, float3 bloom) {
  float mid_gray_bloomed = (0.18f + renodx::color::y::from::BT709(bloom)) / 0.18f;
  float scene_luminance = renodx::color::y::from::BT709(render) * mid_gray_bloomed;
  return smoothstep(0.0f, 0.36f, scene_luminance);
}

float GetSceneToneMapPeak() {
  float peak = RENODX_OUTPUT_ENCODING < 4.0f
      ? 1.0f : RENODX_PEAK_WHITE_NITS / max(RENODX_DIFFUSE_WHITE_NITS, 1.0f);
  if (RENODX_TONE_MAP_TYPE == 0.0f && RENODX_GAMMA_CORRECTION != 0.0f) {
    peak = renodx::color::correct::Gamma(peak, true, RENODX_GAMMA_CORRECTION == 1.0f ? 2.2f : 2.4f);
  }
  return peak;
}

// Limit color in the display gamut, preserving its hue and luminance where possible.
float3 LimitSceneColor(float3 color) {
  bool hdr = RENODX_OUTPUT_ENCODING >= 4.0f;
  if (hdr) color = renodx::color::bt2020::from::BT709(color);
  float peak = GetSceneToneMapPeak();
  float y = clamp(hdr ? renodx::color::y::from::BT2020(color)
                      : renodx::color::y::from::BT709(color), 0.0f, peak);
  float3 chroma = color - y.xxx;
  float scale = 1.0f;
  [unroll]
  for (int channel = 0; channel < 3; ++channel) {
    if (chroma[channel] > 0.000001f) scale = min(scale, (peak - y) / chroma[channel]);
    else if (chroma[channel] < -0.000001f) scale = min(scale, -y / chroma[channel]);
  }
  color = y.xxx + chroma * saturate(scale);
  return hdr ? renodx::color::bt709::from::BT2020(color) : color;
}

// Fit a copy into the SDR LUT; keep the full color for reconstruction.
float3 GetSceneLutInput(float3 color, float scale) {
  color /= scale;
  float y = saturate(renodx::color::y::from::BT709(color));
  return lerp(y.xxx, color, renodx::color::correct::ComputeGamutCompressionScale(color, y));
}

// Transfer the LUT's color change without discarding the HDR color outside it.
float3 ApplySceneLutGrade(float3 color, float3 lut_input, float3 graded, float scale) {
  if (RENODX_COLOR_GRADE_STRENGTH == 0.0f) return color;
  return LimitSceneColor(color + (graded - lut_input) * (scale * RENODX_COLOR_GRADE_STRENGTH));
}

// Tone map the linear scene before the game's color-grading LUT.
float3 ApplySceneToneMap(float3 untonemapped) {
  renodx::draw::Config config = renodx::draw::BuildConfig();
  if (RENODX_TONE_MAP_TYPE == 0.0f) return renodx::draw::ToneMapPass(untonemapped, config);
  if (RENODX_OUTPUT_ENCODING < 4.0f) config.peak_white_nits = config.diffuse_white_nits;
  float3 color = untonemapped * config.tone_map_exposure;
  if (all(color == 0.0f)) return 0.0f;
  float3 lms = mul(renodx::tonemap::psychov::PSYCHO30_BT709_TO_LMS_MAT, color);
  float3 anchor = mul(renodx::tonemap::psychov::PSYCHO30_BT709_TO_LMS_MAT, 0.18f.xxx);
  float purity = config.tone_map_saturation;
  // Adjust highlight color before the tone curve.
  float luminance = renodx::color::yf::from::LMS(lms);
  float neutral = renodx::color::yf::from::LMS(anchor);
  float position = saturate(log2(max(luminance, neutral) / neutral) / (2.75f * log2(10.0f)));
  float rolloff = position * position * position * mad(position, mad(6.0f, position, -15.0f), 10.0f);
  purity *= mad(-config.tone_map_blowout, rolloff, 1.0f);
  float highlight_rolloff = rolloff * rolloff * mad(0.5f, rolloff, 0.5f);
  purity *= mad(config.tone_map_highlight_saturation - 1.0f, highlight_rolloff * (2.0f / 3.0f), 1.0f);
  if (RENODX_GAMMA_CORRECTION != 0.0f) {
    float3 white = mul(renodx::tonemap::psychov::PSYCHO30_BT709_TO_LMS_MAT, 1.0f.xxx);
    lms = renodx::color::correct::GammaSafe(lms / white, false,
        RENODX_GAMMA_CORRECTION == 2.0f ? 2.4f : 2.2f) * white;
  }
  float flare = 0.10f * pow(config.tone_map_flare, 10.0f);
  if (flare > 0.0f) {
    float3 normalized = abs(lms) / anchor;
    float3 shadow_distance = saturate(1.0f - normalized);
    float3 shadow_weight = exp2(-normalized / shadow_distance);
    float3 exponent = mad(shadow_weight, flare / (normalized + flare), 1.0f);
    lms = renodx::math::CopySign(anchor * pow(normalized, exponent), lms);
  }
  color = mul(renodx::tonemap::psychov::PSYCHO30_LMS_TO_BT709_MAT, lms);
  return LimitSceneColor(renodx::tonemap::psychov::psychotm_test30(
      color, max(GetSceneToneMapPeak(), 0.181f), 1.0f,
      config.tone_map_highlights, config.tone_map_shadows, 1.0f, purity,
      1.0f, 100.0f, 1.0f, 1.0f, 0, config.tone_map_contrast * 1.25420332f,
      0.18f.xxx, 0.18f.xxx, 1.0f, RENODX_OUTPUT_ENCODING >= 4.0f ? 1 : 0,
      1.0f, 1.0f, renodx::tonemap::psychov::PSYCHO30_SOURCE_BOUNDARY_BT709));
}

// Match the original SDR hue and color loss while keeping HDR lightness.
float3 ApplySceneReferenceGrading(float3 mapped, float3 sdr_reference) {
  if (RENODX_TONE_MAP_TYPE == 0.0f
      || (RENODX_TONE_MAP_HUE_SHIFT == 0.0f && RENODX_PER_CHANNEL_BLOWOUT_RESTORATION == 0.0f)) return mapped;
  float3 perceptual = renodx::color::oklab::from::BT709(mapped);
  float3 reference = renodx::color::oklab::from::BT709(saturate(sdr_reference));
  float current_chroma = length(perceptual.yz);
  if (perceptual.x <= 0.000001f || current_chroma <= perceptual.x * 0.0000001f) return mapped;
  float reference_chroma = length(reference.yz);
  // Ignore hue in neutral colors and blend angles to avoid sudden color jumps.
  float hue_confidence = smoothstep(0.0001f, 0.001f,
      reference_chroma / max(reference.x, 0.000001f));
  if (RENODX_TONE_MAP_HUE_SHIFT != 0.0f && hue_confidence > 0.0f) {
    float angle = atan2(perceptual.y * reference.z - perceptual.z * reference.y,
                        dot(perceptual.yz, reference.yz)) * RENODX_TONE_MAP_HUE_SHIFT * hue_confidence;
    float sine, cosine;
    sincos(angle, sine, cosine);
    perceptual.yz = float2(perceptual.y * cosine - perceptual.z * sine,
                          perceptual.y * sine + perceptual.z * cosine);
  }
  // Match color loss without adding saturation.
  float target_chroma = min(current_chroma, reference_chroma * hue_confidence);
  perceptual.yz *= lerp(1.0f, target_chroma / current_chroma, RENODX_PER_CHANNEL_BLOWOUT_RESTORATION);
  return LimitSceneColor(renodx::color::bt709::from::OkLab(perceptual));
}

// Apply scene gamma here; UI shaders handle UI gamma separately.
float3 PrepareSceneForUIComposite(float3 color) {
  // PsychoV30 applies scene gamma before compression.
  if (RENODX_TONE_MAP_TYPE != 0.0f) return color;
  if (RENODX_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_2) {
    color = renodx::color::correct::GammaSafe(color, false, 2.2f);
  } else if (RENODX_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_4) {
    color = renodx::color::correct::GammaSafe(color, false, 2.4f);
  }

  return color;
}

#endif  // SRC_ENSHROUDED_COMMON_HLSL_
