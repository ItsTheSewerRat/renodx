// Keep the output pass independent from the larger game-shader injection ABI.
struct SwapChainInjectData {
  float peak_white_nits;
  float diffuse_white_nits;
  float swap_chain_decoding;
  float swap_chain_gamma_correction;
  float swap_chain_custom_color_space;
  float swap_chain_clamp_color_space;
  float swap_chain_encoding;
  float swap_chain_encoding_color_space;
};

struct PushData {
  [[vk::offset(0)]]
  SwapChainInjectData swap_chain_injection;
};

[[vk::push_constant]]
PushData gPush;

#define RENODX_PEAK_WHITE_NITS                 gPush.swap_chain_injection.peak_white_nits
#define RENODX_GRAPHICS_WHITE_NITS             gPush.swap_chain_injection.diffuse_white_nits
#define RENODX_SWAP_CHAIN_DECODING             gPush.swap_chain_injection.swap_chain_decoding
#define RENODX_SWAP_CHAIN_GAMMA_CORRECTION     gPush.swap_chain_injection.swap_chain_gamma_correction
#define RENODX_SWAP_CHAIN_CUSTOM_COLOR_SPACE   gPush.swap_chain_injection.swap_chain_custom_color_space
#define RENODX_SWAP_CHAIN_SCALING_NITS         (gPush.swap_chain_injection.swap_chain_encoding < 4.0f ? 1.0f : gPush.swap_chain_injection.diffuse_white_nits)
#define RENODX_SWAP_CHAIN_CLAMP_NITS           (gPush.swap_chain_injection.swap_chain_encoding < 4.0f ? 1.0f : gPush.swap_chain_injection.peak_white_nits)
#define RENODX_SWAP_CHAIN_CLAMP_COLOR_SPACE    gPush.swap_chain_injection.swap_chain_clamp_color_space
#define RENODX_SWAP_CHAIN_ENCODING             gPush.swap_chain_injection.swap_chain_encoding
#define RENODX_SWAP_CHAIN_ENCODING_COLOR_SPACE gPush.swap_chain_injection.swap_chain_encoding_color_space
#define RENODX_SWAP_CHAIN_OUTPUT_DITHER_BITS   (gPush.swap_chain_injection.swap_chain_encoding == 4.0f ? 10.0f : 0.0f)

#include "../../shaders/renodx.hlsl"

[[vk::binding(0, 0)]]
Texture2D<float4> source_texture;

[[vk::binding(1, 0)]]
SamplerState source_sampler;

float4 main(float4 position : SV_Position,
            [[vk::location(0)]] float2 uv : TEXCOORD0) : SV_Target {
  float4 color = source_texture.Sample(source_sampler, uv);
  color.rgb = renodx::draw::SwapChainPass(color.rgb, position.xy);
  return color;
}
