#ifndef SRC_ENSHROUDED_COMMON_HLSL_
#define SRC_ENSHROUDED_COMMON_HLSL_
#include "./shared.h"
#include "./psychov31.hlsli"

// Reduce bloom on dark pixels. Inputs are exposed linear BT.709.
float GetBloomDarkPixelScale(float3 render, float3 bloom) {
  float mid_gray_bloomed = (0.18f + renodx::color::y::from::BT709(bloom)) / 0.18f;
  float scene_luminance = renodx::color::y::from::BT709(render) * mid_gray_bloomed;
  return lerp(saturate(CUSTOM_BLOOM_BLACK_RETENTION), 1.0f, smoothstep(0.0f, 0.36f, scene_luminance));
}

float GetSceneToneMapPeak() {
  return RENODX_PEAK_WHITE_NITS / max(RENODX_DIFFUSE_WHITE_NITS, 1.0f);
}

// Limit color in the display gamut, preserving its hue and luminance where possible.
float3 LimitSceneColor(float3 color) {
  if (RENODX_IS_HDR) color = renodx::color::bt2020::from::BT709(color);
  float peak = GetSceneToneMapPeak();
  float y = clamp(RENODX_IS_HDR ? renodx::color::y::from::BT2020(color)
                              : renodx::color::y::from::BT709(color), 0.0f, peak);
  float3 chroma = color - y.xxx;
  float scale = 1.0f;
  [unroll]
  for (int channel = 0; channel < 3; ++channel) {
    if (chroma[channel] > 0.000001f) scale = min(scale, (peak - y) / chroma[channel]);
    else if (chroma[channel] < -0.000001f) scale = min(scale, -y / chroma[channel]);
  }
  color = y.xxx + chroma * saturate(scale);
  if (RENODX_GAMMA_CORRECTION != 0.0f && y > 0.0f && y < 1.0f) {
    float luminance_scale = renodx::color::correct::Gamma(y, false, 2.2f) / y;
    color *= min(luminance_scale, peak / renodx::math::Max(color));
  }
  return color;
}

float3 CorrectHueAndPurityMBGated(
    float3 target_color_bt709,
    float3 reference_color_bt709,
    float hue_strength = 1.f,
    float hue_t_ramp_start = 0.5f,
    float hue_t_ramp_end = 1.f,
    float purity_strength = 1.f,
    float curve_gamma = 1.f,
    float2 mb_white_override = float2(-1.f, -1.f),
    float t_min = 1e-6f) {
  static const float kNearWhiteEpsilon = 1e-14f;
  if (purity_strength <= 0.f && hue_strength <= 0.f) {
    return target_color_bt709;
  }

  float3 target_color_bt2020 = renodx::color::bt2020::from::BT709(target_color_bt709);
  float3 reference_color_bt2020 = renodx::color::bt2020::from::BT709(reference_color_bt709);

  float3 target_mb = renodx::color::macleod_boynton::from::BT2020(target_color_bt2020);
  float3 reference_mb = renodx::color::macleod_boynton::from::BT2020(reference_color_bt2020);

  if (target_mb.z <= t_min) {
    return target_color_bt709;
  }

  float hue_blend = saturate(hue_strength) *
                    saturate(renodx::math::DivideSafe(target_mb.z - hue_t_ramp_start,
                                                      hue_t_ramp_end - hue_t_ramp_start, 0.f));

  float2 white = (mb_white_override.x >= 0.f && mb_white_override.y >= 0.f)
                     ? mb_white_override
                     : renodx::color::macleod_boynton::from::D65XY();

  float2 target_direction = target_mb.xy - white;
  float2 reference_direction = reference_mb.xy - white;

  float target_len_sq = dot(target_direction, target_direction);
  float reference_len_sq = dot(reference_direction, reference_direction);

  if (target_len_sq < kNearWhiteEpsilon && reference_len_sq < kNearWhiteEpsilon) {
    return target_color_bt709;
  }

  float target_len = sqrt(max(target_len_sq, 0.f));
  float reference_len = sqrt(max(reference_len_sq, 0.f));

  float purity_blend = pow(saturate(purity_strength), max(curve_gamma, 1e-6f));
  // Only reduce purity; restoring it can amplify near-neutral hue noise.
  float applied_purity = lerp(target_len, min(target_len, reference_len), purity_blend);

  float2 target_unit = (target_len_sq > kNearWhiteEpsilon)
                           ? target_direction * rsqrt(target_len_sq)
                           : float2(0.f, 0.f);
  float2 reference_unit = (reference_len_sq > kNearWhiteEpsilon)
                              ? reference_direction * rsqrt(reference_len_sq)
                              : target_unit;
  if (target_len_sq <= kNearWhiteEpsilon) {
    target_unit = reference_unit;
  }

  float2 blended_unit = target_unit;
  if (hue_blend > 0.f) {
    blended_unit = lerp(target_unit, reference_unit, hue_blend);
    float blended_len_sq = dot(blended_unit, blended_unit);
    if (blended_len_sq <= kNearWhiteEpsilon) {
      blended_unit = (hue_blend >= 0.5f) ? reference_unit : target_unit;
      blended_len_sq = dot(blended_unit, blended_unit);
    }
    blended_unit *= rsqrt(max(blended_len_sq, 1e-20f));
  }

  float2 final_mb_xy = white + blended_unit * max(applied_purity, 0.f);
  float3 final_bt2020 = renodx::color::bt2020::from::MacLeodBoynton(final_mb_xy, target_mb.z);
  return renodx::color::bt709::from::BT2020(final_bt2020);
}


