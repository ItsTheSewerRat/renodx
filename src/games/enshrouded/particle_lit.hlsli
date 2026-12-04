#include "./particle_brightness.hlsli"

struct _85
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
};

struct _86
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
};

struct _87
{
    int _m0;
    uint _m1;
    uint _m2;
    uint _m3;
    uint _m4;
    float _m5;
    float4 _m6;
};

struct _88
{
    float3 _m0;
    float _m1;
};

struct _90
{
    float3 _m0;
#ifdef PARTICLE_EXPLICIT_PADDING
    float _padding0;
#endif
    float3 _m1;
#ifdef PARTICLE_EXPLICIT_PADDING
    float _padding1;
#endif
    _86 _m2;
    _85 _m3;
    float4 _m4;
    float4 _m5;
};

struct _89
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    _90 _m3[8];
};

struct _91
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _92
{
    float3 _m0;
    float3 _m1;
    uint _m2;
};

struct _93
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _94
{
    float _m0;
    float _m1;
    uint _m2;
    uint _m3;
};

struct _95
{
    uint _m0;
    float _m1;
    float2 _m2;
    float3 _m3;
    float _m4;
    float3 _m5;
    float _m6;
    float3 _m7;
    float _m8;
    float3 _m9;
    uint _m10;
};

struct _96
{
    float _m0;
    float _m1;
    float _m2;
    float _m3;
    float _m4;
    float _m5;
    uint _m6;
    uint _m7;
};

struct _98
{
    _86 _m0;
};

struct _97
{
    _98 _m0[2];
    float2 _m1;
    float2 _m2;
    uint _m3;
    uint _m4;
    uint _m5;
    uint _m6;
};

struct _99
{
    uint3 _m0;
    uint _m1;
};

struct _102
{
    _85 _m0;
    float2 _m1;
    uint _m2;
    uint _m3;
};

struct _104
{
    _86 _m0;
};

struct _107
{
    uint _m0;
};

struct _108
{
    uint _m0;
};

struct _106
{
    uint _m0;
    uint _m1;
    uint _m2;
    int _m3;
    uint _m4;
    uint _m5;
    _107 _m6;
    _107 _m7;
    _108 _m8;
    _108 _m9;
    float _m10;
    float3 _m11;
    float _m12;
    float4 _m13;
    float3 _m14;
    float3 _m15;
    float _m16;
    float _m17;
    float2 _m18;
    float2 _m19;
    float2 _m20;
    float2 _m21;
    float _m22;
    _107 _m23;
    float _m24;
    float _m25;
    uint _m26;
    _107 _m27;
    float _m28;
    float _m29;
    uint _m30;
};

struct _110
{
    uint _m0;
};

struct _111
{
    uint _m0;
};

struct _109
{
    uint _m0;
    uint _m1;
    uint _m2;
    int _m3;
    uint _m4;
    uint _m5;
    _110 _m6;
    _110 _m7;
    _111 _m8;
    _111 _m9;
    float _m10;
    float3 _m11;
    float _m12;
    float4 _m13;
    float3 _m14;
    float3 _m15;
    float _m16;
    float _m17;
    float2 _m18;
    float2 _m19;
    float2 _m20;
    float2 _m21;
    float _m22;
    _110 _m23;
    float _m24;
    float _m25;
    uint _m26;
    _110 _m27;
    float _m28;
    float _m29;
    uint _m30;
};

struct _112
{
    uint3 _m0;
    uint _m1;
};

struct _113
{
    uint _m0;
    float _m1;
    float2 _m2;
    float3 _m3;
    float _m4;
    float3 _m5;
    float _m6;
    float3 _m7;
    float _m8;
    float3 _m9;
    uint _m10;
};

struct _114
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _115
{
    float _m0;
    float _m1;
    float _m2;
    float _m3;
    float _m4;
    float _m5;
    uint _m6;
    uint _m7;
};

struct _118
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
};

struct _119
{
    _118 _m0;
    float2 _m1;
    uint _m2;
    uint _m3;
};

