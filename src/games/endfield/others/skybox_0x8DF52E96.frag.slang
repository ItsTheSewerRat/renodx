#include "../sky_sun.hlsli"

// Native Vulkan 0x8DF52E96 sky variant, from its own runtime dump.
static uint _185;

[[vk::binding(0, 3)]] cbuffer _9_10 : register(b0, space3)
{
    column_major float4x4 _10_m0 : packoffset(c0);
    column_major float4x4 _10_m1 : packoffset(c4);
    column_major float4x4 _10_m2 : packoffset(c8);
    column_major float4x4 _10_m3 : packoffset(c12);
    column_major float4x4 _10_m4 : packoffset(c16);
    column_major float4x4 _10_m5 : packoffset(c20);
    column_major float4x4 _10_m6 : packoffset(c24);
    column_major float4x4 _10_m7 : packoffset(c28);
    column_major float4x4 _10_m8 : packoffset(c32);
    column_major float4x4 _10_m9 : packoffset(c36);
    column_major float4x4 _10_m10 : packoffset(c40);
    float4 _10_m11 : packoffset(c44);
    column_major float4x4 _10_m12 : packoffset(c45);
    column_major float4x4 _10_m13 : packoffset(c49);
    column_major float4x4 _10_m14 : packoffset(c53);
    column_major float4x4 _10_m15 : packoffset(c57);
    column_major float4x4 _10_m16 : packoffset(c61);
    column_major float4x4 _10_m17 : packoffset(c65);
    column_major float4x4 _10_m18 : packoffset(c69);
    column_major float4x4 _10_m19 : packoffset(c73);
    column_major float4x4 _10_m20 : packoffset(c77);
    float4 _10_m21 : packoffset(c81);
};

