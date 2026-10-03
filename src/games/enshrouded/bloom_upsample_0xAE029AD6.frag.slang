#include "./shared.h"

[[vk::binding(0, 0)]]
Texture2D<float4> source_texture;

[[vk::binding(1, 0)]]
SamplerState source_sampler;

float4 main([[vk::location(0)]] float2 uv : TEXCOORD0) : SV_Target {
  float3 center = source_texture.SampleLevel(source_sampler, uv, 0.0f).rgb;
  float3 output_color;
  if (CUSTOM_BLOOM_MODE >= 2.0f) {
    uint width;
    uint height;
    uint levels;
    source_texture.GetDimensions(0, width, height, levels);
    float3 axis = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, 0)).rgb;
    axis += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, 0)).rgb;
    axis += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(0, 1)).rgb;
    axis += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(0, -1)).rgb;
    float3 diagonal = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, 1)).rgb;
    diagonal += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, 1)).rgb;
    diagonal += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, -1)).rgb;
    diagonal += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, -1)).rgb;
    output_color = (center * 0.25f) + (axis * 0.125f) + (diagonal * 0.0625f);

    float cutoff = lerp(180.0f, 48.0f, CUSTOM_BLOOM_SPREAD);
    float level_weight = smoothstep(cutoff * 0.5f, cutoff, min(float(width), float(height)));
    float halo_gain = lerp(1.0f, 1.35f, CUSTOM_BLOOM_SPREAD);
    output_color *= level_weight * halo_gain;
  } else {
    float3 axis = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, 0)).rgb;
    axis += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, 0)).rgb;
    axis += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(0, 1)).rgb;
    axis += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(0, -1)).rgb;
    float3 diagonal = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, 1)).rgb;
    diagonal += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, 1)).rgb;
    diagonal += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, -1)).rgb;
    diagonal += source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, -1)).rgb;
    output_color = (center * 0.25f) + (axis * 0.125f) + (diagonal * 0.0625f);
  }

  return float4(output_color, 1.0f);
}
