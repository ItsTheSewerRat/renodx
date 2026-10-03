#include "./shared.h"

struct _28
{
    float4 _m0;
    float3 _m1;
    float _m2;
    float3 _m3;
    float3 _m4;
    uint _m5;
};

struct _29
{
    float _m0;
    float _m1;
    float _m2;
    float _m3;
    float _m4;
    uint _m5;
    uint _m6;
    uint _m7;
};

struct _30
{
    float _m0;
    uint _m1;
    uint _m2;
    uint _m3;
};

struct _27
{
    int _m0;
    _28 _m1;
    _29 _m2;
    _30 _m3;
};

cbuffer _26_4 : register(b0, space0)
{
    uint _4_m0 : packoffset(c0);
    float3 _4_m1 : packoffset(c0.y);
    float _4_m2 : packoffset(c1);
    float _4_m3 : packoffset(c1.y);
    float _4_m4 : packoffset(c1.z);
    float _4_m5 : packoffset(c1.w);
    float _4_m6 : packoffset(c2);
    float _4_m7 : packoffset(c2.y);
    float _4_m8 : packoffset(c2.z);
    float3 _4_m9 : packoffset(c3);
    float3 _4_m10 : packoffset(c4);
    float4 _4_m11 : packoffset(c5);
    float4 _4_m12 : packoffset(c6);
    _27 _4_m13 : packoffset(c7);
};

cbuffer _33_7 : register(b0, space1)
{
    float3 _7_m0 : packoffset(c0);
    float _7_m1 : packoffset(c0.w);
    float _7_m2 : packoffset(c1);
    float _7_m3 : packoffset(c1.y);
    float _7_m4 : packoffset(c1.z);
    float _7_m5 : packoffset(c1.w);
};

[vk::image_format("rgba16f")]
RWTexture2D<float4> _5 : register(u1, space0);
SamplerState _6 : register(s2, space0);
Texture3D<float4> _8 : register(t1, space1);
Texture2D<float4> _9 : register(t0, space2);
[vk::image_format("r32ui")]
RWTexture2D<uint> _10 : register(u1, space2);
[vk::image_format("rgba16f")]
RWTexture2D<float4> _11 : register(u2, space2);

static uint3 gl_GlobalInvocationID;
struct SPIRV_Cross_Input
{
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
};

groupshared float3 _12[8][8];

uint2 spvImageSize(RWTexture2D<float4> Tex, out uint Param)
{
    uint2 ret;
    Tex.GetDimensions(ret.x, ret.y);
    Param = 0u;
    return ret;
}

