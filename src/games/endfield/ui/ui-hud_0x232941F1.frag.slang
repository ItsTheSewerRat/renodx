#include "./hud_visibility.hlsli"

// Native minimap overlay observed after teleport; preserve its material math.
struct _13
{
    column_major float4x4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
    float4 _m4;
    float4 _m5;
};

static float4 _115;
static float _116;

[[vk::binding(0, 0)]] cbuffer _10_11 : register(b0, space0)
{
    column_major float4x4 _11_m0 : packoffset(c0);
    column_major float4x4 _11_m1 : packoffset(c4);
    column_major float4x4 _11_m2 : packoffset(c8);
    column_major float4x4 _11_m3 : packoffset(c12);
    column_major float4x4 _11_m4 : packoffset(c16);
    column_major float4x4 _11_m5 : packoffset(c20);
    column_major float4x4 _11_m6 : packoffset(c24);
    column_major float4x4 _11_m7 : packoffset(c28);
    column_major float4x4 _11_m8 : packoffset(c32);
    column_major float4x4 _11_m9 : packoffset(c36);
    column_major float4x4 _11_m10 : packoffset(c40);
    float4 _11_m11 : packoffset(c44);
    float4 _11_m12 : packoffset(c45);
    float4 _11_m13 : packoffset(c46);
    float4 _11_m14 : packoffset(c47);
    float4 _11_m15 : packoffset(c48);
};

[[vk::binding(0, 2)]] cbuffer _12_14 : register(b0, space2)
{
    _13 _14_m0[1] : packoffset(c0);
};

[[vk::binding(0, 1)]] cbuffer _15_16 : register(b0, space1)
{
    float _16_m0 : packoffset(c0);
    float _16_m1 : packoffset(c0.y);
    float _16_m2 : packoffset(c0.z);
    float _16_m3 : packoffset(c0.w);
    float _16_m4 : packoffset(c1);
    float _16_m5 : packoffset(c1.y);
    float _16_m6 : packoffset(c1.z);
    float _16_m7 : packoffset(c1.w);
    float _16_m8 : packoffset(c2);
    float _16_m9 : packoffset(c2.y);
    float _16_m10 : packoffset(c2.z);
    float _16_m11 : packoffset(c2.w);
    float _16_m12 : packoffset(c3);
    float _16_m13 : packoffset(c3.y);
    float _16_m14 : packoffset(c3.z);
    float _16_m15 : packoffset(c3.w);
    float _16_m16 : packoffset(c4);
    int _16_m17 : packoffset(c4.y);
    int _16_m18 : packoffset(c4.z);
    float _16_m19 : packoffset(c4.w);
    float _16_m20 : packoffset(c5);
    float _16_m21 : packoffset(c5.y);
    float _16_m22 : packoffset(c5.z);
    float _16_m23 : packoffset(c5.w);
    float4 _16_m24 : packoffset(c6);
    float4 _16_m25 : packoffset(c7);
    float4 _16_m26 : packoffset(c8);
    float4 _16_m27 : packoffset(c9);
    float4 _16_m28 : packoffset(c10);
    float4 _16_m29 : packoffset(c11);
    float4 _16_m30 : packoffset(c12);
    float4 _16_m31 : packoffset(c13);
    float4 _16_m32 : packoffset(c14);
    float4 _16_m33 : packoffset(c15);
    float4 _16_m34 : packoffset(c16);
    float4 _16_m35 : packoffset(c17);
    column_major float4x4 _16_m36 : packoffset(c18);
    float _16_m37 : packoffset(c22);
    float _16_m38 : packoffset(c22.y);
    float _16_m39 : packoffset(c22.z);
    float _16_m40 : packoffset(c22.w);
    float4 _16_m41 : packoffset(c23);
    float4 _16_m42 : packoffset(c24);
    float4 _16_m43 : packoffset(c25);
    float4 _16_m44 : packoffset(c26);
};

