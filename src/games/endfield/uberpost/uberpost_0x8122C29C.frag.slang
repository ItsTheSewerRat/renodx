#include "../common.hlsl"

// Native Vulkan 0x8122C29C; retains the updated split-view control flow.
[[vk::binding(6, 3)]] cbuffer _5_6 : register(b6, space3) {
  float4 _6_m0 : packoffset(c0);
  float4 _6_m1 : packoffset(c1);
  float4 _6_m2 : packoffset(c2);
  float4 _6_m3 : packoffset(c3);
  float4 _6_m4 : packoffset(c4);
  float4 _6_m5 : packoffset(c5);
  float4 _6_m6[6] : packoffset(c6);
  float4 _6_m7[6] : packoffset(c12);
  float4 _6_m8 : packoffset(c18);
  float4 _6_m9 : packoffset(c19);
  float4 _6_m10 : packoffset(c20);
  float4 _6_m11 : packoffset(c21);
  float4 _6_m12 : packoffset(c22);
  float4 _6_m13 : packoffset(c23);
  float4 _6_m14 : packoffset(c24);
  float4 _6_m15 : packoffset(c25);
  float _6_m16 : packoffset(c26);
  float _6_m17 : packoffset(c26.y);
  float _6_m18 : packoffset(c26.z);
  uint _6_m19 : packoffset(c26.w);
  float4 _6_m20 : packoffset(c27);
  int4 _6_m21 : packoffset(c28);
  float4 _6_m22 : packoffset(c29);
  float4 _6_m23 : packoffset(c30);
  float4 _6_m24 : packoffset(c31);
  float4 _6_m25 : packoffset(c32);
  float4 _6_m26 : packoffset(c33);
  float4 _6_m27 : packoffset(c34);
  float4 _6_m28 : packoffset(c35);
  float4 _6_m29 : packoffset(c36);
  float4 _6_m30 : packoffset(c37);
  float4 _6_m31 : packoffset(c38);
  float4 _6_m32[4] : packoffset(c39);
  float4 _6_m33[4] : packoffset(c43);
  float4 _6_m34[4] : packoffset(c47);
  float4 _6_m35[4] : packoffset(c51);
  float4 _6_m36 : packoffset(c55);
  float4 _6_m37 : packoffset(c56);
  float4 _6_m38[4] : packoffset(c57);
  float4 _6_m39[4] : packoffset(c61);
  float4 _6_m40[4] : packoffset(c65);
  float4 _6_m41 : packoffset(c69);
  float4 _6_m42 : packoffset(c70);
  float4 _6_m43 : packoffset(c71);
  float4 _6_m44 : packoffset(c72);
  float4 _6_m45 : packoffset(c73);
  float4 _6_m46 : packoffset(c74);
  float4 _6_m47 : packoffset(c75);
  float4 _6_m48 : packoffset(c76);
  float4 _6_m49 : packoffset(c77);
  float4 _6_m50 : packoffset(c78);
  float4 _6_m51 : packoffset(c79);
  float4 _6_m52 : packoffset(c80);
  float4 _6_m53 : packoffset(c81);
  float4 _6_m54 : packoffset(c82);
  float4 _6_m55 : packoffset(c83);
  float4 _6_m56 : packoffset(c84);
  float4 _6_m57 : packoffset(c85);
  float4 _6_m58 : packoffset(c86);
  float4 _6_m59 : packoffset(c87);
  float4 _6_m60 : packoffset(c88);
  float4 _6_m61 : packoffset(c89);
  float4 _6_m62 : packoffset(c90);
  float4 _6_m63 : packoffset(c91);
  float4 _6_m64 : packoffset(c92);
  float4 _6_m65 : packoffset(c93);
  float4 _6_m66 : packoffset(c94);
  float4 _6_m67 : packoffset(c95);
  float4 _6_m68 : packoffset(c96);
  float4 _6_m69 : packoffset(c97);
  float4 _6_m70 : packoffset(c98);
  float4 _6_m71 : packoffset(c99);
  float4 _6_m72 : packoffset(c100);
  float4 _6_m73 : packoffset(c101);
  float4 _6_m74 : packoffset(c102);
  float4 _6_m75 : packoffset(c103);
  float4 _6_m76 : packoffset(c104);
  float4 _6_m77 : packoffset(c105);
  float4 _6_m78 : packoffset(c106);
  float4 _6_m79 : packoffset(c107);
  float4 _6_m80 : packoffset(c108);
  float4 _6_m81 : packoffset(c109);
  float4 _6_m82 : packoffset(c110);
  float4 _6_m83 : packoffset(c111);
  float4 _6_m84 : packoffset(c112);
  float4 _6_m85 : packoffset(c113);
  float4 _6_m86 : packoffset(c114);
  float4 _6_m87 : packoffset(c115);
  float4 _6_m88 : packoffset(c116);
  float4 _6_m89 : packoffset(c117);
  float4 _6_m90 : packoffset(c118);
  float4 _6_m91 : packoffset(c119);
  float4 _6_m92 : packoffset(c120);
  float4 _6_m93 : packoffset(c121);
  float4 _6_m94 : packoffset(c122);
  float4 _6_m95 : packoffset(c123);
  float4 _6_m96 : packoffset(c124);
  float4 _6_m97 : packoffset(c125);
  float4 _6_m98 : packoffset(c126);
  float4 _6_m99 : packoffset(c127);
  float4 _6_m100 : packoffset(c128);
  float4 _6_m101 : packoffset(c129);
  float4 _6_m102[2] : packoffset(c130);
  float4 _6_m103[2] : packoffset(c132);
  float _6_m104 : packoffset(c134);
  float _6_m105 : packoffset(c134.y);
  float _6_m106 : packoffset(c134.z);
  float _6_m107 : packoffset(c134.w);
  float4 _6_m108 : packoffset(c135);
  float4 _6_m109 : packoffset(c136);
  float4 _6_m110 : packoffset(c137);
  float4 _6_m111 : packoffset(c138);
  float4 _6_m112 : packoffset(c139);
  float4 _6_m113 : packoffset(c140);
  float4 _6_m114 : packoffset(c141);
  float4 _6_m115 : packoffset(c142);
  float4 _6_m116 : packoffset(c143);
  float4 _6_m117 : packoffset(c144);
  float4 _6_m118 : packoffset(c145);
  float4 _6_m119 : packoffset(c146);
  float4 _6_m120 : packoffset(c147);
  float4 _6_m121 : packoffset(c148);
  float4 _6_m122 : packoffset(c149);
  float4 _6_m123 : packoffset(c150);
  float4 _6_m124 : packoffset(c151);
  float4 _6_m125 : packoffset(c152);
  float4 _6_m126 : packoffset(c153);
  float4 _6_m127 : packoffset(c154);
  float4 _6_m128 : packoffset(c155);
  float4 _6_m129 : packoffset(c156);
  float4 _6_m130 : packoffset(c157);
  float4 _6_m131 : packoffset(c158);
  float4 _6_m132 : packoffset(c159);
  float4 _6_m133 : packoffset(c160);
  float4 _6_m134 : packoffset(c161);
  float4 _6_m135 : packoffset(c162);
  float4 _6_m136 : packoffset(c163);
  float4 _6_m137 : packoffset(c164);
  column_major float4x4 _6_m138 : packoffset(c165);
  float4 _6_m139 : packoffset(c169);
  float4 _6_m140 : packoffset(c170);
  float4 _6_m141 : packoffset(c171);
  float4 _6_m142 : packoffset(c172);
  int4 _6_m143 : packoffset(c173);
  int4 _6_m144 : packoffset(c174);
  int4 _6_m145 : packoffset(c175);
  float4 _6_m146[32] : packoffset(c176);
};

