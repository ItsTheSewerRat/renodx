#include "../../ui/hud_materials.hlsli"

// Decompiled from the native Endfield 1.7 DX11 shader.
Texture2D<float4> t4 : register(t4);

Texture2D<float4> t3 : register(t3);

Texture2D<float4> t2 : register(t2);

Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s4_s : register(s4);

SamplerState s3_s : register(s3);

SamplerState s2_s : register(s2);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb1 : register(b1)
{
  float4 cb1[23];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[6];
}




// 3Dmigoto declarations
#define cmp -


void main(
  float4 v0 : SV_Position0,
  float4 v1 : TEXCOORD0,
  float4 v2 : TEXCOORD1,
  float4 v3 : TEXCOORD2,
  float4 v4 : TEXCOORD3,
  float4 v5 : TEXCOORD4,
  out float4 o0 : SV_Target0)
{
  float4 r0,r1,r2,r3,r4,r5;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = 255 * v1.w;
  r0.x = round(r0.x);
  r0.w = 0.00392156886 * r0.x;
  r1.xyzw = t0.Sample(s0_s, v2.xy).xyzw;
  r2.x = cmp(0.000000 != cb1[1].y);
  r1.w = r2.x ? 1 : r1.w;
  r1.xyzw = cb0[5].xyzw + r1.xyzw;
  r0.xyz = v1.xyz;
  r2.xyzw = r1.xyzw * r0.xyzw;
  r1.yz = cmp(float2(0.5,0.5) < cb1[3].yz);
  if (r1.y != 0) {
    r2.xyz = t3.Sample(s3_s, v2.xy).xyz;
    r2.w = -r0.x * r1.x + 1;
  }
  r1.xy = cmp(float2(0.5,0.5) < cb1[2].xy);
  if (r1.x != 0) {
    r1.xw = v3.xy * cb1[14].xy + cb1[14].zw;
    r1.xw = float2(200,200) * r1.xw;
    r3.xyz = t2.Sample(s2_s, r1.xw).xyz;
    r3.xyz = float3(-1,-1,-1) + r3.xyz;
    r3.xyz = cb1[1].zzz * r3.xyz + float3(1,1,1);
    r3.xyz = cb1[1].www * r3.xyz;
    r2.xyz = saturate(r3.xyz * r2.xyz);
  }
  r1.x = cmp(0.5 < cb1[4].w);
  if (r1.x != 0) {
    r1.xw = -cb1[10].xy + v3.xy;
    r3.x = cmp(0.5 < cb1[5].w);
    if (r3.x != 0) {
      r3.x = cb1[5].x + cb1[5].x;
      r3.x = max(9.99999975e-006, r3.x);
      r3.xy = r1.xw / r3.xx;
      r3.xy = float2(0.5,0.5) + r3.xy;
      r3.xy = r3.xy * cb1[16].xy + cb1[16].zw;
      r3.x = t0.Sample(s0_s, r3.xy).w;
      r3.x = cb0[5].w + r3.x;
      r3.x = 1 + -r3.x;
      r4.xyzw = cb1[11].xyzw + -r0.xyzw;
      r2.xyzw = r3.xxxx * r4.xyzw + r0.xyzw;
    } else {
      r3.x = cb1[5].x + -cb1[5].y;
      r3.x = max(0, r3.x);
      r1.x = dot(r1.xw, r1.xw);
      r1.x = sqrt(r1.x);
      r1.w = cb1[5].x + -r3.x;
      r1.x = r1.x + -r3.x;
      r1.w = 1 / r1.w;
      r1.x = saturate(r1.x * r1.w);
      r1.w = r1.x * -2 + 3;
      r1.x = r1.x * r1.x;
      r1.x = r1.w * r1.x;
      r1.w = r1.x * -2 + 1;
      r1.x = cb1[5].z * r1.w + r1.x;
      r3.xyzw = cb1[11].xyzw + -r0.xyzw;
      r2.xyzw = r1.xxxx * r3.xyzw + r0.xyzw;
    }
  }
  r0.x = cmp(0.000000 != cb1[0].x);
  r0.yz = cmp(v2.zw < float2(0,0));
  r1.xw = cmp(v2.zw >= float2(0,0));
  r3.xyzw = cmp(cb1[6].xyzw >= v2.zzww);
  r1.xw = r1.xw ? r3.xz : 0;
  r3.xz = cb1[7].xz * v2.zw;
  r3.xz = r3.xz / cb1[6].xz;
  r4.xyzw = -cb1[6].xyzw + v2.zzww;
  r5.xy = cb1[7].yw + -cb1[7].xz;
  r4.xz = r5.xy * r4.xz;
  r5.xy = cb1[6].yw + -cb1[6].xz;
  r4.xz = r4.xz / r5.xy;
  r5.xy = cmp(float2(1,1) >= v2.zw);
  r5.zw = -cb1[7].yw + float2(1,1);
  r4.yw = r5.zw * r4.yw;
  r5.zw = -cb1[6].yw + float2(1,1);
  r4.yw = r4.yw / r5.zw;
  r4.xyzw = cb1[7].xyzw + r4.xyzw;
  r4.yw = r5.xy ? r4.yw : v2.zw;
  r3.yw = r3.yw ? r4.xz : r4.yw;
  r1.xw = r1.xw ? r3.xz : r3.yw;
  r0.yz = r0.yz ? v2.zw : r1.xw;
  r0.xy = r0.xx ? r0.yz : v2.zw;
  r0.zw = r0.xy * cb1[17].xy + cb1[17].zw;
  r0.z = t4.Sample(s4_s, r0.zw).w;
  r1.xw = cmp(float2(1,1) >= r0.xy);
  r1.xw = r1.xw ? float2(1,1) : 0;
  r0.xy = cmp(float2(0,0) >= -r0.xy);
  r0.xy = r0.xy ? float2(1,1) : 0;
  r0.xy = r1.xw * r0.xy;
  r0.x = r0.z * r0.x;
  r0.x = r0.x * r0.y;
  r0.x = r2.w * r0.x;
  r1.xw = cb1[2].zz * v2.xy;
  r3.xy = cmp(r1.xw >= -r1.xw);
  r1.xw = frac(abs(r1.xw));
  r1.xw = r3.xy ? r1.xw : -r1.xw;
  r1.xw = r1.xw * float2(2,2) + float2(-1,-1);
  r1.xw = -cb1[2].ww + abs(r1.xw);
  r3.xy = saturate(r1.xw);
  r2.w = r3.x * r3.y;
  r3.x = cb1[2].w * cb1[2].w;
  r1.xw = ceil(r1.xw);
  r1.x = -r1.x * r1.w + 1;
  r1.w = ceil(r2.w);
  r2.w = saturate(cb1[2].w * cb1[2].w + -r2.w);
  r1.w = r2.w * r1.w;
  r2.w = max(0.00100000005, r3.x);
  r1.w = r1.w / r2.w;
  r1.x = r1.x + r1.w;
  r1.w = cb1[9].w * r1.x;
  r1.x = -r1.x * cb1[9].w + 1;
  r3.xyz = cb1[9].xyz * r1.www;
  r3.xyz = r2.xyz * r1.xxx + r3.xyz;
  r1.xyw = r1.yyy ? r3.xyz : r2.xyz;
  if (r1.z != 0) {
    r2.xy = v5.xy / v5.ww;
    r2.zw = asint(cb1[4].yz);
    r2.xy = r2.xy * r2.zw;
    r2.xy = float2(0.25,0.25) * r2.xy;
    r1.z = t1.Sample(s1_s, r2.xy).x;
    r2.x = cb1[4].x * r1.z;
    r1.z = 3.14159274 * r1.z;
    r1.z = r2.x * cb1[3].w + r1.z;
    r1.z = sin(r1.z);
    r2.x = 1 + -r1.z;
    r1.z = cb1[3].w * r2.x + r1.z;
    r0.x = r1.z * r0.x;
  }
  r1.z = cmp(0.5 < cb1[22].x);
  r2.x = cmp(r1.y >= r1.w);
  r2.x = r2.x ? 1.000000 : 0;
  r2.y = r1.y + -r1.w;
  r2.x = r2.x * r2.y + r1.w;
  r2.y = cmp(r1.x >= r2.x);
  r2.y = r2.y ? 1.000000 : 0;
  r2.z = -r2.x + r1.x;
  r2.x = r2.y * r2.z + r2.x;
  r2.y = r2.x + r2.x;
  r3.xyz = r1.xyw * r0.xxx;
  r1.x = r2.x * 2 + -1;
  r1.y = cmp(0 < r1.x);
  r1.x = cmp(r1.x < 0);
  r1.x = (int)-r1.y + (int)r1.x;
  r1.x = (int)r1.x;
  r1.x = cmp(r1.x < 0);
  r1.y = -r2.x * 2 + 2;
  r1.y = max(0.00999999978, r1.y);
  r1.x = r1.x ? r2.y : r1.y;
  r1.y = 1 + -r0.x;
  r1.w = 1 + -r1.x;
  r1.x = r1.y * r1.w + r1.x;
  r3.w = 1 + -r1.x;
  r0.yzw = r3.xyz;
  r0.xyzw = r1.zzzz ? r3.xyzw : r0.yzwx;
  o0.w = cb1[0].y * -r0.w + r0.w;
  o0.xyz = r0.xyz;
  // RenoDX: preserve native material grading, then apply HUD visibility.
  o0 = EndfieldHudMaskedSprite(v2.zw, v0.xy, o0);
  if (UI_VISIBILITY < 0.5f) o0 = 0.f;
  return;
}