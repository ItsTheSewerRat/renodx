#include "./shared.h"

[[vk::binding(0, 0)]]
cbuffer _14_3 : register(b0, space0)
{
    uint2 _3_m0 : packoffset(c0);
    float2 _3_m1 : packoffset(c0.z);
};

[[vk::binding(1, 0)]]
Texture2D<float4> _4 : register(t1, space0);
[[vk::binding(2, 0)]]
[vk::image_format("rgba16f")]
RWTexture2D<float4> _5 : register(u2, space0);
[[vk::binding(3, 0)]]
SamplerState _6 : register(s3, space0);

static uint3 gl_GlobalInvocationID;
struct SPIRV_Cross_Input
{
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
};

void comp_main()
{
    if (all(bool2(gl_GlobalInvocationID.xy.x < _3_m0.x, gl_GlobalInvocationID.xy.y < _3_m0.y)))
    {
        precise float2 _19 = float2(gl_GlobalInvocationID.xy) + 0.5f.xx;
        precise float2 _20 = _19 * _3_m1;
        precise float _21 = 4.0f / 16.0f;
        precise float3 _22 = _4.SampleLevel(_6, _20, 0.0f).xyz * _21;
        precise float3 _23 = _4.SampleLevel(_6, _20, 0.0f, int2(1, 0)).xyz + _4.SampleLevel(_6, _20, 0.0f, int2(-1, 0)).xyz;
        precise float3 _24 = _23 + _4.SampleLevel(_6, _20, 0.0f, int2(0, 1)).xyz;
        precise float3 _25 = _24 + _4.SampleLevel(_6, _20, 0.0f, int2(0, -1)).xyz;
        precise float3 _26 = _25 * 2.0f;
        precise float3 _27 = _26 / 16.0f.xxx;
        precise float3 _28 = _22 + _27;
        precise float3 _29 = _4.SampleLevel(_6, _20, 0.0f, int2(1, 1)).xyz + _4.SampleLevel(_6, _20, 0.0f, int2(-1, 1)).xyz;
        precise float3 _30 = _29 + _4.SampleLevel(_6, _20, 0.0f, int2(1, -1)).xyz;
        precise float3 _31 = _30 + _4.SampleLevel(_6, _20, 0.0f, int2(-1, -1)).xyz;
        precise float3 _32 = _31 * 1.0f;
        precise float3 _33 = _32 / 16.0f.xxx;
        precise float3 _34 = _28 + _33;
        if (CUSTOM_BLOOM_MODE >= 2.0f) {
            uint width, height;
            _4.GetDimensions(width, height);
            float cutoff = lerp(180.0f, 48.0f, CUSTOM_BLOOM_SPREAD);
            _34 *= smoothstep(cutoff * 0.5f, cutoff, float(min(width, height))) * lerp(1.0f, 1.35f, CUSTOM_BLOOM_SPREAD);
        }
        precise float4 _35 = _5[gl_GlobalInvocationID.xy] + float4(_34, 0.0f);
        _5[gl_GlobalInvocationID.xy] = _35;
    }
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    comp_main();
}
