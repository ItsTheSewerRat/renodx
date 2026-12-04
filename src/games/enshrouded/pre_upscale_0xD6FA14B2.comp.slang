#include "./native_tonemap.hlsli"

[[vk::binding(0, 1)]]
cbuffer _36_7 : register(b0, space1)
{
    float3 _7_m0 : packoffset(c0);
    float _7_m1 : packoffset(c0.w);
    float _7_m2 : packoffset(c1);
    float _7_m3 : packoffset(c1.y);
    float _7_m4 : packoffset(c1.z);
    float _7_m5 : packoffset(c1.w);
};

[vk::image_format("rgba16f")]
[[vk::binding(1, 0)]]
RWTexture2D<float4> _5 : register(u1, space0);
[[vk::binding(2, 0)]]
SamplerState _6 : register(s2, space0);
[[vk::binding(1, 1)]]
Texture3D<float4> _8 : register(t1, space1);
[[vk::binding(0, 2)]]
Texture2D<float4> _9 : register(t0, space2);
[[vk::binding(1, 2)]]
Texture2D<float4> _10 : register(t1, space2);
[vk::image_format("rgba16f")]
[[vk::binding(2, 2)]]
RWTexture2D<float4> _11 : register(u2, space2);
[[vk::binding(3, 2)]]
SamplerState _12 : register(s3, space2);

static uint3 gl_GlobalInvocationID;
struct SPIRV_Cross_Input
{
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
};

groupshared float3 _13[8][8];

uint2 spvImageSize(RWTexture2D<float4> Tex, out uint Param)
{
    uint2 ret;
    Tex.GetDimensions(ret.x, ret.y);
    Param = 0u;
    return ret;
}

