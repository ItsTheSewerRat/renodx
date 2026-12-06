#include "../../ui/hud_materials.hlsli"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 20:48:50 2026
Texture2D<float4> t3 : register(t3);

Texture2D<float4> t2 : register(t2);

Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s3_s : register(s3);

SamplerState s2_s : register(s2);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb1 : register(b1)
{
  float4 cb1[24];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[46];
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
  float4 r0,r1,r2,r3;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = 255 * v1.w;
  r0.x = round(r0.x);
  r0.w = 0.00392156886 * r0.x;
  r1.x = cb0[45].y * 0.0009765625;
  r1.y = cmp(r1.x >= -r1.x);
  r1.x = frac(abs(r1.x));
  r1.x = r1.y ? r1.x : -r1.x;
  r1.x = 1024 * r1.x;
  r1.xyzw = cb1[21].xxyy * r1.xxxx + v2.xxyy;
  r1.xyzw = float4(-0.5,-0.5,-0.5,-0.5) + r1.xyzw;
  r1.xyzw = cb1[22].xyzw * r1.xyzw;
  r1.xy = r1.xy + r1.zw;
  r1.xy = float2(0.5,0.5) + r1.xy;
  r1.xy = r1.xy * cb1[23].xy + cb1[23].zw;
  r1.xyzw = t3.Sample(s3_s, r1.xy).xyzw;
  r2.x = 1;
  r2.w = r1.x;
  r2.xyzw = r2.xxxw + -r1.xyzw;
  r1.xyzw = cb1[20].xxxx * r2.xyzw + r1.xyzw;
  r0.xyz = v1.xyz;
  r2.xyzw = r1.xyzw * r0.xyzw;
  r0.yz = cmp(float2(0.5,0.5) < cb1[18].xy);
  if (r0.y != 0) {
    r2.xyz = t2.Sample(s2_s, v2.xy).xyz;
    r2.w = -r0.x * r1.x + 1;
  }
  r0.x = cmp(0.5 < cb1[14].z);
  if (r0.x != 0) {
    r0.xy = v3.xy * cb1[13].xy + cb1[13].zw;
    r0.xy = float2(200,200) * r0.xy;
    r0.xyw = t1.Sample(s1_s, r0.xy).xyz;
    r0.xyw = float3(-1,-1,-1) + r0.xyw;
    r0.xyw = cb1[14].xxx * r0.xyw + float3(1,1,1);
    r0.xyw = cb1[14].yyy * r0.xyw;
    r2.xyz = saturate(r2.xyz * r0.xyw);
  }
  r0.x = cmp(0.5 < cb1[16].x);
  r0.yw = cb1[16].yy * v2.xy;
  r1.xy = cmp(r0.yw >= -r0.yw);
  r0.yw = frac(abs(r0.yw));
  r0.yw = r1.xy ? r0.yw : -r0.yw;
  r0.yw = r0.yw * float2(2,2) + float2(-1,-1);
  r0.yw = -cb1[16].zz + abs(r0.yw);
  r1.xy = saturate(r0.yw);
  r1.x = r1.x * r1.y;
  r1.y = cb1[16].z * cb1[16].z;
  r0.yw = ceil(r0.yw);
  r0.y = -r0.y * r0.w + 1;
  r0.w = ceil(r1.x);
  r1.x = saturate(cb1[16].z * cb1[16].z + -r1.x);
  r0.w = r1.x * r0.w;
  r1.x = max(0.00100000005, r1.y);
  r0.w = r0.w / r1.x;
  r0.y = r0.y + r0.w;
  r0.w = cb1[15].w * r0.y;
  r0.y = -r0.y * cb1[15].w + 1;
  r1.xyz = cb1[15].xyz * r0.www;
  r1.xyz = r2.xyz * r0.yyy + r1.xyz;
  r0.xyw = r0.xxx ? r1.xyz : r2.xyz;
  if (r0.z != 0) {
    r1.xy = v5.xy / v5.ww;
    r1.zw = asint(cb1[19].xy);
    r1.xy = r1.xy * r1.zw;
    r1.xy = float2(0.25,0.25) * r1.xy;
    r0.z = t0.Sample(s0_s, r1.xy).x;
    r1.x = cb1[18].w * r0.z;
    r0.z = 3.14159274 * r0.z;
    r0.z = r1.x * cb1[18].z + r0.z;
    r0.z = sin(r0.z);
    r1.x = 1 + -r0.z;
    r0.z = cb1[18].z * r1.x + r0.z;
    r2.w = r2.w * r0.z;
  }
  r0.z = cmp(0.5 < cb1[19].z);
  r1.x = cmp(r0.y >= r0.w);
  r1.x = r1.x ? 1.000000 : 0;
  r1.y = r0.y + -r0.w;
  r1.x = r1.x * r1.y + r0.w;
  r1.y = cmp(r0.x >= r1.x);
  r1.y = r1.y ? 1.000000 : 0;
  r1.z = -r1.x + r0.x;
  r1.x = r1.y * r1.z + r1.x;
  r1.y = r1.x + r1.x;
  r3.xyz = r2.www * r0.xyw;
  r0.x = r1.x * 2 + -1;
  r0.y = cmp(0 < r0.x);
  r0.x = cmp(r0.x < 0);
  r0.x = (int)-r0.y + (int)r0.x;
  r0.x = (int)r0.x;
  r0.x = cmp(r0.x < 0);
  r0.y = -r1.x * 2 + 2;
  r0.y = max(0.00999999978, r0.y);
  r0.x = r0.x ? r1.y : r0.y;
  r0.y = 1 + -r2.w;
  r0.w = 1 + -r0.x;
  r0.x = r0.y * r0.w + r0.x;
  r3.w = 1 + -r0.x;
  r2.xyz = r3.xyz;
  r0.xyzw = r0.zzzz ? r3.xyzw : r2.xyzw;
  o0.w = cb1[11].x * -r0.w + r0.w;
  o0.xyz = r0.xyz;
  // RenoDX: preserve premultiplied UI blending while applying shared HUD visibility.
  o0 = EndfieldHudNotificationSprite(t3, v2.xy, v0.xy, o0);
  if (UI_VISIBILITY < 0.5f) o0 = 0.f;
  return;
}
