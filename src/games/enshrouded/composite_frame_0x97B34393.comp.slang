#include "./shared.h"
#include "./ui.slang"

struct _24
{
    int _m0;
    int _m1;
};

[[vk::binding(0, 0)]]
cbuffer _19_5 : register(b0, space0)
{
    int native_gamut : packoffset(c0);
    int native_transfer : packoffset(c0.y);
    float _5_m1 : packoffset(c0.z);
    float _5_m2 : packoffset(c0.w);
    uint2 _5_m3 : packoffset(c1);
    float2 _5_m4 : packoffset(c1.z);
    uint _5_m5 : packoffset(c2);
    uint _5_m6 : packoffset(c2.y);
    uint _5_m7 : packoffset(c2.z);
    uint _5_m8 : packoffset(c2.w);
};

[[vk::binding(1, 0)]]
Texture2D<float4> _6 : register(t1, space0);
[[vk::binding(2, 0)]]
Texture2D<float4> _7 : register(t2, space0);
[[vk::binding(3, 0)]]
[vk::image_format("unknown")]
RWTexture2D<float4> _8 : register(u3, space0);
[[vk::binding(4, 0)]]
SamplerState _9 : register(s4, space0);

static uint3 gl_WorkGroupID;
static uint3 gl_LocalInvocationID;
struct SPIRV_Cross_Input
{
    uint3 gl_WorkGroupID : SV_GroupID;
    uint3 gl_LocalInvocationID : SV_GroupThreadID;
};

