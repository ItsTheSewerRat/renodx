#include "../../ui/hud_materials.hlsli"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 20:48:50 2026
Texture2D<float4> t2 : register(t2);

Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s2_s : register(s2);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb4 : register(b4)
{
  float4 cb4[8];
}

cbuffer cb3 : register(b3)
{
  float4 cb3[48];
}

cbuffer cb2 : register(b2)
{
  float4 cb2[26];
}

cbuffer cb1 : register(b1)
{
  float4 cb1[8];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[1];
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
  float4 v6 : TEXCOORD5,
  float4 v7 : TEXCOORD6,
  float4 v8 : TEXCOORD7,
  float4 v9 : TEXCOORD8,
  out float4 o0 : SV_Target0)
{
  float4 r0,r1,r2,r3,r4;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = cmp(0.5 < cb1[2].x);
  r1.z = cb1[5].z * cb0[0].y;
  r0.y = max(9.99999975e-005, v9.w);
  r2.yz = v9.xy / r0.yy;
  r0.y = max(cb3[47].y, 1);
  r0.y = cb3[47].x / r0.y;
  r2.x = r2.y * r0.y;
  r0.yz = cb1[5].yy * r2.xz;
  r1.xyw = float3(-0.970000029,1.30999994,0.829999983) * r1.zzz;
  r1.zw = r2.xz * cb1[5].yy + r1.zw;
  r0.yz = r0.yz * float2(1.70000005,1.70000005) + r1.xy;
  r0.w = sin(r1.w);
  r0.z = sin(r0.z);
  r1.x = r0.z * 0.5 + r0.w;
  r0.z = cos(r1.z);
  r0.y = cos(r0.y);
  r1.y = r0.y * 0.5 + r0.z;
  r0.yz = float2(0.666700006,0.666700006) * r1.xy;
  r0.w = cb2[25].x + -1;
  r0.w = max(0, r0.w);
  r1.zw = cmp(float2(0,0) < r1.xy);
  r1.xy = cmp(r1.xy < float2(0,0));
  r1.xy = (int2)-r1.zw + (int2)r1.xy;
  r1.xy = (int2)r1.xy;
  r1.z = max(cb1[5].w, 1);
  r0.yz = log2(abs(r0.yz));
  r0.yz = r1.zz * r0.yz;
  r0.yz = exp2(r0.yz);
  r0.yz = r1.xy * r0.yz;
  r0.yz = cb1[5].xx * r0.yz;
  r0.yz = max(r0.yz, -r0.ww);
  r0.yz = min(r0.yz, r0.ww);
  r1.xy = float2(1,1) / cb2[24].zw;
  r0.yz = r1.xy * r0.yz;
  r0.yz = r0.xx ? r0.yz : 0;
  r0.yz = v2.xy + r0.yz;
  r0.w = t2.Sample(s2_s, r0.yz).x;
  r1.z = cmp(0.5 < cb1[6].x);
  if (r1.z != 0) {
    r2.xy = cb1[6].zz * r1.xy;
    r2.z = 0;
    r3.xyzw = r2.xzzy + r0.yzyz;
    r1.x = t2.Sample(s2_s, r3.xy).x;
    r1.x = r1.x + r0.w;
    r2.w = -r2.x;
    r1.yw = r2.wz + r0.yz;
    r1.y = t2.Sample(s2_s, r1.yw).x;
    r1.x = r1.x + r1.y;
    r1.y = t2.Sample(s2_s, r3.zw).x;
    r1.x = r1.x + r1.y;
    r0.yz = r2.zy * float2(1,-1) + r0.yz;
    r0.y = t2.Sample(s2_s, r0.yz).x;
    r0.y = r1.x + r0.y;
    r0.w = 0.200000003 * r0.y;
  }
  r0.y = v3.z + -r0.w;
  r0.z = cb2[20].w * cb2[4].x;
  r0.z = v3.y * r0.z;
  r0.w = cb2[20].w * cb2[2].y;
  r1.x = v3.y * r0.w;
  r2.xyz = cb2[1].xyz * v1.xyz;
  r1.yw = cb2[0].xy * cb3[45].yy + v8.xy;
  r3.xyzw = t1.Sample(s1_s, r1.yw).xyzw;
  r2.xyz = r3.xyz * r2.xyz;
  r3.w = cb2[1].w * r3.w;
  r1.yw = cb2[2].zw * cb3[45].yy + v8.zw;
  r4.xyzw = t0.Sample(s0_s, r1.yw).xyzw;
  r4.xyzw = cb2[3].xyzw * r4.xyzw;
  r1.yw = cb2[20].ww * cb1[6].yw;
  r3.xyz = r3.www * r2.xyz;
  r2.xy = v3.yy * r1.yw;
  r1.y = 0.5 * r2.x;
  r1.y = r0.y * v3.y + -r1.y;
  r1.y = r2.y * 0.5 + r1.y;
  r1.w = r1.w * v3.y + 1;
  r1.y = saturate(r1.y / r1.w);
  r1.y = 1 + -r1.y;
  r2.xyzw = r3.xyzw * r1.yyyy;
  r1.y = 0.5 * r0.z;
  r4.xyz = r4.xyz * r4.www;
  r1.w = saturate(r0.y * v3.y + r1.y);
  r0.z = min(1, r0.z);
  r0.z = sqrt(r0.z);
  r0.z = r1.w * r0.z;
  r4.xyzw = r4.xyzw + -r3.xyzw;
  r3.xyzw = r0.zzzz * r4.xyzw + r3.xyzw;
  r0.y = r0.y * v3.y + -r1.y;
  r0.y = r1.x * 0.5 + r0.y;
  r0.z = r0.w * v3.y + 1;
  r0.y = saturate(r0.y / r0.z);
  r0.y = 1 + -r0.y;
  r3.xyzw = r3.xyzw * r0.yyyy;
  r1.xyzw = r1.zzzz ? r2.xyzw : r3.xyzw;
  r0.y = t2.Sample(s2_s, v6.xy).x;
  r0.zw = cb4[6].zw + -cb4[6].xy;
  r0.zw = -abs(v4.xy) + r0.zw;
  r0.zw = saturate(v4.zw * r0.zw);
  r2.xyzw = max(cb4[6].xyzw, float4(-2e+010,-2e+010,-2e+010,-2e+010));
  r2.xyzw = min(float4(2e+010,2e+010,2e+010,2e+010), r2.xyzw);
  r3.xy = v4.xy + r2.xy;
  r3.xy = r3.xy + r2.zw;
  r0.y = saturate(r0.y * v6.z + -v6.w);
  r4.xyzw = v7.xyzw * r0.yyyy;
  r0.y = 1 + -r1.w;
  r1.xyzw = r4.xyzw * r0.yyyy + r1.xyzw;
  r0.y = r0.z * r0.w;
  r1.xyzw = r1.xyzw * r0.yyyy;
  r0.yz = r3.xy * float2(0.5,0.5) + -r2.xy;
  r4.xyzw = float4(1,1,1,1) / cb4[7].xzyw;
  r0.yz = saturate(r4.xz * r0.yz);
  r2.xy = r0.yz * float2(-2,-2) + float2(3,3);
  r0.yz = r0.yz * r0.yz;
  r0.yz = r2.xy * r0.yz;
  r2.xy = -r3.xy * float2(0.5,0.5) + r2.zw;
  r2.xy = saturate(r2.xy * r4.yw);
  r2.zw = r2.xy * float2(-2,-2) + float2(3,3);
  r2.xy = r2.xy * r2.xy;
  r2.xy = r2.zw * r2.xy;
  r0.y = r2.x * r0.y;
  r0.y = r0.y * r0.z;
  r0.y = r0.y * r2.y;
  r1.xyzw = r1.xyzw * r0.yyyy;
  r0.y = cmp(cb1[4].w >= 0);
  r0.z = 1 + -v5.w;
  r0.y = r0.y ? r0.z : v5.w;
  r0.y = -1 + r0.y;
  r0.y = saturate(abs(cb1[4].w) * r0.y + 1);
  r2.xyzw = r1.xyzw * r0.yyyy;
  r0.xyzw = r0.xxxx ? r2.xyzw : r1.xyzw;
  r0.xyzw = v1.wwww * r0.xyzw;
  o0.w = cb1[7].x * -r0.w + r0.w;
  o0.xyz = r0.xyz;
  // RenoDX: preserve premultiplied UI blending while applying shared HUD visibility.
  o0 *= EndfieldHudOpacity(EndfieldHudPosition(v0.xy)) * EndfieldDialogueNameOpacity(EndfieldHudPosition(v0.xy));
  if (UI_VISIBILITY < 0.5f) o0 = 0.f;
  return;
}
