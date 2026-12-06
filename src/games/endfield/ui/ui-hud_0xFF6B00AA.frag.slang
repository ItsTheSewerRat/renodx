#include "./hud_materials.hlsli"

struct _11
{
    column_major float4x4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
    float4 _m4;
    float4 _m5;
};

static float4 _97;
static float _98;

[[vk::binding(0, 2)]] cbuffer _10_12 : register(b0, space2)
{
    _11 _12_m0[1] : packoffset(c0);
};

[[vk::binding(0, 1)]] cbuffer _13_14 : register(b0, space1)
{
    float _14_m0 : packoffset(c0);
    float _14_m1 : packoffset(c0.y);
    float _14_m2 : packoffset(c0.z);
    float _14_m3 : packoffset(c0.w);
    float _14_m4 : packoffset(c1);
    float _14_m5 : packoffset(c1.y);
    float _14_m6 : packoffset(c1.z);
    float _14_m7 : packoffset(c1.w);
    float _14_m8 : packoffset(c2);
    float _14_m9 : packoffset(c2.y);
    float _14_m10 : packoffset(c2.z);
    float _14_m11 : packoffset(c2.w);
    float _14_m12 : packoffset(c3);
    float _14_m13 : packoffset(c3.y);
    float _14_m14 : packoffset(c3.z);
    float _14_m15 : packoffset(c3.w);
    float _14_m16 : packoffset(c4);
    int _14_m17 : packoffset(c4.y);
    int _14_m18 : packoffset(c4.z);
    float _14_m19 : packoffset(c4.w);
    float _14_m20 : packoffset(c5);
    float _14_m21 : packoffset(c5.y);
    float _14_m22 : packoffset(c5.z);
    float _14_m23 : packoffset(c5.w);
    float4 _14_m24 : packoffset(c6);
    float4 _14_m25 : packoffset(c7);
    float4 _14_m26 : packoffset(c8);
    float4 _14_m27 : packoffset(c9);
    float4 _14_m28 : packoffset(c10);
    float4 _14_m29 : packoffset(c11);
    float4 _14_m30 : packoffset(c12);
    float4 _14_m31 : packoffset(c13);
    float4 _14_m32 : packoffset(c14);
    float4 _14_m33 : packoffset(c15);
    float4 _14_m34 : packoffset(c16);
    float4 _14_m35 : packoffset(c17);
    column_major float4x4 _14_m36 : packoffset(c18);
    float _14_m37 : packoffset(c22);
};

