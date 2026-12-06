#include "../../shared.h"

// ---- Created with 3Dmigoto v1.3.16 on Sun Oct 18 21:09:06 2026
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

cbuffer cb3 : register(b3)
{
  float4 cb3[46];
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
  float4 v6 : TEXCOORD5,
  nointerpolation uint v7 : TEXCOORD6,
  out float4 o0 : SV_Target0,
  out float4 o1 : SV_Target1)
{
  float4 r0,r1,r2,r3,r4,r5,r6,r7,r8,r9;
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
  r1.xy = cmp(float2(0,0) != cb3[35].xy);
  r0.w = r1.y ? r1.x : 0;
  r1.x = ~(int)r0.w;
  if (r0.w == 0) {
    r1.yz = float2(0,1);
  }
  if (r0.w != 0) {
    r0.w = saturate(cb1[109].y);
    r1.w = 4 * r0.w;
    r0.w = 1 + -r0.w;
    r0.w = r1.w * r0.w;
    r0.w = cb3[35].z * r0.w;
    r1.w = cmp(9.99999997e-007 >= r0.w);
    if (r1.w != 0) {
      r1.yz = float2(0,1);
    }
    if (r1.w == 0) {
      r2.xy = r0.xy * cb3[45].xy + cb3[45].zw;
      r2.z = cb1[20].y * cb3[35].w + r2.y;
      r0.x = ddy_coarse(v1.w);
      r0.y = t4.SampleLevel(s0_s, r2.xz, 0).x;
      r0.y = v1.w + r0.y;
      r0.y = -1 + r0.y;
      r0.w = cb1[0].y * r0.w;
      r0.y = r0.w * r0.y;
      r1.y = dot(r0.xx, r0.yy);
      r0.x = v1.w + r1.y;
      r0.y = cmp(r0.x >= 0);
      r0.x = cmp(1 >= r0.x);
      r0.xy = r0.xy ? float2(1,1) : 0;
      r1.z = r0.y * r0.x;
    }
  }
  r0.y = v1.y + r1.y;
  r2.xy = v2.yw + r1.yy;
  r3.y = v3.y + r1.y;
  r0.w = cmp(0.000000 != cb3[1].y);
  r4.xyzw = r0.wwww ? float4(1,1,1,1) : v4.xyzw;
  r4.xyzw = cb3[4].xyzw * r4.xyzw;
  r4.xyzw = cb3[1].zzzw * r4.xyzw;
  r1.yw = cmp(float2(0,0) != cb3[31].zy);
  r0.w = r1.x ? r1.y : 0;
  r0.w = r0.w ? v1.w : 1;
  r1.x = trunc(cb3[11].x);
  r1.x = cb1[26].x + r1.x;
  r2.zw = v2.xz;
  r5.xyzw = t1.SampleBias(s2_s, r2.zx, r1.x).xyzw;
  r6.x = 1;
  r6.w = r5.x;
  r6.xyzw = r6.xxxw + -r5.xyzw;
  r5.xyzw = cb3[11].zzzz * r6.xyzw + r5.xyzw;
  r6.xyz = -cb3[30].xzw + float3(1,1,1);
  r7.xyzw = r5.xywx * cb3[12].xxxy + r6.xxxy;
  r1.x = cmp(0.000000 != cb3[12].x);
  r1.y = cb3[31].w + 1;
  r2.x = r7.x * r1.y + -cb3[31].w;
  r7.x = r7.z * r2.x;
  r3.zw = cmp(float2(0,0) != cb3[33].xy);
  r6.xy = r7.xy * float2(2,2) + float2(-1,-1);
  r6.xy = cb3[32].xx * r6.xy;
  r6.xy = r6.xy * r0.ww;
  r2.xz = cb3[32].xy * r2.xx;
  r2.xz = r2.xz * r0.ww;
  r2.xz = r3.zz ? r6.xy : r2.xz;
  r2.xz = r1.xx ? r2.xz : 0;
  r2.yw = r2.xz * cb3[17].yy + r2.wy;
  r1.x = trunc(cb3[17].x);
  r1.x = cb1[26].x + r1.x;
  r8.xyzw = t2.SampleBias(s3_s, r2.yw, r1.x).xyzw;
  r6.x = 1;
  r6.w = r8.x;
  r9.xyzw = r6.xxxw + -r8.xyzw;
  r8.xyzw = cb3[17].zzzz * r9.xyzw + r8.xyzw;
  r1.x = -cb3[30].x * cb3[30].y + 1;
  r9.yzw = r8.xyw * cb3[18].xxx + r1.xxx;
  r1.x = r8.x * cb3[18].y + r7.w;
  r2.y = cmp(0.000000 != cb3[18].x);
  r1.y = r9.y * r1.y + -cb3[31].w;
  r9.x = r9.w * r1.y;
  r6.xy = r9.xz * float2(2,2) + float2(-1,-1);
  r6.xy = cb3[32].zz * r6.xy;
  r6.xy = r6.xy * r0.ww + r2.xz;
  r7.xy = cb3[32].zw * r1.yy;
  r7.xy = r7.xy * r0.ww + r2.xz;
  r3.zw = r3.ww ? r6.xy : r7.xy;
  r2.xy = r2.yy ? r3.zw : r2.xz;
  r0.w = cb3[33].w * cb3[18].y;
  r1.y = cb3[33].z * r0.w;
  r0.w = -r0.w * cb3[33].z + 1;
  r0.w = r1.x * r1.y + r0.w;
  r2.xy = r2.xy * r0.ww;
  r3.x = v3.x;
  r2.zw = r2.xy * cb3[23].yy + r3.xy;
  r0.w = trunc(cb3[23].x);
  r0.w = cb1[26].x + r0.w;
  r3.xyzw = t3.SampleBias(s4_s, r2.zw, r0.w).xyzw;
  r6.x = 1;
  r6.w = r3.x;
  r7.xyzw = r6.xxxw + -r3.xyzw;
  r3.xyzw = cb3[23].zzzz * r7.xyzw + r3.xyzw;
  r0.w = r3.x * cb3[24].x + r1.x;
  r7.xyzw = cb3[24].zzzz * r3.xyzw;
  r7.xyzw = r8.xyzw * cb3[18].wwww + r7.xyzw;
  r1.x = cb3[33].w * cb3[24].x;
  r1.y = cb3[33].z * r1.x;
  r1.x = -r1.x * cb3[33].z + 1;
  r1.x = r0.w * r1.y + r1.x;
  r1.xy = r2.xy * r1.xx;
  r0.x = v1.x;
  r0.xy = r1.xy * cb3[5].xx + r0.xy;
  r1.x = trunc(cb3[5].z);
  r1.x = cb1[26].x + r1.x;
  r2.xyzw = t0.SampleBias(s1_s, r0.xy, r1.x).xyzw;
  r6.x = 1;
  r6.w = r2.x;
  r9.xyzw = r6.xxxw + -r2.xyzw;
  r2.xyzw = cb3[5].yyyy * r9.xyzw + r2.xyzw;
  r2.xyzw = r4.xyzw * r2.xyzw;
  r4.xyzw = r5.xyzw * cb3[12].zzzz + r6.zzzz;
  r4.xyzw = r8.xyzw * cb3[18].zzzz + r4.xyzw;
  r4.xyzw = r3.xyzw * cb3[24].yyyy + r4.xyzw;
  r5.xyzw = r4.xyzw * r2.xyzw;
  r0.x = r2.w * r4.w + r7.w;
  r0.x = saturate(cb3[37].w * r0.x);
  r2.xyz = r7.xyz * r0.xxx;
  r2.xyz = r2.xyz * cb3[37].xyz + r5.xyz;
  r0.x = cb3[34].w * cb3[33].w;
  r0.y = cb3[34].y + v1.z;
  r1.x = -cb3[33].w * cb3[34].w + 1;
  r0.x = r0.w * r0.x + r1.x;
  r0.y = r0.y * 2.01999998 + -0.00999999046;
  r0.x = r0.x * r0.y + -1;
  r0.x = r3.x * cb3[24].w + -r0.x;
  r0.y = saturate(cb3[34].x * r0.x);
  r0.x = cb3[34].z + -r0.x;
  r0.x = saturate(cb3[34].x * r0.x);
  r0.y = r5.w * r0.y;
  r3.xyz = cb3[38].xyz * r0.xxx;
  r3.xyz = r3.xyz * cb3[1].zzz + -r2.xyz;
  r3.xyz = r0.xxx * r3.xyz + r2.xyz;
  r2.xyz = r1.www ? r3.xyz : r2.xyz;
  r0.x = r1.w ? r0.y : r5.w;
  r1.xyw = -cb3[2].yyy + r2.xyz;
  r1.xyw = max(float3(0,0,0), r1.xyw);
  r1.xyw = r1.xyw * cb3[2].zzz + r2.xyz;
  r0.y = -cb3[3].x + 1;
  r0.y = cb1[27].y * cb3[3].x + r0.y;
  r1.xyw = r1.xyw * r0.yyy;
  r1.xyw = max(float3(0,0,0), r1.xyw);
  r2.xyz = min(float3(1000,1000,1000), r1.xyw);
  r0.y = dot(v0.xy, float2(0.0671105608,0.00583714992));
  r0.y = frac(r0.y);
  r0.y = 52.9829178 * r0.y;
  r0.y = frac(r0.y);
  r0.w = cmp(0.000000 != cb3[28].x);
  r1.xy = -cb3[28].yw + abs(r0.zz);
  r0.z = cb3[28].z + -cb3[28].y;
  r0.z = saturate(r1.x / r0.z);
  r1.x = cb3[29].x + -cb3[28].w;
  r1.x = saturate(r1.y / r1.x);
  r0.z = r1.x * r0.z;
  r0.z = r0.w ? r0.z : 1;
  r0.x = saturate(r0.x * r0.z);
  r0.z = (uint)v7.x << 4;
  r0.w = -cb2[r0.z+4].y + 1;
  r0.x = r0.x * r0.w;
  r0.w = cmp(cb2[r0.z+4].x >= 0);
  r0.y = r0.w ? r0.y : -r0.y;
  r0.y = cb2[r0.z+4].x + -r0.y;
  r0.y = cmp(0 < r0.y);
  r0.zw = -cb3[0].xy + float2(1,1);
  r0.y = r0.y ? 1 : r0.z;
  r2.w = r0.x * r0.y;
  r1.xyzw = r2.xyzw * r1.zzzz;
  r0.x = cb1[109].x + -1;
  r0.x = cb3[36].y * r0.x + 1;
  r0.x = r1.w * r0.x;
  r0.y = cmp(cb3[36].w < 0.5);
  r0.y = r0.y ? 1 : cb3[36].z;
  r0.z = r0.x * r0.y;
  r1.w = cb3[0].w + -cb3[0].x;
  r1.w = saturate(1 + r1.w);
  r1.w = cmp(0.5 < r1.w);
  r2.x = max(9.99999994e-009, v5.z);
  r2.xy = v5.xy / r2.xx;
  r2.z = max(9.99999994e-009, v6.z);
  r2.zw = v6.xy / r2.zz;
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
  /* Vanilla 0x77D13009:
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