// Equal grading anchors preserve the native midgray pivot.
bool HasVanillaUserGrade() {
  return !(RENODX_TONE_MAP_EXPOSURE == 1.0f && RENODX_TONE_MAP_HIGHLIGHTS == 1.0f
      && RENODX_TONE_MAP_SHADOWS == 1.0f && RENODX_TONE_MAP_CONTRAST == 1.0f
      && RENODX_TONE_MAP_FLARE == 0.0f && RENODX_TONE_MAP_SATURATION == 1.0f
      && RENODX_TONE_MAP_HIGHLIGHT_SATURATION == 1.0f && RENODX_TONE_MAP_DECHROMA == 0.0f);
}

float3 ApplyVanillaUserGrade(float3 source_bt2020, float anchor) {
  if (!HasVanillaUserGrade()) return source_bt2020;
  float3 input_lms = mul(renodx::tonemap::psychov::PSYCHO30_BT2020_TO_LMS_MAT,
      max(source_bt2020 * RENODX_TONE_MAP_EXPOSURE, 0.0f));
  if (all(input_lms == 0.0f)) return 0.0f;
  float3 anchor_lms = renodx::tonemap::psychov::PSYCHO30_D65_WHITE_LMS * anchor;
  float3 unused_tonal_input;
  float3 graded_lms = renodx::tonemap::psychov::custom_psycho31_GradeLMS(
      input_lms,
      anchor_lms, anchor_lms,
      RENODX_TONE_MAP_HIGHLIGHTS, RENODX_TONE_MAP_SHADOWS, RENODX_TONE_MAP_CONTRAST,
      0.10f * pow(RENODX_TONE_MAP_FLARE, 10.0f), 1.0f, 1.0f,
      RENODX_TONE_MAP_SATURATION, RENODX_TONE_MAP_HIGHLIGHT_SATURATION,
      RENODX_TONE_MAP_DECHROMA, 0.0f, unused_tonal_input);
  return renodx::color::bt2020::from::BT709(
      mul(renodx::tonemap::psychov::PSYCHO30_LMS_TO_BT709_MAT, graded_lms));
}

// Convert the linear BT.2020 LUT output without clipping negative BT.709 components.
float3 ApplyPsychoV31(float3 graded_bt2020, float2 baseline) {
  return renodx::tonemap::psychov::custom_psychotm_test31(
      renodx::color::bt709::from::BT2020(graded_bt2020),
      max(GetSceneToneMapPeak(), 0.181f),
      RENODX_TONE_MAP_EXPOSURE, RENODX_TONE_MAP_HIGHLIGHTS,
      RENODX_TONE_MAP_SHADOWS, baseline.y * RENODX_TONE_MAP_CONTRAST,
      0.10f * pow(RENODX_TONE_MAP_FLARE, 10.0f), 1.0f, 1.0f,
      RENODX_TONE_MAP_SATURATION, RENODX_TONE_MAP_HIGHLIGHT_SATURATION,
      RENODX_TONE_MAP_DECHROMA, baseline.x.xxx, 0.18f.xxx,
      0.0f, 1.0f,
      RENODX_IS_HDR ? renodx::tonemap::psychov::CUSTOM_PSYCHO31_TARGET_GAMUT_BT2020
                    : renodx::tonemap::psychov::CUSTOM_PSYCHO31_TARGET_GAMUT_BT709,
      1.0f, 1.0f, 0.5f, 0.0f,
      renodx::tonemap::psychov::PSYCHO30_SOURCE_BOUNDARY_BT2020, 1.0f);
}
#endif
