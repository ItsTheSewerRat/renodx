#include "../../common.hlsl"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 20:16:12 2026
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
  float4 r0,r1,r2,r3;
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
      r0.xyzw = t0.SampleLevel(s1_s, r0.xy, 0).xyzw;
      r1.xyz = t2.SampleLevel(s0_s, v1.xy, 0).xyz;
      r2.xy = -cb1[1].xy + v1.xy;
      r1.w = -cb1[2].x + 1;
      r1.w = cb1[1].w * r1.w + cb1[2].x;
      r2.xy = abs(r2.xy) * r1.ww;
      r1.w = saturate(cb1[2].x * 1.04999995);
      r1.w = r1.w * 1.5 + -1;
      r1.w = cb1[1].w * r1.w + 1;
      r1.w = r2.x * r1.w;
      r2.x = cb1[2].x * 2 + -1;
      r2.x = cb1[1].w * r2.x + 1;
      r2.z = saturate(cb1[2].x + -2.79999995);
      r2.z = 5 * r2.z;
      r2.y = saturate(r2.y * r2.x + r2.z);
      r2.z = cb0[27].z + -1;
      r2.z = cb1[2].w * r2.z + 1;
      r2.w = cb0[27].z * 0.5625 + -r2.z;
      r2.z = cb1[1].w * r2.w + r2.z;
      r2.x = saturate(r2.z * r1.w);
      r2.xy = log2(r2.xy);
      r2.xy = cb1[2].zz * r2.xy;
      r2.xy = exp2(r2.xy);
      r0.xyz = cb0[27].xxx * r0.zxy;
      r1.w = saturate(cb1[3].x * 3 + -2);
      r2.z = min(r1.x, r1.y);
      r2.z = min(r2.z, r1.z);
      r2.z = -0.200000003 + r2.z;
      r2.z = cmp(r2.z >= 0);
      r2.z = r2.z ? 1.000000 : 0;
      r1.w = -cb1[3].x + r1.w;
      r1.w = r2.z * r1.w + cb1[3].x;
      r1.xyz = float3(-1,-1,-1) + r1.zxy;
      r1.xyz = r1.www * r1.xyz + float3(1,1,1);
      r0.xyz = r1.xyz * r0.xyz;
      r1.x = dot(r2.xy, r2.xy);
      r1.x = 1 + -r1.x;
      r1.x = max(0, r1.x);
      r1.x = log2(r1.x);
      r1.x = cb1[2].y * r1.x;
      r1.x = exp2(r1.x);
      // Cinematic blinks retain the native colored mask before the LUT.
      bool renodx_blink = cb1[1].w != 0.f;
      float renodx_vignette = renodx_blink ? 1.f : lerp(1.f, r1.x, VIGNETTE_STRENGTH);
      r1.x = renodx_blink ? r1.x : 1.f;
      r1.yzw = -cb1[4].zxy + float3(1,1,1);
      r1.xyz = r1.xxx * r1.yzw + cb1[4].zxy;
      r0.xyz = r1.xyz * r0.xyz;
      r0.xyz = cb1[7].www * r0.xyz;
      // RenoDX code start: shared Vulkan/DX11 LUT sampling and grading.
      /* Vanilla 0x074841A9:
      r0.xyz = r0.xyz * float3(5.55555582,5.55555582,5.55555582) + float3(0.0479959995,0.0479959995,0.0479959995);
      r0.xyz = max(float3(0,0,0), r0.xyz);
      r0.xyz = log2(r0.xyz);
      r0.xyz = saturate(r0.xyz * float3(0.0734997839,0.0734997839,0.0734997839) + float3(0.386036009,0.386036009,0.386036009));
      r1.xyz = cb1[7].zzz * r0.xyz;
      r0.y = floor(r1.x);
      r1.xw = cb1[7].xy * float2(0.5,0.5);
      r1.yz = r1.yz * cb1[7].xy + r1.xw;
      r1.x = r0.y * cb1[7].y + r1.y;
      r2.xyz = t1.SampleLevel(s1_s, r1.xz, 0).xyz;
      r3.x = cb1[7].y;
      r3.y = 0;
      r1.xy = r3.xy + r1.xz;
      r1.xyz = t1.SampleLevel(s1_s, r1.xy, 0).xyz;
      r0.x = r0.x * cb1[7].z + -r0.y;
      r1.xyz = r1.xyz + -r2.xyz;
      r0.xyz = r0.xxx * r1.xyz + r2.xyz;
      */
      LUTSampleResult lut_sample = LUTSAMPLE(s1_s, cb1[7].xyz, t1, r0.yzx);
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
      /* Vanilla 0x074841A9:
      r0.xyz = r0.xyz ? r1.xyz : r2.xyz;
      */
      r0.xyz = renodx_encoded;
      // RenoDX code end
      r1.xy = cb0[0].xy * v1.xy;
      r1.x = dot(float2(171,231), r1.xy);
      r1.xyz = float3(0.00970873795,0.0140845068,0.010309278) * r1.xxx;
      r1.xyz = frac(r1.xyz);
      r1.xyz = float3(-0.5,-0.5,-0.5) + r1.xyz;
      // RenoDX code start: replace SDR dither with optional linear grain.
      /* Vanilla 0x074841A9:
      o0.xyz = r1.xyz * float3(0.0013725491,0.0013725491,0.0013725491) + r0.xyz;
      */
      o0.xyz = r0.xyz;
      // RenoDX code end
      o0.w = min(1, r0.w);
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
