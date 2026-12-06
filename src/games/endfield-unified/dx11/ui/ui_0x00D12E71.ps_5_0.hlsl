#include "../../ui/hud_materials.hlsli"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 20:48:50 2026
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
  float4 cb1[20];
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
  r2.x = cmp(0.000000 != cb1[12].x);
  r1.w = r2.x ? 1 : r1.w;
  r1.xyzw = cb0[5].xyzw + r1.xyzw;
  r0.xyz = v1.xyz;
  r2.xyzw = r1.xyzw * r0.xyzw;
  r0.yz = cmp(float2(0.5,0.5) < cb1[18].xy);
  if (r0.y != 0) {
    r2.xyz = t3.Sample(s3_s, v2.xy).xyz;
    r2.w = -r0.x * r1.x + 1;
  }
  r0.x = cmp(0.5 < cb1[14].z);
  if (r0.x != 0) {
    r0.xy = v3.xy * cb1[13].xy + cb1[13].zw;
    r0.xy = float2(200,200) * r0.xy;
    r0.xyw = t2.Sample(s2_s, r0.xy).xyz;
    r0.xyw = float3(-1,-1,-1) + r0.xyw;
    r0.xyw = cb1[14].xxx * r0.xyw + float3(1,1,1);
    r0.xyw = cb1[14].yyy * r0.xyw;
    r2.xyz = saturate(r2.xyz * r0.xyw);
  }
  r0.x = cmp(0.000000 != cb1[7].x);
  r0.yw = cmp(v2.zw < float2(0,0));
  r1.xy = cmp(v2.zw >= float2(0,0));
  r3.xyzw = cmp(cb1[5].xyzw >= v2.zzww);
  r1.xy = r1.xy ? r3.xz : 0;
  r1.zw = cb1[6].xz * v2.zw;
  r1.zw = r1.zw / cb1[5].xz;
  r4.xyzw = -cb1[5].xyzw + v2.zzww;
  r3.xz = cb1[6].yw + -cb1[6].xz;
  r3.xz = r4.xz * r3.xz;
  r4.xz = cb1[5].yw + -cb1[5].xz;
  r3.xz = r3.xz / r4.xz;
  r3.xz = cb1[6].xz + r3.xz;
  r4.xz = cmp(float2(1,1) >= v2.zw);
  r5.xy = -cb1[6].yw + float2(1,1);
  r4.yw = r5.xy * r4.yw;
  r5.xy = -cb1[5].yw + float2(1,1);
  r4.yw = r4.yw / r5.xy;
  r4.yw = cb1[6].yw + r4.yw;
  r4.xy = r4.xz ? r4.yw : v2.zw;
  r3.xy = r3.yw ? r3.xz : r4.xy;
  r1.xy = r1.xy ? r1.zw : r3.xy;
  r0.yw = r0.yw ? v2.zw : r1.xy;
  r0.xy = r0.xx ? r0.yw : v2.zw;
  r1.xy = r0.xy * cb1[0].xy + cb1[0].zw;
  r0.w = t4.Sample(s4_s, r1.xy).w;
  r1.xy = cmp(float2(1,1) >= r0.xy);
  r1.xy = r1.xy ? float2(1,1) : 0;
  r0.xy = cmp(float2(0,0) >= -r0.xy);
  r0.xy = r0.xy ? float2(1,1) : 0;
  r0.xy = r1.xy * r0.xy;
  r0.x = r0.w * r0.x;
  r0.x = r0.x * r0.y;
  r1.x = r2.w * r0.x;
  r0.x = cmp(0.5 < cb1[16].x);
  r0.yw = cb1[16].yy * v2.xy;
  r3.xy = cmp(r0.yw >= -r0.yw);
  r0.yw = frac(abs(r0.yw));
  r0.yw = r3.xy ? r0.yw : -r0.yw;
  r0.yw = r0.yw * float2(2,2) + float2(-1,-1);
  r0.yw = -cb1[16].zz + abs(r0.yw);
  r3.xy = saturate(r0.yw);
  r2.w = r3.x * r3.y;
  r3.x = cb1[16].z * cb1[16].z;
  r0.yw = ceil(r0.yw);
  r0.y = -r0.y * r0.w + 1;
  r0.w = ceil(r2.w);
  r2.w = saturate(cb1[16].z * cb1[16].z + -r2.w);
  r0.w = r2.w * r0.w;
  r2.w = max(0.00100000005, r3.x);
  r0.w = r0.w / r2.w;
  r0.y = r0.y + r0.w;
  r0.w = cb1[15].w * r0.y;
  r0.y = -r0.y * cb1[15].w + 1;
  r3.xyz = cb1[15].xyz * r0.www;
  r3.xyz = r2.xyz * r0.yyy + r3.xyz;
  r0.xyw = r0.xxx ? r3.xyz : r2.xyz;
  if (r0.z != 0) {
    r2.xy = v5.xy / v5.ww;
    r2.zw = asint(cb1[19].xy);
    r2.xy = r2.xy * r2.zw;
    r2.xy = float2(0.25,0.25) * r2.xy;
    r0.z = t1.Sample(s1_s, r2.xy).x;
    r2.x = cb1[18].w * r0.z;
    r0.z = 3.14159274 * r0.z;
    r0.z = r2.x * cb1[18].z + r0.z;
    r0.z = sin(r0.z);
    r2.x = 1 + -r0.z;
    r0.z = cb1[18].z * r2.x + r0.z;
    r1.x = r1.x * r0.z;
  }
  r0.z = cmp(0.5 < cb1[19].z);
  r2.x = cmp(r0.y >= r0.w);
  r2.x = r2.x ? 1.000000 : 0;
  r2.y = r0.y + -r0.w;
  r2.x = r2.x * r2.y + r0.w;
  r2.y = cmp(r0.x >= r2.x);
  r2.y = r2.y ? 1.000000 : 0;
  r2.z = -r2.x + r0.x;
  r2.x = r2.y * r2.z + r2.x;
  r2.y = r2.x + r2.x;
  r3.xyz = r1.xxx * r0.xyw;
  r0.x = r2.x * 2 + -1;
  r0.y = cmp(0 < r0.x);
  r0.x = cmp(r0.x < 0);
  r0.x = (int)-r0.y + (int)r0.x;
  r0.x = (int)r0.x;
  r0.x = cmp(r0.x < 0);
  r0.y = -r2.x * 2 + 2;
  r0.y = max(0.00999999978, r0.y);
  r0.x = r0.x ? r2.y : r0.y;
  r0.y = 1 + -r1.x;
  r0.w = 1 + -r0.x;
  r0.x = r0.y * r0.w + r0.x;
  r3.w = 1 + -r0.x;
  r1.yzw = r3.xyz;
  r0.xyzw = r0.zzzz ? r3.xyzw : r1.yzwx;
  o0.w = cb1[11].x * -r0.w + r0.w;
  o0.xyz = r0.xyz;
  // RenoDX: preserve premultiplied UI blending while applying shared HUD visibility.
  o0 = EndfieldHudMaskedSprite(v2.zw, v0.xy, o0);
  if (UI_VISIBILITY < 0.5f) o0 = 0.f;
  return;
}
