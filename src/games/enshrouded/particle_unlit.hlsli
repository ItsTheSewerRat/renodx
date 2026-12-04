#include "./particle_brightness.hlsli"

struct _77
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
};

struct _78
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
};

struct _79
{
    int _m0;
    uint _m1;
    uint _m2;
    uint _m3;
    uint _m4;
    float _m5;
    float4 _m6;
};

struct _80
{
    float3 _m0;
    float _m1;
};

struct _82
{
    float3 _m0;
#ifdef PARTICLE_EXPLICIT_PADDING
    float _padding0;
#endif
    float3 _m1;
#ifdef PARTICLE_EXPLICIT_PADDING
    float _padding1;
#endif
    _78 _m2;
    _77 _m3;
    float4 _m4;
    float4 _m5;
};

struct _81
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    _82 _m3[8];
};

struct _83
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _84
{
    float3 _m0;
    float3 _m1;
    uint _m2;
};

struct _85
{
    float3 _m0;
    float _m1;
    float3 _m2;
    float _m3;
};

struct _86
{
    float _m0;
    float _m1;
    uint _m2;
    uint _m3;
};

struct _87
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

struct _88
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

struct _90
{
    _78 _m0;
};

struct _89
{
    _90 _m0[2];
    float2 _m1;
    float2 _m2;
    uint _m3;
    uint _m4;
    uint _m5;
    uint _m6;
};

struct _91
{
    uint3 _m0;
    uint _m1;
};

struct _93
{
    _78 _m0;
};

struct _96
{
    uint _m0;
};

struct _97
{
    uint _m0;
};

struct _95
{
    uint _m0;
    uint _m1;
    uint _m2;
    int _m3;
    uint _m4;
    uint _m5;
    _96 _m6;
    _96 _m7;
    _97 _m8;
    _97 _m9;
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
    _96 _m23;
    float _m24;
    float _m25;
    uint _m26;
    _96 _m27;
    float _m28;
    float _m29;
    uint _m30;
};

struct _99
{
    uint _m0;
};

struct _100
{
    uint _m0;
};

struct _98
{
    uint _m0;
    uint _m1;
    uint _m2;
    int _m3;
    uint _m4;
    uint _m5;
    _99 _m6;
    _99 _m7;
    _100 _m8;
    _100 _m9;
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
    _99 _m23;
    float _m24;
    float _m25;
    uint _m26;
    _99 _m27;
    float _m28;
    float _m29;
    uint _m30;
};

static float _317;
static float4 _323;

[[vk::binding(11, 0)]]
cbuffer _76_13 : register(b11, space0)
{
    _77 _13_m0 : packoffset(c0);
    _78 _13_m1 : packoffset(c3);
    _78 _13_m2 : packoffset(c7);
    float _13_m3 : packoffset(c11);
    float2 _13_m4 : packoffset(c11.y);
    uint2 _13_m5 : packoffset(c12);
    _79 _13_m6 : packoffset(c13);
    _80 _13_m7 : packoffset(c16);
    uint _13_m8 : packoffset(c17);
    uint _13_m9 : packoffset(c17.y);
    uint _13_m10 : packoffset(c17.z);
    uint _13_m11 : packoffset(c17.w);
    uint _13_m12 : packoffset(c18);
    uint _13_m13 : packoffset(c18.y);
    _81 _13_m14 : packoffset(c19);
    _83 _13_m15 : packoffset(c110);
    _84 _13_m16 : packoffset(c112);
    _85 _13_m17 : packoffset(c114);
    _86 _13_m18 : packoffset(c116);
    _87 _13_m19 : packoffset(c117);
    _88 _13_m20 : packoffset(c122);
    _89 _13_m21 : packoffset(c124);
    _91 _13_m22 : packoffset(c134);
    _78 _13_m23 : packoffset(c135);
    _78 _13_m24 : packoffset(c139);
    float3 _13_m25 : packoffset(c143);
    float3 _13_m26 : packoffset(c144);
    uint _13_m27 : packoffset(c144.w);
};

