#include "./shared.h"

[[vk::binding(0, 0)]]
Texture2D<float4> source_texture;

[[vk::binding(1, 0)]]
SamplerState source_sampler;

float4 main(float4 position : SV_Position,
            [[vk::location(0)]] float2 uv : TEXCOORD0) : SV_Target {
  float4 color = source_texture.Sample(source_sampler, uv);
  color.rgb = renodx::draw::SwapChainPass(color.rgb, uv);
  return color;
}
