#ifndef SRC_ENSHROUDED_SHARED_H_
#define SRC_ENSHROUDED_SHARED_H_

struct ShaderInjectData {
  float peak_white_nits;
  float diffuse_white_nits;
  float graphics_white_nits;
  float tone_map_type;

  float tone_map_exposure;
  float tone_map_highlights;
  float tone_map_shadows;
  float tone_map_contrast;

  float tone_map_saturation;
  float tone_map_highlight_saturation;
  float tone_map_dechroma;
  float tone_map_flare;

  float gamma_correction;
  float swap_chain_gamma_correction;
  float output_encoding;

  float color_grade_strength;
  float tone_map_hue_shift;
  float per_channel_blowout_restoration;

  float fx_rcas_sharpening;
  float fx_rcas_amount;
  float fx_grain_strength;
  float fx_vignette_strength;

  float fx_chromatic_aberration;
  float fx_bloom_strength;
  float fx_bloom_mode;

  float fx_bloom_saturation;
  float fx_bloom_spread;
  float color_correction_method;
  float fx_skip_native_dither;
  float fx_bloom_black_retention;
  float grading_preset;
  float scene_shadow_protection;

};

#ifdef __cplusplus
#include <cstddef>

static_assert(sizeof(ShaderInjectData) == 128);
static_assert(alignof(ShaderInjectData) == 4);
static_assert(offsetof(ShaderInjectData, peak_white_nits) == 0);
static_assert(offsetof(ShaderInjectData, diffuse_white_nits) == 4);
static_assert(offsetof(ShaderInjectData, graphics_white_nits) == 8);
static_assert(offsetof(ShaderInjectData, tone_map_type) == 12);
static_assert(offsetof(ShaderInjectData, tone_map_exposure) == 16);
static_assert(offsetof(ShaderInjectData, tone_map_highlights) == 20);
static_assert(offsetof(ShaderInjectData, tone_map_shadows) == 24);
static_assert(offsetof(ShaderInjectData, tone_map_contrast) == 28);
static_assert(offsetof(ShaderInjectData, tone_map_saturation) == 32);
static_assert(offsetof(ShaderInjectData, tone_map_highlight_saturation) == 36);
static_assert(offsetof(ShaderInjectData, tone_map_dechroma) == 40);
static_assert(offsetof(ShaderInjectData, tone_map_flare) == 44);
static_assert(offsetof(ShaderInjectData, gamma_correction) == 48);
static_assert(offsetof(ShaderInjectData, swap_chain_gamma_correction) == 52);
static_assert(offsetof(ShaderInjectData, output_encoding) == 56);
static_assert(offsetof(ShaderInjectData, color_grade_strength) == 60);
static_assert(offsetof(ShaderInjectData, tone_map_hue_shift) == 64);
static_assert(offsetof(ShaderInjectData, per_channel_blowout_restoration) == 68);
static_assert(offsetof(ShaderInjectData, fx_rcas_sharpening) == 72);
static_assert(offsetof(ShaderInjectData, fx_rcas_amount) == 76);
static_assert(offsetof(ShaderInjectData, fx_grain_strength) == 80);
static_assert(offsetof(ShaderInjectData, fx_vignette_strength) == 84);
static_assert(offsetof(ShaderInjectData, fx_chromatic_aberration) == 88);
static_assert(offsetof(ShaderInjectData, fx_bloom_strength) == 92);
static_assert(offsetof(ShaderInjectData, fx_bloom_mode) == 96);
static_assert(offsetof(ShaderInjectData, fx_bloom_saturation) == 100);
static_assert(offsetof(ShaderInjectData, fx_bloom_spread) == 104);
static_assert(offsetof(ShaderInjectData, color_correction_method) == 108);
static_assert(offsetof(ShaderInjectData, fx_skip_native_dither) == 112);
static_assert(offsetof(ShaderInjectData, fx_bloom_black_retention) == 116);
static_assert(offsetof(ShaderInjectData, grading_preset) == 120);
static_assert(offsetof(ShaderInjectData, scene_shadow_protection) == 124);
#endif

#ifndef __cplusplus