[[vk::binding(11, 3)]]
cbuffer _92_16 : register(b11, space3)
{
    _93 _16_m0 : packoffset(c0);
    float2 _16_m1 : packoffset(c4);
    float2 _16_m2 : packoffset(c4.z);
    uint _16_m3 : packoffset(c5);
    uint _16_m4 : packoffset(c5.y);
    uint _16_m5 : packoffset(c5.z);
    uint _16_m6 : packoffset(c5.w);
};

[[vk::binding(12, 3)]]
ByteAddressBuffer _17 : register(t12, space3);
[[vk::binding(1, 1)]]
SamplerState _14 : register(s1, space1);
[[vk::binding(2, 1)]]
SamplerState _15 : register(s2, space1);
[[vk::binding(13, 3)]]
Texture2D<float4> _18 : register(t13, space3);
[[vk::binding(14, 3)]]
Texture2D<float4> _19 : register(t14, space3);
[[vk::binding(15, 3)]]
Texture2D<float4> _20 : register(t15, space3);
[[vk::binding(22, 3)]]
Texture2D<float4> _21 : register(t22, space3);
[[vk::binding(23, 3)]]
Texture2D<float4> _22 : register(t23, space3);
[[vk::binding(24, 3)]]
Texture2D<float4> _23 : register(t24, space3);
[[vk::binding(27, 3)]]
Texture3D<float4> _24 : register(t27, space3);
[[vk::binding(28, 3)]]
Texture3D<float4> _25 : register(t28, space3);
[[vk::binding(0, 4)]]
Texture2D<float4> _26[32768] : register(t0, space4);
[[vk::binding(1, 4)]]
SamplerState _27[256] : register(s1, space4);

static float4 gl_FragCoord;
static uint _3;
static float4 _5;
static float2 _6;
static float _7;
static float4 _8;
static float _9;
static float _10;
static float _11;
static float _12;

struct SPIRV_Cross_Input
{
    [[vk::location(0)]] nointerpolation uint _3 : TEXCOORD0;
    [[vk::location(3)]] float4 _5 : TEXCOORD3;
    [[vk::location(4)]] float2 _6 : TEXCOORD4;
    [[vk::location(5)]] float _7 : TEXCOORD5;
    float4 gl_FragCoord : SV_Position;
};

struct SPIRV_Cross_Output
{
    float4 _8 : SV_Target0;
    float _9 : SV_Target1;
    float _10 : SV_Target2;
    float _11 : SV_Target3;
    float _12 : SV_Target4;
};

