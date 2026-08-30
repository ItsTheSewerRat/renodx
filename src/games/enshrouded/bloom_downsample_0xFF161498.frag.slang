#include "./shared.h"

[[vk::binding(0, 0)]]
Texture2D<float4> source_texture;

[[vk::binding(1, 0)]]
SamplerState source_sampler;

float BloomLuminance(float3 color) {
  return renodx::color::y::from::BT709(max(color, 0.0f.xxx));
}

float BloomSourceWeight(
    float3 color,
    float local_luminance,
    float nits_per_scene_luminance,
    float gate_start_nits,
    float gate_end_nits) {
  float luminance = BloomLuminance(color);
  float local_weight = saturate((luminance - local_luminance) / max(luminance, 0.0001f));
  float absolute_weight = smoothstep(
      gate_start_nits,
      gate_end_nits,
      luminance * nits_per_scene_luminance);
  return absolute_weight * max(local_weight * local_weight * 4.0f, 1.0f);
}

float4 main([[vk::location(0)]] float2 uv : TEXCOORD0) : SV_Target {
  float3 center = source_texture.SampleLevel(source_sampler, uv, 0.0f).rgb;
  float3 diagonal_pp = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, 1)).rgb;
  float3 diagonal_np = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, 1)).rgb;
  float3 diagonal_pn = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(1, -1)).rgb;
  float3 diagonal_nn = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-1, -1)).rgb;
  float3 axis_p0 = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(2, 0)).rgb;
  float3 axis_n0 = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-2, 0)).rgb;
  float3 axis_0p = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(0, 2)).rgb;
  float3 axis_0n = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(0, -2)).rgb;
  float3 far_pp = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(2, 2)).rgb;
  float3 far_np = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-2, 2)).rgb;
  float3 far_pn = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(2, -2)).rgb;
  float3 far_nn = source_texture.SampleLevel(source_sampler, uv, 0.0f, int2(-2, -2)).rgb;

  float3 output_color = (center + diagonal_pp + diagonal_np + diagonal_pn + diagonal_nn) * 0.125f;
  output_color += (axis_p0 + axis_n0 + axis_0p + axis_0n) * 0.0625f;
  output_color += (far_pp + far_np + far_pn + far_nn) * 0.03125f;

  if (CUSTOM_BLOOM_MODE >= 2.0f) {
    float peak_luminance = BloomLuminance(center);
    peak_luminance = max(peak_luminance, BloomLuminance(diagonal_pp));
    peak_luminance = max(peak_luminance, BloomLuminance(diagonal_np));
    peak_luminance = max(peak_luminance, BloomLuminance(diagonal_pn));
    peak_luminance = max(peak_luminance, BloomLuminance(diagonal_nn));
    peak_luminance = max(peak_luminance, BloomLuminance(axis_p0));
    peak_luminance = max(peak_luminance, BloomLuminance(axis_n0));
    peak_luminance = max(peak_luminance, BloomLuminance(axis_0p));
    peak_luminance = max(peak_luminance, BloomLuminance(axis_0n));
    peak_luminance = max(peak_luminance, BloomLuminance(far_pp));
    peak_luminance = max(peak_luminance, BloomLuminance(far_np));
    peak_luminance = max(peak_luminance, BloomLuminance(far_pn));
    peak_luminance = max(peak_luminance, BloomLuminance(far_nn));

    renodx::draw::Config tone_map_config = renodx::draw::BuildConfig();
    float gate_start_nits = RENODX_DIFFUSE_WHITE_NITS;
    float gate_end_nits = max(
        min(RENODX_DIFFUSE_WHITE_NITS * 2.0f, RENODX_PEAK_WHITE_NITS),
        gate_start_nits + 1.0f);
    float mapped_peak_nits = BloomLuminance(
        renodx::draw::ToneMapPass(peak_luminance.xxx, tone_map_config))
        * RENODX_DIFFUSE_WHITE_NITS;
    float nits_per_scene_luminance = mapped_peak_nits / max(peak_luminance, 0.0001f);
    float filtered_luminance = BloomLuminance(output_color);
    output_color = (
        center * BloomSourceWeight(center, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + diagonal_pp * BloomSourceWeight(diagonal_pp, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + diagonal_np * BloomSourceWeight(diagonal_np, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + diagonal_pn * BloomSourceWeight(diagonal_pn, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + diagonal_nn * BloomSourceWeight(diagonal_nn, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)) * 0.125f;
    output_color += (
        axis_p0 * BloomSourceWeight(axis_p0, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + axis_n0 * BloomSourceWeight(axis_n0, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + axis_0p * BloomSourceWeight(axis_0p, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + axis_0n * BloomSourceWeight(axis_0n, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)) * 0.0625f;
    output_color += (
        far_pp * BloomSourceWeight(far_pp, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + far_np * BloomSourceWeight(far_np, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + far_pn * BloomSourceWeight(far_pn, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)
        + far_nn * BloomSourceWeight(far_nn, filtered_luminance, nits_per_scene_luminance, gate_start_nits, gate_end_nits)) * 0.03125f;
  }

  return float4(output_color, 1.0f);
}