[[vk::binding(1, 3)]] cbuffer _11_12 : register(b1, space3)
{
    float4 _12_m0 : packoffset(c0);
    float4 _12_m1 : packoffset(c1);
    float4 _12_m2 : packoffset(c2);
    float4 _12_m3 : packoffset(c3);
    float4 _12_m4 : packoffset(c4);
    float4 _12_m5 : packoffset(c5);
    float4 _12_m6[6] : packoffset(c6);
    float4 _12_m7[6] : packoffset(c12);
    float4 _12_m8 : packoffset(c18);
    float4 _12_m9 : packoffset(c19);
    float4 _12_m10 : packoffset(c20);
    float4 _12_m11 : packoffset(c21);
    float4 _12_m12 : packoffset(c22);
    float4 _12_m13 : packoffset(c23);
    float4 _12_m14 : packoffset(c24);
    float4 _12_m15 : packoffset(c25);
    float _12_m16 : packoffset(c26);
    float _12_m17 : packoffset(c26.y);
    float _12_m18 : packoffset(c26.z);
    uint _12_m19 : packoffset(c26.w);
    float4 _12_m20 : packoffset(c27);
    int4 _12_m21 : packoffset(c28);
    float4 _12_m22 : packoffset(c29);
    float4 _12_m23 : packoffset(c30);
    float4 _12_m24 : packoffset(c31);
    float4 _12_m25 : packoffset(c32);
    float4 _12_m26 : packoffset(c33);
    float4 _12_m27 : packoffset(c34);
    float4 _12_m28 : packoffset(c35);
    float4 _12_m29 : packoffset(c36);
    float4 _12_m30 : packoffset(c37);
    float4 _12_m31 : packoffset(c38);
    float4 _12_m32[4] : packoffset(c39);
    float4 _12_m33[4] : packoffset(c43);
    float4 _12_m34[4] : packoffset(c47);
    float4 _12_m35[4] : packoffset(c51);
    float4 _12_m36 : packoffset(c55);
    float4 _12_m37 : packoffset(c56);
    float4 _12_m38[4] : packoffset(c57);
    float4 _12_m39[4] : packoffset(c61);
    float4 _12_m40[4] : packoffset(c65);
    float4 _12_m41 : packoffset(c69);
    float4 _12_m42 : packoffset(c70);
    float4 _12_m43 : packoffset(c71);
    float4 _12_m44 : packoffset(c72);
    float4 _12_m45 : packoffset(c73);
    float4 _12_m46 : packoffset(c74);
    float4 _12_m47 : packoffset(c75);
    float4 _12_m48 : packoffset(c76);
    float4 _12_m49 : packoffset(c77);
    float4 _12_m50 : packoffset(c78);
    float4 _12_m51 : packoffset(c79);
    float4 _12_m52 : packoffset(c80);
    float4 _12_m53 : packoffset(c81);
    float4 _12_m54 : packoffset(c82);
    float4 _12_m55 : packoffset(c83);
    float4 _12_m56 : packoffset(c84);
    float4 _12_m57 : packoffset(c85);
    float4 _12_m58 : packoffset(c86);
    float4 _12_m59 : packoffset(c87);
    float4 _12_m60 : packoffset(c88);
    float4 _12_m61 : packoffset(c89);
    float4 _12_m62 : packoffset(c90);
    float4 _12_m63 : packoffset(c91);
    float4 _12_m64 : packoffset(c92);
    float4 _12_m65 : packoffset(c93);
    float4 _12_m66 : packoffset(c94);
    float4 _12_m67 : packoffset(c95);
    float4 _12_m68 : packoffset(c96);
    float4 _12_m69 : packoffset(c97);
    float4 _12_m70 : packoffset(c98);
    float4 _12_m71 : packoffset(c99);
    float4 _12_m72 : packoffset(c100);
    float4 _12_m73 : packoffset(c101);
    float4 _12_m74 : packoffset(c102);
    float4 _12_m75 : packoffset(c103);
    float4 _12_m76 : packoffset(c104);
    float4 _12_m77 : packoffset(c105);
    float4 _12_m78 : packoffset(c106);
    float4 _12_m79 : packoffset(c107);
    float4 _12_m80 : packoffset(c108);
    float4 _12_m81 : packoffset(c109);
    float4 _12_m82 : packoffset(c110);
    float4 _12_m83 : packoffset(c111);
    float4 _12_m84 : packoffset(c112);
    float4 _12_m85 : packoffset(c113);
    float4 _12_m86 : packoffset(c114);
    float4 _12_m87 : packoffset(c115);
    float4 _12_m88 : packoffset(c116);
    float4 _12_m89 : packoffset(c117);
    float4 _12_m90 : packoffset(c118);
    float4 _12_m91 : packoffset(c119);
    float4 _12_m92 : packoffset(c120);
    float4 _12_m93 : packoffset(c121);
    float4 _12_m94 : packoffset(c122);
    float4 _12_m95 : packoffset(c123);
    float4 _12_m96 : packoffset(c124);
    float4 _12_m97 : packoffset(c125);
    float4 _12_m98 : packoffset(c126);
    float4 _12_m99 : packoffset(c127);
    float4 _12_m100 : packoffset(c128);
    float4 _12_m101 : packoffset(c129);
    float4 _12_m102[2] : packoffset(c130);
    float4 _12_m103[2] : packoffset(c132);
    float _12_m104 : packoffset(c134);
    float _12_m105 : packoffset(c134.y);
    float _12_m106 : packoffset(c134.z);
    float _12_m107 : packoffset(c134.w);
    float4 _12_m108 : packoffset(c135);
    float4 _12_m109 : packoffset(c136);
    float4 _12_m110 : packoffset(c137);
    float4 _12_m111 : packoffset(c138);
    float4 _12_m112 : packoffset(c139);
    float4 _12_m113 : packoffset(c140);
    float4 _12_m114 : packoffset(c141);
    float4 _12_m115 : packoffset(c142);
    float4 _12_m116 : packoffset(c143);
    float4 _12_m117 : packoffset(c144);
    float4 _12_m118 : packoffset(c145);
    float4 _12_m119 : packoffset(c146);
    float4 _12_m120 : packoffset(c147);
    float4 _12_m121 : packoffset(c148);
    float4 _12_m122 : packoffset(c149);
    float4 _12_m123 : packoffset(c150);
    float4 _12_m124 : packoffset(c151);
    float4 _12_m125 : packoffset(c152);
    float4 _12_m126 : packoffset(c153);
    float4 _12_m127 : packoffset(c154);
    float4 _12_m128 : packoffset(c155);
    float4 _12_m129 : packoffset(c156);
    float4 _12_m130 : packoffset(c157);
    float4 _12_m131 : packoffset(c158);
    float4 _12_m132 : packoffset(c159);
    float4 _12_m133 : packoffset(c160);
    float4 _12_m134 : packoffset(c161);
    float4 _12_m135 : packoffset(c162);
    float4 _12_m136 : packoffset(c163);
    float4 _12_m137 : packoffset(c164);
    column_major float4x4 _12_m138 : packoffset(c165);
    float4 _12_m139 : packoffset(c169);
    float4 _12_m140 : packoffset(c170);
    float4 _12_m141 : packoffset(c171);
    float4 _12_m142 : packoffset(c172);
    int4 _12_m143 : packoffset(c173);
    int4 _12_m144 : packoffset(c174);
    int4 _12_m145 : packoffset(c175);
    float4 _12_m146[32] : packoffset(c176);
};