void frag_main()
{
    precise float _106 = 1.0f / gl_FragCoord.w;
    _95 _333;
    _333._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 0);
    _333._m1 = _17.Load<uint>((_3 >> 16u) * 176 + 4);
    _333._m2 = _17.Load<uint>((_3 >> 16u) * 176 + 8);
    _333._m3 = _17.Load<int>((_3 >> 16u) * 176 + 12);
    _333._m4 = _17.Load<uint>((_3 >> 16u) * 176 + 16);
    _333._m5 = _17.Load<uint>((_3 >> 16u) * 176 + 20);
    _333._m6._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 24);
    _333._m7._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 28);
    _333._m8._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 32);
    _333._m9._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 36);
    _333._m10 = _17.Load<float>((_3 >> 16u) * 176 + 40);
    _333._m11 = _17.Load<float3>((_3 >> 16u) * 176 + 44);
    _333._m12 = _17.Load<float>((_3 >> 16u) * 176 + 56);
    _333._m13 = _17.Load<float4>((_3 >> 16u) * 176 + 60);
    _333._m14 = _17.Load<float3>((_3 >> 16u) * 176 + 76);
    _333._m15 = _17.Load<float3>((_3 >> 16u) * 176 + 88);
    _333._m16 = _17.Load<float>((_3 >> 16u) * 176 + 100);
    _333._m17 = _17.Load<float>((_3 >> 16u) * 176 + 104);
    _333._m18 = _17.Load<float2>((_3 >> 16u) * 176 + 108);
    _333._m19 = _17.Load<float2>((_3 >> 16u) * 176 + 116);
    _333._m20 = _17.Load<float2>((_3 >> 16u) * 176 + 124);
    _333._m21 = _17.Load<float2>((_3 >> 16u) * 176 + 132);
    _333._m22 = _17.Load<float>((_3 >> 16u) * 176 + 140);
    _333._m23._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 144);
    _333._m24 = _17.Load<float>((_3 >> 16u) * 176 + 148);
    _333._m25 = _17.Load<float>((_3 >> 16u) * 176 + 152);
    _333._m26 = _17.Load<uint>((_3 >> 16u) * 176 + 156);
    _333._m27._m0 = _17.Load<uint>((_3 >> 16u) * 176 + 160);
    _333._m28 = _17.Load<float>((_3 >> 16u) * 176 + 164);
    _333._m29 = _17.Load<float>((_3 >> 16u) * 176 + 168);
    _333._m30 = _17.Load<uint>((_3 >> 16u) * 176 + 172);
    _98 _334;
    _334._m0 = _333._m0;
    _334._m1 = _333._m1;
    _334._m2 = _333._m2;
    _334._m3 = _333._m3;
    _334._m4 = _333._m4;
    _334._m5 = _333._m5;
    _334._m6._m0 = _333._m6._m0;
    _334._m7._m0 = _333._m7._m0;
    _334._m8._m0 = _333._m8._m0;
    _334._m9._m0 = _333._m9._m0;
    _334._m10 = _333._m10;
    _334._m11 = _333._m11;
    _334._m12 = _333._m12;
    _334._m13 = _333._m13;
    _334._m14 = _333._m14;
    _334._m15 = _333._m15;
    _334._m16 = _333._m16;
    _334._m17 = _333._m17;
    _334._m18 = _333._m18;
    _334._m19 = _333._m19;
    _334._m20 = _333._m20;
    _334._m21 = _333._m21;
    _334._m22 = _333._m22;
    _334._m23._m0 = _333._m23._m0;
    _334._m24 = _333._m24;
    _334._m25 = _333._m25;
    _334._m26 = _333._m26;
    _334._m27._m0 = _333._m27._m0;
    _334._m28 = _333._m28;
    _334._m29 = _333._m29;
    _334._m30 = _333._m30;
    precise float2 _107 = gl_FragCoord.xy * _16_m2;
    precise float2 _108 = _6 * _334._m19;
    precise float2 _109 = _108 + _334._m18;
    precise float2 _110 = _6 * _334._m21;
    precise float2 _111 = _110 + _334._m20;
    float3 _351 = float3(_111, _334._m22);
    float4 _455;
    do
    {
        if (_334._m8._m0 == 0u)
        {
            _455 = 1.0f.xxxx;
            break;
        }
        if (_334._m30 != 0u)
        {
            uint _373 = _334._m30 & 65535u;
            uint _374 = _334._m30 >> 16u;
            uint _148 = _373 * _374;
            precise float _149 = frac(_334._m29) * float(_148);
            uint _378 = uint(_149);
            precise float2 _159 = float2(float(_378 % _373), float(_378 / _373)) + _109;
            float2 _382 = float2(uint2(_373, _374));
            precise float2 _160 = _159 / _382;
            float2 _408;
            float2 _409;
            float _410;
            if (_334._m27._m0 != 0u)
            {
                bool _393;
                uint _151 = (_378 + 1u) % _148;
                precise float2 _163 = float2(float(_151 % _373), float(_151 / _373)) + _109;
                precise float2 _164 = _163 / _382;
                float _390 = frac(_149);
                precise float _152 = 1.0f - _390;
                precise float _153 = _334._m28 * _390;
                float2 _399;
                do
                {
                    _393 = _334._m27._m0 == 0u;
                    if (_393)
                    {
                        _399 = 0.0f.xx;
                        break;
                    }
                    uint _168 = _334._m27._m0;
                    precise float2 _165 = 2.0f.xx * _26[NonUniformResourceIndex(_168)].Sample(_27[_334._m8._m0], _160).xy;
                    precise float2 _166 = _165 + (-1.0f).xx;
                    precise float2 _167 = _166 * _153;
                    _399 = _167;
                    break;
                } while(false);
                precise float _154 = _334._m28 * _152;
                float2 _407;
                do
                {
                    if (_393)
                    {
                        _407 = 0.0f.xx;
                        break;
                    }
                    uint _174 = _334._m27._m0;
                    precise float2 _171 = 2.0f.xx * _26[NonUniformResourceIndex(_174)].Sample(_27[_334._m8._m0], _164).xy;
                    precise float2 _172 = _171 + (-1.0f).xx;
                    precise float2 _173 = _172 * _154;
                    _407 = _173;
                    break;
                } while(false);
                precise float2 _155 = _160 - _399;
                precise float2 _156 = _164 + _407;
                _408 = _155;
                _409 = _156;
                _410 = _390;
            }
            else
            {
                _408 = _160;
                _409 = 0.0f.xx;
                _410 = 0.0f;
            }
            float2 _424;
            do
            {
                if (_334._m23._m0 == 0u)
                {
                    _424 = 0.0f.xx;
                    break;
                }
                uint _182 = _334._m23._m0;
                precise float2 _179 = 2.0f.xx * _26[NonUniformResourceIndex(_182)].Sample(_27[_334._m9._m0], _351.xy).xy;
                precise float2 _180 = _179 + (-1.0f).xx;
                precise float2 _181 = _180 * _334._m22;
                _424 = _181;
                break;
            } while(false);
            precise float2 _177 = _408 + _424;
            precise float2 _178 = _409 + _424;
            float4 _434;
            if (_334._m6._m0 != 0u)
            {
                uint _185 = _334._m6._m0;
                _434 = lerp(_26[NonUniformResourceIndex(_185)].Sample(_27[_334._m8._m0], _177), _26[NonUniformResourceIndex(_185)].Sample(_27[_334._m8._m0], _178), _410.xxxx);
            }
            else
            {
                _434 = 1.0f.xxxx;
            }
            _455 = _434;
            break;
        }
        float2 _448;
        do
        {
            if (_334._m23._m0 == 0u)
            {
                _448 = 0.0f.xx;
                break;
            }
            uint _192 = _334._m23._m0;
            precise float2 _189 = 2.0f.xx * _26[NonUniformResourceIndex(_192)].Sample(_27[_334._m9._m0], _351.xy).xy;
            precise float2 _190 = _189 + (-1.0f).xx;
            precise float2 _191 = _190 * _334._m22;
            _448 = _191;
            break;
        } while(false);
        precise float2 _147 = _109 + _448;
        float4 _454;
        if (_334._m6._m0 != 0u)
        {
            uint _195 = _334._m6._m0;
            _454 = _26[NonUniformResourceIndex(_195)].Sample(_27[_334._m8._m0], _147);
        }
        else
        {
            _454 = 1.0f.xxxx;
        }
        _455 = _454;
        break;
    } while(false);
    precise float _112 = _334._m16 * _7;
    bool _457 = (_334._m26 & 4u) != 0u;
    bool _465;
    if (!(!_457))
    {
        _465 = !((_334._m26 & 8u) != 0u);
    }
    else
    {
        _465 = true;
    }
    float _470;
    if (_465)
    {
        precise float _113 = _112 * _5.w;
        _470 = _113;
    }
    else
    {
        _470 = _112;
    }
    float _488;
    if (_457)
    {
        float _482;
        if ((_334._m26 & 8u) != 0u)
        {
            _482 = _5.w;
        }
        else
        {
            _482 = 1.0f;
        }
        precise float _114 = _334._m24 * _482;
        precise float _115 = 1.0f - _114;
        precise float _116 = 1.0f - _334._m25;
        precise float _117 = clamp(_115, 0.0f, 1.0f) * _116;
        precise float _118 = _117 + _334._m25;
        precise float _119 = _455.w + _334._m25;
        precise float _120 = _455.w - _334._m25;
        precise float _121 = _470 * smoothstep(min(0.999000012874603271484375f, _119), max(0.0f, _120), _118);
        _488 = _121;
    }
    else
    {
        precise float _122 = _470 * _455.w;
        _488 = _122;
    }
    if (_488 == 0.0f)
    {
        discard;
    }
    float4 _495 = _19.SampleLevel(_14, _107, 0.0f);
    float _496 = _495.x;
    precise float2 _123 = _107 * float2(_13_m5);
    float4 _502 = _20.Load(int3(uint2(_123), 0u));
    precise float _198 = _502.z * 1023.0f;
    precise float _199 = _198 + 0.5f;
    precise float _200 = _502.w * 3.0f;
    precise float _201 = _200 + 0.5f;
    bool _508 = (uint(_201) & 1u) != 0u;
    bool _512 = (_334._m26 & 32u) != 0u;
    bool _514 = (_334._m26 & 16u) != 0u;
    bool _535;
    bool _536;
    bool _537;
    if (_508)
    {
#if PARTICLE_FOG_VARIANT
        _535 = int(_514) != 0;
#else
        _535 = (int(_514) | 1) != 0;
#endif
        _536 = gl_FragCoord.z > _496;
#if PARTICLE_FOG_VARIANT
        _537 = (int(_512) | 1) != 0;
#else
        _537 = int(_512) != 0;
#endif
    }
    else
    {
        bool _522;
        if ((uint(_199) & 256u) != 0u)
        {
            _522 = gl_FragCoord.z < _496;
        }
        else
        {
            _522 = false;
        }
#if PARTICLE_FOG_VARIANT
        _535 = (int(_514) | 1) != 0;
#else
        _535 = int(_514) != 0;
#endif
        _536 = _522;
#if PARTICLE_FOG_VARIANT
        _537 = int(_512) != 0;
#else
        _537 = (int(_512) | 1) != 0;
#endif
    }
    bool _541;
    if (_537)
    {
        _541 = !_536;
    }
    else
    {
        _541 = false;
    }
    bool _546;
    if (!_541)
    {
        _546 = _535 ? _536 : false;
    }
    else
    {
        _546 = true;
    }
    if (_546)
    {
        discard;
    }
    precise float _202 = 1.0f - _16_m1.y;
    precise float _203 = _496 * _16_m1.y;
    precise float _204 = _202 + _203;
    precise float _205 = _16_m1.x / _204;
    precise float _124 = _106 - _205;
    float _559;
    if ((_334._m26 & 64u) != 0u)
    {
        precise float _125 = abs(_124) / _334._m12;
        precise float _126 = _488 * clamp(_125, 0.0f, 1.0f);
        _559 = _126;
    }
    else
    {
        _559 = _488;
    }
    float _575;
    [branch]
    if (_334._m12 > 0.001000000047497451305389404296875f)
    {
        precise float _206 = _18.Load(int3(int3(int(gl_FragCoord.x), int(gl_FragCoord.y), 0).xy, 0)).x * _16_m1.y;
        precise float _207 = _202 + _206;
        precise float _208 = _16_m1.x / _207;
        precise float _127 = _208 - _106;
        precise float _128 = abs(_127) / _334._m12;
        precise float _129 = _559 * clamp(_128, 0.0f, 1.0f);
        _575 = _129;
    }
    else
    {
        _575 = _559;
    }
    float _576 = clamp(_575, 0.0f, 1.0f);
    precise float3 _209 = _5.xyz * _5.xyz;
    precise float3 _130 = _209 * _455.xyz;
    precise float3 _131 = _130 * _334._m15;
    bool _580 = (_334._m26 & 1u) != 0u;
    precise float3 _132 = _131 * _576;
    precise float _133 = ((uint(_580) != 0u) ? 0.0f : 1.0f) * _576;
    precise float3 _134 = _132.xyz * _13_m20._m4;
    float _593;
    if (!((_334._m26 & 2u) != 0u))
    {
        precise float _135 = dot(_134.xyz, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) / _106;
        _593 = _135;
    }
    else
    {
        _593 = 0.0f;
    }
    float3 effect_source = 0.0f;
    float4 _652;
    float _653;
    if (_536)
    {
        precise float3 _137 = _13_m25 * (-(_508 ? _106 : _124));
        precise float3 _138 = _134.xyz * exp2(_137);
        effect_source = _138;
        _652 = float4(_138.x, _138.y, _138.z, _323.w);
        _653 = _593;
    }
    else
    {
        float4 _605 = _23.SampleLevel(_15, _107, 0.0f);
        precise float _224 = _106 * _13_m17._m0.x;
        precise float _225 = _224 + _13_m17._m0.y;
        precise float _226 = log2(_225) * _13_m17._m0.z;
        float3 _619 = float3(_107, _226);
        precise float3 _211 = _24.SampleLevel(_14, _619, 0.0f).xyz * _13_m20._m4;
        float4 _628 = _25.SampleLevel(_14, _619, 0.0f);
        float _629 = _605.x;
        precise float _227 = _629 * _629;
        precise float _212 = _227 - _605.y;
        precise float _213 = _106 - _629;
        precise float _214 = 4.0f * sqrt(abs(_212));
        precise float _215 = _213 / _214;
        precise float _216 = _215 + 0.5f;
        float _633 = clamp(_216, 0.0f, 1.0f);
        float _634 = lerp(1.0f, _22.SampleLevel(_15, _107, 0.0f).x, _633);
        precise float _217 = _634 * min(min(_628.x, _628.y), _628.z);
        precise float3 _218 = _134.xyz * _217;
        effect_source = _218;
        precise float3 _219 = _211 * _634;
        precise float3 _220 = _21.SampleLevel(_15, _107, 0.0f).xyz * _633;
        precise float3 _221 = _219 + _220;
        precise float3 _222 = _221 * _133;
        precise float3 _223 = _218.xyz + _222;
        float4 _645 = float4(_223, _634);
        precise float _139 = _593 * _634;
        _652 = float4(_645.x, _645.y, _645.z, _323.w);
        _653 = _139;
    }
    float _663;
    float _664;
    if (_13_m13 != 0u)
    {
        precise float _140 = 1.0f / _106;
        precise float _142 = dot(_652.xyz, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f)) + 0.100000001490116119384765625f;
        precise float _143 = _142 * _576;
        precise float _144 = _143 * _140;
        precise float _145 = _142 * _144;
        float _661 = float(_145 > 0.000750000006519258022308349609375f);
        precise float _146 = _661 * min(_144, 0.89999997615814208984375f);
        _663 = _146;
        _664 = _661;
    }
    else
    {
        _663 = _317;
        _664 = _317;
    }
    float _671;
    if (_580)
    {
        precise float _228 = dot(_652.xyz, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) * 0.20000000298023223876953125f;
        _671 = min(_228, 1.0f);
    }
    else
    {
        _671 = _576;
    }
    precise float _231 = gl_FragCoord.z * 0.89999997615814208984375f;
    precise float _232 = 1.0f * pow(_231, 3.0f);
    precise float4 _229 = float4(_652.xyz, _671) * clamp(_232, 0.00999999977648258209228515625f, 3000.0f);
    // Scale only unlit source RGB; retain native fog, alpha and weighted blending.
    if ((_334._m26 & 2u) == 0u) {
        _229.xyz += effect_source * (effect_brightness - 1.0f) * clamp(_232, 0.00999999977648258209228515625f, 3000.0f);
    }
    _8 = _229;
    _9 = _653;
    _10 = _663;
    _11 = _664;
    _12 = _671;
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
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output._8 = _8;
    stage_output._9 = _9;
    stage_output._10 = _10;
    stage_output._11 = _11;
    stage_output._12 = _12;
    return stage_output;
}