static float _396;
static float _402;
static float4 _403;

[[vk::binding(11, 0)]]
cbuffer _84_15 : register(b11, space0)
{
    _85 _15_m0 : packoffset(c0);
    _86 _15_m1 : packoffset(c3);
    _86 _15_m2 : packoffset(c7);
    float _15_m3 : packoffset(c11);
    float2 _15_m4 : packoffset(c11.y);
    uint2 _15_m5 : packoffset(c12);
    _87 _15_m6 : packoffset(c13);
    _88 _15_m7 : packoffset(c16);
    uint _15_m8 : packoffset(c17);
    uint _15_m9 : packoffset(c17.y);
    uint _15_m10 : packoffset(c17.z);
    uint _15_m11 : packoffset(c17.w);
    uint _15_m12 : packoffset(c18);
    uint _15_m13 : packoffset(c18.y);
    _89 _15_m14 : packoffset(c19);
    _91 _15_m15 : packoffset(c110);
    _92 _15_m16 : packoffset(c112);
    _93 _15_m17 : packoffset(c114);
    _94 _15_m18 : packoffset(c116);
    _95 _15_m19 : packoffset(c117);
    _96 _15_m20 : packoffset(c122);
    _97 _15_m21 : packoffset(c124);
    _99 _15_m22 : packoffset(c134);
    _86 _15_m23 : packoffset(c135);
    _86 _15_m24 : packoffset(c139);
    float3 _15_m25 : packoffset(c143);
    float3 _15_m26 : packoffset(c144);
    uint _15_m27 : packoffset(c144.w);
};

[[vk::binding(9, 3)]]
cbuffer _101_19 : register(b9, space3)
{
    _102 _19_m0[9] : packoffset(c0);
    _99 _19_m1 : packoffset(c36);
    float _19_m2 : packoffset(c37);
    float _19_m3 : packoffset(c37.y);
    float _19_m4 : packoffset(c37.z);
    float2 _19_m5 : packoffset(c38);
    float3 _19_m6 : packoffset(c39);
    uint _19_m7 : packoffset(c39.w);
};

[[vk::binding(11, 3)]]
cbuffer _103_21 : register(b11, space3)
{
    _104 _21_m0 : packoffset(c0);
    float2 _21_m1 : packoffset(c4);
    float2 _21_m2 : packoffset(c4.z);
    uint _21_m3 : packoffset(c5);
    uint _21_m4 : packoffset(c5.y);
    uint _21_m5 : packoffset(c5.z);
    uint _21_m6 : packoffset(c5.w);
};

[[vk::binding(12, 3)]]
ByteAddressBuffer _22 : register(t12, space3);
[[vk::binding(0, 0)]]
Texture2D<float4> _14 : register(t0, space0);
[[vk::binding(20, 0)]]
SamplerState _16 : register(s20, space0);
[[vk::binding(1, 1)]]
SamplerState _17 : register(s1, space1);
[[vk::binding(2, 1)]]
SamplerState _18 : register(s2, space1);
[[vk::binding(10, 3)]]
Texture2DArray<float4> _20 : register(t10, space3);
[[vk::binding(13, 3)]]
Texture2D<float4> _23 : register(t13, space3);
[[vk::binding(14, 3)]]
Texture2D<float4> _24 : register(t14, space3);
[[vk::binding(15, 3)]]
Texture2D<float4> _25 : register(t15, space3);
[[vk::binding(22, 3)]]
Texture2D<float4> _26 : register(t22, space3);
[[vk::binding(23, 3)]]
Texture2D<float4> _27 : register(t23, space3);
[[vk::binding(24, 3)]]
Texture2D<float4> _28 : register(t24, space3);
[[vk::binding(25, 3)]]
Texture3D<float4> _29 : register(t25, space3);
[[vk::binding(26, 3)]]
Texture3D<float4> _30 : register(t26, space3);
[[vk::binding(27, 3)]]
Texture3D<float4> _31 : register(t27, space3);
[[vk::binding(28, 3)]]
Texture3D<float4> _32 : register(t28, space3);
[[vk::binding(31, 3)]]
SamplerState _33 : register(s31, space3);
[[vk::binding(0, 4)]]
Texture2D<float4> _34[32768] : register(t0, space4);
[[vk::binding(1, 4)]]
SamplerState _35[256] : register(s1, space4);

