#include "./shared.h"
#include "./ui.slang"

[[vk::binding(1, 0)]]
cbuffer UIParams : register(b1, space0) {
  float4 ui_params[3];
};

[[vk::binding(2, 0)]]
Texture2D<float4> ui_texture;

[[vk::binding(3, 0)]]
SamplerState ui_sampler;

float4 main([[vk::location(0)]] float2 uv : TEXCOORD0,
            [[vk::location(1)]] float4 vertex_color : COLOR0) : SV_Target {
  float2 texel_offset = ui_params[0].zw * 0.5f;
  float coverage = (
      ui_texture.Sample(ui_sampler, uv + float2(0.0f, texel_offset.y)).r
      + ui_texture.Sample(ui_sampler, uv - float2(0.0f, texel_offset.y)).r
      + ui_texture.Sample(ui_sampler, uv + float2(texel_offset.x, 0.0f)).r
      + ui_texture.Sample(ui_sampler, uv - float2(texel_offset.x, 0.0f)).r
      + 2.0f * ui_texture.Sample(ui_sampler, uv).r) / 6.0f;

  float edge = ui_params[0].x;
  float4 output_color;
  if (ui_params[0].y > 0.0f) {
    float outer_coverage = smoothstep(0.5f - ui_params[0].y - edge, 0.5f - ui_params[0].y + edge, coverage);
    float inner_coverage = smoothstep(0.5f - edge, 0.5f + edge, coverage);
    output_color = lerp(ui_params[2], ui_params[1], inner_coverage) * outer_coverage;
  } else {
    output_color = ui_params[1] * smoothstep(0.5f - edge, 0.5f + edge, coverage);
  }

  output_color.rgb *= vertex_color.rgb;
  output_color *= vertex_color.a;
  output_color.rgb = ScaleUIPremultiplied(output_color.rgb, output_color.a);
  return output_color;
}
