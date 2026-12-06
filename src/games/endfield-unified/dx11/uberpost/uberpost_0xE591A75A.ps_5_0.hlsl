#include "../../common.hlsl"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 20:16:12 2026
Texture2D<float4> t2 : register(t2);

Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s0_s : register(s0);

cbuffer cb0 : register(b0)
{
  float4 cb0[29];
}




// 3Dmigoto declarations
#define cmp -


void main(
  float4 v0 : SV_Position0,
  float2 v1 : TEXCOORD0,
  out float4 o0 : SV_Target0)
{
  const float4 icb[] = { { 0.500000, 0, 0, 0},
                              { 1.000000, 0, 0, 0},
                              { 1.500000, 0, 0, 0},
                              { 2.000000, 0, 0, 0},
                              { 2.500000, 0, 0, 0} };
  float4 r0,r1,r2,r3,r4,r5;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = dot(cb0[26].xy, v1.xy);
  r0.x = cb0[26].z + r0.x;
  r0.y = cmp(cb0[26].w < abs(r0.x));
  if (r0.y != 0) {
    r0.x = cmp(r0.x < 0);
    r0.xyzw = r0.xxxx ? cb0[27].xyzw : cb0[28].xyzw;
    r0.zw = v1.xy * r0.xy + r0.zw;
    r1.xy = cmp(r0.zw < float2(0,0));
    r1.x = (int)r1.y | (int)r1.x;
    r1.yz = cmp(float2(1,1) < r0.zw);
    r1.y = (int)r1.z | (int)r1.y;
    r1.x = (int)r1.y | (int)r1.x;
    if (r1.x == 0) {
      r1.xyzw = t0.SampleLevel(s0_s, r0.zw, 0).xyzw;
      r2.xy = -cb0[0].xy + v1.xy;
      r2.z = dot(r2.xy, r2.xy);
      r2.z = sqrt(r2.z);
      r2.w = log2(r2.z);
      r2.w = cb0[0].w * r2.w;
      r2.w = exp2(r2.w);
      r2.xy = r2.xy * r2.ww;
      r2.z = max(0.00999999978, r2.z);
      r2.z = 1 / r2.z;
      r2.z = -1 + r2.z;
      r2.z = cb0[25].z * r2.z + 1;
      r2.xy = r2.xy * r2.zz;
      r0.xy = r2.xy * r0.xy;
      r2.xyz = r1.zxy;
      r2.w = 0;
      while (true) {
        r3.x = cmp((int)r2.w >= 5);
        if (r3.x != 0) break;
      /* Vanilla 0xE591A75A: r3.x = icb[r2.w+0].x * cb0[0].z; */
        r3.x = icb[r2.w+0].x * (cb0[0].z * CHROMATIC_ABERRATION_STRENGTH); // RenoDX: aberration strength.
        r3.xy = -r0.xy * r3.xx + r0.zw;
        r3.xyz = t0.SampleLevel(s0_s, r3.xy, 0).xyz;
        r3.xyz = r3.xyz + r2.yzx;
        r3.w = (int)r2.w + 1;
        r2.xyzw = r3.zxyw;
        continue;
      }
      r1.xyz = float3(0.166666672,0.166666672,0.166666672) * r2.xyz;
      r0.xyzw = t1.SampleLevel(s0_s, r0.zw, 0).xyzw;
      r2.w = -cb0[9].z + 1;
      r3.xyz = r2.www * r0.zxy;
      r3.xyz = cmp(float3(0.300000012,0.300000012,0.300000012) < r3.xyz);
      r4.xyz = log2(r0.zxy);
      r4.xyz = float3(0.330000013,0.330000013,0.330000013) * r4.xyz;
      r4.xyz = exp2(r4.xyz);
      r4.xyz = r4.xyz * float3(1.49380004,1.49380004,1.49380004) + float3(-0.699999988,-0.699999988,-0.699999988);
      r2.w = max(r1.y, r1.z);
      r2.w = max(r2.w, r1.x);
      r5.xy = -cb0[10].yx + r2.ww;
      r3.w = max(0, r5.x);
      r3.w = min(cb0[10].z, r3.w);
      r3.w = r3.w * r3.w;
      r3.w = cb0[10].w * r3.w;
      r3.w = max(r3.w, r5.y);
      r2.w = max(9.99999975e-005, r2.w);
      r2.w = r3.w / r2.w;
      r5.xyz = r2.www * r1.xyz;
      r5.xyz = -r5.xyz * cb0[9].zzz + r1.xyz;
      r0.xyz = r3.xyz ? r4.xyz : r0.zxy;
      r0.xyz = r0.xyz * cb0[11].zxy + r5.xyz;
      r0.xyz = -r2.xyz * float3(0.166666672,0.166666672,0.166666672) + r0.xyz;
      r0.xyz = cb0[9].xxx * r0.xyz + r1.xyz;
      o0.w = saturate(r1.w + r0.w);
      r0.w = cb0[16].z + cb0[16].x;
      r1.x = dot(cb0[16].xx, cb0[16].zz);
      r0.w = -r1.x + r0.w;
      r1.xyz = cb0[7].www * r0.xyz;
      // RenoDX code start: shared Vulkan/DX11 LUT sampling and grading.
      /* Vanilla 0xE591A75A:
      r1.xyz = r1.xyz * float3(5.55555582,5.55555582,5.55555582) + float3(0.0479959995,0.0479959995,0.0479959995);
      r1.xyz = max(float3(0,0,0), r1.xyz);
      r1.xyz = log2(r1.xyz);
      r1.xyz = saturate(r1.xyz * float3(0.0734997839,0.0734997839,0.0734997839) + float3(0.386036009,0.386036009,0.386036009));
      r1.yzw = cb0[7].zzz * r1.xyz;
      r0.x = floor(r1.y);
      r2.xy = cb0[7].xy * float2(0.5,0.5);
      r2.yz = r1.zw * cb0[7].xy + r2.xy;
      r2.x = r0.x * cb0[7].y + r2.y;
      r1.yzw = t2.SampleLevel(s0_s, r2.xz, 0).xyz;
      r3.x = cb0[7].y;
      r3.y = 0;
      r2.xy = r3.xy + r2.xz;
      r2.xyz = t2.SampleLevel(s0_s, r2.xy, 0).xyz;
      r0.x = r1.x * cb0[7].z + -r0.x;
      r2.xyz = r2.xyz + -r1.yzw;
      r1.xyz = r0.xxx * r2.xyz + r1.yzw;
      */
      LUTSampleResult lut_sample = LUTSAMPLE(s0_s, cb0[7].xyz, t2, r1.yzx);
      r1.xyz = (RENODX_TONE_MAP_TYPE == 0.f ? SDRGRADE(lut_sample) : HDRGRADE(lut_sample)) * 1.f;
      // RenoDX code end
      // RenoDX: capture color before native sRGB calculations reuse its registers.
      float3 renodx_encoded = renodx::color::srgb::EncodeSafe(r1.xyz);
      r2.xyz = float3(12.9200001,12.9200001,12.9200001) * r1.xyz;
      r3.xyz = log2(abs(r1.xyz));
      r3.xyz = float3(0.416666657,0.416666657,0.416666657) * r3.xyz;
      r3.xyz = exp2(r3.xyz);
      r3.xyz = r3.xyz * float3(1.05499995,1.05499995,1.05499995) + float3(-0.0549999997,-0.0549999997,-0.0549999997);
      r1.xyz = cmp(float3(0.00313080009,0.00313080009,0.00313080009) >= r1.xyz);
      r0.x = 1 + -r0.w;
      r0.xz = -cb0[16].yy + r0.xw;
      r0.z = r0.z + -r0.x;
      r0.x = r0.y + -r0.x;
      r0.y = 1 / r0.z;
      r0.x = saturate(r0.x * r0.y);
      r0.y = r0.x * -2 + 3;
      r0.x = r0.x * r0.x;
      r0.z = r0.y * r0.x;
      // RenoDX code start: preserve extended values through sRGB encoding.
      /* Vanilla 0xE591A75A:
      r1.xyz = r1.xyz ? r2.xyz : r3.xyz;
      */
      r1.xyz = renodx_encoded;
      // RenoDX code end
      r0.x = -r0.y * r0.x + 1;
      r0.xyw = cb0[22].xyz * r0.xxx;
      r0.xyz = cb0[21].xyz * r0.zzz + r0.xyw;
      r0.xyz = r0.xyz + -r1.xyz;
      o0.xyz = cb0[20].www * r0.xyz + r1.xyz;
      // RenoDX code start: encode the HDR intermediate after native compositing.
      o0.xyz = renodx::color::srgb::DecodeSafe(o0.xyz);
      if (CUSTOM_GRAIN_STRENGTH > 0.f) {
        o0.xyz = renodx::effects::ApplyFilmGrain(o0.xyz, v1.xy, CUSTOM_RANDOM, CUSTOM_GRAIN_STRENGTH * 0.03f);
      }
      o0.xyz = renodx::draw::RenderIntermediatePass(o0.xyz);
      // RenoDX code end
    } else {
      o0.xyzw = float4(0,0,0,1);
    }
  } else {
    o0.xyzw = float4(0,0,0,1);
  }
  return;
}
