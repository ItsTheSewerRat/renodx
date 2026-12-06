#include "./shared.h"
#include "../../shaders/color/macleod_boynton.hlsl"
#include "../../shaders/tonemap/psychov/test35.hlsl"

static inline float3 AutoHDRVideo(float3 sdr_video) {
  if (RENODX_TONE_MAP_TYPE == 0.f || RENODX_TONE_MAP_HDR_VIDEO == 0.f) {
    return sdr_video;
  }
  renodx::draw::Config config = renodx::draw::BuildConfig();
  config.peak_white_nits = RENODX_VIDEO_NITS;

  float3 hdr_video = renodx::draw::UpscaleVideoPass(saturate(sdr_video), config);
  hdr_video = renodx::color::srgb::DecodeSafe(hdr_video);
  hdr_video = renodx::draw::RenderIntermediatePass(hdr_video);
  return hdr_video = max(0, hdr_video);  // bt709 clamp ;
}

float3 HueAndChrominanceOKLab(
    float3 incorrect_color, float3 reference_color,
    float hue_correct_strength = 0.f,
    float chrominance_correct_strength = 0.f,
    float saturation = 1.f) {
  if (hue_correct_strength != 0.0 || chrominance_correct_strength != 0.0 || saturation != 0.0) {
    float3 perceptual_new = renodx::color::oklab::from::BT709(incorrect_color);
    const float3 reference_oklab = renodx::color::oklab::from::BT709(reference_color);

    float chrominance_current = length(perceptual_new.yz);
    float chrominance_ratio = 1.0;

    if (hue_correct_strength != 0.0) {
      const float chrominance_pre = chrominance_current;
      perceptual_new.yz = lerp(perceptual_new.yz, reference_oklab.yz, hue_correct_strength);
      const float chrominancePost = length(perceptual_new.yz);
      chrominance_ratio = renodx::math::SafeDivision(chrominance_pre, chrominancePost, 1);
      chrominance_current = chrominancePost;
    }

    if (chrominance_correct_strength != 0.0) {
      const float reference_chrominance = length(reference_oklab.yz);
      float target_chrominance_ratio = renodx::math::SafeDivision(reference_chrominance, chrominance_current, 1);
      chrominance_ratio = lerp(chrominance_ratio, target_chrominance_ratio, chrominance_correct_strength);
    }
    perceptual_new.yz *= chrominance_ratio;
    perceptual_new.yz *= saturation;

    incorrect_color = renodx::color::bt709::from::OkLab(perceptual_new);
    incorrect_color = renodx::color::bt709::clamp::AP1(incorrect_color);
  }
  return incorrect_color;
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
  float applied_purity = lerp(target_len, reference_len, purity_blend);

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

float3 ApplyColorCorrection(float3 color, float3 reference, float hue_strength, float chroma_strength) {
  if (hue_strength <= 0.f && chroma_strength <= 0.f) return color;
  if (shader_injection.color_correction_method < 0.5f) {
    return CorrectHueAndPurityMBGated(color, reference, hue_strength, 0.5f, 1.f, chroma_strength, 1.f);
  }

  // Both correction methods use the same AP1 Reinhard reference supplied by the grading pass.
  float3 perceptual = renodx::color::ictcp::from::BT709(color);
  float3 perceptual_reference = renodx::color::ictcp::from::BT709(reference);
  float chroma = length(perceptual.yz);
  float chroma_ratio = 1.f;
  if (hue_strength > 0.f && chroma > 1e-6f) {
    float original_chroma = chroma;
    perceptual.yz = lerp(perceptual.yz, perceptual_reference.yz, saturate(hue_strength));
    chroma = length(perceptual.yz);
    chroma_ratio = renodx::math::DivideSafe(original_chroma, chroma, 1.f);
  }
  if (chroma_strength > 0.f) {
    chroma_ratio = lerp(chroma_ratio,
                        renodx::math::DivideSafe(length(perceptual_reference.yz), chroma, 1.f),
                        saturate(chroma_strength));
  }
  perceptual.yz *= chroma_ratio;
  return renodx::color::bt709::clamp::AP1(renodx::color::bt709::from::ICtCp(perceptual));
}

float3 ApplyMBLowHueThenHighHueAndPurity(
    float3 target_bt709,
    float3 low_hue_reference_bt709,
    float3 high_reference_bt709,
    float high_hue_strength = 1.f,
    float hue_t_ramp_start = 0.5f,
    float hue_t_ramp_end = 1.f,
    float curve_gamma = 1.f,
    float2 mb_white_override = float2(-1.f, -1.f),
    float t_min = 1e-6f) {
  const float kNearWhiteEpsilon = 1e-14f;

  float3 target_bt2020 = renodx::color::bt2020::from::BT709(target_bt709);
  float3 low_reference_bt2020 = renodx::color::bt2020::from::BT709(low_hue_reference_bt709);
  float3 high_reference_bt2020 = renodx::color::bt2020::from::BT709(high_reference_bt709);

  float3 target_mb = renodx::color::macleod_boynton::from::BT2020(target_bt2020);
  float3 low_reference_mb = renodx::color::macleod_boynton::from::BT2020(low_reference_bt2020);
  float3 high_reference_mb = renodx::color::macleod_boynton::from::BT2020(high_reference_bt2020);

  if (target_mb.z <= t_min) {
    return target_bt709;
  }

  float2 white = (mb_white_override.x >= 0.f && mb_white_override.y >= 0.f)
                     ? mb_white_override
                     : renodx::color::macleod_boynton::from::D65XY();

  float2 target_direction = target_mb.xy - white;
  float2 low_reference_direction = low_reference_mb.xy - white;
  float2 high_reference_direction = high_reference_mb.xy - white;

  float target_len_sq = dot(target_direction, target_direction);
  float low_len_sq = dot(low_reference_direction, low_reference_direction);
  float high_len_sq = dot(high_reference_direction, high_reference_direction);

  float2 low_unit = float2(0.f, 0.f);
  if (low_len_sq > kNearWhiteEpsilon) {
    low_unit = low_reference_direction * rsqrt(low_len_sq);
  } else if (target_len_sq > kNearWhiteEpsilon) {
    low_unit = target_direction * rsqrt(target_len_sq);
  } else if (high_len_sq > kNearWhiteEpsilon) {
    low_unit = high_reference_direction * rsqrt(high_len_sq);
  }

  float2 high_unit = (high_len_sq > kNearWhiteEpsilon)
                         ? high_reference_direction * rsqrt(high_len_sq)
                         : low_unit;

  float hue_blend = saturate(high_hue_strength) *
                    saturate(renodx::math::DivideSafe(target_mb.z - hue_t_ramp_start,
                                                      hue_t_ramp_end - hue_t_ramp_start, 0.f));

  float2 hue_unit = lerp(low_unit, high_unit, hue_blend);

  float hue_len_sq = dot(hue_unit, hue_unit);
  if (hue_len_sq <= kNearWhiteEpsilon) {
    if (target_len_sq <= kNearWhiteEpsilon) {
      return target_bt709;
    }
    float target_len = sqrt(max(target_len_sq, 0.f));
    float high_len = sqrt(max(high_len_sq, 0.f));
    float applied_purity = pow(max(high_len, 0.f), max(curve_gamma, 1e-6f));
    float2 target_unit = target_direction * rsqrt(target_len_sq);
    float2 final_mb_xy = white + target_unit * max(applied_purity, 0.f);
    float3 final_bt2020 = renodx::color::bt2020::from::MacLeodBoynton(final_mb_xy, target_mb.z);
    return renodx::color::bt709::from::BT2020(final_bt2020);
  }

  hue_unit *= rsqrt(hue_len_sq);
  float high_len = sqrt(max(high_len_sq, 0.f));
  float applied_purity = pow(max(high_len, 0.f), max(curve_gamma, 1e-6f));
  float2 final_mb_xy = white + hue_unit * max(applied_purity, 0.f);
  float3 final_bt2020 = renodx::color::bt2020::from::MacLeodBoynton(final_mb_xy, target_mb.z);
  return renodx::color::bt709::from::BT2020(final_bt2020);
}

float3 ApplyHermiteSplineByMaxChannel(float3 input, float peak_ratio, float white_clip = 100.f) {
  float max_channel = renodx::math::Max(input);

  float mapped_peak = exp2(renodx::tonemap::HermiteSplineRolloff(log2(max_channel), log2(peak_ratio), log2(white_clip)));
  float scale = renodx::math::DivideSafe(mapped_peak, max_channel, 1.f);
  float3 tonemapped = input * scale;
  return tonemapped;
}
float3 ApplyNeutwoByMaxChannel(float3 input, float peak_ratio, float white_clip = 100.f) {
  float max_channel = renodx::math::Max(input);

  float mapped_peak = renodx::tonemap::Neutwo(max_channel, peak_ratio, white_clip);
  float scale = renodx::math::DivideSafe(mapped_peak, max_channel, 1.f);
  float3 tonemapped = input * scale;
  return tonemapped;
}

struct UserGradingConfig {
  float exposure;
  float highlights;
  float shadows;
  float contrast;
  float flare;
  float saturation;
  float dechroma;
  float hue_emulation_strength;
  float highlight_saturation;
  float chrominance_emulation_strength;
};

UserGradingConfig CreateColorGradeConfig() {
  const UserGradingConfig cg_config = {
    RENODX_TONE_MAP_EXPOSURE,                             // float exposure;
    RENODX_TONE_MAP_HIGHLIGHTS,                           // float highlights;
    RENODX_TONE_MAP_SHADOWS,                              // float shadows;
    RENODX_TONE_MAP_CONTRAST,                             // float contrast;
    0.10f * pow(RENODX_TONE_MAP_FLARE, 10.f),             // float flare;
    RENODX_TONE_MAP_SATURATION,                           // float saturation;
    RENODX_TONE_MAP_DECHROMA,                             // float dechroma;
    RENODX_TONE_MAP_HUE_SHIFT,                            // float hue_emulation_strength;
    -1.f * (RENODX_TONE_MAP_HIGHLIGHT_SATURATION - 1.f),  // float highlight_saturation;
    RENODX_TONE_MAP_BLOWOUT                               // float chrominance_emulation_strength;
  };
  return cg_config;
}

float Highlights(float x, float highlights, float mid_gray) {
  if (highlights == 1.f) return x;

  if (highlights > 1.f) {
    return max(x, lerp(x, mid_gray * pow(x / mid_gray, highlights), min(x, 10.f)));
  } else {  // highlights < 1.f
    x /= mid_gray;
    return lerp(x, pow(x, highlights), step(1.f, x)) * mid_gray;
  }
}

float Shadows(float x, float shadows, float mid_gray) {
  if (shadows == 1.f) return x;

  const float ratio = max(renodx::math::DivideSafe(x, mid_gray, 0.f), 0.f);
  const float base_term = x * mid_gray;
  const float base_scale = renodx::math::DivideSafe(base_term, ratio, 0.f);

  if (shadows > 1.f) {
    float raised = x * (1.f + renodx::math::DivideSafe(base_term, pow(ratio, shadows), 0.f));
    float reference = x * (1.f + base_scale);
    return max(x, x + (raised - reference));
  } else {  // shadows < 1.f
    float lowered = x * (1.f - renodx::math::DivideSafe(base_term, pow(ratio, 2.f - shadows), 0.f));
    float reference = x * (1.f - base_scale);
    return clamp(x + (lowered - reference), 0.f, x);
  }
}

float3 ApplyExposureContrastFlareHighlightsShadowsByLuminance(float3 untonemapped, float y, UserGradingConfig config, float mid_gray = 0.18f) {
  if (config.exposure == 1.f && config.shadows == 1.f && config.highlights == 1.f && config.contrast == 1.f && config.flare == 0.f) {
    return untonemapped;
  }
  float3 color = untonemapped;

  color *= config.exposure;

  // contrast & flare
  const float y_normalized = y / mid_gray;
  float flare = renodx::math::DivideSafe(y_normalized + config.flare, y_normalized, 1.f);
  float exponent = config.contrast * flare;
  const float y_contrasted = pow(y_normalized, exponent) * mid_gray;

  // highlights
  float y_highlighted = Highlights(y_contrasted, config.highlights, mid_gray);

  // shadows
  float y_shadowed = Shadows(y_highlighted, config.shadows, mid_gray);

  const float y_final = y_shadowed;

  color = renodx::color::correct::Luminance(color, y, y_final);

  return color;
}

float3 ApplySaturationBlowoutHueCorrectionHighlightSaturation(float3 tonemapped, float3 hue_reference_color, float y, UserGradingConfig config) {
  float3 color = tonemapped;
  if (config.saturation != 1.f || config.dechroma != 0.f || config.hue_emulation_strength != 0.f || config.chrominance_emulation_strength != 0.f || config.highlight_saturation != 0.f) {
    if (config.hue_emulation_strength != 0.0 || config.chrominance_emulation_strength != 0.0) {
      color = ApplyColorCorrection(
          color,
          hue_reference_color,
          config.hue_emulation_strength,
          config.chrominance_emulation_strength);
    }

    float mb_scale = max(config.saturation, 0.f);

    if (config.dechroma != 0.f) {
      float dechroma_scale = lerp(1.f, 0.f, saturate(pow(y / (10000.f / 100.f), (1.f - config.dechroma))));
      mb_scale *= max(dechroma_scale, 0.f);
    }

    if (config.highlight_saturation != 0.f) {
      if (shader_injection.tone_map_type >= 2.f) {
        // Scene-referred V35 input: protect shadows/midtones explicitly.
        // Start two stops above Endfield's reference gray and reach full
        // strength at five stops. The legacy exponential has no such floor.
        float highlight_weight = smoothstep(2.f, 5.f, log2(max(y / 0.26545990f, 1.f)));
        mb_scale *= max(1.f - config.highlight_saturation * highlight_weight, 0.f);
      } else {
        float percent_max = saturate(y * 100.f / 10000.f);
        float highlight_saturation_strength = 100.f;
        float highlight_saturation_change = pow(1.f - percent_max, highlight_saturation_strength * abs(config.highlight_saturation));
        if (config.highlight_saturation < 0) {
          highlight_saturation_change = (2.f - highlight_saturation_change);
        }
        mb_scale *= max(highlight_saturation_change, 0.f);
      }
    }

    if (abs(mb_scale - 1.f) > 1e-6f) {
      float3 color_bt2020 = renodx::color::bt2020::from::BT709(color);
      float3 color_mb = renodx::color::macleod_boynton::from::BT2020(color_bt2020);
      float2 white = renodx::color::macleod_boynton::from::D65XY();
      float2 direction = color_mb.xy - white;
      float len_sq = dot(direction, direction);
      if (len_sq > 1e-14f) {
        float len = sqrt(len_sq);
        float scaled_len = len * mb_scale;
        float2 scaled_xy = white + direction * (scaled_len / len);
        color_bt2020 = renodx::color::bt2020::from::MacLeodBoynton(scaled_xy, color_mb.z);
      }
      color = renodx::color::bt709::from::BT2020(color_bt2020);
    }

    if (shader_injection.tone_map_type < 2.f) {
      color = renodx::color::bt709::clamp::AP1(color);
    }

    /* Old OKlab stuff

    float3 perceptual_new = renodx::color::oklab::from::BT709(color);

    // hue and chrominance emulation
    if (config.hue_emulation_strength != 0.0 || config.chrominance_emulation_strength != 0.0) {
      const float3 perceptual_reference = renodx::color::oklab::from::BT709(hue_reference_color);

      float chrominance_current = length(perceptual_new.yz);
      float chrominance_ratio = 1.0;

      if (config.hue_emulation_strength != 0.0) {
        const float chrominance_pre = chrominance_current;
        perceptual_new.yz = lerp(perceptual_new.yz, perceptual_reference.yz, config.hue_emulation_strength);
        const float chrominancePost = length(perceptual_new.yz);
        chrominance_ratio = renodx::math::SafeDivision(chrominance_pre, chrominancePost, 1);
        chrominance_current = chrominancePost;
      }

      if (config.chrominance_emulation_strength != 0.0) {
        const float reference_chrominance = length(perceptual_reference.yz);
        float target_chrominance_ratio = renodx::math::SafeDivision(reference_chrominance, chrominance_current, 1);
        chrominance_ratio = lerp(chrominance_ratio, target_chrominance_ratio, config.chrominance_emulation_strength);
      }
      perceptual_new.yz *= chrominance_ratio;
    }

    // dechroma
    if (config.dechroma != 0.f) {
      perceptual_new.yz *= lerp(1.f, 0.f, saturate(pow(y / (10000.f / 100.f), (1.f - config.dechroma))));
    }

    // highlight saturation
    if (config.highlight_saturation != 0.f) {
      float percent_max = saturate(y * 100.f / 10000.f);
      // positive = 1 to 0, negative = 1 to 2
      float highlight_saturation_strength = 100.f;
      float highlight_saturation_change = pow(1.f - percent_max, highlight_saturation_strength * abs(config.highlight_saturation));
      if (config.highlight_saturation < 0) {
        highlight_saturation_change = (2.f - highlight_saturation_change);
      }

      perceptual_new.yz *= highlight_saturation_change;
    }

    // saturation
    perceptual_new.yz *= config.saturation;

    color = renodx::color::bt709::from::OkLab(perceptual_new);

    color = renodx::color::bt709::clamp::AP1(color);

    */
  }
  return color;
}

// Evaluated by the game builder and by addon-owned LUT regeneration.
float3 ApplyPsychoVGrading(float3 color) {
  if (shader_injection.tone_map_exposure <= 0.f) return 0.f;
  color = renodx::color::bt709::clamp::AP1(color);
  float peak = shader_injection.peak_white_nits / shader_injection.diffuse_white_nits;
  float anchor_out = min(0.18f, peak * 0.95f);
  float y = dot(renodx::tonemap::psychov::PSYCHO35_YF_WEIGHTS,
                mul(renodx::tonemap::psychov::PSYCHO35_BT709_TO_LMS_MAT, color * shader_injection.tone_map_exposure));
  float anchor_y = dot(renodx::tonemap::psychov::PSYCHO35_YF_WEIGHTS,
                       renodx::tonemap::psychov::PSYCHO35_D65_WHITE_LMS * 0.26545990f);
  if (y <= 0.f) return 0.f;
  float stops = log2(max(y / anchor_y, 1e-20f));
  // V35 has no internal flare parameter. Preserve the anchored shadow adapter.
  if (shader_injection.tone_map_flare > 0.f && y < anchor_y) {
    float normalized = y / anchor_y;
    float flare = 0.10f * pow(shader_injection.tone_map_flare, 10.f);
    float exponent = 1.f + exp2(-normalized / (1.f - normalized)) * flare / (normalized + flare);
    float flared_y = anchor_y * pow(normalized, exponent);
    color *= flared_y / y;
    y = flared_y;
  }
  // test35's subtractive Shadows curve can cross zero. Its logarithmic cone
  // response is undefined there; crushed shadow inputs must resolve to black.
  if (shader_injection.tone_map_shadows < 1.f && y < anchor_y) {
    float ratio = y / anchor_y;
    float blend = y > anchor_y * exp2(-4.f) ? saturate(log2(ratio) / -4.f) : 1.f;
    blend = blend * blend * blend * (blend * (blend * 6.f - 15.f) + 10.f);
    float target_y = y * (1.f + anchor_y * anchor_y)
                     - anchor_y * anchor_y * anchor_y * pow(ratio, shader_injection.tone_map_shadows);
    if (lerp(y, target_y, blend) <= 0.f) return 0.f;
  }
  // These two extra controls modulate V35's internal purity using the exposed
  // input brightness; the reserved bleaching argument in test35 is unused.
  float purity = shader_injection.tone_map_saturation;
  purity *= 1.f + (shader_injection.tone_map_highlight_saturation - 1.f) * (2.f / 3.f) * smoothstep(2.f, 5.f, stops);
  purity *= 1.f - shader_injection.tone_map_dechroma * smoothstep(0.f, 3.f, stops);
  return renodx::tonemap::psychov::psychotm_test35(
      color, peak,
      shader_injection.tone_map_exposure, shader_injection.tone_map_highlights,
      shader_injection.tone_map_shadows,
      // Avoid unstable near-zero response/purity ratios while keeping the full
      // increase above neutral and a continuous decrease toward 0.5 below it.
      shader_injection.tone_map_contrast < 1.f ? rcp(2.f - shader_injection.tone_map_contrast) : shader_injection.tone_map_contrast,
      max(purity, 0.f),
      1.f, 100.f, 1.f, 1.f, 0,
      1.35304150f, 0.26545990f.xxx, anchor_out.xxx,
      1.f, 1, 1.f, 1.f,
      renodx::tonemap::psychov::PSYCHO35_SOURCE_BOUNDARY_AP1, true);
}

#ifdef __SLANG__
[[vk::binding(15, 4)]] Texture2D<float4> endfield_owned_lut : register(t15, space4);
#else
Texture2D<float4> endfield_owned_lut : register(t15);
#endif

struct LUTSampleResult {
  float3 graded;
  float y;
  float3 graded_ap1;
};

LUTSampleResult LUTSAMPLE(
    SamplerState lut_sampler,
    float3 lut_size,
    Texture2D<float4> lut_texture,
    float3 sample_input) {
  [branch]
  if (shader_injection.tone_map_type > 0.f && shader_injection.tone_map_type < 2.f) {
    UserGradingConfig cg_config = CreateColorGradeConfig();
    float sample_input_y = renodx::color::y::from::BT709(sample_input);
    sample_input = ApplyExposureContrastFlareHighlightsShadowsByLuminance(
        sample_input, sample_input_y, cg_config);
  }

  LUTSampleResult result;
  float strength = saturate(shader_injection.color_grade_strength);
  result.graded = sample_input;
  if (shader_injection.tone_map_type == 0.f || strength > 0.f) {
    renodx::lut::Config lut_config = renodx::lut::config::Create(
        lut_sampler, 1.f, 0.f, renodx::lut::config::type::ARRI_C1000_NO_CUT,
        renodx::lut::config::type::LINEAR, lut_size);
    result.graded = renodx::lut::Sample(endfield_owned_lut, lut_config, sample_input);
    if (shader_injection.tone_map_type != 0.f && strength < 1.f) {
      result.graded = lerp(sample_input, result.graded, strength);
    }
  }
  result.y = renodx::color::y::from::BT709(result.graded);
  result.graded_ap1 = renodx::color::ap1::from::BT709(result.graded);
  return result;
}

float3 SDRGRADE(LUTSampleResult lut_sample) {
  // Vanilla retains its original LUT/curve; optional correction is a post grade.
  return ApplyColorCorrection(
      lut_sample.graded,
      renodx::color::bt709::from::AP1(renodx::tonemap::ReinhardPiecewise(lut_sample.graded_ap1, 2.f, 0.18f)),
      shader_injection.tone_map_hue_shift, shader_injection.tone_map_blowout);
}

float3 HDRGRADE(LUTSampleResult lut_sample) {
  float3 hue_chrominance_reference_color =
      renodx::color::bt709::from::AP1(renodx::tonemap::ReinhardPiecewise(lut_sample.graded_ap1, 2.f, 0.18f));
  float3 output;
  if (shader_injection.tone_map_type >= 2.f) {
    // The sampled LUT already contains V35 and the native post-curve transform.
    output = lut_sample.graded;
    if (shader_injection.tone_map_hue_shift != 0.f || shader_injection.tone_map_blowout != 0.f) {
      output = ApplyColorCorrection(output, hue_chrominance_reference_color,
                                    shader_injection.tone_map_hue_shift, shader_injection.tone_map_blowout);
      output = renodx::color::bt709::clamp::AP1(output);
    }
  } else {
    output = ApplySaturationBlowoutHueCorrectionHighlightSaturation(
        lut_sample.graded, hue_chrominance_reference_color, lut_sample.y, CreateColorGradeConfig());
  }
  output = renodx::color::bt2020::from::BT709(output);
  float peak = shader_injection.peak_white_nits / shader_injection.diffuse_white_nits;
  if (shader_injection.tone_map_type < 2.f) {
    // Vanilla Extended still needs its display mapping. PsychoV already maps
    // to peak inside the LUT; applying this shoulder again lowers its ceiling.
    output = renodx::tonemap::neutwo::MaxChannel(
        output, peak, max(65.f, peak));
  } else {
    // Bound excursions from live grading without compressing in-range output.
    output = max(output, 0.f);
    output *= min(1.f, peak / max(max(max(output.r, output.g), output.b), 1e-6f));
  }
  output = renodx::color::bt709::from::BT2020(output);
  return output;
}

static float ACESLikeScalar(float value) {
  static const float a = 278.5085;
  static const float b = 10.7772;
  static const float c = 293.6045;
  static const float d = 88.7122;
  static const float e = 80.6889;
  const float divergence_point = 0.267010625;

  float tonemapped = (value * (a * value + b)) / (value * (c * value + d) + e);
  float linear_extension = 0.9174704430474515 * value - 0.06355161968502177;
  return (value < divergence_point) ? tonemapped : linear_extension;
}
