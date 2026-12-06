#include "./hud_materials.hlsli"

struct _12
{
    column_major float4x4 _m0;
    float4 _m1;
    float4 _m2;
    float4 _m3;
    float4 _m4;
    float4 _m5;
};

static float4 _103;
static float _104;

[[vk::binding(0, 2)]] cbuffer _11_13 : register(b0, space2)
{
    _12 _13_m0[1] : packoffset(c0);
};

[[vk::binding(0, 1)]] cbuffer _14_15 : register(b0, space1)
{
    float _15_m0 : packoffset(c0);
    float _15_m1 : packoffset(c0.y);
    float _15_m2 : packoffset(c0.z);
    float _15_m3 : packoffset(c0.w);
    float _15_m4 : packoffset(c1);
    float _15_m5 : packoffset(c1.y);
    float _15_m6 : packoffset(c1.z);
    float _15_m7 : packoffset(c1.w);
    float _15_m8 : packoffset(c2);
    float _15_m9 : packoffset(c2.y);
    float _15_m10 : packoffset(c2.z);
    float _15_m11 : packoffset(c2.w);
    float _15_m12 : packoffset(c3);
    float _15_m13 : packoffset(c3.y);
    float _15_m14 : packoffset(c3.z);
    float _15_m15 : packoffset(c3.w);
    float _15_m16 : packoffset(c4);
    int _15_m17 : packoffset(c4.y);
    int _15_m18 : packoffset(c4.z);
    float _15_m19 : packoffset(c4.w);
    float _15_m20 : packoffset(c5);
    float _15_m21 : packoffset(c5.y);
    float _15_m22 : packoffset(c5.z);
    float _15_m23 : packoffset(c5.w);
    float4 _15_m24 : packoffset(c6);
    float4 _15_m25 : packoffset(c7);
    float4 _15_m26 : packoffset(c8);
    float4 _15_m27 : packoffset(c9);
    float4 _15_m28 : packoffset(c10);
    float4 _15_m29 : packoffset(c11);
    float4 _15_m30 : packoffset(c12);
    float4 _15_m31 : packoffset(c13);
    float4 _15_m32 : packoffset(c14);
    float4 _15_m33 : packoffset(c15);
    float4 _15_m34 : packoffset(c16);
    float4 _15_m35 : packoffset(c17);
    column_major float4x4 _15_m36 : packoffset(c18);
    float _15_m37 : packoffset(c22);
};

[[vk::binding(1, 3)]] Texture2D<float4> _17 : register(t1, space3);
[[vk::binding(0, 3)]] SamplerState _18 : register(s0, space3);
[[vk::binding(5, 1)]] Texture2D<float4> _19 : register(t5, space1);
[[vk::binding(2, 1)]] SamplerState _20 : register(s2, space1);
[[vk::binding(6, 1)]] Texture2D<float4> _21 : register(t6, space1);
[[vk::binding(3, 1)]] SamplerState _22 : register(s3, space1);
[[vk::binding(4, 1)]] Texture2D<float4> _23 : register(t4, space1);
[[vk::binding(1, 1)]] SamplerState _24 : register(s1, space1);

static float4 _3;
static float2 _4;
static float4 _5;
static float4 _6;
static float4 _7;
static float4 _8;

struct SPIRV_Cross_Input
{
    float4 position : SV_Position;
    [[vk::location(0)]] float4 _3 : TEXCOORD0;
    [[vk::location(1)]] float2 _4 : TEXCOORD1;
    [[vk::location(2)]] float4 _5 : TEXCOORD2;
    [[vk::location(3)]] float4 _6 : TEXCOORD3;
    [[vk::location(4)]] float4 _7 : TEXCOORD4;
};

struct SPIRV_Cross_Output
{
    [[vk::location(0)]] float4 _8 : SV_Target0;
};

