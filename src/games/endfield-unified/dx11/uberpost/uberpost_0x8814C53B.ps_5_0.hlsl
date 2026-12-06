#include "../../common.hlsl"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 20:25:51 2026
Texture2D<float4> t3 : register(t3);

Texture2D<float4> t2 : register(t2);

Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb1 : register(b1)
{
  float4 cb1[29];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[28];
}




// 3Dmigoto declarations
#define cmp -


void main(
  float4 v0 : SV_Position0,
  float2 v1 : TEXCOORD0,
  out float4 o0 : SV_Target0)
{
  float4 r0,r1,r2,r3,r4,r5,r6,r7,r8;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = dot(cb1[26].xy, v1.xy);
  r0.x = cb1[26].z + r0.x;
  r0.y = cmp(cb1[26].w < abs(r0.x));
  if (r0.y != 0) {
    r0.x = cmp(r0.x < 0);
    r0.xyzw = r0.xxxx ? cb1[27].xyzw : cb1[28].xyzw;
    r0.xy = v1.xy * r0.xy + r0.zw;
    r0.zw = cmp(r0.xy < float2(0,0));
    r0.z = (int)r0.w | (int)r0.z;
    r1.xy = cmp(float2(1,1) < r0.xy);
    r0.w = (int)r1.y | (int)r1.x;
    r0.z = (int)r0.w | (int)r0.z;
    if (r0.z == 0) {
      r1.xyzw = t0.SampleLevel(s1_s, r0.xy, 0).xyzw;
      r2.xw = float2(0,0);
      r2.yz = cb0[0].wz;
      r3.xyzw = r2.xyzw + r0.xyxy;
      r4.xyz = t0.SampleLevel(s1_s, r3.xy, 0).xyz;
      r2.xyzw = -r2.zwxy + r0.xyxy;
      r5.xyz = t0.SampleLevel(s1_s, r2.xy, 0).xyz;
      r3.xyz = t0.SampleLevel(s1_s, r3.zw, 0).xyz;
      r2.xyz = t0.SampleLevel(s1_s, r2.zw, 0).xyz;
      r0.z = r4.x * 0.5 + r4.y;
      r0.z = r4.z * 0.5 + r0.z;
      r0.w = r5.x * 0.5 + r5.y;
      r0.w = r5.z * 0.5 + r0.w;
      r2.w = r1.x * 0.5 + r1.y;
      r2.w = r1.z * 0.5 + r2.w;
      r3.w = r3.x * 0.5 + r3.y;
      r3.w = r3.z * 0.5 + r3.w;
      r4.w = r2.x * 0.5 + r2.y;
      r4.w = r2.z * 0.5 + r4.w;
      r6.xyz = min(r5.xyz, r3.xyz);
      r6.xyz = min(r6.xyz, r4.xyz);
      r6.xyz = min(r6.xyz, r2.xyz);
      r7.xyz = max(r5.xyz, r3.xyz);
      r7.xyz = max(r7.xyz, r4.xyz);
      r7.xyz = max(r7.xyz, r2.xyz);
      r8.xyz = float3(0.25,0.25,0.25) / r7.xyz;
      r8.xyz = r8.xyz * r6.xyz;
      r7.xyz = float3(1,1,1) + -r7.xyz;
      r6.xyz = r6.xyz * float3(4,4,4) + float3(-4,-4,-4);
      r6.xyz = float3(1,1,1) / r6.xyz;
      r6.xyz = r7.xyz * r6.xyz;
      r6.xyz = max(-r8.xyz, r6.xyz);
      r5.w = max(r6.y, r6.z);
      r5.w = max(r6.x, r5.w);
      r5.w = min(0, r5.w);
      r5.w = max(-0.1875, r5.w);
      r5.w = cb1[24].x * r5.w;
      r6.x = r0.z + r0.w;
      r6.x = r6.x + r3.w;
      r6.x = r6.x + r4.w;
      r6.x = r6.x * 0.25 + -r2.w;
      r6.y = max(r2.w, r0.w);
      r6.y = max(r6.y, r0.z);
      r6.z = max(r4.w, r3.w);
      r6.y = max(r6.y, r6.z);
      r0.w = min(r2.w, r0.w);
      r0.z = min(r0.z, r0.w);
      r0.w = min(r4.w, r3.w);
      r0.z = min(r0.z, r0.w);
      r0.z = r6.y + -r0.z;
      r0.z = 1 / r0.z;
      r0.z = saturate(abs(r6.x) * r0.z);
      r0.z = r0.z * -0.5 + 1;
      r0.z = r5.w * r0.z;
      r0.w = r0.z * 4 + 1;
      r0.w = 1 / r0.w;
      r4.xyz = r5.zxy + r4.zxy;
      r2.xyz = r4.xyz + r2.zxy;
      r2.xyz = r2.xyz + r3.zxy;
      r1.xyz = r0.zzz * r2.xyz + r1.zxy;
      r1.xyz = r1.xyz * r0.www;
      r2.xyz = cb0[27].xxx * r1.xyz;
      r0.xyz = t1.SampleLevel(s1_s, r0.xy, 0).xyz;
      r0.w = -cb1[9].z + 1;
      r3.xyz = r0.zxy * r0.www;
      r3.xyz = cmp(float3(0.300000012,0.300000012,0.300000012) < r3.xyz);
      r4.xyz = log2(r0.zxy);
      r4.xyz = float3(0.330000013,0.330000013,0.330000013) * r4.xyz;
      r4.xyz = exp2(r4.xyz);
      r4.xyz = r4.xyz * float3(1.49380004,1.49380004,1.49380004) + float3(-0.699999988,-0.699999988,-0.699999988);
      r0.w = max(r2.y, r2.z);
      r0.w = max(r0.w, r2.x);
      r5.xy = -cb1[10].yx + r0.ww;
      r2.w = max(0, r5.x);
      r2.w = min(cb1[10].z, r2.w);
      r5.xzw = t3.SampleLevel(s0_s, v1.xy, 0).xyz;
      r6.xy = -cb1[1].xy + v1.xy;
      r3.w = -cb1[2].x + 1;
      r3.w = cb1[1].w * r3.w + cb1[2].x;
      r6.xy = abs(r6.xy) * r3.ww;
      r3.w = saturate(cb1[2].x * 1.04999995);
      r3.w = r3.w * 1.5 + -1;
      r3.w = cb1[1].w * r3.w + 1;
      r3.w = r6.x * r3.w;
      r4.w = cb1[2].x * 2 + -1;
      r4.w = cb1[1].w * r4.w + 1;
      r6.x = saturate(cb1[2].x + -2.79999995);
      r6.x = 5 * r6.x;
      r6.y = saturate(r6.y * r4.w + r6.x);
      r4.w = cb0[27].z + -1;
      r4.w = cb1[2].w * r4.w + 1;
      r6.z = cb0[27].z * 0.5625 + -r4.w;
      r4.w = cb1[1].w * r6.z + r4.w;
      r6.x = saturate(r4.w * r3.w);
      r6.xy = log2(r6.xy);
      r6.xy = cb1[2].zz * r6.xy;
      r6.xy = exp2(r6.xy);
      r2.w = r2.w * r2.w;
      r2.w = cb1[10].w * r2.w;
      r2.w = max(r2.w, r5.y);
      r0.w = max(9.99999975e-005, r0.w);
      r0.w = r2.w / r0.w;
      r7.xyz = r2.xyz * r0.www;
      r7.xyz = -r7.xyz * cb1[9].zzz + r2.xyz;
      r0.xyz = r3.xyz ? r4.xyz : r0.zxy;
      r0.xyz = r0.xyz * cb1[11].zxy + r7.xyz;
      r0.xyz = -r1.xyz * cb0[27].xxx + r0.xyz;
      r0.xyz = cb1[9].xxx * r0.xyz + r2.xyz;
      r0.w = saturate(cb1[3].x * 3 + -2);
      r1.x = min(r5.x, r5.z);
      r1.x = min(r1.x, r5.w);
      r1.x = -0.200000003 + r1.x;
      r1.x = cmp(r1.x >= 0);
      r1.x = r1.x ? 1.000000 : 0;
      r0.w = -cb1[3].x + r0.w;
      r0.w = r1.x * r0.w + cb1[3].x;
      r1.xyz = float3(-1,-1,-1) + r5.wxz;
      r1.xyz = r0.www * r1.xyz + float3(1,1,1);
      r0.xyz = r1.xyz * r0.xyz;
      r0.w = dot(r6.xy, r6.xy);
      r0.w = 1 + -r0.w;
      r0.w = max(0, r0.w);
      r0.w = log2(r0.w);
      r0.w = cb1[2].y * r0.w;
      r0.w = exp2(r0.w);
      // Cinematic blinks retain the native colored mask before the LUT.
      bool renodx_blink = cb1[1].w != 0.f;
      float renodx_vignette = renodx_blink ? 1.f : lerp(1.f, r0.w, VIGNETTE_STRENGTH);
      r0.w = renodx_blink ? r0.w : 1.f;
      r1.xyz = -cb1[4].zxy + float3(1,1,1);
      r1.xyz = r0.www * r1.xyz + cb1[4].zxy;
      r0.xyz = r1.xyz * r0.xyz;
      r0.xyz = cb1[7].www * r0.xyz;
      // RenoDX code start: shared Vulkan/DX11 LUT sampling and grading.
      /* Vanilla 0x8814C53B:
      r0.xyz = r0.xyz * float3(5.55555582,5.55555582,5.55555582) + float3(0.0479959995,0.0479959995,0.0479959995);
      r0.xyz = max(float3(0,0,0), r0.xyz);
      r0.xyz = log2(r0.xyz);
      r0.xyz = saturate(r0.xyz * float3(0.0734997839,0.0734997839,0.0734997839) + float3(0.386036009,0.386036009,0.386036009));
      r0.yzw = cb1[7].zzz * r0.xyz;
      r0.y = floor(r0.y);
      r1.xy = cb1[7].xy * float2(0.5,0.5);
      r1.yz = r0.zw * cb1[7].xy + r1.xy;
      r1.x = r0.y * cb1[7].y + r1.y;
      r2.xyz = t2.SampleLevel(s1_s, r1.xz, 0).xyz;
      r3.x = cb1[7].y;
      r3.y = 0;
      r0.zw = r3.xy + r1.xz;
      r1.xyz = t2.SampleLevel(s1_s, r0.zw, 0).xyz;
      r0.x = r0.x * cb1[7].z + -r0.y;
      r0.yzw = r1.xyz + -r2.xyz;
      r0.xyz = r0.xxx * r0.yzw + r2.xyz;
      */
      LUTSampleResult lut_sample = LUTSAMPLE(s1_s, cb1[7].xyz, t2, r0.yzx);
      r0.xyz = (RENODX_TONE_MAP_TYPE == 0.f ? SDRGRADE(lut_sample) : HDRGRADE(lut_sample)) * renodx_vignette;
      // RenoDX code end
      // RenoDX: capture color before native sRGB calculations reuse its registers.
      float3 renodx_encoded = renodx::color::srgb::EncodeSafe(r0.xyz);
      r1.xyz = float3(12.9200001,12.9200001,12.9200001) * r0.xyz;
      r2.xyz = log2(abs(r0.xyz));
      r2.xyz = float3(0.416666657,0.416666657,0.416666657) * r2.xyz;
      r2.xyz = exp2(r2.xyz);
      r2.xyz = r2.xyz * float3(1.05499995,1.05499995,1.05499995) + float3(-0.0549999997,-0.0549999997,-0.0549999997);
      r0.xyz = cmp(float3(0.00313080009,0.00313080009,0.00313080009) >= r0.xyz);
      // RenoDX code start: preserve extended values through sRGB encoding.
      /* Vanilla 0x8814C53B:
      r0.xyz = r0.xyz ? r1.xyz : r2.xyz;
      */
      r0.xyz = renodx_encoded;
      // RenoDX code end
      r1.xy = cb0[0].xy * v1.xy;
      r0.w = dot(float2(171,231), r1.xy);
      r1.xyz = float3(0.00970873795,0.0140845068,0.010309278) * r0.www;
      r1.xyz = frac(r1.xyz);
      r1.xyz = float3(-0.5,-0.5,-0.5) + r1.xyz;
      // RenoDX code start: replace SDR dither with optional linear grain.
      /* Vanilla 0x8814C53B:
      o0.xyz = r1.xyz * float3(0.0013725491,0.0013725491,0.0013725491) + r0.xyz;
      */
      o0.xyz = r0.xyz;
      // RenoDX code end
      o0.w = min(1, r1.w);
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