[[vk::binding(0, 1)]] cbuffer _30_31 : register(b0, space1)
{
    float _31_m0 : packoffset(c0);
    float _31_m1 : packoffset(c0.y);
    float _31_m2 : packoffset(c0.z);
    float _31_m3 : packoffset(c0.w);
    float _31_m4 : packoffset(c1);
    float _31_m5 : packoffset(c1.y);
    float _31_m6 : packoffset(c1.z);
    float _31_m7 : packoffset(c1.w);
    float _31_m8 : packoffset(c2);
    float _31_m9 : packoffset(c2.y);
    float _31_m10 : packoffset(c2.z);
    float _31_m11 : packoffset(c2.w);
    float4 _31_m12 : packoffset(c3);
    float4 _31_m13 : packoffset(c4);
    float4 _31_m14 : packoffset(c5);
    float4 _31_m15 : packoffset(c6);
    float4 _31_m16 : packoffset(c7);
    float4 _31_m17 : packoffset(c8);
    float4 _31_m18 : packoffset(c9);
    float4 _31_m19 : packoffset(c10);
    float4 _31_m20 : packoffset(c11);
    float4 _31_m21 : packoffset(c12);
    float4 _31_m22 : packoffset(c13);
    float4 _31_m23 : packoffset(c14);
    float4 _31_m24 : packoffset(c15);
    float4 _31_m25 : packoffset(c16);
    float4 _31_m26 : packoffset(c17);
    float4 _31_m27 : packoffset(c18);
    float4 _31_m28 : packoffset(c19);
    float4 _31_m29 : packoffset(c20);
    float4 _31_m30 : packoffset(c21);
    float4 _31_m31 : packoffset(c22);
    float4 _31_m32 : packoffset(c23);
    float4 _31_m33 : packoffset(c24);
    float4 _31_m34 : packoffset(c25);
    float4 _31_m35 : packoffset(c26);
    float4 _31_m36 : packoffset(c27);
    float4 _31_m37 : packoffset(c28);
    float4 _31_m38 : packoffset(c29);
    float4 _31_m39 : packoffset(c30);
    float4 _31_m40 : packoffset(c31);
    float4 _31_m41 : packoffset(c32);
    float4 _31_m42 : packoffset(c33);
    float4 _31_m43 : packoffset(c34);
    float4 _31_m44 : packoffset(c35);
    float4 _31_m45 : packoffset(c36);
    float4 _31_m46 : packoffset(c37);
    float4 _31_m47 : packoffset(c38);
    float4 _31_m48 : packoffset(c39);
    float4 _31_m49 : packoffset(c40);
    float4 _31_m50 : packoffset(c41);
    float4 _31_m51 : packoffset(c42);
    float4 _31_m52 : packoffset(c43);
    float4 _31_m53 : packoffset(c44);
    float4 _31_m54 : packoffset(c45);
    float4 _31_m55 : packoffset(c46);
    float4 _31_m56 : packoffset(c47);
    float4 _31_m57 : packoffset(c48);
    float4 _31_m58 : packoffset(c49);
    float4 _31_m59 : packoffset(c50);
    float4 _31_m60 : packoffset(c51);
};