void frag_main()
{
    float4 _106 = _3;
    _106.w = round(_106.w * 255.0f) * 0.0039215688593685626983642578125f;
    float4 _119 = _17.Sample(_18, _4);
    _119.w = (_15_m5 != 0.0f) ? 1.0f : _119.w;
    float4 _129 = _106 * (_119 + _13_m0[0]._m2);
    float4 _143;
    if (_15_m13 > 0.5f)
    {
        float4 _138 = _23.Sample(_24, _4);
        float4 _141;
        _141.w = 1.0f - _129.x;
        _143 = float4(_138.x, _138.y, _138.z, _141.w);
    }
    else
    {
        _143 = _129;
    }
    float4 _174;
    if (_15_m8 > 0.5f)
    {
        float3 _172 = clamp((_143.xyz * (lerp(1.0f.xxx, _21.Sample(_22, ((_5.xy * _15_m32.xy) + _15_m32.zw) * 200.0f.xx).xyz, _15_m6.xxx) * _15_m7)).xyz, 0.0f.xxx, 1.0f.xxx);
        _174 = float4(_172.x, _172.y, _172.z, _143.w);
    }
    else
    {
        _174 = _143;
    }
    float4 _232;
    if (_15_m19 > 0.5f)
    {
        float2 _184 = _5.xy - _15_m28.xy;
        float4 _231;
        [branch]
        if (_15_m23 > 0.5f)
        {
            _231 = lerp(_106, _15_m29, (1.0f - (_17.Sample(_18, (((_184 / max(_15_m20 * 2.0f, 9.9999997473787516355514526367188e-06f).xx) + 0.5f.xx) * _15_m34.xy) + _15_m34.zw) + _13_m0[0]._m2).w).xxxx);
        }
        else
        {
            float _222 = smoothstep(max(_15_m20 - _15_m21, 0.0f), _15_m20, length(_184));
            _231 = lerp(_106, _15_m29, lerp(_222, 1.0f - _222, _15_m22).xxxx);
        }
        _232 = _231;
    }
    else
    {
        _232 = _174;
    }
    float4 _283;
    if (_15_m9 > 0.5f)
    {
        float2 _253 = abs((float2(fmod(_4.x * _15_m10, 1.0f), fmod(_4.y * _15_m10, 1.0f)) * 2.0f) - 1.0f.xx) - _15_m11.xx;
        float2 _254 = clamp(_253, 0.0f.xx, 1.0f.xx);
        float _257 = _254.x * _254.y;
        float _259 = _15_m11 * _15_m11;
        float2 _263 = ceil(_253);
        float _274 = ((1.0f - (_263.x * _263.y)) + ((ceil(_257) * clamp(_259 - _257, 0.0f, 1.0f)) / max(_259, 0.001000000047497451305389404296875f))) * _15_m27.w;
        float3 _281 = (_232.xyz * (1.0f - _274)) + (_15_m27.xyz * _274);
        _283 = float4(_281.x, _281.y, _281.z, _232.w);
    }
    else
    {
        _283 = _232;
    }
    float4 _325;
    if (_15_m14 > 0.5f)
    {
        float2 _293 = _7.xy / _7.w.xx;
        float4 _314 = _19.Sample(_20, float2((_293.x * float(_15_m17)) * 0.25f, (_293.y * float(_15_m18)) * 0.25f));
        float _315 = _314.x;
        float4 _324 = _283;
        _324.w = _283.w * lerp(sin(((_315 * _15_m16) * _15_m15) + (_315 * 3.1415927410125732421875f)), 1.0f, _15_m15);
        _325 = _324;
    }
    else
    {
        _325 = _283;
    }
    float2 _336 = clamp(((_13_m0[0]._m3.zw - _13_m0[0]._m3.xy) - abs(_6.xy)) * _6.zw, 0.0f.xx, 1.0f.xx);
    float4 _342 = clamp(_13_m0[0]._m3, (-20000000000.0f).xxxx, 20000000000.0f.xxxx);
    float2 _347 = ((_6.xy + _342.xy) + _342.zw) * 0.5f;
    float _348 = _347.x;
    float _353 = _347.y;
    float _373 = (_325.w * (_336.x * _336.y)) * (((smoothstep(0.0f, _13_m0[0]._m4.x, _348 - _342.x) * smoothstep(0.0f, _13_m0[0]._m4.z, _342.z - _348)) * smoothstep(0.0f, _13_m0[0]._m4.y, _353 - _342.y)) * smoothstep(0.0f, _13_m0[0]._m4.w, _342.w - _353));
    float4 _374 = _325;
    _374.w = _373;
    float4 _415;
    if (_15_m37 > 0.5f)
    {
        float4 _388 = lerp(float4(_325.zy, -1.0f, 0.666666686534881591796875f), float4(_325.yz, 0.0f, -0.3333333432674407958984375f), step(_325.z, _325.y).xxxx);
        float _390 = _388.x;
        float _397 = lerp(float4(_390, _104, _104, _325.x), float4(_325.x, _104, _104, _390), step(_390, _325.x).xxxx).x * 2.0f;
        float3 _406 = _374.xyz * _373;
        float4 _407 = float4(_406.x, _406.y, _406.z, _374.w);
        _407.w = 1.0f - lerp((float(int(sign(_397 - 1.0f))) < 0.0f) ? _397 : max(2.0f - _397, 0.00999999977648258209228515625f), 1.0f, 1.0f - _373);
        _415 = _407;
    }
    else
    {
        float3 _413 = _374.xyz * _373;
        _415 = float4(_413.x, _413.y, _413.z, _374.w);
    }
    float4 _420 = _415;
    _420.w = lerp(_415.w, 0.0f, _15_m1);
    _8 = _420;
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    _3 = stage_input._3;
    _4 = stage_input._4;
    _5 = stage_input._5;
    _6 = stage_input._6;
    _7 = stage_input._7;
    frag_main();
    SPIRV_Cross_Output stage_output;
    // RenoDX: preserve native material grading, then apply HUD visibility.
    _8 *= EndfieldHudOpacity(EndfieldHudPosition(stage_input.position.xy)) * EndfieldDialogueNameOpacity(EndfieldHudPosition(stage_input.position.xy));
    stage_output._8 = _8;
    return stage_output;
}
