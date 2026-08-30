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
  float tone_map_blowout;
  float tone_map_flare;

  float eye_adaptation_strength;
  float gamma_correction;
  float swap_chain_gamma_correction;
  float output_encoding;

  float color_grade_strength;
  float tone_map_hue_shift;
  float per_channel_blowout_restoration;
  float atmospheric_fog_strength;

  float post_texture_blend_strength;
  float native_filmic_strength;
  float game_lut_strength;
  float ui_composite_strength;

  float screen_overlay_strength;
  float color_overlay_strength;
  float output_dither_strength;
};

#ifdef __cplusplus
#include <cstddef>

static_assert(sizeof(ShaderInjectData) == 108);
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
static_assert(offsetof(ShaderInjectData, tone_map_blowout) == 40);
static_assert(offsetof(ShaderInjectData, tone_map_flare) == 44);
static_assert(offsetof(ShaderInjectData, eye_adaptation_strength) == 48);
static_assert(offsetof(ShaderInjectData, gamma_correction) == 52);
static_assert(offsetof(ShaderInjectData, swap_chain_gamma_correction) == 56);
static_assert(offsetof(ShaderInjectData, output_encoding) == 60);
static_assert(offsetof(ShaderInjectData, color_grade_strength) == 64);
static_assert(offsetof(ShaderInjectData, tone_map_hue_shift) == 68);
static_assert(offsetof(ShaderInjectData, per_channel_blowout_restoration) == 72);
static_assert(offsetof(ShaderInjectData, atmospheric_fog_strength) == 76);
static_assert(offsetof(ShaderInjectData, post_texture_blend_strength) == 80);
static_assert(offsetof(ShaderInjectData, native_filmic_strength) == 84);
static_assert(offsetof(ShaderInjectData, game_lut_strength) == 88);
static_assert(offsetof(ShaderInjectData, ui_composite_strength) == 92);
static_assert(offsetof(ShaderInjectData, screen_overlay_strength) == 96);
static_assert(offsetof(ShaderInjectData, color_overlay_strength) == 100);
static_assert(offsetof(ShaderInjectData, output_dither_strength) == 104);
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
#define RENODX_PEAK_WHITE_NITS               shader_injection.peak_white_nits
#define RENODX_DIFFUSE_WHITE_NITS            shader_injection.diffuse_white_nits
#define RENODX_GRAPHICS_WHITE_NITS           shader_injection.graphics_white_nits
#define RENODX_TONE_MAP_TYPE                 shader_injection.tone_map_type
#define RENODX_TONE_MAP_EXPOSURE             shader_injection.tone_map_exposure
#define RENODX_TONE_MAP_HIGHLIGHTS           shader_injection.tone_map_highlights
#define RENODX_TONE_MAP_SHADOWS              shader_injection.tone_map_shadows
#define RENODX_TONE_MAP_CONTRAST             shader_injection.tone_map_contrast
#define RENODX_TONE_MAP_SATURATION           shader_injection.tone_map_saturation
#define RENODX_TONE_MAP_HIGHLIGHT_SATURATION shader_injection.tone_map_highlight_saturation
#define RENODX_TONE_MAP_BLOWOUT              shader_injection.tone_map_blowout
#define RENODX_TONE_MAP_FLARE                shader_injection.tone_map_flare
#define CUSTOM_EYE_ADAPTATION_STRENGTH       shader_injection.eye_adaptation_strength
#define RENODX_GAMMA_CORRECTION              shader_injection.gamma_correction
#define RENODX_SWAP_CHAIN_GAMMA_CORRECTION   shader_injection.swap_chain_gamma_correction
#define RENODX_OUTPUT_ENCODING               shader_injection.output_encoding
#define RENODX_COLOR_GRADE_STRENGTH          shader_injection.color_grade_strength
#define RENODX_TONE_MAP_HUE_SHIFT            shader_injection.tone_map_hue_shift
#define RENODX_PER_CHANNEL_BLOWOUT_RESTORATION shader_injection.per_channel_blowout_restoration
#define CUSTOM_ATMOSPHERIC_FOG_STRENGTH       shader_injection.atmospheric_fog_strength
#define CUSTOM_POST_TEXTURE_BLEND_STRENGTH     shader_injection.post_texture_blend_strength
#define CUSTOM_NATIVE_FILMIC_STRENGTH          shader_injection.native_filmic_strength
#define CUSTOM_GAME_LUT_STRENGTH                shader_injection.game_lut_strength
#define CUSTOM_UI_COMPOSITE_STRENGTH            shader_injection.ui_composite_strength
#define CUSTOM_SCREEN_OVERLAY_STRENGTH          shader_injection.screen_overlay_strength
#define CUSTOM_COLOR_OVERLAY_STRENGTH           shader_injection.color_overlay_strength
#define CUSTOM_OUTPUT_DITHER_STRENGTH           shader_injection.output_dither_strength

#define RENODX_RENO_DRT_TONE_MAP_METHOD      renodx::tonemap::renodrt::config::tone_map_method::NEUTWO

#include "../../shaders/renodx.hlsl"

#endif

#endif  // SRC_ENSHROUDED_SHARED_H_
