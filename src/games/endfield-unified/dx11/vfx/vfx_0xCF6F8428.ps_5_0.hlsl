#include "../../shared.h"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 21:09:06 2026
Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb3 : register(b3)
{
  float4 cb3[29];
}

cbuffer cb2 : register(b2)
{
  float4 cb2[4085];
}

cbuffer cb1 : register(b1)
{
  float4 cb1[110];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[28];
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
  nointerpolation uint v6 : TEXCOORD5,
  out float4 o0 : SV_Target0,
  out float4 o1 : SV_Target1)
{
  float4 r0,r1,r2,r3,r4;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.xy = cb1[0].zw * v0.xy;
  r0.zw = r0.xy * float2(2,2) + float2(-1,-1);
  r1.xyzw = cb0[25].xyzw * -r0.wwww;
  r1.xyzw = cb0[24].xyzw * r0.zzzz + r1.xyzw;
  r1.xyzw = cb0[26].xyzw * v0.zzzz + r1.xyzw;
  r1.xyzw = cb0[27].xyzw + r1.xyzw;
  r1.xyz = r1.xyz / r1.www;
  r0.z = cb0[1].z * r1.y;
  r0.z = cb0[0].z * r1.x + r0.z;
  r0.z = cb0[2].z * r1.z + r0.z;
  r0.z = cb0[3].z + r0.z;
  r1.xy = cmp(float2(0,0) != cb3[18].xy);
  r0.w = r1.y ? r1.x : 0;
  if (r0.w == 0) {
    r1.xy = float2(0,1);
  }
  if (r0.w != 0) {
    r0.w = saturate(cb1[109].y);
    r1.z = 4 * r0.w;
    r0.w = 1 + -r0.w;
    r0.w = r1.z * r0.w;
    r0.w = cb3[18].z * r0.w;
    r1.z = cmp(9.99999997e-007 >= r0.w);
    if (r1.z != 0) {
      r1.xy = float2(0,1);
    }
    if (r1.z == 0) {
      r2.xy = r0.xy * cb3[28].xy + cb3[28].zw;
      r2.z = cb1[20].y * cb3[18].w + r2.y;
      r0.x = ddy_coarse(v1.w);
      r0.y = t1.SampleLevel(s0_s, r2.xz, 0).x;
      r0.y = v1.w + r0.y;
      r0.y = -1 + r0.y;
      r0.w = cb1[0].y * r0.w;
      r0.y = r0.w * r0.y;
      r1.x = dot(r0.xx, r0.yy);
      r0.x = v1.w + r1.x;
      r0.y = cmp(r0.x >= 0);
      r0.x = cmp(1 >= r0.x);
      r0.xy = r0.xy ? float2(1,1) : 0;
      r1.y = r0.y * r0.x;
    }
  }
  r0.y = v1.y + r1.x;
  r0.w = cmp(0.000000 != cb3[1].y);
  r2.xyzw = r0.wwww ? float4(1,1,1,1) : v3.xyzw;
  r2.xyzw = cb3[4].xyzw * r2.xyzw;
  r2.xyzw = cb3[1].zzzw * r2.xyzw;
  r0.w = trunc(cb3[5].z);
  r0.w = cb1[26].x + r0.w;
  r0.x = v1.x;
  r3.xyzw = t0.SampleBias(s1_s, r0.xy, r0.w).xyzw;
  r0.x = 1;
  r0.w = r3.x;
  r4.xyzw = r0.xxxw + -r3.xyzw;
  r3.xyzw = cb3[5].yyyy * r4.xyzw + r3.xyzw;
  r2.xyzw = r3.xyzw * r2.xyzw;
  r0.xy = -cb3[13].wz + float2(1,1);
  r2.xyzw = r2.xyzw * r0.xxxx;
  r0.x = cb3[17].w * cb3[16].w;
  r0.w = cmp(0.000000 != cb3[14].y);
  r1.x = cb3[17].y + v1.z;
  r1.z = -cb3[16].w * cb3[17].w + 1;
  r0.x = r0.y * r0.x + r1.z;
  r0.y = r1.x * 2.01999998 + -0.00999999046;
  r0.x = r0.x * r0.y + -1;
  r0.y = saturate(cb3[17].x * -r0.x);
  r0.x = cb3[17].z + r0.x;
  r0.x = saturate(cb3[17].x * r0.x);
  r0.y = r2.w * r0.y;
  r1.xzw = cb3[21].xyz * r0.xxx;
  r1.xzw = r1.xzw * cb3[1].zzz + -r2.xyz;
  r1.xzw = r0.xxx * r1.xzw + r2.xyz;
  r1.xzw = r0.www ? r1.xzw : r2.xyz;
  r0.x = r0.w ? r0.y : r2.w;
  r2.xyz = -cb3[2].yyy + r1.xzw;
  r2.xyz = max(float3(0,0,0), r2.xyz);
  r1.xzw = r2.xyz * cb3[2].zzz + r1.xzw;
  r0.y = -cb3[3].x + 1;
  r0.y = cb1[27].y * cb3[3].x + r0.y;
  r1.xzw = r1.xzw * r0.yyy;
  r1.xzw = max(float3(0,0,0), r1.xzw);
  r2.xyz = min(float3(1000,1000,1000), r1.xzw);
  r0.y = dot(v0.xy, float2(0.0671105608,0.00583714992));
  r0.y = frac(r0.y);
  r0.y = 52.9829178 * r0.y;
  r0.y = frac(r0.y);
  r0.w = cmp(0.000000 != cb3[11].x);
  r1.xz = -cb3[11].yw + abs(r0.zz);
  r0.z = cb3[11].z + -cb3[11].y;
  r0.z = saturate(r1.x / r0.z);
  r1.x = cb3[12].x + -cb3[11].w;
  r1.x = saturate(r1.z / r1.x);
  r0.z = r1.x * r0.z;
  r0.z = r0.w ? r0.z : 1;
  r0.x = saturate(r0.x * r0.z);
  r0.z = (uint)v6.x << 4;
  r0.w = -cb2[r0.z+4].y + 1;
  r0.x = r0.x * r0.w;
  r0.w = cmp(cb2[r0.z+4].x >= 0);
  r0.y = r0.w ? r0.y : -r0.y;
  r0.y = cb2[r0.z+4].x + -r0.y;
  r0.y = cmp(0 < r0.y);
  r0.zw = -cb3[0].xy + float2(1,1);
  r0.y = r0.y ? 1 : r0.z;
  r2.w = r0.x * r0.y;
  r1.xyzw = r2.xyzw * r1.yyyy;
  r0.x = cb1[109].x + -1;
  r0.x = cb3[19].y * r0.x + 1;
  r0.x = r1.w * r0.x;
  r0.y = cmp(cb3[19].w < 0.5);
  r0.y = r0.y ? 1 : cb3[19].z;
  r0.z = r0.x * r0.y;
  r1.w = cb3[0].w + -cb3[0].x;
  r1.w = saturate(1 + r1.w);
  r1.w = cmp(0.5 < r1.w);
  r2.x = max(9.99999994e-009, v4.z);
  r2.xy = v4.xy / r2.xx;
  r2.z = max(9.99999994e-009, v5.z);
  r2.zw = v5.xy / r2.zz;
  r2.xy = r2.xy + -r2.zw;
  r3.xy = float2(0.5,-0.5) * r2.xy;
  r3.xy = sqrt(abs(r3.xy));
  r3.xy = sqrt(r3.xy);
  r2.z = -r2.y;
  r2.yw = cmp(float2(0,0) < r2.xz);
  r2.xz = cmp(r2.xz < float2(0,0));
  r2.xy = (int2)-r2.yw + (int2)r2.xz;
  r2.xy = (int2)r2.xy;
  r2.xy = r3.xy * r2.xy;
  r2.xy = r2.xy * float2(0.5,0.5) + float2(0.5,0.5);
  r2.xy = r1.ww ? r2.xy : 0;
  r1.w = cmp(2.000000 == cb3[0].y);
  // RenoDX code start: boost only the fingerprint-matched effect, before grading.
  /* Vanilla 0xCF6F8428:
  r3.xyz = r1.xyz * r0.zzz;
  r0.x = -r0.x * r0.y + 1;
  r4.xyz = r1.xyz * r0.zzz + r0.xxx;
  */
  r3.xyz = ApplyVFXBoost(r1.xyz * r0.zzz);
  r0.x = -r0.x * r0.y + 1;
  r4.xyz = r3.xyz + r0.xxx;
  // RenoDX code end
  r3.xyz = r1.www ? r4.xyz : r3.xyz;
  r0.x = max(0, r0.w);
  o0.w = r0.z * r0.x;
  r0.x = dot(r3.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r4.xyz = r3.xyz + -r0.xxx;
  r4.xyz = cb1[106].www * r4.xyz + r0.xxx;
  r4.xyz = cb1[106].xyz * r4.xyz;
  r0.x = -cb3[2].w + 1;
  r3.xyz = r3.xyz * r0.xxx;
  o0.xyz = r4.xyz * cb3[2].www + r3.xyz;
  o1.xy = min(float2(1,1), r2.xy);
  r0.x = cb3[0].z * cb3[0].x;
  r0.y = dot(r1.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r0.y = r0.y * r0.z;
  r0.z = r0.z * r0.w;
  r0.y = max(r0.y, r0.z);
  r0.y = saturate(10 * r0.y);
  r0.y = cmp(0.5 < r0.y);
  r0.y = r0.y ? 1.000000 : 0;
  o1.w = r0.x * r0.y;
  o1.z = 1;
  return;
}
