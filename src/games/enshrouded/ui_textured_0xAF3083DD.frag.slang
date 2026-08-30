#include "./shared.h"
#include "./ui.slang"

[[vk::binding(1, 0)]]
cbuffer UIParams : register(b1, space0) {
  float4 ui_params[2];
};

[[vk::binding(2, 0)]]
Texture2D<float4> ui_texture;

[[vk::binding(3, 0)]]
SamplerState ui_sampler;

float4 main(float4 position : SV_Position,
            [[vk::location(0)]] float2 uv : TEXCOORD0,
            [[vk::location(1)]] float4 vertex_color : COLOR0) : SV_Target {
  float4 texture_color = ui_texture.Sample(ui_sampler, uv);
  if (ui_params[1].z > 0.0f) {
    float2 offset = ui_params[1].zw;
    texture_color += ui_texture.Sample(ui_sampler, uv + float2(offset.x, 0.0f));
    texture_color += ui_texture.Sample(ui_sampler, uv + float2(0.0f, offset.y));
    texture_color += ui_texture.Sample(ui_sampler, uv + offset);
    texture_color /= 4.0f;
  }

  vertex_color.rgb *= vertex_color.a;
  float4 output_color = saturate(texture_color) * vertex_color;
  output_color.rgb = ScaleUIPremultiplied(output_color.rgb, output_color.a);

  if (RENODX_TONE_MAP_TYPE == 0.0f) {
    float random = dot(float2(171.0f, 231.0f), position.xy);
    output_color.rgb += (frac(random.xxx / float3(103.0f, 71.0f, 97.0f)) - 0.5f) / 255.0f;
  }
  return output_color;
}
