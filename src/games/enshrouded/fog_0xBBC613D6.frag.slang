// ShaderInjectData follows the native 8-byte vertex push-constant range.
#define CUSTOM_PUSH_CONSTANT_PREFIX float2 native_push_constants;
#include "./shared.h"

struct FogTransform {
  float4 rows[3];
};

struct FogParams {
  float4 rows[4];
};

[[vk::binding(0, 0)]]
cbuffer FogConstants : register(b0, space0) {
  FogTransform fog_transform;
  FogParams fog_params;
  float3 fog_origin;
  float4 fog_color;
  float2 fog_range;
  float2 fog_falloff;
};

float4 main([[vk::location(0)]] float3 position : TEXCOORD0) : SV_Target {
  float distance_from_origin = length(position);
  float near_falloff = saturate(distance_from_origin * fog_falloff.x + fog_falloff.y);
  float far_falloff = saturate(distance_from_origin * fog_range.x + fog_range.y);
  return fog_color * (near_falloff * far_falloff * CUSTOM_ATMOSPHERIC_FOG_STRENGTH);
}
