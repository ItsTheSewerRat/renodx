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

static float4 _102;
static float _103;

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
[[vk::binding(7, 1)]] Texture2D<float4> _18 : register(t7, space1);
[[vk::binding(3, 1)]] SamplerState _19 : register(s3, space1);
[[vk::binding(8, 1)]] Texture2D<float4> _20 : register(t8, space1);
[[vk::binding(4, 1)]] SamplerState _21 : register(s4, space1);
[[vk::binding(6, 1)]] Texture2D<float4> _22 : register(t6, space1);
[[vk::binding(2, 1)]] SamplerState _23 : register(s2, space1);
[[vk::binding(5, 1)]] Texture2D<float4> _24 : register(t5, space1);
[[vk::binding(1, 1)]] SamplerState _25 : register(s1, space1);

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
    float4 _105 = _3;
    _105.w = round(_105.w * 255.0f) * 0.0039215688593685626983642578125f;
    float4 _118 = _16.Sample(_17, _4.xy);
    _118.w = (_14_m5 != 0.0f) ? 1.0f : _118.w;
    float4 _128 = _105 * (_118 + _12_m0[0]._m2);
    float4 _142;
    if (_14_m13 > 0.5f)
    {
        float4 _137 = _22.Sample(_23, _4.xy);
        float4 _140;
        _140.w = 1.0f - _128.x;
        _142 = float4(_137.x, _137.y, _137.z, _140.w);
    }
    else
    {
        _142 = _128;
    }
    float4 _173;
    if (_14_m8 > 0.5f)
    {
        float3 _171 = clamp((_142.xyz * (lerp(1.0f.xxx, _20.Sample(_21, ((_5.xy * _14_m32.xy) + _14_m32.zw) * 200.0f.xx).xyz, _14_m6.xxx) * _14_m7)).xyz, 0.0f.xxx, 1.0f.xxx);
        _173 = float4(_171.x, _171.y, _171.z, _142.w);
    }
    else
    {
        _173 = _142;
    }
    float4 _231;
    if (_14_m19 > 0.5f)
    {
        float2 _183 = _5.xy - _14_m28.xy;
        float4 _230;
        [branch]
        if (_14_m23 > 0.5f)
        {
            _230 = lerp(_105, _14_m29, (1.0f - (_16.Sample(_17, (((_183 / max(_14_m20 * 2.0f, 9.9999997473787516355514526367188e-06f).xx) + 0.5f.xx) * _14_m34.xy) + _14_m34.zw) + _12_m0[0]._m2).w).xxxx);
        }
        else
        {
            float _221 = smoothstep(max(_14_m20 - _14_m21, 0.0f), _14_m20, length(_183));
            _230 = lerp(_105, _14_m29, lerp(_221, 1.0f - _221, _14_m22).xxxx);
        }
        _231 = _230;
    }
    else
    {
        _231 = _173;
    }
    bool2 _301 = (_14_m0 != 0.0f).xx;
    float2 _302 = float2((_4.z < 0.0f) ? _4.z : (((_4.z >= 0.0f) && (_4.z <= _14_m24.x)) ? ((_4.z * _14_m25.x) / _14_m24.x) : ((_4.z <= _14_m24.y) ? ((((_4.z - _14_m24.x) * (_14_m25.y - _14_m25.x)) / (_14_m24.y - _14_m24.x)) + _14_m25.x) : ((_4.z <= 1.0f) ? ((((_4.z - _14_m24.y) * (1.0f - _14_m25.y)) / (1.0f - _14_m24.y)) + _14_m25.y) : _4.z))), (_4.w < 0.0f) ? _4.w : (((_4.w >= 0.0f) && (_4.w <= _14_m24.z)) ? ((_4.w * _14_m25.z) / _14_m24.z) : ((_4.w <= _14_m24.w) ? ((((_4.w - _14_m24.z) * (_14_m25.w - _14_m25.z)) / (_14_m24.w - _14_m24.z)) + _14_m25.z) : ((_4.w <= 1.0f) ? ((((_4.w - _14_m24.w) * (1.0f - _14_m25.w)) / (1.0f - _14_m24.w)) + _14_m25.w) : _4.w))));
    float2 _304 = float2(_301.x ? _302.x : _4.zw.x, _301.y ? _302.y : _4.zw.y);
    float _316 = _304.x;
    float _323 = _304.y;
    float4 _331 = _231;
    _331.w = _231.w * ((_24.Sample(_25, (_304.xy * _14_m35.xy) + _14_m35.zw).w * (step(_316, 1.0f) * step(-_316, 0.0f))) * (step(_323, 1.0f) * step(-_323, 0.0f)));
    float4 _382;
    if (_14_m9 > 0.5f)
    {
        float2 _352 = abs((float2(fmod(_4.x * _14_m10, 1.0f), fmod(_4.y * _14_m10, 1.0f)) * 2.0f) - 1.0f.xx) - _14_m11.xx;
        float2 _353 = clamp(_352, 0.0f.xx, 1.0f.xx);
        float _356 = _353.x * _353.y;
        float _358 = _14_m11 * _14_m11;
        float2 _362 = ceil(_352);
        float _373 = ((1.0f - (_362.x * _362.y)) + ((ceil(_356) * clamp(_358 - _356, 0.0f, 1.0f)) / max(_358, 0.001000000047497451305389404296875f))) * _14_m27.w;
        float3 _380 = (_331.xyz * (1.0f - _373)) + (_14_m27.xyz * _373);
        _382 = float4(_380.x, _380.y, _380.z, _331.w);
    }
    else
    {
        _382 = _331;
    }
    float4 _424;
    if (_14_m14 > 0.5f)
    {
        float2 _392 = _6.xy / _6.w.xx;
        float4 _413 = _18.Sample(_19, float2((_392.x * float(_14_m17)) * 0.25f, (_392.y * float(_14_m18)) * 0.25f));
        float _414 = _413.x;
        float4 _423 = _382;
        _423.w = _382.w * lerp(sin(((_414 * _14_m16) * _14_m15) + (_414 * 3.1415927410125732421875f)), 1.0f, _14_m15);
        _424 = _423;
    }
    else
    {
        _424 = _382;
    }
    float4 _467;
    if (_14_m37 > 0.5f)
    {
        float4 _438 = lerp(float4(_424.zy, -1.0f, 0.666666686534881591796875f), float4(_424.yz, 0.0f, -0.3333333432674407958984375f), step(_424.z, _424.y).xxxx);
        float _440 = _438.x;
        float _447 = lerp(float4(_440, _103, _103, _424.x), float4(_424.x, _103, _103, _440), step(_440, _424.x).xxxx).x * 2.0f;
        float3 _457 = _424.xyz * _424.w;
        float4 _458 = float4(_457.x, _457.y, _457.z, _424.w);
        _458.w = 1.0f - lerp((float(int(sign(_447 - 1.0f))) < 0.0f) ? _447 : max(2.0f - _447, 0.00999999977648258209228515625f), 1.0f, 1.0f - _424.w);
        _467 = _458;
    }
    else
    {
        float3 _465 = _424.xyz * _424.w;
        _467 = float4(_465.x, _465.y, _465.z, _424.w);
    }
    float4 _472 = _467;
    _472.w = lerp(_467.w, 0.0f, _14_m1);
    _7 = _472;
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
    _7 = EndfieldHudMaskedSprite(_4.zw, stage_input.position.xy, _7);
    stage_output._7 = _7;
    return stage_output;
}
