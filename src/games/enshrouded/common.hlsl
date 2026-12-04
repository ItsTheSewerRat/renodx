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

float3 ReduceVanillaLUTSaturation(float3 display_color, float3 input_bt709, float3 graded_bt2020) {
  float input_y = renodx::color::y::from::BT709(input_bt709);
  float graded_y = renodx::color::y::from::BT2020(graded_bt2020);
  if (input_y <= 0.0f || graded_y <= 0.0f) return display_color;

  float3 graded_bt709 = renodx::color::bt709::from::BT2020(graded_bt2020);
  float graded_saturation = 1.0f - renodx::math::Min(graded_bt709) / graded_y;
  if (graded_saturation <= 0.9f) return display_color;

  float input_saturation = 1.0f - renodx::math::Min(input_bt709) / input_y;
  float retained = clamp(input_saturation / graded_saturation, 1.0f / 1.05f, 1.0f);
  float reduction = (1.0f - retained) * smoothstep(0.9f, 1.0f, graded_saturation) * RENODX_COLOR_GRADE_STRENGTH;
  float display_y = RENODX_IS_HDR ? renodx::color::y::from::BT2020(display_color)
                                  : renodx::color::y::from::BT709(display_color);
  return lerp(display_color, display_y.xxx, reduction);
}

static const float2 D65_UV = float2(0.19783001f, 0.46831999f);

float2 ChromaUV(float3 xyz) {
  return float2(4.0f, 9.0f) * xyz.xy / max(dot(xyz, float3(1.0f, 15.0f, 3.0f)), 1e-8f) - D65_UV;
}

float3 PreserveGTHighlightHue(float3 mapped_bt709, float3 graded_bt2020) {
  float3 xyz = renodx::color::xyz::from::BT709(mapped_bt709);
  float start = RENODX_IS_HDR ? 1.0f : 0.5f;
  float peak = GetSceneToneMapPeak();
  if (xyz.y <= start || peak <= start) return mapped_bt709;

  float2 mapped = ChromaUV(xyz);
  float2 source = ChromaUV(renodx::color::xyz::from::BT2020(graded_bt2020));
  float mapped_radius = length(mapped);
  float source_radius = length(source);
  float chroma_weight = smoothstep(0.002f, 0.01f, min(mapped_radius, source_radius));
  if (chroma_weight == 0.0f) return mapped_bt709;

  float strength = 0.65f * smoothstep(start, lerp(start, peak, 0.65f), xyz.y) * chroma_weight;
  float2 direction = lerp(mapped / mapped_radius, source / source_radius, strength);
  float2 uv = D65_UV + direction * (mapped_radius / max(length(direction), 0.25f));
  float3 corrected_xyz = float3(9.0f * uv.x, 4.0f * uv.y, 12.0f - 3.0f * uv.x - 20.0f * uv.y);
  float3 corrected = renodx::color::bt709::from::XYZ(corrected_xyz * (xyz.y / max(4.0f * uv.y, 1e-8f)));
  if (!RENODX_IS_HDR && RENODX_GAMMA_CORRECTION != 0.0f) {
    // Keep the native brightness where the 2.2 adjustment runs out of channel headroom.
    float gain = renodx::color::correct::Gamma(xyz.y, false, 2.2f) / xyz.y;
    float highest = renodx::math::Max(max(mapped_bt709, corrected)) * gain;
    corrected = lerp(corrected, mapped_bt709, smoothstep(0.95f, 1.0f, highest));
  }
  return corrected;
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


float GetVanillaTonalGain(float scene_y) {
  if (scene_y <= 0.0f || RENODX_TONE_MAP_EXPOSURE == 0.0f
      || (RENODX_TONE_MAP_HIGHLIGHTS == 1.0f && RENODX_TONE_MAP_SHADOWS == 1.0f
          && RENODX_TONE_MAP_CONTRAST == 1.0f && RENODX_TONE_MAP_FLARE == 0.0f))
    return RENODX_TONE_MAP_EXPOSURE;

  const float gray = 0.18f;
  float y = scene_y;
  if (RENODX_TONE_MAP_CONTRAST != 1.0f || RENODX_TONE_MAP_FLARE != 0.0f) {
    float relative_y = y / gray;
    float flare = 0.1f * pow(RENODX_TONE_MAP_FLARE, 10.0f);
    y = gray * pow(relative_y, RENODX_TONE_MAP_CONTRAST * (1.0f + flare / relative_y));
  }
  if (y > gray && RENODX_TONE_MAP_HIGHLIGHTS != 1.0f) {
    float highlighted = gray * pow(y / gray, RENODX_TONE_MAP_HIGHLIGHTS);
    y = RENODX_TONE_MAP_HIGHLIGHTS > 1.0f ? lerp(y, highlighted, min(y, 10.0f)) : highlighted;
  }
  if (y > 0.0f && y < gray && RENODX_TONE_MAP_SHADOWS != 1.0f) {
    float shadows = RENODX_TONE_MAP_SHADOWS - 1.0f;
    float delta = gray * gray * (gray * pow(y / gray, 1.0f - abs(shadows)) - y);
    y = max(y + sign(shadows) * delta, 0.0f);
  }
  return RENODX_TONE_MAP_EXPOSURE * (y / scene_y);
}

float3 ApplyVanillaSaturation(float3 color_bt2020) {
  float saturation = RENODX_TONE_MAP_SATURATION;
  float highlights = RENODX_TONE_MAP_HIGHLIGHT_SATURATION - 1.0f;
  if (saturation == 1.0f && highlights == 0.0f && RENODX_TONE_MAP_DECHROMA == 0.0f)
    return color_bt2020;

  float relative_y = saturate(renodx::color::y::from::BT2020(color_bt2020) / 100.0f);
  if (RENODX_TONE_MAP_DECHROMA > 0.0f && relative_y > 0.0f)
    saturation *= 1.0f - pow(relative_y, 1.0f - RENODX_TONE_MAP_DECHROMA);
  if (highlights != 0.0f) {
    float rolloff = pow(1.0f - relative_y, 100.0f * abs(highlights));
    saturation *= highlights > 0.0f ? 2.0f - rolloff : rolloff;
  }
  // Scaling MacLeod-Boynton chroma at fixed L+M is a linear mix with the D65 gray of equal L+M.
  const float3x3 to_lms = renodx::color::macleod_boynton::BT2020_TO_LMS_WEIGHTED_MAT;
  const float3 l_plus_m = to_lms[0] + to_lms[1];
  float gray = dot(color_bt2020, l_plus_m / dot(l_plus_m, float3(1.0f)));
  return renodx::color::bt2020::clamp::AP1(lerp(gray.xxx, color_bt2020, saturation));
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