struct PushData {
#ifdef CUSTOM_PUSH_CONSTANT_PREFIX
  CUSTOM_PUSH_CONSTANT_PREFIX
#endif
  ShaderInjectData shader_injection;
};

[[vk::push_constant]]
PushData gPush;

#define shader_injection                     gPush.shader_injection
#define RENODX_IS_HDR                        (shader_injection.output_encoding == 4.0f)
#define RENODX_PEAK_WHITE_NITS               (RENODX_IS_HDR ? shader_injection.peak_white_nits : 1.0f)
#define RENODX_DIFFUSE_WHITE_NITS            (RENODX_IS_HDR ? shader_injection.diffuse_white_nits : 1.0f)
#define RENODX_GRAPHICS_WHITE_NITS           (RENODX_IS_HDR ? shader_injection.graphics_white_nits : 1.0f)
#define RENODX_TONE_MAP_TYPE                 shader_injection.tone_map_type
#define CUSTOM_VANILLA_PLUS                  (RENODX_TONE_MAP_TYPE == 2.0f)
#define CUSTOM_CINEMATIC_LOOK                (shader_injection.grading_preset == 1.0f)
#define CUSTOM_GT_TONEMAP                    (RENODX_TONE_MAP_TYPE == 0.0f || CUSTOM_VANILLA_PLUS)
#define RENODX_TONE_MAP_EXPOSURE             shader_injection.tone_map_exposure
#define RENODX_TONE_MAP_HIGHLIGHTS           shader_injection.tone_map_highlights
#define RENODX_TONE_MAP_SHADOWS              shader_injection.tone_map_shadows
#define RENODX_TONE_MAP_CONTRAST             shader_injection.tone_map_contrast
#define RENODX_TONE_MAP_SATURATION           shader_injection.tone_map_saturation
#define RENODX_TONE_MAP_HIGHLIGHT_SATURATION shader_injection.tone_map_highlight_saturation
#define RENODX_TONE_MAP_DECHROMA              shader_injection.tone_map_dechroma
#define RENODX_TONE_MAP_FLARE                shader_injection.tone_map_flare
#define RENODX_GAMMA_CORRECTION              shader_injection.gamma_correction
#define CUSTOM_SCENE_SHADOW_PROTECTION       shader_injection.scene_shadow_protection
#define RENODX_SWAP_CHAIN_GAMMA_CORRECTION   shader_injection.swap_chain_gamma_correction
#define RENODX_OUTPUT_ENCODING               shader_injection.output_encoding
#define CUSTOM_COLOR_CORRECTION_METHOD          shader_injection.color_correction_method
#define RENODX_COLOR_GRADE_STRENGTH          shader_injection.color_grade_strength
#define RENODX_TONE_MAP_HUE_SHIFT            shader_injection.tone_map_hue_shift
#define RENODX_PER_CHANNEL_BLOWOUT_RESTORATION shader_injection.per_channel_blowout_restoration
#define CUSTOM_RCAS_SHARPENING                 shader_injection.fx_rcas_sharpening
#define CUSTOM_RCAS_AMOUNT                     shader_injection.fx_rcas_amount
#define CUSTOM_SKIP_NATIVE_DITHER              shader_injection.fx_skip_native_dither
#define CUSTOM_GRAIN_STRENGTH                  shader_injection.fx_grain_strength
#define CUSTOM_VIGNETTE_STRENGTH               shader_injection.fx_vignette_strength
#define CUSTOM_CHROMATIC_ABERRATION             shader_injection.fx_chromatic_aberration
#define CUSTOM_BLOOM_STRENGTH                   shader_injection.fx_bloom_strength
#define CUSTOM_BLOOM_BLACK_RETENTION            shader_injection.fx_bloom_black_retention
#define CUSTOM_BLOOM_MODE                       shader_injection.fx_bloom_mode
#define CUSTOM_BLOOM_SATURATION                 shader_injection.fx_bloom_saturation
#define CUSTOM_BLOOM_SPREAD                      shader_injection.fx_bloom_spread


#include "../../shaders/renodx.hlsl"

#endif

#endif  // SRC_ENSHROUDED_SHARED_H_