void comp_main()
{
    uint _161_dummy_parameter;
    uint2 _161 = spvImageSize(_5, _161_dummy_parameter);
    uint2 _42 = gl_GlobalInvocationID.xy % uint2(8u, 8u);
    uint _162 = _42.y;
    uint _163 = _42.x;
    _12[_162][_163] = 0.0f.xxx;
    GroupMemoryBarrierWithGroupSync();
    bool _166 = all(bool2(gl_GlobalInvocationID.xy.x < _161.x, gl_GlobalInvocationID.xy.y < _161.y));
    float4 _171;
    if (_166)
    {
        _171 = _5[gl_GlobalInvocationID.xy];
    }
    else
    {
        _171 = 0.0f.xxxx;
    }
    bool4 _172 = isnan(_171);
    bool4 _174 = any(_172).xxxx;
    float4 _175 = float4(_174.x ? 0.0f.xxxx.x : _171.x, _174.y ? 0.0f.xxxx.y : _171.y, _174.z ? 0.0f.xxxx.z : _171.z, _174.w ? 0.0f.xxxx.w : _171.w);
    float4 _218;
    [branch]
    if ((_4_m0 & 1u) != 0u)
    {
        precise float2 _43 = float2(gl_GlobalInvocationID.xy) / 32.0f.xx;
        // Preserve wide-gamut RGB; only the exposure calculation needs positive luminance.
        float3 _185 = RENODX_TONE_MAP_TYPE == 0.0f ? max(_175.xyz, 0.0f.xxx) : _175.xyz;
        precise float3 _44 = _185 * _7_m1;
        precise float _45 = max(dot(_44, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)), 0.0f) + 0.000244140625f;
        float _188 = log2(_45);
        precise float _46 = _188 - (-12.0f);
        precise float _47 = _46 * 0.0416666679084300994873046875f;
        precise float2 _48 = _43 * _7_m0.xy;
        float4 _200 = _8.SampleLevel(_6, float3(clamp(_48, 0.0f.xx, 1.0f.xx), clamp(_47, 0.0f, 1.0f)), 0.0f);
        precise float _49 = _200.y + 9.9999997473787516355514526367188e-05f;
        precise float _50 = _200.x / _49;
        precise float _51 = _50 - _7_m2;
        precise float _52 = _188 - _50;
        float _213;
        if (_51 > 0.0f)
        {
            _213 = _7_m3;
        }
        else
        {
            _213 = _7_m4;
        }
        precise float _53 = _213 * _51;
        precise float _54 = _7_m5 * _52;
        precise float _55 = _7_m2 + _53;
        precise float _56 = _55 + _54;
        // 100% keeps native eye adaptation; 0% disables it.
        precise float _57;
        if (CUSTOM_EYE_ADAPTATION_STRENGTH == 1.0f)
        {
            _57 = exp2(_56) / _45;
        }
        else
        {
            _57 = exp2((_56 - _188) * CUSTOM_EYE_ADAPTATION_STRENGTH);
        }
        precise float3 _58 = _185 * _57;
        _218 = float4(_58.x, _58.y, _58.z, _175.w);
    }
    else
    {
        _218 = _175;
    }
    [branch]
    if ((_4_m0 & 2u) != 0u)
    {
        precise float _38 = _9.Load(int3(gl_GlobalInvocationID.xy, 0u)).x * _4_m3;
        precise float _39 = 1.0f + _38;
        precise float3 _40 = _218.xyz * _4_m6;
        precise float3 _41 = _40 * _39;
        _12[_162][_163] = _41;
        GroupMemoryBarrierWithGroupSync();
        bool _243;
        if ((gl_GlobalInvocationID.x & 1u) == 0u)
        {
            _243 = (gl_GlobalInvocationID.y & 1u) == 0u;
        }
        else
        {
            _243 = false;
        }
        if (_243)
        {
            float3 _157[4];
            _157[0] = _12[_162][_163];
            uint _60 = _163 + 1u;
            _157[1] = _12[_162][_60];
            uint _61 = _162 + 1u;
            _157[2] = _12[_61][_163];
            _157[3] = _12[_61][_60];
            float3 _258;
            float3 _260;
            float3 _262;
            _258 = 0.0f.xxx;
            _260 = RENODX_TONE_MAP_TYPE == 0.0f ? 0.0f.xxx : -1000000.0f.xxx;
            _262 = 1000000.0f.xxx;
            for (uint _264 = 0u; _264 < 4u; )
            {
                precise float3 _62 = _258 + _157[_264];
                _258 = _62;
                _260 = max(_260, _157[_264]);
                _262 = min(_262, _157[_264]);
                _264++;
                continue;
            }
            uint2 _64 = gl_GlobalInvocationID.xy / uint2(2u, 2u);
            uint4 _270 = _10[_64].xxxx;
            uint _271 = _270.x;
            precise float3 _69 = float3(uint3(_271, _271 >> 9u, _271 >> 18u) & uint3(511u, 511u, 511u)) * exp2(float(int(_271 >> 27u) - 24).xxx);
            precise float3 _65 = _69 * _4_m7;
            precise float3 _66 = _258 * 0.25f;
            float3 _283 = lerp(clamp(_65, _262, _260), _66, 0.100000001490116119384765625f.xxx);
            bool3 _286 = any(isnan(_283)).xxx;
            float3 _287 = float3(_286.x ? 0.0f.xxx.x : _283.x, _286.y ? 0.0f.xxx.y : _283.y, _286.z ? 0.0f.xxx.z : _283.z);
            precise float3 _67 = _287 * _4_m5;
            float3 _291 = clamp(_67, 0.0f.xxx, asfloat(1199538176u).xxx);
            float _300 = asfloat((asuint(max(max(asfloat(931135488u), _291.x), max(_291.y, _291.z))) + 125845504u) & 2139095040u);
            precise float3 _71 = _291 + _300.xxx;
            uint3 _302 = asuint(_71);
            _10[_64] = ((((asuint(_300) << 4u) + 268435456u) | (_302.z << 18u)) | (_302.y << 9u)) | (_302.x & 511u);
            _11[_64] = float4(_287, 1.0f);
        }
    }
    if (_166)
    {
        _5[gl_GlobalInvocationID.xy] = float4(_218.xyz, ((_4_m0 & 512u) != 0u) ? 1.0f : _175.w);
    }
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    comp_main();
}
