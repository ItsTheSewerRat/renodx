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

  float swap_chain_output_preset;
  float eye_adaptation_strength;
};

#ifdef __cplusplus
#include <cstddef>

static_assert(sizeof(ShaderInjectData) == 56);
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
static_assert(offsetof(ShaderInjectData, swap_chain_output_preset) == 48);
static_assert(offsetof(ShaderInjectData, eye_adaptation_strength) == 52);
#endif

#ifndef __cplusplus

struct PushData {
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
#define RENODX_SWAP_CHAIN_OUTPUT_PRESET      shader_injection.swap_chain_output_preset
#define CUSTOM_EYE_ADAPTATION_STRENGTH       shader_injection.eye_adaptation_strength

// The game applies an sRGB OETF before writing its UNORM backbuffer. The float
// proxy preserves that signal, so the proxy pass must decode it before PQ output.
#define RENODX_SWAP_CHAIN_DECODING           ENCODING_SRGB
#define RENODX_SWAP_CHAIN_SCALING_NITS       RENODX_DIFFUSE_WHITE_NITS
#define RENODX_SWAP_CHAIN_OUTPUT_DITHER_BITS 10.0f

#define RENODX_RENO_DRT_TONE_MAP_METHOD      renodx::tonemap::renodrt::config::tone_map_method::NEUTWO
#include "../../shaders/renodx.hlsl"

#endif

#endif  // SRC_ENSHROUDED_SHARED_H_