[[vk::binding(7, 3)]] SamplerState _14 : register(s7, space3);
[[vk::binding(6, 3)]] SamplerState _15 : register(s6, space3);
[[vk::binding(13, 3)]] Texture3D<float4> _18 : register(t13, space3);
[[vk::binding(8, 3)]] Texture2D<float4> _19 : register(t8, space3);
[[vk::binding(14, 3)]] Texture2D<float4> _20 : register(t14, space3);
[[vk::binding(15, 3)]] Texture2D<float4> _21 : register(t15, space3);
[[vk::binding(12, 3)]] Texture2D<float4> _22 : register(t12, space3);
[[vk::binding(5, 3)]] SamplerState _23 : register(s5, space3);
[[vk::binding(11, 3)]] Texture2D<float4> _24 : register(t11, space3);
[[vk::binding(4, 3)]] SamplerState _25 : register(s4, space3);
[[vk::binding(10, 3)]] Texture2D<float4> _26 : register(t10, space3);
[[vk::binding(3, 3)]] SamplerState _27 : register(s3, space3);
[[vk::binding(9, 3)]] Texture2D<float4> _28 : register(t9, space3);
[[vk::binding(2, 3)]] SamplerState _29 : register(s2, space3);

static float4 gl_FragCoord;
static float3 _4;
static float3 _5;
static float3 _6;
static float4 _7;
static float4 _8;

struct SPIRV_Cross_Input
{
    [[vk::location(0)]] float3 _4 : TEXCOORD0;
    [[vk::location(2)]] float3 _5 : TEXCOORD2;
    [[vk::location(3)]] float3 _6 : TEXCOORD3;
    float4 gl_FragCoord : SV_Position;
};

struct SPIRV_Cross_Output
{
    [[vk::location(0)]] float4 _7 : SV_Target0;
    [[vk::location(1)]] float4 _8 : SV_Target1;
};

