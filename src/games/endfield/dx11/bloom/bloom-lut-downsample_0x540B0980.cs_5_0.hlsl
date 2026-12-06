#include "../../common.hlsl"

// Reconstructed from 0x540B0980: native 8x8 dispatch, four source samples per
// thread, half-precision sample storage and separable nine-tap Gaussian kernel.
Texture2D<float4> t0 : register(t0);
Texture2D<float4> t1 : register(t1);
SamplerState s0_s : register(s0);
SamplerState s1_s : register(s1);
cbuffer cb0 : register(b0) { float4 cb0[28]; }
cbuffer cb1 : register(b1) { float4 cb1[3]; }
RWTexture2D<float4> u0 : register(u0);

groupshared float3 samples[256];
groupshared float3 horizontal[128];
static const float weights[5] = {0.2734375f, 0.21875f, 0.109375f, 0.03125f, 0.00390625f};

[numthreads(8, 8, 1)]
void main(uint3 group_id : SV_GroupID, uint3 local_id : SV_GroupThreadID,
          uint3 dispatch_id : SV_DispatchThreadID) {
  [loop]
  for (uint sample_index = 0; sample_index < 4; ++sample_index) {
    uint2 tile = local_id.xy * 2u + uint2(sample_index & 1u, sample_index >> 1u);
    float2 uv = (float2(int2(group_id.xy * 8u + tile) - 4) + 0.5f) * cb1[0].zw;
    float3 input_color = t0.SampleLevel(s0_s, uv, 0).xyz * cb0[27].x * cb1[2].w;
    // RenoDX code start: use the same HDR-aware LUT and tone mapping as uberpost.
    /* Vanilla 0x540B0980 (one of the four identical sample transforms):
  r1.yzw = cb0[27].xxx * r1.wyz;
  r1.yzw = cb1[2].www * r1.yzw;
  r1.yzw = r1.yzw * float3(5.55555582,5.55555582,5.55555582) + float3(0.0479959995,0.0479959995,0.0479959995);
  r1.yzw = max(float3(0,0,0), r1.yzw);
  r1.yzw = log2(r1.yzw);
  r1.yzw = saturate(r1.yzw * float3(0.0734997839,0.0734997839,0.0734997839) + float3(0.386036009,0.386036009,0.386036009));
  r3.xyz = cb1[2].zzz * r1.yzw;
  r1.z = floor(r3.x);
  r1.y = r1.y * cb1[2].z + -r1.z;
  r3.xw = cb1[2].xy * float2(0.5,0.5);
  r4.yz = r3.yz * cb1[2].xy + r3.xw;
  r4.x = r1.z * cb1[2].y + r4.y;
  r5.xyz = t1.SampleLevel(s1_s, r4.xz, 0).xyz;
  r6.x = cb1[2].y;
  r6.y = 0;
  r1.zw = r6.xy + r4.xz;
  r4.xyz = t1.SampleLevel(s1_s, r1.zw, 0).xyz;
  r4.xyz = r4.xyz + -r5.xyz;
  r1.yzw = r1.yyy * r4.xyz + r5.xyz;
  r4.xyz = log2(abs(r1.yzw));
  r4.xyz = float3(0.416666657,0.416666657,0.416666657) * r4.xyz;
  r4.xyz = exp2(r4.xyz);
  r4.xyz = r4.xyz * float3(1.05499995,1.05499995,1.05499995) + float3(-0.0549999997,-0.0549999997,-0.0549999997);
  r5.xyz = float3(12.9200001,12.9200001,12.9200001) * r1.yzw;
  r1.yzw = cmp(float3(0.00313080009,0.00313080009,0.00313080009) >= r1.yzw);
  r1.yzw = r1.yzw ? r5.xyz : r4.xyz;
    */
    LUTSampleResult lut_sample = LUTSAMPLE(s1_s, cb1[2].xyz, t1, input_color);
    float3 color = RENODX_TONE_MAP_TYPE == 0.f ? SDRGRADE(lut_sample) : HDRGRADE(lut_sample);
    color = renodx::color::srgb::EncodeSafe(color);
    // RenoDX code end
    color /= max(max(max(color.x, color.y), color.z), cb1[1].x) / cb1[1].x;
    samples[tile.y * 16u + tile.x] = f16tof32(f32tof16(color));
  }
  GroupMemoryBarrierWithGroupSync();

  [unroll]
  for (uint row_index = 0; row_index < 2; ++row_index) {
    uint row = local_id.y * 2u + row_index;
    uint center = row * 16u + local_id.x + 4u;
    float3 color = samples[center] * weights[0];
    [unroll]
    for (uint offset = 1; offset <= 4; ++offset) {
      color += (samples[center - offset] + samples[center + offset]) * weights[offset];
    }
    horizontal[row * 8u + local_id.x] = color;
  }
  GroupMemoryBarrierWithGroupSync();

  uint center = (local_id.y + 4u) * 8u + local_id.x;
  float3 color = horizontal[center] * weights[0];
  [unroll]
  for (uint offset = 1; offset <= 4; ++offset) {
    color += (horizontal[center - offset * 8u] + horizontal[center + offset * 8u]) * weights[offset];
  }
  u0[dispatch_id.xy] = color.xyzx * float(all(dispatch_id.xy < uint2(cb1[0].xy)));
}