static float4 gl_FragCoord;
static uint _3;
static float4 _5;
static float2 _6;
static float _7;
static float3 _8;
static float4 _9;
static float _10;
static float _11;
static float _12;
static float _13;

struct SPIRV_Cross_Input
{
    [[vk::location(0)]] nointerpolation uint _3 : TEXCOORD0;
    [[vk::location(3)]] float4 _5 : TEXCOORD3;
    [[vk::location(4)]] float2 _6 : TEXCOORD4;
    [[vk::location(5)]] float _7 : TEXCOORD5;
    [[vk::location(6)]] float3 _8 : TEXCOORD6;
    float4 gl_FragCoord : SV_Position;
};

struct SPIRV_Cross_Output
{
    float4 _9 : SV_Target0;
    float _10 : SV_Target1;
    float _11 : SV_Target2;
    float _12 : SV_Target3;
    float _13 : SV_Target4;
};

void frag_main()
{
    precise float _125 = 1.0f / gl_FragCoord.w;
    _106 _414;
    _414._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 0);
    _414._m1 = _22.Load<uint>((_3 >> 16u) * 176 + 4);
    _414._m2 = _22.Load<uint>((_3 >> 16u) * 176 + 8);
    _414._m3 = _22.Load<int>((_3 >> 16u) * 176 + 12);
    _414._m4 = _22.Load<uint>((_3 >> 16u) * 176 + 16);
    _414._m5 = _22.Load<uint>((_3 >> 16u) * 176 + 20);
    _414._m6._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 24);
    _414._m7._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 28);
    _414._m8._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 32);
    _414._m9._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 36);
    _414._m10 = _22.Load<float>((_3 >> 16u) * 176 + 40);
    _414._m11 = _22.Load<float3>((_3 >> 16u) * 176 + 44);
    _414._m12 = _22.Load<float>((_3 >> 16u) * 176 + 56);
    _414._m13 = _22.Load<float4>((_3 >> 16u) * 176 + 60);
    _414._m14 = _22.Load<float3>((_3 >> 16u) * 176 + 76);
    _414._m15 = _22.Load<float3>((_3 >> 16u) * 176 + 88);
    _414._m16 = _22.Load<float>((_3 >> 16u) * 176 + 100);
    _414._m17 = _22.Load<float>((_3 >> 16u) * 176 + 104);
    _414._m18 = _22.Load<float2>((_3 >> 16u) * 176 + 108);
    _414._m19 = _22.Load<float2>((_3 >> 16u) * 176 + 116);
    _414._m20 = _22.Load<float2>((_3 >> 16u) * 176 + 124);
    _414._m21 = _22.Load<float2>((_3 >> 16u) * 176 + 132);
    _414._m22 = _22.Load<float>((_3 >> 16u) * 176 + 140);
    _414._m23._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 144);
    _414._m24 = _22.Load<float>((_3 >> 16u) * 176 + 148);
    _414._m25 = _22.Load<float>((_3 >> 16u) * 176 + 152);
    _414._m26 = _22.Load<uint>((_3 >> 16u) * 176 + 156);
    _414._m27._m0 = _22.Load<uint>((_3 >> 16u) * 176 + 160);
    _414._m28 = _22.Load<float>((_3 >> 16u) * 176 + 164);
    _414._m29 = _22.Load<float>((_3 >> 16u) * 176 + 168);
    _414._m30 = _22.Load<uint>((_3 >> 16u) * 176 + 172);
    _109 _415;
    _415._m0 = _414._m0;
    _415._m1 = _414._m1;
    _415._m2 = _414._m2;
    _415._m3 = _414._m3;
    _415._m4 = _414._m4;
    _415._m5 = _414._m5;
    _415._m6._m0 = _414._m6._m0;
    _415._m7._m0 = _414._m7._m0;
    _415._m8._m0 = _414._m8._m0;
    _415._m9._m0 = _414._m9._m0;
    _415._m10 = _414._m10;
    _415._m11 = _414._m11;
    _415._m12 = _414._m12;
    _415._m13 = _414._m13;
    _415._m14 = _414._m14;
    _415._m15 = _414._m15;
    _415._m16 = _414._m16;
    _415._m17 = _414._m17;
    _415._m18 = _414._m18;
    _415._m19 = _414._m19;
    _415._m20 = _414._m20;
    _415._m21 = _414._m21;
    _415._m22 = _414._m22;
    _415._m23._m0 = _414._m23._m0;
    _415._m24 = _414._m24;
    _415._m25 = _414._m25;
    _415._m26 = _414._m26;
    _415._m27._m0 = _414._m27._m0;
    _415._m28 = _414._m28;
    _415._m29 = _414._m29;
    _415._m30 = _414._m30;
    precise float2 _126 = gl_FragCoord.xy * _21_m2;
    precise float2 _127 = _6 * _415._m19;
    precise float2 _128 = _127 + _415._m18;
    precise float2 _129 = _6 * _415._m21;
    precise float2 _130 = _129 + _415._m20;
    float3 _432 = float3(_130, _415._m22);
    float4 _536;
    do
    {
        if (_415._m8._m0 == 0u)
        {
            _536 = 1.0f.xxxx;
            break;
        }
        if (_415._m30 != 0u)
        {
            uint _454 = _415._m30 & 65535u;
            uint _455 = _415._m30 >> 16u;
            uint _170 = _454 * _455;
            precise float _171 = frac(_415._m29) * float(_170);
            uint _459 = uint(_171);
            precise float2 _181 = float2(float(_459 % _454), float(_459 / _454)) + _128;
            float2 _463 = float2(uint2(_454, _455));
            precise float2 _182 = _181 / _463;
            float2 _489;
            float2 _490;
            float _491;
            if (_415._m27._m0 != 0u)
            {
                bool _474;
                uint _173 = (_459 + 1u) % _170;
                precise float2 _185 = float2(float(_173 % _454), float(_173 / _454)) + _128;
                precise float2 _186 = _185 / _463;
                float _471 = frac(_171);
                precise float _174 = 1.0f - _471;
                precise float _175 = _415._m28 * _471;
                float2 _480;
                do
                {
                    _474 = _415._m27._m0 == 0u;
                    if (_474)
                    {
                        _480 = 0.0f.xx;
                        break;
                    }
                    uint _190 = _415._m27._m0;
                    precise float2 _187 = 2.0f.xx * _34[NonUniformResourceIndex(_190)].Sample(_35[_415._m8._m0], _182).xy;
                    precise float2 _188 = _187 + (-1.0f).xx;
                    precise float2 _189 = _188 * _175;
                    _480 = _189;
                    break;
                } while(false);
                precise float _176 = _415._m28 * _174;
                float2 _488;
                do
                {
                    if (_474)
                    {
                        _488 = 0.0f.xx;
                        break;
                    }
                    uint _196 = _415._m27._m0;
                    precise float2 _193 = 2.0f.xx * _34[NonUniformResourceIndex(_196)].Sample(_35[_415._m8._m0], _186).xy;
                    precise float2 _194 = _193 + (-1.0f).xx;
                    precise float2 _195 = _194 * _176;
                    _488 = _195;
                    break;
                } while(false);
                precise float2 _177 = _182 - _480;
                precise float2 _178 = _186 + _488;
                _489 = _177;
                _490 = _178;
                _491 = _471;
            }
            else
            {
                _489 = _182;
                _490 = 0.0f.xx;
                _491 = 0.0f;
            }
            float2 _505;
            do
            {
                if (_415._m23._m0 == 0u)
                {
                    _505 = 0.0f.xx;
                    break;
                }
                uint _204 = _415._m23._m0;
                precise float2 _201 = 2.0f.xx * _34[NonUniformResourceIndex(_204)].Sample(_35[_415._m9._m0], _432.xy).xy;
                precise float2 _202 = _201 + (-1.0f).xx;
                precise float2 _203 = _202 * _415._m22;
                _505 = _203;
                break;
            } while(false);
            precise float2 _199 = _489 + _505;
            precise float2 _200 = _490 + _505;
            float4 _515;
            if (_415._m6._m0 != 0u)
            {
                uint _207 = _415._m6._m0;
                _515 = lerp(_34[NonUniformResourceIndex(_207)].Sample(_35[_415._m8._m0], _199), _34[NonUniformResourceIndex(_207)].Sample(_35[_415._m8._m0], _200), _491.xxxx);
            }
            else
            {
                _515 = 1.0f.xxxx;
            }
            _536 = _515;
            break;
        }
        float2 _529;
        do
        {
            if (_415._m23._m0 == 0u)
            {
                _529 = 0.0f.xx;
                break;
            }
            uint _214 = _415._m23._m0;
            precise float2 _211 = 2.0f.xx * _34[NonUniformResourceIndex(_214)].Sample(_35[_415._m9._m0], _432.xy).xy;
            precise float2 _212 = _211 + (-1.0f).xx;
            precise float2 _213 = _212 * _415._m22;
            _529 = _213;
            break;
        } while(false);
        precise float2 _169 = _128 + _529;
        float4 _535;
        if (_415._m6._m0 != 0u)
        {
            uint _217 = _415._m6._m0;
            _535 = _34[NonUniformResourceIndex(_217)].Sample(_35[_415._m8._m0], _169);
        }
        else
        {
            _535 = 1.0f.xxxx;
        }
        _536 = _535;
        break;
    } while(false);
    precise float _131 = _415._m16 * _7;
    bool _538 = (_415._m26 & 4u) != 0u;
    bool _546;
    if (!(!_538))
    {
        _546 = !((_415._m26 & 8u) != 0u);
    }
    else
    {
        _546 = true;
    }
    float _551;
    if (_546)
    {
        precise float _132 = _131 * _5.w;
        _551 = _132;
    }
    else
    {
        _551 = _131;
    }
    float _569;
    if (_538)
    {
        float _563;
        if ((_415._m26 & 8u) != 0u)
        {
            _563 = _5.w;
        }
        else
        {
            _563 = 1.0f;
        }
        precise float _133 = _415._m24 * _563;
        precise float _134 = 1.0f - _133;
        precise float _135 = 1.0f - _415._m25;
        precise float _136 = clamp(_134, 0.0f, 1.0f) * _135;
        precise float _137 = _136 + _415._m25;
        precise float _138 = _536.w + _415._m25;
        precise float _139 = _536.w - _415._m25;
        precise float _140 = _551 * smoothstep(min(0.999000012874603271484375f, _138), max(0.0f, _139), _137);
        _569 = _140;
    }
    else
    {
        precise float _141 = _551 * _536.w;
        _569 = _141;
    }
    if (_569 == 0.0f)
    {
        discard;
    }
    precise float3 _220 = _8 * 131072.0f;
    _112 _578;
    _578._m0 = _15_m22._m0;
    _578._m1 = _15_m22._m1;
    float4 _585 = _24.SampleLevel(_17, _126, 0.0f);
    float _586 = _585.x;
    precise float2 _142 = _126 * float2(_15_m5);
    float4 _592 = _25.Load(int3(uint2(_142), 0u));
    precise float _222 = _592.z * 1023.0f;
    precise float _223 = _222 + 0.5f;
    precise float _224 = _592.w * 3.0f;
    precise float _225 = _224 + 0.5f;
    bool _598 = (uint(_225) & 1u) != 0u;
    bool _602 = (_415._m26 & 32u) != 0u;
    bool _604 = (_415._m26 & 16u) != 0u;
    bool _625;
    bool _626;
    bool _627;
    if (_598)
    {
#if PARTICLE_FOG_VARIANT
        _625 = int(_604) != 0;
#else
        _625 = (int(_604) | 1) != 0;
#endif
        _626 = gl_FragCoord.z > _586;
#if PARTICLE_FOG_VARIANT
        _627 = (int(_602) | 1) != 0;
#else
        _627 = int(_602) != 0;
#endif
    }
    else
    {
        bool _612;
        if ((uint(_223) & 256u) != 0u)
        {
            _612 = gl_FragCoord.z < _586;
        }
        else
        {
            _612 = false;
        }
#if PARTICLE_FOG_VARIANT
        _625 = (int(_604) | 1) != 0;
#else
        _625 = int(_604) != 0;
#endif
        _626 = _612;
#if PARTICLE_FOG_VARIANT
        _627 = int(_602) != 0;
#else
        _627 = (int(_602) | 1) != 0;
#endif
    }
    bool _631;
    if (_627)
    {
        _631 = !_626;
    }
    else
    {
        _631 = false;
    }
    bool _636;
    if (!_631)
    {
        _636 = _625 ? _626 : false;
    }
    else
    {
        _636 = true;
    }
    if (_636)
    {
        discard;
    }
    precise float _226 = 1.0f - _21_m1.y;
    precise float _227 = _586 * _21_m1.y;
    precise float _228 = _226 + _227;
    precise float _229 = _21_m1.x / _228;
    precise float _143 = _125 - _229;
    float _649;
    if ((_415._m26 & 64u) != 0u)
    {
        precise float _144 = abs(_143) / _415._m12;
        precise float _145 = _569 * clamp(_144, 0.0f, 1.0f);
        _649 = _145;
    }
    else
    {
        _649 = _569;
    }
    float _665;
    [branch]
    if (_415._m12 > 0.001000000047497451305389404296875f)
    {
        precise float _230 = _23.Load(int3(int3(int(gl_FragCoord.x), int(gl_FragCoord.y), 0).xy, 0)).x * _21_m1.y;
        precise float _231 = _226 + _230;
        precise float _232 = _21_m1.x / _231;
        precise float _146 = _232 - _125;
        precise float _147 = abs(_146) / _415._m12;
        precise float _148 = _649 * clamp(_147, 0.0f, 1.0f);
        _665 = _148;
    }
    else
    {
        _665 = _649;
    }
    float _666 = clamp(_665, 0.0f, 1.0f);
    precise float3 _233 = _5.xyz * _5.xyz;
    precise float3 _149 = _233 * _536.xyz;
    precise float3 _150 = _149 * _415._m15;
    bool _670 = (_415._m26 & 2u) != 0u;
    float3 _780;
    [branch]
    if (_670)
    {
        _113 _675;
        _675._m0 = _15_m19._m0;
        _675._m1 = _15_m19._m1;
        _675._m2 = _15_m19._m2;
        _675._m3 = _15_m19._m3;
        _675._m4 = _15_m19._m4;
        _675._m5 = _15_m19._m5;
        _675._m6 = _15_m19._m6;
        _675._m7 = _15_m19._m7;
        _675._m8 = _15_m19._m8;
        _675._m9 = _15_m19._m9;
        _675._m10 = _15_m19._m10;
        precise float _234 = _125 * _15_m17._m0.x;
        precise float _235 = _234 + _15_m17._m0.y;
        precise float _236 = log2(_235) * _15_m17._m0.z;
        float3 _686 = float3(_126, _236);
        _114 _694;
        _694._m0 = _15_m15._m0;
        _694._m1 = _15_m15._m1;
        _694._m2 = _15_m15._m2;
        _694._m3 = _15_m15._m3;
        _115 _697;
        _697._m0 = _15_m20._m0;
        _697._m1 = _15_m20._m1;
        _697._m2 = _15_m20._m2;
        _697._m3 = _15_m20._m3;
        _697._m4 = _15_m20._m4;
        _697._m5 = _15_m20._m5;
        _697._m6 = _15_m20._m6;
        _697._m7 = _15_m20._m7;
        precise float _237 = float(int(round(_220).y) + int(_578._m0.y)) * 7.62939453125e-06f;
        precise float3 _241 = _694._m2 * _30.SampleLevel(_17, _686, 0.0f).x;
        float3 _717;
        if (_675._m0 != 0u)
        {
            precise float _244 = _694._m0.y + 0.1500000059604644775390625f;
            precise float _245 = 1.0f + 0.1500000059604644775390625f;
            precise float _246 = _244 / _245;
            precise float _247 = _237 * _675._m2.x;
            precise float _248 = _247 + _675._m2.y;
            precise float3 _242 = _241 * _14.SampleLevel(_16, float2(clamp(_246, 0.0f, 1.0f), pow(clamp(_248, 0.0f, 1.0f), 0.5f)), 0.0f).xyz;
            _717 = _242;
        }
        else
        {
            _717 = _241;
        }
        precise float3 _243 = _717 * _697._m0;
        precise float _238 = 4.0f * 3.1415927410125732421875f;
        precise float _239 = 1.0f / _238;
        precise float3 _240 = _243 * _239;
        float3 _779;
        if (_626)
        {
            _118 _727;
            _727._m0 = _19_m0[0u]._m0._m0;
            _727._m1 = _19_m0[0u]._m0._m1;
            _727._m2 = _19_m0[0u]._m0._m2;
            float4 _733 = float4(_8, 1.0f);
            precise float2 _252 = float3(dot(_727._m0, _733), dot(_727._m1, _733), _402).xy * _19_m3;
            float2 _738 = abs(_252);
            precise float _253 = log2(max(_738.x, _738.y)) + _19_m4;
            float _746 = clamp(ceil(_253), 0.0f, 8.0f);
            float _747 = exp2(_746);
            uint _748 = uint(_746);
            _119 _751;
            _751._m0._m0 = _19_m0[_748]._m0._m0;
            _751._m0._m1 = _19_m0[_748]._m0._m1;
            _751._m0._m2 = _19_m0[_748]._m0._m2;
            _751._m1 = _19_m0[_748]._m1;
            _751._m2 = _19_m0[_748]._m2;
            _751._m3 = _19_m0[_748]._m3;
            precise float _266 = dot(_751._m0._m2, _733);
            precise float2 _254 = float3(dot(_751._m0._m0, _733), dot(_751._m0._m1, _733), _266).xy * _19_m3;
            precise float _255 = _19_m2 * _747;
            precise float2 _257 = _254 + fmod(_751._m1, _255.xx);
            precise float2 _258 = _257 / _747.xx;
            precise float2 _259 = _258 * float2(0.5f, -0.5f);
            precise float2 _260 = _259 + 0.5f.xx;
            precise float _261 = _20.SampleLevel(_33, float3(_260, _746), 0.0f).x * _19_m5.x;
            precise float _262 = _261 + _19_m5.y;
            precise float _263 = _266 - _262;
            precise float3 _249 = _19_m6 * max(_263, 0.0f);
            precise float3 _151 = _240 * exp2(_249);
            _779 = _151;
        }
        else
        {
            _779 = _240;
        }
        precise float3 _152 = _29.SampleLevel(_17, _686, 0.0f).xyz + _779;
        precise float3 _153 = _150 * _152;
        _780 = _153;
    }
    else
    {
        _780 = _150;
    }
    bool _782 = (_415._m26 & 1u) != 0u;
    precise float3 _154 = _780 * _666;
    precise float _155 = ((uint(_782) != 0u) ? 0.0f : 1.0f) * _666;
    precise float3 _156 = _154.xyz * _15_m20._m4;
    float _793;
    if (!_670)
    {
        precise float _157 = dot(_156.xyz, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) / _125;
        _793 = _157;
    }
    else
    {
        _793 = 0.0f;
    }
    float3 effect_source = 0.0f;
    float4 _852;
    float _853;
    if (_626)
    {
        precise float3 _159 = _15_m25 * (-(_598 ? _125 : _143));
        precise float3 _160 = _156.xyz * exp2(_159);
        effect_source = _160;
        _852 = float4(_160.x, _160.y, _160.z, _403.w);
        _853 = _793;
    }
    else
    {
        float4 _805 = _28.SampleLevel(_18, _126, 0.0f);
        precise float _281 = _125 * _15_m17._m0.x;
        precise float _282 = _281 + _15_m17._m0.y;
        precise float _283 = log2(_282) * _15_m17._m0.z;
        float3 _819 = float3(_126, _283);
        precise float3 _268 = _31.SampleLevel(_17, _819, 0.0f).xyz * _15_m20._m4;
        float4 _828 = _32.SampleLevel(_17, _819, 0.0f);
        float _829 = _805.x;
        precise float _284 = _829 * _829;
        precise float _269 = _284 - _805.y;
        precise float _270 = _125 - _829;
        precise float _271 = 4.0f * sqrt(abs(_269));
        precise float _272 = _270 / _271;
        precise float _273 = _272 + 0.5f;
        float _833 = clamp(_273, 0.0f, 1.0f);
        float _834 = lerp(1.0f, _27.SampleLevel(_18, _126, 0.0f).x, _833);
        precise float _274 = _834 * min(min(_828.x, _828.y), _828.z);
        precise float3 _275 = _156.xyz * _274;
        effect_source = _275;
        precise float3 _276 = _268 * _834;
        precise float3 _277 = _26.SampleLevel(_18, _126, 0.0f).xyz * _833;
        precise float3 _278 = _276 + _277;
        precise float3 _279 = _278 * _155;
        precise float3 _280 = _275.xyz + _279;
        float4 _845 = float4(_280, _834);
        precise float _161 = _793 * _834;
        _852 = float4(_845.x, _845.y, _845.z, _403.w);
        _853 = _161;
    }
    float _863;
    float _864;
    if (_15_m13 != 0u)
    {
        precise float _162 = 1.0f / _125;
        precise float _164 = dot(_852.xyz, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f)) + 0.100000001490116119384765625f;
        precise float _165 = _164 * _666;
        precise float _166 = _165 * _162;
        precise float _167 = _164 * _166;
        float _861 = float(_167 > 0.000750000006519258022308349609375f);
        precise float _168 = _861 * min(_166, 0.89999997615814208984375f);
        _863 = _168;
        _864 = _861;
    }
    else
    {
        _863 = _396;
        _864 = _396;
    }
    float _871;
    if (_782)
    {
        precise float _285 = dot(_852.xyz, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) * 0.20000000298023223876953125f;
        _871 = min(_285, 1.0f);
    }
    else
    {
        _871 = _666;
    }
    precise float _288 = gl_FragCoord.z * 0.89999997615814208984375f;
    precise float _289 = 1.0f * pow(_288, 3.0f);
    precise float4 _286 = float4(_852.xyz, _871) * clamp(_289, 0.00999999977648258209228515625f, 3000.0f);
    // Scale only unlit source RGB; retain native fog, alpha and weighted blending.
    if ((_415._m26 & 2u) == 0u) {
        _286.xyz += effect_source * (effect_brightness - 1.0f) * clamp(_289, 0.00999999977648258209228515625f, 3000.0f);
    }
    _9 = _286;
    _10 = _853;
    _11 = _863;
    _12 = _864;
    _13 = _871;
}

[earlydepthstencil]
SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    gl_FragCoord = stage_input.gl_FragCoord;
    gl_FragCoord.w = 1.0 / gl_FragCoord.w;
    _3 = stage_input._3;
    _5 = stage_input._5;
    _6 = stage_input._6;
    _7 = stage_input._7;
    _8 = stage_input._8;
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output._9 = _9;
    stage_output._10 = _10;
    stage_output._11 = _11;
    stage_output._12 = _12;
    stage_output._13 = _13;
    return stage_output;
}