[[vk::binding(1, 3)]] Texture2D<float4> _16 : register(t1, space3);
[[vk::binding(0, 3)]] SamplerState _17 : register(s0, space3);
[[vk::binding(5, 1)]] Texture2D<float4> _18 : register(t5, space1);
[[vk::binding(2, 1)]] SamplerState _19 : register(s2, space1);
[[vk::binding(6, 1)]] Texture2D<float4> _20 : register(t6, space1);
[[vk::binding(3, 1)]] SamplerState _21 : register(s3, space1);
[[vk::binding(4, 1)]] Texture2D<float4> _22 : register(t4, space1);
[[vk::binding(1, 1)]] SamplerState _23 : register(s1, space1);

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
    float4 _100 = _3;
    _100.w = round(_100.w * 255.0f) * 0.0039215688593685626983642578125f;
    float4 _112 = _16.Sample(_17, _4);
    _112.w = (_14_m5 != 0.0f) ? 1.0f : _112.w;
    float4 _122 = _100 * (_112 + _12_m0[0]._m2);
    float4 _136;
    if (_14_m13 > 0.5f)
    {
        float4 _131 = _22.Sample(_23, _4);
        float4 _134;
        _134.w = 1.0f - _122.x;
        _136 = float4(_131.x, _131.y, _131.z, _134.w);
    }
    else
    {
        _136 = _122;
    }
    float4 _167;
    if (_14_m8 > 0.5f)
    {
        float3 _165 = clamp((_136.xyz * (lerp(1.0f.xxx, _20.Sample(_21, ((_5.xy * _14_m32.xy) + _14_m32.zw) * 200.0f.xx).xyz, _14_m6.xxx) * _14_m7)).xyz, 0.0f.xxx, 1.0f.xxx);
        _167 = float4(_165.x, _165.y, _165.z, _136.w);
    }
    else
    {
        _167 = _136;
    }
    float4 _225;
    if (_14_m19 > 0.5f)
    {
        float2 _177 = _5.xy - _14_m28.xy;
        float4 _224;
        [branch]
        if (_14_m23 > 0.5f)
        {
            _224 = lerp(_100, _14_m29, (1.0f - (_16.Sample(_17, (((_177 / max(_14_m20 * 2.0f, 9.9999997473787516355514526367188e-06f).xx) + 0.5f.xx) * _14_m34.xy) + _14_m34.zw) + _12_m0[0]._m2).w).xxxx);
        }
        else
        {
            float _215 = smoothstep(max(_14_m20 - _14_m21, 0.0f), _14_m20, length(_177));
            _224 = lerp(_100, _14_m29, lerp(_215, 1.0f - _215, _14_m22).xxxx);
        }
        _225 = _224;
    }
    else
    {
        _225 = _167;
    }
    float4 _276;
    if (_14_m9 > 0.5f)
    {
        float2 _246 = abs((float2(fmod(_4.x * _14_m10, 1.0f), fmod(_4.y * _14_m10, 1.0f)) * 2.0f) - 1.0f.xx) - _14_m11.xx;
        float2 _247 = clamp(_246, 0.0f.xx, 1.0f.xx);
        float _250 = _247.x * _247.y;
        float _252 = _14_m11 * _14_m11;
        float2 _256 = ceil(_246);
        float _267 = ((1.0f - (_256.x * _256.y)) + ((ceil(_250) * clamp(_252 - _250, 0.0f, 1.0f)) / max(_252, 0.001000000047497451305389404296875f))) * _14_m27.w;
        float3 _274 = (_225.xyz * (1.0f - _267)) + (_14_m27.xyz * _267);
        _276 = float4(_274.x, _274.y, _274.z, _225.w);
    }
    else
    {
        _276 = _225;
    }
    float4 _318;
    if (_14_m14 > 0.5f)
    {
        float2 _286 = _6.xy / _6.w.xx;
        float4 _307 = _18.Sample(_19, float2((_286.x * float(_14_m17)) * 0.25f, (_286.y * float(_14_m18)) * 0.25f));
        float _308 = _307.x;
        float4 _317 = _276;
        _317.w = _276.w * lerp(sin(((_308 * _14_m16) * _14_m15) + (_308 * 3.1415927410125732421875f)), 1.0f, _14_m15);
        _318 = _317;
    }
    else
    {
        _318 = _276;
    }
    float4 _361;
    if (_14_m37 > 0.5f)
    {
        float4 _332 = lerp(float4(_318.zy, -1.0f, 0.666666686534881591796875f), float4(_318.yz, 0.0f, -0.3333333432674407958984375f), step(_318.z, _318.y).xxxx);
        float _334 = _332.x;
        float _341 = lerp(float4(_334, _98, _98, _318.x), float4(_318.x, _98, _98, _334), step(_334, _318.x).xxxx).x * 2.0f;
        float3 _351 = _318.xyz * _318.w;
        float4 _352 = float4(_351.x, _351.y, _351.z, _318.w);
        _352.w = 1.0f - lerp((float(int(sign(_341 - 1.0f))) < 0.0f) ? _341 : max(2.0f - _341, 0.00999999977648258209228515625f), 1.0f, 1.0f - _318.w);
        _361 = _352;
    }
    else
    {
        float3 _359 = _318.xyz * _318.w;
        _361 = float4(_359.x, _359.y, _359.z, _318.w);
    }
    float4 _366 = _361;
    _366.w = lerp(_361.w, 0.0f, _14_m1);
    _7 = _366;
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
    _7 = EndfieldHudSprite(_16, _17, _4, stage_input.position.xy, _7);
    stage_output._7 = _7;
    return stage_output;
}