[[vk::binding(5, 3)]] cbuffer _13_14 : register(b5, space3) {
  float4 _14_m0 : packoffset(c0);
  float4 _14_m1 : packoffset(c1);
  float4 _14_m2 : packoffset(c2);
  float4 _14_m3 : packoffset(c3);
  float4 _14_m4 : packoffset(c4);
  float4 _14_m5 : packoffset(c5);
  float4 _14_m6 : packoffset(c6);
  float4 _14_m7 : packoffset(c7);
  float4 _14_m8 : packoffset(c8);
  float4 _14_m9 : packoffset(c9);
  float4 _14_m10 : packoffset(c10);
  float4 _14_m11 : packoffset(c11);
  float4 _14_m12 : packoffset(c12);
  float4 _14_m13 : packoffset(c13);
  float4 _14_m14 : packoffset(c14);
  float4 _14_m15 : packoffset(c15);
  float4 _14_m16 : packoffset(c16);
  float4 _14_m17 : packoffset(c17);
  float4 _14_m18 : packoffset(c18);
  float4 _14_m19 : packoffset(c19);
  float4 _14_m20 : packoffset(c20);
  float4 _14_m21 : packoffset(c21);
  float4 _14_m22 : packoffset(c22);
  float4 _14_m23 : packoffset(c23);
  float4 _14_m24 : packoffset(c24);
  float4 _14_m25 : packoffset(c25);
  float4 _14_m26 : packoffset(c26);
  float4 _14_m27 : packoffset(c27);
  float4 _14_m28 : packoffset(c28);
};

