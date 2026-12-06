#include "./hud_materials.hlsli"

struct _13
{
    column_major float4x4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
    float4 _m4;
    float4 _m5;
};

static float4 _109;
static float _110;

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
};

[[vk::binding(1, 3)]] Texture2D<float4> _18 : register(t1, space3);
[[vk::binding(0, 3)]] SamplerState _19 : register(s0, space3);
[[vk::binding(7, 1)]] Texture2D<float4> _20 : register(t7, space1);
[[vk::binding(3, 1)]] SamplerState _21 : register(s3, space1);
[[vk::binding(8, 1)]] Texture2D<float4> _22 : register(t8, space1);
[[vk::binding(4, 1)]] SamplerState _23 : register(s4, space1);
[[vk::binding(6, 1)]] Texture2D<float4> _24 : register(t6, space1);
[[vk::binding(2, 1)]] SamplerState _25 : register(s2, space1);
[[vk::binding(5, 1)]] Texture2D<float4> _26 : register(t5, space1);
[[vk::binding(1, 1)]] SamplerState _27 : register(s1, space1);

static float4 _3;
static float2 _4;
static float4 _5;
static float4 _6;
static float4 _7;

struct SPIRV_Cross_Input
{
    float4 position : SV_Position;
    [[vk::location(0)]] float4 _3 : TEXCOORD0;
    [[vk::location(1)]] float2 _4 : TEXCOORD1;
    [[vk::location(2)]] float4 _5 : TEXCOORD2;
    [[vk::location(4)]] float4 _6 : TEXCOORD4;
};

struct SPIRV_Cross_Output
{
    [[vk::location(0)]] float4 _7 : SV_Target0;
};

void frag_main()
{
    float4 _112 = _3;
    _112.w = round(_112.w * 255.0f) * 0.0039215688593685626983642578125f;
    float4 _156 = _26.Sample(_27, ((mul((lerp(_4, _4, _16_m40.xx) + (_16_m41.xy * fmod(_11_m12.y, 1024.0f))) - 0.5f.xx, float2x2(float2(_16_m42.xy), float2(_16_m42.zw))) + 0.5f.xx) * _16_m43.xy) + _16_m43.zw);
    float4 _161 = _112 * lerp(_156, float4(1.0f, 1.0f, 1.0f, _156.x), _16_m39.xxxx);
    float4 _175;
    if (_16_m13 > 0.5f)
    {
        float4 _170 = _24.Sample(_25, _4);
        float4 _173;
        _173.w = 1.0f - _161.x;
        _175 = float4(_170.x, _170.y, _170.z, _173.w);
    }
    else
    {
        _175 = _161;
    }
    float4 _206;
    if (_16_m8 > 0.5f)
    {
        float3 _204 = clamp((_175.xyz * (lerp(1.0f.xxx, _22.Sample(_23, ((_5.xy * _16_m32.xy) + _16_m32.zw) * 200.0f.xx).xyz, _16_m6.xxx) * _16_m7)).xyz, 0.0f.xxx, 1.0f.xxx);
        _206 = float4(_204.x, _204.y, _204.z, _175.w);
    }
    else
    {
        _206 = _175;
    }
    float4 _266;
    if (_16_m19 > 0.5f)
    {
        float2 _216 = _5.xy - _16_m28.xy;
        float4 _265;
        [branch]
        if (_16_m23 > 0.5f)
        {
            _265 = lerp(_112, _16_m29, (1.0f - (_18.Sample(_19, (((_216 / max(_16_m20 * 2.0f, 9.9999997473787516355514526367188e-06f).xx) + 0.5f.xx) * _16_m34.xy) + _16_m34.zw) + _14_m0[0]._m2).w).xxxx);
        }
        else
        {
            float _256 = smoothstep(max(_16_m20 - _16_m21, 0.0f), _16_m20, length(_216));
            _265 = lerp(_112, _16_m29, lerp(_256, 1.0f - _256, _16_m22).xxxx);
        }
        _266 = _265;
    }
    else
    {
        _266 = _206;
    }
    float4 _317;
    if (_16_m9 > 0.5f)
    {
        float2 _287 = abs((float2(fmod(_4.x * _16_m10, 1.0f), fmod(_4.y * _16_m10, 1.0f)) * 2.0f) - 1.0f.xx) - _16_m11.xx;
        float2 _288 = clamp(_287, 0.0f.xx, 1.0f.xx);
        float _291 = _288.x * _288.y;
        float _293 = _16_m11 * _16_m11;
        float2 _297 = ceil(_287);
        float _308 = ((1.0f - (_297.x * _297.y)) + ((ceil(_291) * clamp(_293 - _291, 0.0f, 1.0f)) / max(_293, 0.001000000047497451305389404296875f))) * _16_m27.w;
        float3 _315 = (_266.xyz * (1.0f - _308)) + (_16_m27.xyz * _308);
        _317 = float4(_315.x, _315.y, _315.z, _266.w);
    }
    else
    {
        _317 = _266;
    }
    float4 _359;
    if (_16_m14 > 0.5f)
    {
        float2 _327 = _6.xy / _6.w.xx;
        float4 _348 = _20.Sample(_21, float2((_327.x * float(_16_m17)) * 0.25f, (_327.y * float(_16_m18)) * 0.25f));
        float _349 = _348.x;
        float4 _358 = _317;
        _358.w = _317.w * lerp(sin(((_349 * _16_m16) * _16_m15) + (_349 * 3.1415927410125732421875f)), 1.0f, _16_m15);
        _359 = _358;
    }
    else
    {
        _359 = _317;
    }
    float4 _402;
    if (_16_m37 > 0.5f)
    {
        float4 _373 = lerp(float4(_359.zy, -1.0f, 0.666666686534881591796875f), float4(_359.yz, 0.0f, -0.3333333432674407958984375f), step(_359.z, _359.y).xxxx);
        float _375 = _373.x;
        float _382 = lerp(float4(_375, _110, _110, _359.x), float4(_359.x, _110, _110, _375), step(_375, _359.x).xxxx).x * 2.0f;
        float3 _392 = _359.xyz * _359.w;
        float4 _393 = float4(_392.x, _392.y, _392.z, _359.w);
        _393.w = 1.0f - lerp((float(int(sign(_382 - 1.0f))) < 0.0f) ? _382 : max(2.0f - _382, 0.00999999977648258209228515625f), 1.0f, 1.0f - _359.w);
        _402 = _393;
    }
    else
    {
        float3 _400 = _359.xyz * _359.w;
        _402 = float4(_400.x, _400.y, _400.z, _359.w);
    }
    float4 _407 = _402;
    _407.w = lerp(_402.w, 0.0f, _16_m1);
    _7 = _407;
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    _3 = stage_input._3;
    _4 = stage_input._4;
    _5 = stage_input._5;
    _6 = stage_input._6;
    frag_main();
    SPIRV_Cross_Output stage_output;
    // RenoDX: preserve native material grading, then apply HUD visibility.
    _7 = EndfieldHudNotificationSprite(_26, _4, stage_input.position.xy, _7);
    stage_output._7 = _7;
    return stage_output;
}