void frag_main()
{
    float _189 = 1.0f / gl_FragCoord.w;
    uint2 _194 = uint2(gl_FragCoord.xy);
    float3 _198 = _4 - _10_m11.xyz;
    float _199 = dot(_198, _198);
    float _201 = rsqrt(max(_199, 9.9999999392252902907785028219223e-09f));
    float3 _202 = _198 * _201;
    float _203 = _199 * _201;
    float3 _207 = _202 * (1.0f / dot(abs(_202), 1.0f.xxx));
    float _208 = _207.x;
    float _209 = _207.z;
    float _220 = _202.y;
    float4 _224 = _19.SampleLevel(_14, float2((_208 + _209) + 1.0f, (_208 - _209) + 1.0f) * 0.5f, 0.0f) * clamp(1.0f + (_220 * 10.0f), 0.0f, 1.0f);
    float3 _232 = -_202;
    /* Vanilla 0x8DF52E96:
    float _237 = pow(clamp(dot(-_31_m53.xyz, _232), 0.0f, 1.0f), _31_m52.x);
    */
    float _237 = pow(clamp(dot(-_31_m53.xyz, _232), 0.0f, 1.0f), _31_m52.x * (SUN_INTENSITY > 0.5f ? 5.f : 1.f));
    float _249 = (0.010016442276537418365478515625f * (1.0f + (_237 * _237))) / max(pow(1.98010003566741943359375f - (_237 * 1.980000019073486328125f), pow(_31_m51.w, 0.64999997615814208984375f) * 8.0f), 9.9999997473787516355514526367188e-05f);
    float2 _275 = frac(((_12_m10.x * 20.0f) * _31_m50.z).xx + float2(0.0f, 0.5f)) - 0.5f.xx;
    float _276 = _202.x;
    float _277 = _202.z;
    float _278 = _276 / _277;
    float _279 = abs(_278);
    bool _280 = _279 < 1.0f;
    float _282 = _280 ? _279 : (1.0f / _279);
    float _283 = _282 * _282;
    float _288 = (1.0f + (((-0.3018949925899505615234375f) + (0.087292902171611785888671875f * _283)) * _283)) * _282;
    float _290 = _280 ? _288 : (1.57079637050628662109375f - _288);
    float _300 = abs(_220);
    float _307 = ((((0.04688780009746551513671875f * _300) + (-0.203471004962921142578125f)) * _300) + 1.57079601287841796875f) * sqrt(1.0f - _300);
    float2 _314 = (float2(((_278 < 0.0f) ? (-_290) : _290) + (((_276 >= 0.0f) ? 3.141592502593994140625f : (-3.141592502593994140625f)) * float(_277 < 0.0f)), 1.57079637050628662109375f - ((_220 >= 0.0f) ? _307 : (3.1415927410125732421875f - _307))) * float2(0.159099996089935302734375f, 0.3183000087738037109375f)) + 0.5f.xx;
    float2 _324 = float2(_314.x + (1.0f - (_31_m50.w * 0.00277777784503996372222900390625f)), (_314.y * 2.0f) - 1.0f);
    float4 _330 = _21.SampleBias(_15, _324, _12_m16);
    float2 _331 = _330.xy;
    float2 _339 = (((_331 * 2.0f) - 1.0f.xx) + (_331 * _31_m50.xy)) * _330.w;
    float _342 = _275.x;
    float4 _357 = lerp(_20.SampleBias(_15, _324 + (_339 * _342), _12_m16), _20.SampleBias(_15, _324 + (_339 * _275.y), _12_m16), abs(2.0f * _342).xxxx);
    float3 _363 = ((_357.xyz - 0.5f.xxx) * _31_m49.y) + 0.5f.xxx;
    float4 _367 = float4(_363.x, _363.y, _363.z, _357.w) * _31_m47;
    // Vanilla 0x8DF52E96:
    // float4 _380 = (lerp(_367, max(_367.x, _367.y).xxxx, _31_m49.x.xxxx) * _31_m48) * step(0.0f, _220);
    float4 _380 = (lerp(_367, max(_367.x, _367.y).xxxx, _31_m49.x.xxxx) * _31_m48) * step(0.0f, _220);
    float _382 = clamp(_380.w, 0.0f, 1.0f);
    // RenoDX code start: HDR Sun for this native sky variant.
    /* Vanilla 0x8DF52E96:
    float3 _383 = (_224.xyz + clamp(((_31_m51.xyz * lerp(smoothstep(0.5f, 1.0f, _249) * _249, _249, _31_m52.y)) * _31_m52.w) * _31_m53.w, 0.0f.xxx, 3.0f.xxx)).xyz;
    */
  float3 renodx_sun = max(((_31_m51.xyz * lerp(smoothstep(0.5f, 1.0f, _249) * _249, _249, _31_m52.y)) * _31_m52.w) * _31_m53.w, 0.f.xxx);
  renodx_sun = ApplyHDRSun(renodx_sun);
  float3 _383 = (_224.xyz + renodx_sun).xyz;
    // RenoDX code end
    float3 _525;
    float _526;
    float3 _527;
    float _528;
    [branch]
    if (_31_m0 > 0.75f)
    {
        float3 _418 = normalize(_198);
        float _419 = dot(_418, _31_m24.xyz);
        float _424 = ((_31_m28.x * _31_m28.x) - 1.0f) + (_419 * _419);
        float3 _437 = (((_418 * (_419 - sqrt(max(0.0f, _424)))) - _31_m24.xyz) / _31_m28.x.xxx).xyz;
        float _439 = float(max(_424 * clamp(dot(_418, normalize(_31_m24.xyz)), 0.0f, 1.0f), 0.0f) > 0.0f);
        float _441 = dot(_437, _31_m30.xyz);
        float _442 = -_441;
        float3 _450 = normalize(_437 - (_31_m30.xyz * _441));
        float _459 = float(int(sign(dot(_450, _31_m34.xyz))));
        float2 _464 = float2(clamp(-_459, 0.0f, 1.0f) + (_459 * (acos(dot(_450, _31_m32.xyz)) * 0.15915493667125701904296875f)), ((((-0.22222222387790679931640625f) * (_442 * _442)) + (-0.27777779102325439453125f)) * _442) + 0.500000059604644775390625f);
        float4 _466 = _22.SampleBias(_23, _464, _12_m16);
        float _481 = _466.w;
        float4 _486 = float4((_466.xyz * clamp((clamp(dot(_31_m26.xyz, _437), 0.0f, 1.0f) * _31_m4) + _31_m6, 0.0f, 1.0f)) + (_26.SampleBias(_27, _464, _12_m16).xyz * _31_m18.xyz), _481) * _439;
        float3 _488 = _486.xyz * _481;
        float4 _494 = (float4(_488.x, _488.y, _488.z, _486.w) * _31_m14) * lerp(1.0f, clamp(_418.y, 0.0f, 1.0f), _31_m38.w);
        float3 _495 = _494.xyz;
        float _506 = max(0.0f, _439);
        float _507 = _494.w;
        float _510 = step(0.5f, _31_m8) * step(_31_m8, 1.5f);
        float _513 = _507 * (1.0f - _510);
        float3 _516 = (lerp(dot(_495, float3(0.21267290413379669189453125f, 0.715152204036712646484375f, 0.072175003588199615478515625f)).xxx, _495, _12_m78.w.xxx) * _12_m78.xyz).xyz;
        _525 = _516 * _510;
        _526 = max(0.0f, max(_506, _513));
        _527 = (_383 * (1.0f - _513)) + (_516 * (1.0f - ((1.0f - _507) * step(_31_m8, 0.5f))));
        _528 = _506;
    }
    else
    {
        _525 = 0.0f.xxx;
        _526 = 0.0f;
        _527 = _383;
        _528 = 0.0f;
    }
    float3 _660;
    float _661;
    float3 _662;
    [branch]
    if (_31_m1 > 0.75f)
    {
        float3 _563 = normalize(_198);
        float _564 = dot(_563, _31_m25.xyz);
        float _569 = ((_31_m29.x * _31_m29.x) - 1.0f) + (_564 * _564);
        float3 _582 = (((_563 * (_564 - sqrt(max(0.0f, _569)))) - _31_m25.xyz) / _31_m29.x.xxx).xyz;
        float _584 = float(max(_569 * clamp(dot(_563, normalize(_31_m25.xyz)), 0.0f, 1.0f), 0.0f) > 0.0f);
        float _586 = dot(_582, _31_m31.xyz);
        float _587 = -_586;
        float3 _595 = normalize(_582 - (_31_m31.xyz * _586));
        float _604 = float(int(sign(dot(_595, _31_m35.xyz))));
        float2 _609 = float2(clamp(-_604, 0.0f, 1.0f) + (_604 * (acos(dot(_595, _31_m33.xyz)) * 0.15915493667125701904296875f)), ((((-0.22222222387790679931640625f) * (_587 * _587)) + (-0.27777779102325439453125f)) * _587) + 0.500000059604644775390625f);
        float4 _611 = _24.SampleBias(_25, _609, _12_m16);
        float _626 = _611.w;
        float4 _631 = float4((_611.xyz * clamp((clamp(dot(_31_m27.xyz, _582), 0.0f, 1.0f) * _31_m5) + _31_m7, 0.0f, 1.0f)) + (_28.SampleBias(_29, _609, _12_m16).xyz * _31_m19.xyz), _626) * _584;
        float3 _633 = _631.xyz * _626;
        float4 _639 = (float4(_633.x, _633.y, _633.z, _631.w) * _31_m15) * lerp(1.0f, clamp(_563.y, 0.0f, 1.0f), _31_m41.w);
        float _641 = _639.w;
        float _644 = step(0.5f, _31_m9) * step(_31_m9, 1.5f);
        float _647 = _641 * (1.0f - _644);
        float3 _650 = _639.xyz;
        _660 = _525 + (_650 * _644);
        _661 = max(_526, max(max(_528, _584), _647));
        _662 = (_527 * (1.0f - _647)) + (_650 * (1.0f - ((1.0f - _641) * step(_31_m9, 0.5f))));
    }
    else
    {
        _660 = _525;
        _661 = _526;
        _662 = _527;
    }
    float _665 = 1.0f - _31_m10;
    float3 _679 = (lerp(_662.xyz, _380.xyz, (_382 * (1.0f - (_661 * _665))).xxx).xyz + (_660 * ((_382 * _665) * (1.0f - _661)))).xyz;
    float _707 = _4.y * _12_m46.w;
    float _712 = max(0.00999999977648258209228515625f, _707 + _12_m47.w);
    // Vanilla 0x8DF52E96:
    // float3 _726 = exp(_12_m45.xyz * ((-max(0.0f, (_203 * _12_m44.w) - _12_m43.w)) * (((1.0f - exp(-_712)) / _712) * exp(_707 + _12_m48.w))));
    float3 _726 = exp(_12_m45.xyz * ((-max(0.0f, (_203 * _12_m44.w) - _12_m43.w)) * (((1.0f - exp(-_712)) / _712) * exp(_707 + _12_m48.w))));
    float _729 = dot(_202, _12_m44.xyz);
    float _735 = _12_m45.w * _12_m45.w;
    float _739 = (1.0f + _735) - ((2.0f * _12_m45.w) * _729);
    float3 _1066;
    float _1067;
    if (_12_m55.z > 0.0f)
    {
        uint3 _893 = (uint3(int3(int(_194.x), int(_194.y), int(_12_m19 & 7u))) * uint3(1664525u, 1664525u, 1664525u)) + uint3(1013904223u, 1013904223u, 1013904223u);
        uint _894 = _893.y;
        uint _895 = _893.z;
        uint _898 = _893.x + (_894 * _895);
        uint _900 = _894 + (_895 * _898);
        uint _902 = _895 + (_898 * _900);
        uint _904 = _898 + (_900 * _902);
        float _931 = dot(_202, -_10_m0[2].xyz);
        float _939 = (_12_m55.w * ((_931 > 5.9604644775390625e-08f) ? (1.0f / _931) : 0.0f)) * (1.0f / _203);
        float _940 = _198.y;
        float _941 = _939 * _940;
        float _943 = _10_m11.y + _941;
        float _944 = _940 - _941;
        float _946 = (1.0f - _939) * _203;
        float _960 = max(-127.0f, _12_m49.z * _944);
        float _984 = max(-127.0f, _12_m52.x * _944);
        float _995 = ((_12_m49.y * exp2(-max(-127.0f, _12_m49.z * (_943 - _12_m49.x)))) * ((abs(_960) > 5.9604644775390625e-08f) ? ((1.0f - exp2(-_960)) / _960) : (0.693147182464599609375f - (0.2402265071868896484375f * _960)))) + ((_12_m52.y * exp2(-max(-127.0f, _12_m52.x * (_943 - _12_m52.z)))) * ((abs(_984) > 5.9604644775390625e-08f) ? ((1.0f - exp2(-_984)) / _984) : (0.693147182464599609375f - (0.2402265071868896484375f * _984))));
        float _1017 = clamp((_203 * _12_m50.w) + _12_m50.z, 0.0f, 1.0f);
        float _1020 = clamp((max(clamp(exp2(-(_995 * _946)), 0.0f, 1.0f), _12_m51.w) + clamp((_203 * _12_m50.y) + _12_m50.x, 0.0f, 1.0f)) + _1017, 0.0f, 1.0f);
        float4 _1060 = lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), _18.SampleLevel(_14, float3((float2(_194) + ((((float3(uint3(_904, _900 + (_902 * _904), _185) >> uint3(16u, 16u, 16u)) * 1.525902189314365386962890625e-05f.xxx) * 2.0f) - 1.0f.xxx) * _12_m59.w).xy) * _12_m57.xy, (log2((_189 * _12_m56.x) + _12_m56.y) * _12_m56.z) / _12_m55.z), 0.0f), clamp((_189 - _12_m58.z) * 1000000.0f, 0.0f, 1.0f).xxxx);
        _1066 = _1060.xyz + ((((_12_m51.xyz) * (1.0f - _1020)) + ((((_12_m54.xyz) * pow(clamp(dot(_232, _12_m53.xyz), 0.0f, 1.0f), _12_m54.w)) * (1.0f - clamp(exp2(-(_995 * max(_946 - _12_m53.w, 0.0f))), 0.0f, 1.0f))) * (1.0f - _1017))) * _1060.w);
        _1067 = _1060.w * _1020;
    }
    else
    {
        float _767 = _198.y;
        float _781 = max(-127.0f, _12_m49.z * _767);
        float _805 = max(-127.0f, _12_m52.x * _767);
        float _816 = ((_12_m49.y * exp2(-max(-127.0f, _12_m49.z * (_10_m11.y - _12_m49.x)))) * ((abs(_781) > 5.9604644775390625e-08f) ? ((1.0f - exp2(-_781)) / _781) : (0.693147182464599609375f - (0.2402265071868896484375f * _781)))) + ((_12_m52.y * exp2(-max(-127.0f, _12_m52.x * (_10_m11.y - _12_m52.z)))) * ((abs(_805) > 5.9604644775390625e-08f) ? ((1.0f - exp2(-_805)) / _805) : (0.693147182464599609375f - (0.2402265071868896484375f * _805))));
        float _838 = clamp((_203 * _12_m50.w) + _12_m50.z, 0.0f, 1.0f);
        float _841 = clamp((max(clamp(exp2(-(_816 * _203)), 0.0f, 1.0f), _12_m51.w) + clamp((_203 * _12_m50.y) + _12_m50.x, 0.0f, 1.0f)) + _838, 0.0f, 1.0f);
        _1066 = ((_12_m51.xyz) * (1.0f - _841)) + ((((_12_m54.xyz) * pow(clamp(dot(_232, _12_m53.xyz), 0.0f, 1.0f), _12_m54.w)) * (1.0f - clamp(exp2(-(_816 * max(_203 - _12_m53.w, 0.0f))), 0.0f, 1.0f))) * (1.0f - _838));
        _1067 = _841;
    }
    float3 _1072 = ((lerp(dot(_679, float3(0.21267290413379669189453125f, 0.715152204036712646484375f, 0.072175003588199615478515625f)).xxx, _679, _12_m78.w.xxx) * _12_m78.xyz).xyz * (_726 * _1067)) + ((((clamp((((_12_m46.xyz) * (0.0596831031143665313720703125f * (1.0f + (_729 * _729)))) + (_12_m48.xyz)) + ((_12_m47.xyz) * ((1.0f - _735) / max((12.56637096405029296875f * _739) * sqrt(_739), 0.001000000047497451305389404296875f))), 0.0f.xxx, 1.0f.xxx) * 255.0f) * (1.0f.xxx - _726)) * _1067) + _1066);
    float4 _1073 = float4(_1072.x, _1072.y, _1072.z, _224.w);
    _1073.w = 1.0f;
    float2 _1087 = (_5.xy / max(_5.z, 9.9999999392252902907785028219223e-09f).xx) - (_6.xy / max(_6.z, 9.9999999392252902907785028219223e-09f).xx);
    _1087.y = -_1087.y;
    _7 = _1073;
    // RenoDX: match the existing Tech Test Look sky desaturation.
    if (TECH_TEST_LOOK > 0.5f) {
        _7.xyz = lerp(_7.xyz, dot(_7.xyz, float3(0.2126f, 0.7152f, 0.0722f)).xxx, 0.5f);
    }
    _8 = float4(((sqrt(sqrt(abs(_1087 * 0.5f))) * float2(int2(sign(_1087)))) * 0.5f) + 0.5f.xx, 0.0f, 0.0f);
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    gl_FragCoord = stage_input.gl_FragCoord;
    gl_FragCoord.w = 1.0 / gl_FragCoord.w;
    _4 = stage_input._4;
    _5 = stage_input._5;
    _6 = stage_input._6;
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output._7 = _7;
    stage_output._8 = _8;
    return stage_output;
}