void comp_main()
{
    uint _148_dummy_parameter;
    uint2 _148 = spvImageSize(_5, _148_dummy_parameter);
    uint2 _46 = gl_GlobalInvocationID.xy % uint2(8u, 8u);
    uint _149 = _46.y;
    uint _150 = _46.x;
    _13[_149][_150] = 0.0f.xxx;
    GroupMemoryBarrierWithGroupSync();
    bool _153 = all(bool2(gl_GlobalInvocationID.xy.x < _148.x, gl_GlobalInvocationID.xy.y < _148.y));
    float4 _158;
    if (_153)
    {
        _158 = _5[gl_GlobalInvocationID.xy];
    }
    else
    {
        _158 = 0.0f.xxxx;
    }
    bool4 _159 = isnan(_158);
    bool4 _161 = any(_159).xxxx;
    float4 _162 = float4(_161.x ? 0.0f.xxxx.x : _158.x, _161.y ? 0.0f.xxxx.y : _158.y, _161.z ? 0.0f.xxxx.z : _158.z, _161.w ? 0.0f.xxxx.w : _158.w);
    float4 _205;
    [branch]
    if ((_4_m1 & 1u) != 0u)
    {
        precise float2 _47 = float2(gl_GlobalInvocationID.xy) / 32.0f.xx;
        float3 _172 = max(_162.xyz, 0.0f.xxx);
        precise float3 _48 = _172 * _7_m1;
        precise float _49 = dot(_48, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) + 0.000244140625f;
        float _175 = log2(_49);
        precise float _50 = _175 - (-12.0f);
        precise float _51 = _50 * 0.0416666679084300994873046875f;
        precise float2 _52 = _47 * _7_m0.xy;
        float4 _187 = _8.SampleLevel(_6, float3(clamp(_52, 0.0f.xx, 1.0f.xx), clamp(_51, 0.0f, 1.0f)), 0.0f);
        precise float _53 = _187.y + 9.9999997473787516355514526367188e-05f;
        precise float _54 = _187.x / _53;
        precise float _55 = _54 - _7_m2;
        precise float _56 = _175 - _54;
        float _200;
        if (_55 > 0.0f)
        {
            _200 = _7_m3;
        }
        else
        {
            _200 = _7_m4;
        }
        precise float _57 = _200 * _55;
        precise float _58 = _7_m5 * _56;
        precise float _59 = _7_m2 + _57;
        precise float _60 = _59 + _58;
        precise float _61 = exp2(_60) / _49;
        precise float3 _62 = _172 * _61;
        _205 = float4(_62.x, _62.y, _62.z, _162.w);
    }
    else
    {
        _205 = _162;
    }
    [branch]
    if ((_4_m1 & 2u) != 0u)
    {
        precise float _41 = _9.Load(int3(gl_GlobalInvocationID.xy, 0u)).x * _4_m5;
        precise float _42 = 1.0f + _41;
        precise float3 _43 = _205.xyz * _4_m8;
        precise float3 _44 = _43 * _42;
        precise float2 _45 = float2(gl_GlobalInvocationID.xy) / float2(_148);
        _13[_149][_150] = _44;
        GroupMemoryBarrierWithGroupSync();
        bool _232;
        if ((gl_GlobalInvocationID.x & 1u) == 0u)
        {
            _232 = (gl_GlobalInvocationID.y & 1u) == 0u;
        }
        else
        {
            _232 = false;
        }
        if (_232)
        {
            float3 _144[4];
            _144[0] = _13[_149][_150];
            uint _64 = _150 + 1u;
            _144[1] = _13[_149][_64];
            uint _65 = _149 + 1u;
            _144[2] = _13[_65][_150];
            _144[3] = _13[_65][_64];
            float3 _247;
            float3 _249;
            float3 _251;
            _247 = 0.0f.xxx;
            _249 = 0.0f.xxx;
            _251 = 1000000.0f.xxx;
            for (uint _253 = 0u; _253 < 4u; )
            {
                precise float3 _66 = _247 + _144[_253];
                _247 = _66;
                _249 = max(_249, _144[_253]);
                _251 = min(_251, _144[_253]);
                _253++;
                continue;
            }
            if (CUSTOM_BLOOM_MODE >= 2.0f) {
                // Filter the native 2x2 footprint before temporal accumulation.
                float local_luminance = max(renodx::color::y::from::BT709(_247 * (0.25f * _4_m7)), 0.0f);
                float nits_per_scene_luminance = 1.0f;
                if (RENODX_IS_HDR) {
                    float peak_luminance = 0.0f;
                    [unroll] for (uint i = 0u; i < 4u; ++i)
                        peak_luminance = max(peak_luminance, renodx::color::y::from::BT709(_144[i] * _4_m7));
                    float graded_peak = CUSTOM_GT_TONEMAP ? peak_luminance * GetVanillaTonalGain(peak_luminance) : peak_luminance;
                    nits_per_scene_luminance = max(renodx::color::y::from::BT709(
                        ApplyConfiguredToneMap(graded_peak.xxx, VANILLA_BASELINE, false)), 0.0f)
                        * RENODX_DIFFUSE_WHITE_NITS / max(peak_luminance, 0.0001f);
                }
                float gate_end_nits = max(min(RENODX_DIFFUSE_WHITE_NITS * 2.0f, RENODX_PEAK_WHITE_NITS),
                    RENODX_DIFFUSE_WHITE_NITS + 1.0f);
                _247 = 0.0f;
                _249 = -1000000.0f;
                _251 = 1000000.0f;
                [unroll] for (uint j = 0u; j < 4u; ++j) {
                    float luminance = max(renodx::color::y::from::BT709(_144[j] * _4_m7), 0.0f);
                    float local_weight = saturate((luminance - local_luminance) / max(luminance, 0.0001f));
                    float weight = smoothstep(RENODX_DIFFUSE_WHITE_NITS, gate_end_nits,
                        luminance * nits_per_scene_luminance) * max(local_weight * local_weight * 4.0f, 1.0f);
                    float3 filtered = _144[j] * weight;
                    _247 += filtered;
                    _249 = max(_249, filtered);
                    _251 = min(_251, filtered);
                }
            }
            precise float3 _68 = _10.SampleLevel(_12, _45, 0.0f).xyz * _4_m9;
            precise float3 _69 = _247 * 0.25f;
            float3 _264 = lerp(clamp(_68, _251, _249), _69, 0.100000001490116119384765625f.xxx);
            bool3 _267 = any(isnan(_264)).xxx;
            precise float3 _70 = float3(_267.x ? 0.0f.xxx.x : _264.x, _267.y ? 0.0f.xxx.y : _264.y, _267.z ? 0.0f.xxx.z : _264.z) * _4_m7;
            _11[gl_GlobalInvocationID.xy / uint2(2u, 2u)] = float4(_70, 1.0f);
        }
    }
    if (_153)
    {
        _5[gl_GlobalInvocationID.xy] = float4(_205.xyz, ((_4_m1 & 512u) != 0u) ? 1.0f : _162.w);
    }
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    comp_main();
}
