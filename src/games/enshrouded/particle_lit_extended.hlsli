#include "./particle_brightness.hlsli"

struct _88
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
};

struct _89
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
};

struct _90
{
    int _m0;
    uint _m1;
    uint _m2;
    uint _m3;
    uint _m4;
    float _m5;
    float4 _m6;
};

struct _91
{
    float3 _m0;
    float _m1;
};

struct _93
{
    float3 _m0;
#ifdef PARTICLE_EXPLICIT_PADDING
    float _padding0;
#endif
    float3 _m1;
#ifdef PARTICLE_EXPLICIT_PADDING
    float _padding1;
#endif
    _89 _m2;
    _88 _m3;
    float4 _m4;
    float4 _m5;
};

struct _92
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    _93 _m3[8];
};

struct _94
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _95
{
    float3 _m0;
    float3 _m1;
    uint _m2;
};

struct _96
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _97
{
    float _m0;
    float _m1;
    uint _m2;
    uint _m3;
};

struct _98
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

struct _99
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

struct _101
{
    _89 _m0;
};

struct _100
{
    _101 _m0[2];
    float2 _m1;
    float2 _m2;
    uint _m3;
    uint _m4;
    uint _m5;
    uint _m6;
};

struct _102
{
    uint3 _m0;
    uint _m1;
};

struct _105
{
    _88 _m0;
    float2 _m1;
    uint _m2;
    uint _m3;
};

struct _107
{
    _89 _m0;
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

struct _113
{
    uint _m0;
};

struct _114
{
    uint _m0;
};

struct _112
{
    uint _m0;
    uint _m1;
    uint _m2;
    int _m3;
    uint _m4;
    uint _m5;
    _113 _m6;
    _113 _m7;
    _114 _m8;
    _114 _m9;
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
    _113 _m23;
    float _m24;
    float _m25;
    uint _m26;
    _113 _m27;
    float _m28;
    float _m29;
    uint _m30;
};

struct _115
{
    uint3 _m0;
    uint _m1;
};

struct _116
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

struct _117
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _118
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

struct _121
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
};

struct _122
{
    _121 _m0;
    float2 _m1;
    uint _m2;
    uint _m3;
};

static float _480;
static float _488;
static float4 _489;

[[vk::binding(11, 0)]]
cbuffer _87_17 : register(b11, space0)
{
    _88 _17_m0 : packoffset(c0);
    _89 _17_m1 : packoffset(c3);
    _89 _17_m2 : packoffset(c7);
    float _17_m3 : packoffset(c11);
    float2 _17_m4 : packoffset(c11.y);
    uint2 _17_m5 : packoffset(c12);
    _90 _17_m6 : packoffset(c13);
    _91 _17_m7 : packoffset(c16);
    uint _17_m8 : packoffset(c17);
    uint _17_m9 : packoffset(c17.y);
    uint _17_m10 : packoffset(c17.z);
    uint _17_m11 : packoffset(c17.w);
    uint _17_m12 : packoffset(c18);
    uint _17_m13 : packoffset(c18.y);
    _92 _17_m14 : packoffset(c19);
    _94 _17_m15 : packoffset(c110);
    _95 _17_m16 : packoffset(c112);
    _96 _17_m17 : packoffset(c114);
    _97 _17_m18 : packoffset(c116);
    _98 _17_m19 : packoffset(c117);
    _99 _17_m20 : packoffset(c122);
    _100 _17_m21 : packoffset(c124);
    _102 _17_m22 : packoffset(c134);
    _89 _17_m23 : packoffset(c135);
    _89 _17_m24 : packoffset(c139);
    float3 _17_m25 : packoffset(c143);
    float3 _17_m26 : packoffset(c144);
    uint _17_m27 : packoffset(c144.w);
};

[[vk::binding(9, 3)]]
cbuffer _104_22 : register(b9, space3)
{
    _105 _22_m0[9] : packoffset(c0);
    _102 _22_m1 : packoffset(c36);
    float _22_m2 : packoffset(c37);
    float _22_m3 : packoffset(c37.y);
    float _22_m4 : packoffset(c37.z);
    float2 _22_m5 : packoffset(c38);
    float3 _22_m6 : packoffset(c39);
    uint _22_m7 : packoffset(c39.w);
};