[[vk::binding(3, 3)]] Texture2D<float4> _9 : register(t3, space3);
[[vk::binding(4, 3)]] Texture2D<float4> _10 : register(t4, space3);
[[vk::binding(2, 3)]] Texture2D<float4> _11 : register(t2, space3);
[[vk::binding(1, 3)]] SamplerState _12 : register(s1, space3);

static float2 _3;
static float4 _4;

struct SPIRV_Cross_Input {
  [[vk::location(0)]] float2 _3 : TEXCOORD0;
};

struct SPIRV_Cross_Output {
  [[vk::location(0)]] float4 _4 : SV_Target0;
};

void frag_main() {
  float4 _478;
  do {
    float _127 = dot(_14_m26.xy, _3) + _14_m26.z;
    bool4 _129 = (_127 < 0.0f).xxxx;
    float4 _134 = float4(_129.x ? _14_m27.x : _14_m28.x, _129.y ? _14_m27.y : _14_m28.y, _129.z ? _14_m27.z : _14_m28.z, _129.w ? _14_m27.w : _14_m28.w);
    if (abs(_127) <= _14_m26.w) {
      _478 = float4(0.0f, 0.0f, 0.0f, 1.0f);
      break;
    }
    float2 _141 = _134.xy;
    float2 _144 = (_3 * _141) + _134.zw;
    if (any(bool2(_144.x < 0.0f.xx.x, _144.y < 0.0f.xx.y)) || any(bool2(_144.x > 1.0f.xx.x, _144.y > 1.0f.xx.y))) {
      _478 = float4(0.0f, 0.0f, 0.0f, 1.0f);
      break;
    }
    float2 _155 = _3 - _14_m0.xy;
    float _157 = sqrt(dot(_155, _155));
    float _159 = 1.0f / max(0.00999999977648258209228515625f, _157);
    float2 _165 = _155 * pow(_157 * _157, _14_m0.w * 0.5f);
    float4 _169 = _9.SampleLevel(_12, _144, 0.0f);
    float3 _172 = _169.xyz * float3(1.0f, 0.0f, 0.0f);
    float3 _311;
    [branch] if (_14_m25.x > 3.0f) {
      bool2 _186 = ((_14_m25.w != 0.0f) || (_14_m25.z != 0.0f)).xx;
      float2 _187 = _165 * _159;
      float2 _189 = float2(_186.x ? _187.x : _165.x, _186.y ? _187.y : _165.y) * _141;
      // RenoDX code start: retain the existing post-effect control.
      /* Vanilla 0x8122C29C:
          float _194 = _14_m0.z + _14_m25.y;
      */
      float _194 = (_14_m0.z * CHROMATIC_ABERRATION_STRENGTH) + (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH);
      // RenoDX code end
      // RenoDX code start: retain the existing post-effect control.
      /* Vanilla 0x8122C29C:
          float _223 = 2.0f * _14_m25.y;
      */
      float _223 = 2.0f * (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH);
      // RenoDX code end
      // RenoDX code start: retain the existing post-effect control.
      /* Vanilla 0x8122C29C:
          float _234 = 2.0f * _14_m0.z;
      */
      float _234 = 2.0f * (_14_m0.z * CHROMATIC_ABERRATION_STRENGTH);
      // RenoDX code end
      // RenoDX code start: retain the existing post-effect control.
      /* Vanilla 0x8122C29C:
          float _235 = 3.0f * _14_m25.y;
      */
      float _235 = 3.0f * (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH);
      // RenoDX code end
      // RenoDX code start: retain the existing post-effect control.
      /* Vanilla 0x8122C29C:
          float3 _276 = ((((((((_172 + (_9.SampleLevel(_12, _144 - (_189 * _194), 0.0f).xyz * float3(1.0f, 0.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (2.0f * _194)), 0.0f).xyz * float3(1.0f, 0.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * _14_m25.y), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_14_m0.z + _223)), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_234 + _235)), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * _223), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_14_m0.z + _235)), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_234 + (4.0f * _14_m25.y))), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f))) * 0.3333334028720855712890625f;
      */
      float3 _276 = ((((((((_172 + (_9.SampleLevel(_12, _144 - (_189 * _194), 0.0f).xyz * float3(1.0f, 0.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (2.0f * _194)), 0.0f).xyz * float3(1.0f, 0.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH)), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * ((_14_m0.z * CHROMATIC_ABERRATION_STRENGTH) + _223)), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_234 + _235)), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_189 * _223), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f))) + (_9.SampleLevel(_12, _144 - (_189 * ((_14_m0.z * CHROMATIC_ABERRATION_STRENGTH) + _235)), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f))) + (_9.SampleLevel(_12, _144 - (_189 * (_234 + (4.0f * (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH)))), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f))) * 0.3333334028720855712890625f;
      // RenoDX code end
      _311 = _276;
    }
    else {
      bool2 _280 = (_14_m25.w != 0.0f).xx;
      float2 _281 = _165 * _159;
      float2 _283 = float2(_280.x ? _281.x : _165.x, _280.y ? _281.y : _165.y) * _141;
      // RenoDX code start: retain the existing post-effect control.
      /* Vanilla 0x8122C29C:
          _311 = (_172 + (_9.SampleLevel(_12, _144 - (_283 * (_14_m0.z + (2.0f * _14_m25.y))), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_283 * ((2.0f * _14_m0.z) + (3.0f * _14_m25.y))), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f));
      */
      _311 = (_172 + (_9.SampleLevel(_12, _144 - (_283 * ((_14_m0.z * CHROMATIC_ABERRATION_STRENGTH) + (2.0f * (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH)))), 0.0f).xyz * float3(0.0f, 1.0f, 0.0f))) + (_9.SampleLevel(_12, _144 - (_283 * ((2.0f * (_14_m0.z * CHROMATIC_ABERRATION_STRENGTH)) + (3.0f * (_14_m25.y * CHROMATIC_ABERRATION_STRENGTH)))), 0.0f).xyz * float3(0.0f, 0.0f, 1.0f));
      // RenoDX code end
    }
    float3 _314 = _311 * _6_m20.x;
    float3 _319 = _10.SampleLevel(_12, _144, 0.0f).xyz;
    float3 _323 = _319 * (1.0f - _14_m9.z);
    bool3 _324 = bool3(_323.x > 0.300000011920928955078125f.xxx.x, _323.y > 0.300000011920928955078125f.xxx.y, _323.z > 0.300000011920928955078125f.xxx.z);
    float3 _327 = (pow(_319, 0.3300000131130218505859375f.xxx) * 1.49380004405975341796875f) - 0.699999988079071044921875f.xxx;
    float _337 = max(max(_314.x, _314.y), _314.z);
    float _341 = clamp(_337 - _14_m10.y, 0.0f, _14_m10.z);
    float2 _379 = abs(_3 - _14_m1.xy) * lerp(_14_m2.x, 1.0f, _14_m1.w);
    float _394 = _379.x * lerp(1.0f, 1.5f * clamp(_14_m2.x * 1.0499999523162841796875f, 0.0f, 1.0f), _14_m1.w);
    float2 _395 = float2(_394, clamp((_379.y * lerp(1.0f, _14_m2.x * 2.0f, _14_m1.w)) + (clamp(_14_m2.x - 2.7999999523162841796875f, 0.0f, 1.0f) * 5.0f), 0.0f, 1.0f));
    _395.x = _394 * lerp(lerp(1.0f, _6_m20.z, _14_m2.w), _6_m20.z * 0.5625f, _14_m1.w);
    float2 _403 = pow(clamp(_395, 0.0f.xx, 1.0f.xx), _14_m2.z.xx);

    // RenoDX code start: grade the native linear scene before the LUT/output transfer.
    /* Vanilla 0x8122C29C:
float3 _422 = clamp(((log2(max((((lerp(_314, (_314 - ((_314 * (max((_14_m10.w * _341) * _341, _337 - _14_m10.x) / max(_337, 9.9999997473787516355514526367188e-05f))) * _14_m9.z)) + (float3(_324.x ? _327.x : _319.x, _324.y ? _327.y : _319.y, _324.z ? _327.z : _319.z) * _14_m11.xyz), _14_m9.x.xxx) * lerp(_14_m4.xyz, 1.0f.xxx, pow(clamp(1.0f - dot(_403, _403), 0.0f, 1.0f), _14_m2.y).xxx)) * _14_m7.w) * 5.555555820465087890625f) + 0.04799599945545196533203125f.xxx, 0.0f.xxx)) * 0.3010300099849700927734375f) * 0.24416099488735198974609375f) + 0.3860360085964202880859375f.xxx, 0.0f.xxx, 1.0f.xxx);
    float _428 = _422.z * _14_m7.z;
    float _429 = floor(_428);
    float2 _435 = ((_422.xy * _14_m7.z) * _14_m7.xy) + (_14_m7.xy * 0.5f);
    float3 _436 = float3(_435.x, _435.y, _422.z);
    _436.x = _435.x + (_429 * _14_m7.y);
    float3 _453 = lerp(_11.SampleLevel(_12, _436.xy, 0.0f).xyz, _11.SampleLevel(_12, _436.xy + float2(_14_m7.y, 0.0f), 0.0f).xyz, (_428 - _429).xxx);
    float3 _454 = _453 * 12.9200000762939453125f;
    float3 _458 = (pow(abs(_453), 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx;
    bool3 _459 = bool3(_453.x <= 0.003130800090730190277099609375f.xxx.x, _453.y <= 0.003130800090730190277099609375f.xxx.y, _453.z <= 0.003130800090730190277099609375f.xxx.z);
    */
    // Cinematic blinks retain the native colored mask before the LUT.
    bool renodx_blink = _14_m1.w != 0.f;
    float renodx_vignette_mask = pow(clamp(1.0f - dot(_403, _403), 0.0f, 1.0f), _14_m2.y);
    float renodx_vignette = renodx_blink ? 1.f : lerp(1.f, renodx_vignette_mask, VIGNETTE_STRENGTH);
    LUTSampleResult lut_sample = LUTSAMPLE(_12, _14_m7.xyz, _11, ((lerp(_314, (_314 - ((_314 * (max((_14_m10.w * _341) * _341, _337 - _14_m10.x) / max(_337, 9.9999997473787516355514526367188e-05f))) * _14_m9.z)) + (float3(_324.x ? _327.x : _319.x, _324.y ? _327.y : _319.y, _324.z ? _327.z : _319.z) * _14_m11.xyz), _14_m9.x.xxx) * (renodx_blink ? lerp(_14_m4.xyz, 1.0f.xxx, renodx_vignette_mask.xxx) : 1.0f.xxx)) * _14_m7.w));
    float3 renodx_color = shader_injection.tone_map_type == 0.f ? SDRGRADE(lut_sample) : HDRGRADE(lut_sample);
    renodx_color *= renodx_vignette;
    float3 renodx_encoded = renodx::color::srgb::EncodeSafe(renodx_color);
    // RenoDX code end
    // RenoDX code start: use the graded output and optional grain.
    /* Vanilla 0x8122C29C:
    _478 = float4(float3(_459.x ? _454.x : _458.x, _459.y ? _454.y : _458.y, _459.z ? _454.z : _458.z) + (((frac(dot(float2(171.0f, 231.0f), _3 * _6_m0.xy).xxx * float3(0.00970873795449733734130859375f, 0.0140845067799091339111328125f, 0.010309278033673763275146484375f)) - 0.5f.xxx) * 0.0039215688593685626983642578125f.xxx) * 0.3499999940395355224609375f), min(_169.w, 1.0f));
    */
    _478 = float4(renodx_encoded, min(_169.w, 1.0f));
    // RenoDX code end
    // RenoDX code start: return the native composite to linear and encode the HDR intermediate.
    _478.xyz = renodx::color::srgb::DecodeSafe(_478.xyz);
    if (CUSTOM_GRAIN_STRENGTH > 0.f) {
      _478.xyz = renodx::effects::ApplyFilmGrain(_478.xyz, _3, CUSTOM_RANDOM, CUSTOM_GRAIN_STRENGTH * 0.03f);
    }
    _478.xyz = renodx::draw::RenderIntermediatePass(_478.xyz);
    // RenoDX code end
    break;
  } while (false);
  _4 = _478;
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input) {
  _3 = stage_input._3;
  frag_main();
  SPIRV_Cross_Output stage_output;
  stage_output._4 = _4;
  return stage_output;
}
