#ifndef SRC_ENSHROUDED_LUT_HLSL_
#define SRC_ENSHROUDED_LUT_HLSL_

[[vk::binding(6, 0)]]
StructuredBuffer<float4> extended_lut;

float3 SampleSceneLutCell(float3 color) {
  const float log_scale = 0.24416099488735199f / log2(10.0f);
  float3 position = (log2(color * 5.555555820465088f + 0.047995999455452f)
                     * log_scale + 0.3860360085964203f) * 32.0f;
  // The first three native nodes decode to black.
  uint3 low = uint3(clamp(floor(position), 2.0f, 31.0f));
  float3 low_color = max((exp2((float3(low) / 32.0f - 0.3860360085964203f) / log_scale)
                          - 0.047995999455452f) / 5.555555820465088f, 0.0f);
  float3 high_color = max((exp2((float3(low + 1u) / 32.0f - 0.3860360085964203f) / log_scale)
                           - 0.047995999455452f) / 5.555555820465088f, 0.0f);
  float3 weight = (color - low_color) / (high_color - low_color);
  uint index = low.x + low.y * 33u + low.z * 1089u;
  float3 bottom = lerp(lerp(extended_lut[index].rgb, extended_lut[index + 1u].rgb, weight.x),
                       lerp(extended_lut[index + 33u].rgb, extended_lut[index + 34u].rgb, weight.x), weight.y);
  float3 top = lerp(lerp(extended_lut[index + 1089u].rgb, extended_lut[index + 1090u].rgb, weight.x),
                    lerp(extended_lut[index + 1122u].rgb, extended_lut[index + 1123u].rgb, weight.x), weight.y);
  return lerp(bottom, top, weight.z);
}

float3 SampleExtendedSceneLut(float3 color) {
  const float log_scale = 0.24416099488735199f / log2(10.0f);
  const float maximum = (exp2((1.0f - 0.3860360085964203f) / log_scale) - 0.047995999455452f) / 5.555555820465088f;
  const float previous = (exp2((31.0f / 32.0f - 0.3860360085964203f) / log_scale) - 0.047995999455452f) / 5.555555820465088f;
  const float first = (exp2((3.0f / 32.0f - 0.3860360085964203f) / log_scale) - 0.047995999455452f) / 5.555555820465088f;
  float3 base_color = clamp(color, 0.0f, maximum);
  float3 base = SampleSceneLutCell(base_color);
  float3 result = base;
  // Extend each edge separately to avoid amplifying near-black rounding errors.
  for (uint axis = 0; axis < 3; ++axis) {
    if (color[axis] != base_color[axis]) {
      float3 reference = base_color;
      reference[axis] = color[axis] < 0.0f ? clamp(-color[axis], first, maximum) : previous;
      result += (SampleSceneLutCell(reference) - base)
                * ((color[axis] - base_color[axis]) / (reference[axis] - base_color[axis]));
    }
  }
  return result;
}
#endif