[[vk::binding(11, 3)]]
cbuffer _106_24 : register(b11, space3)
{
    _107 _24_m0 : packoffset(c0);
    float2 _24_m1 : packoffset(c4);
    float2 _24_m2 : packoffset(c4.z);
    uint _24_m3 : packoffset(c5);
    uint _24_m4 : packoffset(c5.y);
    uint _24_m5 : packoffset(c5.z);
    uint _24_m6 : packoffset(c5.w);
};

[[vk::binding(12, 3)]]
ByteAddressBuffer _25 : register(t12, space3);
[[vk::binding(0, 0)]]
Texture2D<float4> _16 : register(t0, space0);
[[vk::binding(18, 0)]]
Texture2D<float4> _18 : register(t18, space0);
[[vk::binding(20, 0)]]
SamplerState _19 : register(s20, space0);
[[vk::binding(1, 1)]]
SamplerState _20 : register(s1, space1);
[[vk::binding(2, 1)]]
SamplerState _21 : register(s2, space1);
[[vk::binding(10, 3)]]
Texture2DArray<float4> _23 : register(t10, space3);
[[vk::binding(13, 3)]]
Texture2D<float4> _26 : register(t13, space3);
[[vk::binding(14, 3)]]
Texture2D<float4> _27 : register(t14, space3);
[[vk::binding(15, 3)]]
Texture2D<float4> _28 : register(t15, space3);
[[vk::binding(22, 3)]]
Texture2D<float4> _29 : register(t22, space3);
[[vk::binding(23, 3)]]
Texture2D<float4> _30 : register(t23, space3);
[[vk::binding(24, 3)]]
Texture2D<float4> _31 : register(t24, space3);
[[vk::binding(25, 3)]]
Texture3D<float4> _32 : register(t25, space3);
[[vk::binding(26, 3)]]
Texture3D<float4> _33 : register(t26, space3);
[[vk::binding(27, 3)]]
Texture3D<float4> _34 : register(t27, space3);
[[vk::binding(28, 3)]]
Texture3D<float4> _35 : register(t28, space3);
[[vk::binding(31, 3)]]
SamplerState _36 : register(s31, space3);
[[vk::binding(0, 4)]]
Texture2D<float4> _37[32768] : register(t0, space4);
[[vk::binding(1, 4)]]
SamplerState _38[256] : register(s1, space4);

static float4 gl_FragCoord;
static uint _3;
static float3 _5;
static float4 _6;
static float4 _7;
static float2 _8;
static float _9;
static float3 _10;
static float4 _11;
static float _12;
static float _13;
static float _14;
static float _15;

struct SPIRV_Cross_Input
{
    [[vk::location(0)]] nointerpolation uint _3 : TEXCOORD0;
    [[vk::location(1)]] float3 _5 : TEXCOORD1;
    [[vk::location(2)]] float4 _6 : TEXCOORD2;
    [[vk::location(3)]] float4 _7 : TEXCOORD3;
    [[vk::location(4)]] float2 _8 : TEXCOORD4;
    [[vk::location(5)]] float _9 : TEXCOORD5;
    [[vk::location(6)]] float3 _10 : TEXCOORD6;
    float4 gl_FragCoord : SV_Position;
};

struct SPIRV_Cross_Output
{
    float4 _11 : SV_Target0;
    float _12 : SV_Target1;
    float _13 : SV_Target2;
    float _14 : SV_Target3;
    float _15 : SV_Target4;
};