[[vk::binding(1, 3)]] Texture2D<float4> _18 : register(t1, space3);
[[vk::binding(0, 3)]] SamplerState _19 : register(s0, space3);
[[vk::binding(8, 1)]] Texture2D<float4> _20 : register(t8, space1);
[[vk::binding(3, 1)]] SamplerState _21 : register(s3, space1);
[[vk::binding(9, 1)]] Texture2D<float4> _22 : register(t9, space1);
[[vk::binding(4, 1)]] SamplerState _23 : register(s4, space1);
[[vk::binding(7, 1)]] Texture2D<float4> _24 : register(t7, space1);
[[vk::binding(2, 1)]] SamplerState _25 : register(s2, space1);
[[vk::binding(6, 1)]] Texture2D<float4> _26 : register(t6, space1);
[[vk::binding(1, 1)]] SamplerState _27 : register(s1, space1);
[[vk::binding(10, 1)]] Texture2D<float4> _28 : register(t10, space1);
[[vk::binding(5, 1)]] SamplerState _29 : register(s5, space1);

static float4 _3;
static float4 _4;
static float4 _5;
static float4 _6;
static float4 _7;

struct SPIRV_Cross_Input
{
    float4 position : SV_Position;
    [[vk::location(0)]] float4 _3 : TEXCOORD0;
    [[vk::location(1)]] float4 _4 : TEXCOORD1;
    [[vk::location(2)]] float4 _5 : TEXCOORD2;
    [[vk::location(4)]] float4 _6 : TEXCOORD4;
};

struct SPIRV_Cross_Output
{
    [[vk::location(0)]] float4 _7 : SV_Target0;
};