void comp_main()
{
    do
    {
        uint2 _27 = (gl_WorkGroupID.xy * uint2(8u, 8u)) + uint2((gl_LocalInvocationID.x & 1u) | ((gl_LocalInvocationID.x >> 2u) & 6u), ((gl_LocalInvocationID.x >> 1u) & 3u) | ((gl_LocalInvocationID.x >> 3u) & 4u));
        if (any(bool2(_27.x >= _5_m3.x, _27.y >= _5_m3.y)))
        {
            break;
        }
        precise float2 _28 = float2(_27) + 0.5f.xx;
        precise float2 _29 = _28 * _5_m4;
        float4 _171 = _6.SampleLevel(_9, _29, 0.0f);
        float4 _173 = _7.Load(int3(_27, 0u));
        bool custom_hdr = native_transfer == 2 && (_5_m5 & 1u) != 0u;
        if (custom_hdr) _173.xyz = ScaleUIPremultiplied(_173.xyz, _173.w, (_5_m5 & 4u) != 0u);
        float _174 = _173.w;
        precise float _30 = 1.0f - _174;
        float _190;
        if ((_5_m5 & 2u) != 0u)
        {
            precise float _31 = dot(_171.xyz, _5_m2.xxx);
            float _189;
            if (_31 > 1.0f)
            {
                precise float _32 = _31 * _174;
                precise float _33 = 1.0f / _32;
                precise float _34 = _30 * clamp(_33, 0.0f, 1.0f);
                _189 = _34;
            }
            else
            {
                _189 = _30;
            }
            _190 = _189;
        }
        else
        {
            _190 = _30;
        }
        float4 _198;
        if (native_gamut == 1)
        {
            precise float3 _39 = mul(float3x3(float3(0.627402007579803466796875f, 0.329291999340057373046875f, 0.043306000530719757080078125f), float3(0.06909500062465667724609375f, 0.9195439815521240234375f, 0.011359999887645244598388671875f), float3(0.0163940005004405975341796875f, 0.08802799880504608154296875f, 0.89557802677154541015625f)), _173.xyz);
            _198 = float4(_39.x, _39.y, _39.z, _173.w);
        }
        else
        {
            _198 = _173;
        }
        precise float3 _35 = _171.xyz * _190;
        precise float3 _36 = _198.xyz + _35;
        float3 _234;
        if ((_5_m5 & 4u) != 0u)
        {
            _234 = _36;
        }
        else
        {
            float _214;
            do
            {
                if (_36.x <= 0.040449999272823333740234375f)
                {
                    precise float _42 = _36.x / 12.9200000762939453125f;
                    _214 = _42;
                    break;
                }
                else
                {
                    precise float _40 = _36.x + 0.054999999701976776123046875f;
                    precise float _41 = _40 / 1.05499994754791259765625f;
                    _214 = pow(_41, 2.400000095367431640625f);
                    break;
                }
                break; // unreachable workaround
            } while(false);
            float _223;
            do
            {
                if (_36.y <= 0.040449999272823333740234375f)
                {
                    precise float _45 = _36.y / 12.9200000762939453125f;
                    _223 = _45;
                    break;
                }
                else
                {
                    precise float _43 = _36.y + 0.054999999701976776123046875f;
                    precise float _44 = _43 / 1.05499994754791259765625f;
                    _223 = pow(_44, 2.400000095367431640625f);
                    break;
                }
                break; // unreachable workaround
            } while(false);
            float _232;
            do
            {
                if (_36.z <= 0.040449999272823333740234375f)
                {
                    precise float _48 = _36.z / 12.9200000762939453125f;
                    _232 = _48;
                    break;
                }
                else
                {
                    precise float _46 = _36.z + 0.054999999701976776123046875f;
                    precise float _47 = _46 / 1.05499994754791259765625f;
                    _232 = pow(_47, 2.400000095367431640625f);
                    break;
                }
                break; // unreachable workaround
            } while(false);
            _234 = float3(_214, _223, _232);
        }
        bool _243;
        if ((_5_m5 & 8u) != 0u)
        {
            precise float _37 = float(_27.y) / 64.0f;
            _243 = fmod(floor(_37), 2.0f) == 1.0f;
        }
        else
        {
            _243 = false;
        }
        float3 _247;
        if (_243)
        {
            _247 = clamp(_234, 0.0f.xxx, 1.0f.xxx);
        }
        else
        {
            _247 = _234;
        }
        float3 _274;
        if ((_5_m5 & 1u) != 0u)
        {
            _24 _255;
            _255._m0 = native_gamut;
            _255._m1 = native_transfer;
            float3 _273;
            switch (_255._m1)
            {
                case 0:
                {
                    _273 = _247;
                    break;
                }
                case 1:
                {
                    precise float3 _59 = pow(_247, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f;
                    precise float3 _60 = _59 - 0.054999999701976776123046875f.xxx;
                    precise float3 _61 = _247 * 12.9200000762939453125f;
                    _273 = lerp(_61, _60, step(0.003130800090730190277099609375f.xxx, _247));
                    break;
                }
                case 2:
                {
                    precise float _49 = (custom_hdr ? RENODX_DIFFUSE_WHITE_NITS : _5_m1) / 10000.0f;
                    precise float3 _50 = _247 * _49;
                    precise float _51 = 2523.0f / 4096.0f;
                    precise float _52 = _51 * 128.0f;
                    precise float _53 = _52 * 1.0f;
                    float3 _267 = pow(abs(_50), 0.1593017578125f.xxx);
                    precise float3 _54 = _267 * 18.8515625f;
                    precise float3 _55 = 0.8359375f.xxx + _54;
                    precise float3 _56 = _267 * 18.6875f;
                    precise float3 _57 = 1.0f.xxx + _56;
                    precise float3 _58 = _55 / _57;
                    _273 = pow(_58, _53.xxx);
                    break;
                }
                case 3:
                {
                    _273 = _247;
                    break;
                }
                case 4:
                {
                    _273 = _247;
                    break;
                }
                case 5:
                {
                    _273 = _247;
                    break;
                }
                default:
                {
                    _273 = _247;
                    break;
                }
            }
            _274 = _273;
        }
        else
        {
            _274 = _247;
        }
        _8[_27] = float4(_274, _198.w);
        break;
    } while(false);
}

[numthreads(64, 1, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_WorkGroupID = stage_input.gl_WorkGroupID;
    gl_LocalInvocationID = stage_input.gl_LocalInvocationID;
    comp_main();
}