void frag_main()
{
    precise float _128 = 1.0f / gl_FragCoord.w;
    _109 _502;
    _502._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 0);
    _502._m1 = _25.Load<uint>((_3 >> 16u) * 176 + 4);
    _502._m2 = _25.Load<uint>((_3 >> 16u) * 176 + 8);
    _502._m3 = _25.Load<int>((_3 >> 16u) * 176 + 12);
    _502._m4 = _25.Load<uint>((_3 >> 16u) * 176 + 16);
    _502._m5 = _25.Load<uint>((_3 >> 16u) * 176 + 20);
    _502._m6._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 24);
    _502._m7._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 28);
    _502._m8._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 32);
    _502._m9._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 36);
    _502._m10 = _25.Load<float>((_3 >> 16u) * 176 + 40);
    _502._m11 = _25.Load<float3>((_3 >> 16u) * 176 + 44);
    _502._m12 = _25.Load<float>((_3 >> 16u) * 176 + 56);
    _502._m13 = _25.Load<float4>((_3 >> 16u) * 176 + 60);
    _502._m14 = _25.Load<float3>((_3 >> 16u) * 176 + 76);
    _502._m15 = _25.Load<float3>((_3 >> 16u) * 176 + 88);
    _502._m16 = _25.Load<float>((_3 >> 16u) * 176 + 100);
    _502._m17 = _25.Load<float>((_3 >> 16u) * 176 + 104);
    _502._m18 = _25.Load<float2>((_3 >> 16u) * 176 + 108);
    _502._m19 = _25.Load<float2>((_3 >> 16u) * 176 + 116);
    _502._m20 = _25.Load<float2>((_3 >> 16u) * 176 + 124);
    _502._m21 = _25.Load<float2>((_3 >> 16u) * 176 + 132);
    _502._m22 = _25.Load<float>((_3 >> 16u) * 176 + 140);
    _502._m23._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 144);
    _502._m24 = _25.Load<float>((_3 >> 16u) * 176 + 148);
    _502._m25 = _25.Load<float>((_3 >> 16u) * 176 + 152);
    _502._m26 = _25.Load<uint>((_3 >> 16u) * 176 + 156);
    _502._m27._m0 = _25.Load<uint>((_3 >> 16u) * 176 + 160);
    _502._m28 = _25.Load<float>((_3 >> 16u) * 176 + 164);
    _502._m29 = _25.Load<float>((_3 >> 16u) * 176 + 168);
    _502._m30 = _25.Load<uint>((_3 >> 16u) * 176 + 172);
    _112 _503;
    _503._m0 = _502._m0;
    _503._m1 = _502._m1;
    _503._m2 = _502._m2;
    _503._m3 = _502._m3;
    _503._m4 = _502._m4;
    _503._m5 = _502._m5;
    _503._m6._m0 = _502._m6._m0;
    _503._m7._m0 = _502._m7._m0;
    _503._m8._m0 = _502._m8._m0;
    _503._m9._m0 = _502._m9._m0;
    _503._m10 = _502._m10;
    _503._m11 = _502._m11;
    _503._m12 = _502._m12;
    _503._m13 = _502._m13;
    _503._m14 = _502._m14;
    _503._m15 = _502._m15;
    _503._m16 = _502._m16;
    _503._m17 = _502._m17;
    _503._m18 = _502._m18;
    _503._m19 = _502._m19;
    _503._m20 = _502._m20;
    _503._m21 = _502._m21;
    _503._m22 = _502._m22;
    _503._m23._m0 = _502._m23._m0;
    _503._m24 = _502._m24;
    _503._m25 = _502._m25;
    _503._m26 = _502._m26;
    _503._m27._m0 = _502._m27._m0;
    _503._m28 = _502._m28;
    _503._m29 = _502._m29;
    _503._m30 = _502._m30;
    precise float2 _129 = gl_FragCoord.xy * _24_m2;
    precise float2 _130 = _8 * _503._m19;
    precise float2 _131 = _130 + _503._m18;
    precise float2 _132 = _8 * _503._m21;
    precise float2 _133 = _132 + _503._m20;
    float3 _523 = float3(_133, _503._m22);
    float4 _643;
    float4 _644;
    do
    {
        if (_503._m8._m0 == 0u)
        {
            _643 = 1.0f.xxxx;
            _644 = float4(0.5f, 0.5f, 1.0f, 1.0f);
            break;
        }
        if (_503._m30 != 0u)
        {
            uint _545 = _503._m30 & 65535u;
            uint _546 = _503._m30 >> 16u;
            uint _190 = _545 * _546;
            precise float _191 = frac(_503._m29) * float(_190);
            uint _550 = uint(_191);
            precise float2 _201 = float2(float(_550 % _545), float(_550 / _545)) + _131;
            float2 _554 = float2(uint2(_545, _546));
            precise float2 _202 = _201 / _554;
            float2 _580;
            float2 _581;
            float _582;
            if (_503._m27._m0 != 0u)
            {
                bool _565;
                uint _193 = (_550 + 1u) % _190;
                precise float2 _205 = float2(float(_193 % _545), float(_193 / _545)) + _131;
                precise float2 _206 = _205 / _554;
                float _562 = frac(_191);
                precise float _194 = 1.0f - _562;
                precise float _195 = _503._m28 * _562;
                float2 _571;
                do
                {
                    _565 = _503._m27._m0 == 0u;
                    if (_565)
                    {
                        _571 = 0.0f.xx;
                        break;
                    }
                    uint _210 = _503._m27._m0;
                    precise float2 _207 = 2.0f.xx * _37[NonUniformResourceIndex(_210)].Sample(_38[_503._m8._m0], _202).xy;
                    precise float2 _208 = _207 + (-1.0f).xx;
                    precise float2 _209 = _208 * _195;
                    _571 = _209;
                    break;
                } while(false);
                precise float _196 = _503._m28 * _194;
                float2 _579;
                do
                {
                    if (_565)
                    {
                        _579 = 0.0f.xx;
                        break;
                    }
                    uint _216 = _503._m27._m0;
                    precise float2 _213 = 2.0f.xx * _37[NonUniformResourceIndex(_216)].Sample(_38[_503._m8._m0], _206).xy;
                    precise float2 _214 = _213 + (-1.0f).xx;
                    precise float2 _215 = _214 * _196;
                    _579 = _215;
                    break;
                } while(false);
                precise float2 _197 = _202 - _571;
                precise float2 _198 = _206 + _579;
                _580 = _197;
                _581 = _198;
                _582 = _562;
            }
            else
            {
                _580 = _202;
                _581 = 0.0f.xx;
                _582 = 0.0f;
            }
            float2 _596;
            do
            {
                if (_503._m23._m0 == 0u)
                {
                    _596 = 0.0f.xx;
                    break;
                }
                uint _224 = _503._m23._m0;
                precise float2 _221 = 2.0f.xx * _37[NonUniformResourceIndex(_224)].Sample(_38[_503._m9._m0], _523.xy).xy;
                precise float2 _222 = _221 + (-1.0f).xx;
                precise float2 _223 = _222 * _503._m22;
                _596 = _223;
                break;
            } while(false);
            precise float2 _219 = _580 + _596;
            precise float2 _220 = _581 + _596;
            float4 _606;
            if (_503._m6._m0 != 0u)
            {
                uint _227 = _503._m6._m0;
                _606 = lerp(_37[NonUniformResourceIndex(_227)].Sample(_38[_503._m8._m0], _219), _37[NonUniformResourceIndex(_227)].Sample(_38[_503._m8._m0], _220), _582.xxxx);
            }
            else
            {
                _606 = 1.0f.xxxx;
            }
            float4 _616;
            if (_503._m7._m0 != 0u)
            {
                uint _231 = _503._m7._m0;
                _616 = lerp(_37[NonUniformResourceIndex(_231)].Sample(_38[_503._m8._m0], _219), _37[NonUniformResourceIndex(_231)].Sample(_38[_503._m8._m0], _220), _582.xxxx);
            }
            else
            {
                _616 = float4(0.5f, 0.5f, 1.0f, 1.0f);
            }
            _643 = _606;
            _644 = _616;
            break;
        }
        float2 _630;
        do
        {
            if (_503._m23._m0 == 0u)
            {
                _630 = 0.0f.xx;
                break;
            }
            uint _238 = _503._m23._m0;
            precise float2 _235 = 2.0f.xx * _37[NonUniformResourceIndex(_238)].Sample(_38[_503._m9._m0], _523.xy).xy;
            precise float2 _236 = _235 + (-1.0f).xx;
            precise float2 _237 = _236 * _503._m22;
            _630 = _237;
            break;
        } while(false);
        precise float2 _189 = _131 + _630;
        float4 _636;
        if (_503._m6._m0 != 0u)
        {
            uint _241 = _503._m6._m0;
            _636 = _37[NonUniformResourceIndex(_241)].Sample(_38[_503._m8._m0], _189);
        }
        else
        {
            _636 = 1.0f.xxxx;
        }
        float4 _642;
        if (_503._m7._m0 != 0u)
        {
            uint _244 = _503._m7._m0;
            _642 = _37[NonUniformResourceIndex(_244)].Sample(_38[_503._m8._m0], _189);
        }
        else
        {
            _642 = float4(0.5f, 0.5f, 1.0f, 1.0f);
        }
        _643 = _636;
        _644 = _642;
        break;
    } while(false);
    precise float _134 = _503._m16 * _9;
    bool _646 = (_503._m26 & 4u) != 0u;
    bool _654;
    if (!(!_646))
    {
        _654 = !((_503._m26 & 8u) != 0u);
    }
    else
    {
        _654 = true;
    }
    float _659;
    if (_654)
    {
        precise float _135 = _134 * _7.w;
        _659 = _135;
    }
    else
    {
        _659 = _134;
    }
    float _677;
    if (_646)
    {
        float _671;
        if ((_503._m26 & 8u) != 0u)
        {
            _671 = _7.w;
        }
        else
        {
            _671 = 1.0f;
        }
        precise float _136 = _503._m24 * _671;
        precise float _137 = 1.0f - _136;
        precise float _138 = 1.0f - _503._m25;
        precise float _139 = clamp(_137, 0.0f, 1.0f) * _138;
        precise float _140 = _139 + _503._m25;
        precise float _141 = _643.w + _503._m25;
        precise float _142 = _643.w - _503._m25;
        precise float _143 = _659 * smoothstep(min(0.999000012874603271484375f, _141), max(0.0f, _142), _140);
        _677 = _143;
    }
    else
    {
        precise float _144 = _659 * _643.w;
        _677 = _144;
    }
    if (_677 == 0.0f)
    {
        discard;
    }
    precise float3 _247 = _10 * 131072.0f;
    _115 _686;
    _686._m0 = _17_m22._m0;
    _686._m1 = _17_m22._m1;
    float4 _693 = _27.SampleLevel(_20, _129, 0.0f);
    float _694 = _693.x;
    precise float2 _145 = _129 * float2(_17_m5);
    float4 _700 = _28.Load(int3(uint2(_145), 0u));
    precise float _249 = _700.z * 1023.0f;
    precise float _250 = _249 + 0.5f;
    precise float _251 = _700.w * 3.0f;
    precise float _252 = _251 + 0.5f;
    bool _706 = (uint(_252) & 1u) != 0u;
    bool _710 = (_503._m26 & 32u) != 0u;
    bool _712 = (_503._m26 & 16u) != 0u;
    bool _733;
    bool _734;
    bool _735;
    if (_706)
    {
#if PARTICLE_FOG_VARIANT
        _733 = int(_712) != 0;
#else
        _733 = (int(_712) | 1) != 0;
#endif
        _734 = gl_FragCoord.z > _694;
#if PARTICLE_FOG_VARIANT
        _735 = (int(_710) | 1) != 0;
#else
        _735 = int(_710) != 0;
#endif
    }
    else
    {
        bool _720;
        if ((uint(_250) & 256u) != 0u)
        {
            _720 = gl_FragCoord.z < _694;
        }
        else
        {
            _720 = false;
        }
#if PARTICLE_FOG_VARIANT
        _733 = (int(_712) | 1) != 0;
#else
        _733 = int(_712) != 0;
#endif
        _734 = _720;
#if PARTICLE_FOG_VARIANT
        _735 = int(_710) != 0;
#else
        _735 = (int(_710) | 1) != 0;
#endif
    }
    bool _739;
    if (_735)
    {
        _739 = !_734;
    }
    else
    {
        _739 = false;
    }
    bool _744;
    if (!_739)
    {
        _744 = _733 ? _734 : false;
    }
    else
    {
        _744 = true;
    }
    if (_744)
    {
        discard;
    }
    precise float _253 = 1.0f - _24_m1.y;
    precise float _254 = _694 * _24_m1.y;
    precise float _255 = _253 + _254;
    precise float _256 = _24_m1.x / _255;
    precise float _146 = _128 - _256;
    float _757;
    if ((_503._m26 & 64u) != 0u)
    {
        precise float _147 = abs(_146) / _503._m12;
        precise float _148 = _677 * clamp(_147, 0.0f, 1.0f);
        _757 = _148;
    }
    else
    {
        _757 = _677;
    }
    float _773;
    [branch]
    if (_503._m12 > 0.001000000047497451305389404296875f)
    {
        precise float _257 = _26.Load(int3(int3(int(gl_FragCoord.x), int(gl_FragCoord.y), 0).xy, 0)).x * _24_m1.y;
        precise float _258 = _253 + _257;
        precise float _259 = _24_m1.x / _258;
        precise float _149 = _259 - _128;
        precise float _150 = abs(_149) / _503._m12;
        precise float _151 = _757 * clamp(_150, 0.0f, 1.0f);
        _773 = _151;
    }
    else
    {
        _773 = _757;
    }
    float _774 = clamp(_773, 0.0f, 1.0f);
    precise float3 _260 = _7.xyz * _7.xyz;
    precise float3 _152 = _260 * _643.xyz;
    precise float3 _153 = _152 * _503._m15;
    bool _778 = (_503._m26 & 2u) != 0u;
    float3 _957;
    [branch]
    if (_778)
    {
        _116 _783;
        _783._m0 = _17_m19._m0;
        _783._m1 = _17_m19._m1;
        _783._m2 = _17_m19._m2;
        _783._m3 = _17_m19._m3;
        _783._m4 = _17_m19._m4;
        _783._m5 = _17_m19._m5;
        _783._m6 = _17_m19._m6;
        _783._m7 = _17_m19._m7;
        _783._m8 = _17_m19._m8;
        _783._m9 = _17_m19._m9;
        _783._m10 = _17_m19._m10;
        precise float _261 = _128 * _17_m17._m0.x;
        precise float _262 = _261 + _17_m17._m0.y;
        precise float _263 = log2(_262) * _17_m17._m0.z;
        float3 _794 = float3(_129, _263);
        _117 _802;
        _802._m0 = _17_m15._m0;
        _802._m1 = _17_m15._m1;
        _802._m2 = _17_m15._m2;
        _802._m3 = _17_m15._m3;
        _118 _805;
        _805._m0 = _17_m20._m0;
        _805._m1 = _17_m20._m1;
        _805._m2 = _17_m20._m2;
        _805._m3 = _17_m20._m3;
        _805._m4 = _17_m20._m4;
        _805._m5 = _17_m20._m5;
        _805._m6 = _17_m20._m6;
        _805._m7 = _17_m20._m7;
        precise float _264 = float(int(round(_247).y) + int(_686._m0.y)) * 7.62939453125e-06f;
        precise float3 _268 = _802._m2 * _33.SampleLevel(_20, _794, 0.0f).x;
        float3 _825;
        if (_783._m0 != 0u)
        {
            precise float _271 = _802._m0.y + 0.1500000059604644775390625f;
            precise float _272 = 1.0f + 0.1500000059604644775390625f;
            precise float _273 = _271 / _272;
            precise float _274 = _264 * _783._m2.x;
            precise float _275 = _274 + _783._m2.y;
            precise float3 _269 = _268 * _16.SampleLevel(_19, float2(clamp(_273, 0.0f, 1.0f), pow(clamp(_275, 0.0f, 1.0f), 0.5f)), 0.0f).xyz;
            _825 = _269;
        }
        else
        {
            _825 = _268;
        }
        precise float3 _270 = _825 * _805._m0;
        precise float _265 = 4.0f * 3.1415927410125732421875f;
        precise float _266 = 1.0f / _265;
        precise float3 _267 = _270 * _266;
        float3 _830 = _32.SampleLevel(_20, _794, 0.0f).xyz;
        float3 _887;
        if (_734)
        {
            _121 _835;
            _835._m0 = _22_m0[0u]._m0._m0;
            _835._m1 = _22_m0[0u]._m0._m1;
            _835._m2 = _22_m0[0u]._m0._m2;
            float4 _841 = float4(_10, 1.0f);
            precise float2 _279 = float3(dot(_835._m0, _841), dot(_835._m1, _841), _488).xy * _22_m3;
            float2 _846 = abs(_279);
            precise float _280 = log2(max(_846.x, _846.y)) + _22_m4;
            float _854 = clamp(ceil(_280), 0.0f, 8.0f);
            float _855 = exp2(_854);
            uint _856 = uint(_854);
            _122 _859;
            _859._m0._m0 = _22_m0[_856]._m0._m0;
            _859._m0._m1 = _22_m0[_856]._m0._m1;
            _859._m0._m2 = _22_m0[_856]._m0._m2;
            _859._m1 = _22_m0[_856]._m1;
            _859._m2 = _22_m0[_856]._m2;
            _859._m3 = _22_m0[_856]._m3;
            precise float _293 = dot(_859._m0._m2, _841);
            precise float2 _281 = float3(dot(_859._m0._m0, _841), dot(_859._m0._m1, _841), _293).xy * _22_m3;
            precise float _282 = _22_m2 * _855;
            precise float2 _284 = _281 + fmod(_859._m1, _282.xx);
            precise float2 _285 = _284 / _855.xx;
            precise float2 _286 = _285 * float2(0.5f, -0.5f);
            precise float2 _287 = _286 + 0.5f.xx;
            precise float _288 = _23.SampleLevel(_36, float3(_287, _854), 0.0f).x * _22_m5.x;
            precise float _289 = _288 + _22_m5.y;
            precise float _290 = _293 - _289;
            precise float3 _276 = _22_m6 * max(_290, 0.0f);
            precise float3 _154 = _267 * exp2(_276);
            _887 = _154;
        }
        else
        {
            _887 = _267;
        }
        precise float3 _155 = _830 + _887;
        precise float3 _156 = _153 * _155;
        float3 _956;
        [branch]
        if ((_503._m26 & 128u) != 0u)
        {
            float3 _904;
            if (_503._m7._m0 != 0u)
            {
                precise float3 _294 = _6.www * cross(_5, _6.xyz);
                precise float2 _295 = _644.xy * 2.0f;
                precise float2 _296 = _295 - 1.0f.xx;
                precise float _298 = 1.0f - dot(_296.xy, _296.xy);
                precise float3 _299 = _6.xyz * _296.x;
                precise float3 _300 = _294 * _296.y;
                precise float3 _301 = _299 + _300;
                precise float3 _302 = _5 * sqrt(max(0.0f, _298));
                precise float3 _303 = _301 + _302;
                _904 = _303;
            }
            else
            {
                _904 = _5;
            }
            float3 _905 = normalize(_904);
            float3 _906 = normalize(-_10);
            float _907 = max(dot(_905, _906), 0.001000000047497451305389404296875f);
            precise float _304 = _503._m17 * _503._m17;
            float _910 = clamp(dot(_905, _17_m15._m0), 0.0f, 1.0f);
            float3 _923;
            if (_910 > 0.0f)
            {
                precise float3 _160 = _17_m15._m0 + _906;
                float3 _914 = normalize(_160);
                float _915 = clamp(dot(_905, _914), 0.0f, 1.0f);
                float _916 = clamp(dot(_906, _914), 0.0f, 1.0f);
                float _917 = max(_304, 0.001000000047497451305389404296875f);
                precise float _305 = _917 * _917;
                precise float _306 = _915 * _305;
                precise float _307 = _306 - _915;
                precise float _308 = _307 * _915;
                precise float _309 = _308 + 1.0f;
                precise float _310 = 3.1415927410125732421875f * _309;
                precise float _311 = _310 * _309;
                precise float _312 = _305 / _311;
                precise float3 _313 = 1.0f.xxx - 0.039999999105930328369140625f.xxx;
                precise float _315 = (-5.554729938507080078125f) * _916;
                precise float _316 = _315 - 6.9831600189208984375f;
                precise float _317 = _316 * _916;
                precise float3 _318 = _313 * exp2(_317);
                precise float3 _319 = 0.039999999105930328369140625f.xxx + _318;
                precise float _320 = _304 * _304;
                precise float _322 = (-_907) * _320;
                precise float _323 = _322 + _907;
                precise float _324 = _323 * _907;
                precise float _325 = _324 + _320;
                precise float _326 = _910 * sqrt(_325);
                precise float _328 = (-_910) * _320;
                precise float _329 = _328 + _910;
                precise float _330 = _329 * _910;
                precise float _331 = _330 + _320;
                precise float _332 = _907 * sqrt(_331);
                precise float _333 = _326 + _332;
                precise float _334 = 0.5f / _333;
                precise float _163 = _312 * _334;
                precise float _164 = _163 * clamp(_319, 0.0f.xxx, 1.0f.xxx).x;
                precise float _165 = _164 * 4.0f;
                precise float _166 = _165 * 3.1415927410125732421875f;
                precise float3 _167 = _887 * _166;
                precise float3 _168 = _156 + _167;
                _923 = _168;
            }
            else
            {
                _923 = _156;
            }
            float3 _924 = reflect(-_906, _905);
            precise float _335 = abs(_924.x) + abs(_924.y);
            float _931 = _924.z;
            precise float _336 = _335 + abs(_931);
            precise float _337 = 1.0f / _336;
            precise float2 _338 = _924.xy * _337;
            float2 _952;
            if (_931 < 0.0f)
            {
                precise float2 _339 = 1.0f.xx - abs(_338.yx);
                float _944;
                if (_338.x >= 0.0f)
                {
                    _944 = 1.0f;
                }
                else
                {
                    _944 = -1.0f;
                }
                float _950;
                if (_338.y >= 0.0f)
                {
                    _950 = 1.0f;
                }
                else
                {
                    _950 = -1.0f;
                }
                precise float2 _340 = _339 * float2(_944, _950);
                _952 = _340;
            }
            else
            {
                _952 = _338;
            }
            precise float2 _170 = _952 * 0.5f;
            precise float2 _171 = _170 + 0.5f.xx;
            precise float3 _172 = _830 * _18.SampleLevel(_20, _171, _304).x;
            precise float3 _173 = _923 + _172;
            _956 = _173;
        }
        else
        {
            _956 = _156;
        }
        _957 = _956;
    }
    else
    {
        _957 = _153;
    }
    bool _959 = (_503._m26 & 1u) != 0u;
    precise float3 _174 = _957 * _774;
    precise float _175 = ((uint(_959) != 0u) ? 0.0f : 1.0f) * _774;
    precise float3 _176 = _174.xyz * _17_m20._m4;
    float _970;
    if (!_778)
    {
        precise float _177 = dot(_176.xyz, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) / _128;
        _970 = _177;
    }
    else
    {
        _970 = 0.0f;
    }
    float3 effect_source = 0.0f;
    float4 _1029;
    float _1030;
    if (_734)
    {
        precise float3 _179 = _17_m25 * (-(_706 ? _128 : _146));
        precise float3 _180 = _176.xyz * exp2(_179);
        effect_source = _180;
        _1029 = float4(_180.x, _180.y, _180.z, _489.w);
        _1030 = _970;
    }
    else
    {
        float4 _982 = _31.SampleLevel(_21, _129, 0.0f);
        precise float _357 = _128 * _17_m17._m0.x;
        precise float _358 = _357 + _17_m17._m0.y;
        precise float _359 = log2(_358) * _17_m17._m0.z;
        float3 _996 = float3(_129, _359);
        precise float3 _344 = _34.SampleLevel(_20, _996, 0.0f).xyz * _17_m20._m4;
        float4 _1005 = _35.SampleLevel(_20, _996, 0.0f);
        float _1006 = _982.x;
        precise float _360 = _1006 * _1006;
        precise float _345 = _360 - _982.y;
        precise float _346 = _128 - _1006;
        precise float _347 = 4.0f * sqrt(abs(_345));
        precise float _348 = _346 / _347;
        precise float _349 = _348 + 0.5f;
        float _1010 = clamp(_349, 0.0f, 1.0f);
        float _1011 = lerp(1.0f, _30.SampleLevel(_21, _129, 0.0f).x, _1010);
        precise float _350 = _1011 * min(min(_1005.x, _1005.y), _1005.z);
        precise float3 _351 = _176.xyz * _350;
        effect_source = _351;
        precise float3 _352 = _344 * _1011;
        precise float3 _353 = _29.SampleLevel(_21, _129, 0.0f).xyz * _1010;
        precise float3 _354 = _352 + _353;
        precise float3 _355 = _354 * _175;
        precise float3 _356 = _351.xyz + _355;
        float4 _1022 = float4(_356, _1011);
        precise float _181 = _970 * _1011;
        _1029 = float4(_1022.x, _1022.y, _1022.z, _489.w);
        _1030 = _181;
    }
    float _1040;
    float _1041;
    if (_17_m13 != 0u)
    {
        precise float _182 = 1.0f / _128;
        precise float _184 = dot(_1029.xyz, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f)) + 0.100000001490116119384765625f;
        precise float _185 = _184 * _774;
        precise float _186 = _185 * _182;
        precise float _187 = _184 * _186;
        float _1038 = float(_187 > 0.000750000006519258022308349609375f);
        precise float _188 = _1038 * min(_186, 0.89999997615814208984375f);
        _1040 = _188;
        _1041 = _1038;
    }
    else
    {
        _1040 = _480;
        _1041 = _480;
    }
    float _1048;
    if (_959)
    {
        precise float _361 = dot(_1029.xyz, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) * 0.20000000298023223876953125f;
        _1048 = min(_361, 1.0f);
    }
    else
    {
        _1048 = _774;
    }
    precise float _364 = gl_FragCoord.z * 0.89999997615814208984375f;
    precise float _365 = 1.0f * pow(_364, 3.0f);
    precise float4 _362 = float4(_1029.xyz, _1048) * clamp(_365, 0.00999999977648258209228515625f, 3000.0f);
    // Scale only unlit source RGB; retain native fog, alpha and weighted blending.
    if ((_503._m26 & 2u) == 0u) {
        _362.xyz += effect_source * (effect_brightness - 1.0f) * clamp(_365, 0.00999999977648258209228515625f, 3000.0f);
    }
    _11 = _362;
    _12 = _1030;
    _13 = _1040;
    _14 = _1041;
    _15 = _1048;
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
    _9 = stage_input._9;
    _10 = stage_input._10;
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output._11 = _11;
    stage_output._12 = _12;
    stage_output._13 = _13;
    stage_output._14 = _14;
    stage_output._15 = _15;
    return stage_output;
}