void frag_main()
{
    float4 _118 = _3;
    _118.w = round(_118.w * 255.0f) * 0.0039215688593685626983642578125f;
    float4 _131 = _18.Sample(_19, _4.xy);
    _131.w = (_16_m5 != 0.0f) ? 1.0f : _131.w;
    float4 _141 = _118 * (_131 + _14_m0[0]._m2);
    float4 _155;
    if (_16_m13 > 0.5f)
    {
        float4 _150 = _24.Sample(_25, _4.xy);
        float4 _153;
        _153.w = 1.0f - _141.x;
        _155 = float4(_150.x, _150.y, _150.z, _153.w);
    }
    else
    {
        _155 = _141;
    }
    float4 _186;
    if (_16_m8 > 0.5f)
    {
        float3 _184 = clamp((_155.xyz * (lerp(1.0f.xxx, _22.Sample(_23, ((_5.xy * _16_m32.xy) + _16_m32.zw) * 200.0f.xx).xyz, _16_m6.xxx) * _16_m7)).xyz, 0.0f.xxx, 1.0f.xxx);
        _186 = float4(_184.x, _184.y, _184.z, _155.w);
    }
    else
    {
        _186 = _155;
    }
    float4 _244;
    if (_16_m19 > 0.5f)
    {
        float2 _196 = _5.xy - _16_m28.xy;
        float4 _243;
        [branch]
        if (_16_m23 > 0.5f)
        {
            _243 = lerp(_118, _16_m29, (1.0f - (_18.Sample(_19, (((_196 / max(_16_m20 * 2.0f, 9.9999997473787516355514526367188e-06f).xx) + 0.5f.xx) * _16_m34.xy) + _16_m34.zw) + _14_m0[0]._m2).w).xxxx);
        }
        else
        {
            float _234 = smoothstep(max(_16_m20 - _16_m21, 0.0f), _16_m20, length(_196));
            _243 = lerp(_118, _16_m29, lerp(_234, 1.0f - _234, _16_m22).xxxx);
        }
        _244 = _243;
    }
    else
    {
        _244 = _186;
    }
    float4 _280 = _28.Sample(_29, ((mul((lerp(_4.xy, _4.xy, _16_m39.xx) + (_16_m44.xy * fmod(_11_m12.y, 1024.0f))) - 0.5f.xx, float2x2(float2(_16_m41.xy), float2(_16_m41.zw))) + 0.5f.xx) * _16_m42.xy) + _16_m42.zw);
    float4 _289 = lerp(_244, _280 * _16_m43, clamp((_244.w + _280.w) * _16_m43.w, 0.0f, 1.0f).xxxx);
    float4 _290 = float4(_289.x, _289.y, _289.z, _244.w);
    bool2 _360 = (_16_m0 != 0.0f).xx;
    float2 _361 = float2((_4.z < 0.0f) ? _4.z : (((_4.z >= 0.0f) && (_4.z <= _16_m24.x)) ? ((_4.z * _16_m25.x) / _16_m24.x) : ((_4.z <= _16_m24.y) ? ((((_4.z - _16_m24.x) * (_16_m25.y - _16_m25.x)) / (_16_m24.y - _16_m24.x)) + _16_m25.x) : ((_4.z <= 1.0f) ? ((((_4.z - _16_m24.y) * (1.0f - _16_m25.y)) / (1.0f - _16_m24.y)) + _16_m25.y) : _4.z))), (_4.w < 0.0f) ? _4.w : (((_4.w >= 0.0f) && (_4.w <= _16_m24.z)) ? ((_4.w * _16_m25.z) / _16_m24.z) : ((_4.w <= _16_m24.w) ? ((((_4.w - _16_m24.z) * (_16_m25.w - _16_m25.z)) / (_16_m24.w - _16_m24.z)) + _16_m25.z) : ((_4.w <= 1.0f) ? ((((_4.w - _16_m24.w) * (1.0f - _16_m25.w)) / (1.0f - _16_m24.w)) + _16_m25.w) : _4.w))));
    float2 _363 = float2(_360.x ? _361.x : _4.zw.x, _360.y ? _361.y : _4.zw.y);
    float _375 = _363.x;
    float _382 = _363.y;
    _290.w = _244.w * ((_26.Sample(_27, (_363.xy * _16_m35.xy) + _16_m35.zw).w * (step(_375, 1.0f) * step(-_375, 0.0f))) * (step(_382, 1.0f) * step(-_382, 0.0f)));
    float4 _440;
    if (_16_m9 > 0.5f)
    {
        float2 _410 = abs((float2(fmod(_4.x * _16_m10, 1.0f), fmod(_4.y * _16_m10, 1.0f)) * 2.0f) - 1.0f.xx) - _16_m11.xx;
        float2 _411 = clamp(_410, 0.0f.xx, 1.0f.xx);
        float _414 = _411.x * _411.y;
        float _416 = _16_m11 * _16_m11;
        float2 _420 = ceil(_410);
        float _431 = ((1.0f - (_420.x * _420.y)) + ((ceil(_414) * clamp(_416 - _414, 0.0f, 1.0f)) / max(_416, 0.001000000047497451305389404296875f))) * _16_m27.w;
        float3 _438 = (_290.xyz * (1.0f - _431)) + (_16_m27.xyz * _431);
        _440 = float4(_438.x, _438.y, _438.z, _290.w);
    }
    else
    {
        _440 = _290;
    }
    float4 _482;
    if (_16_m14 > 0.5f)
    {
        float2 _450 = _6.xy / _6.w.xx;
        float4 _471 = _20.Sample(_21, float2((_450.x * float(_16_m17)) * 0.25f, (_450.y * float(_16_m18)) * 0.25f));
        float _472 = _471.x;
        float4 _481 = _440;
        _481.w = _440.w * lerp(sin(((_472 * _16_m16) * _16_m15) + (_472 * 3.1415927410125732421875f)), 1.0f, _16_m15);
        _482 = _481;
    }
    else
    {
        _482 = _440;
    }
    float4 _525;
    if (_16_m37 > 0.5f)
    {
        float4 _496 = lerp(float4(_482.zy, -1.0f, 0.666666686534881591796875f), float4(_482.yz, 0.0f, -0.3333333432674407958984375f), step(_482.z, _482.y).xxxx);
        float _498 = _496.x;
        float _505 = lerp(float4(_498, _116, _116, _482.x), float4(_482.x, _116, _116, _498), step(_498, _482.x).xxxx).x * 2.0f;
        float3 _515 = _482.xyz * _482.w;
        float4 _516 = float4(_515.x, _515.y, _515.z, _482.w);
        _516.w = 1.0f - lerp((float(int(sign(_505 - 1.0f))) < 0.0f) ? _505 : max(2.0f - _505, 0.00999999977648258209228515625f), 1.0f, 1.0f - _482.w);
        _525 = _516;
    }
    else
    {
        float3 _523 = _482.xyz * _482.w;
        _525 = float4(_523.x, _523.y, _523.z, _482.w);
    }
    float4 _530 = _525;
    _530.w = lerp(_525.w, 0.0f, _16_m1);
    _7 = _530;
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    _3 = stage_input._3;
    _4 = stage_input._4;
    _5 = stage_input._5;
    _6 = stage_input._6;
    frag_main();
    SPIRV_Cross_Output stage_output;
    // This overlay is interleaved into the gameplay HUD batch.
    _7 *= EndfieldHudOpacity(EndfieldHudPosition(stage_input.position.xy));
    stage_output._7 = _7;
    return stage_output;
}
