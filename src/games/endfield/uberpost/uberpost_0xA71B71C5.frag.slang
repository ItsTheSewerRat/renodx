#include "../common.hlsl"

// Native Vulkan 0xA71B71C5; retains the updated split-view control flow.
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
    float _125 = dot(_14_m26.xy, _3) + _14_m26.z;
    bool4 _127 = (_125 < 0.0f).xxxx;
    float4 _132 = float4(_127.x ? _14_m27.x : _14_m28.x, _127.y ? _14_m27.y : _14_m28.y, _127.z ? _14_m27.z : _14_m28.z, _127.w ? _14_m27.w : _14_m28.w);
    if (abs(_125) <= _14_m26.w) {
      _478 = float4(0.0f, 0.0f, 0.0f, 1.0f);
      break;
    }
    float2 _142 = (_3 * _132.xy) + _132.zw;
    if (any(bool2(_142.x < 0.0f.xx.x, _142.y < 0.0f.xx.y)) || any(bool2(_142.x > 1.0f.xx.x, _142.y > 1.0f.xx.y))) {
      _478 = float4(0.0f, 0.0f, 0.0f, 1.0f);
      break;
    }
    float4 _153 = _9.SampleLevel(_12, _142, 0.0f);
    float3 _160 = float3(_6_m0.z, _6_m0.w, 0.0f);
    float2 _163 = _160.zy;
    float4 _166 = _9.SampleLevel(_12, _142 + _163, 0.0f);
    float2 _169 = _160.xz;
    float4 _172 = _9.SampleLevel(_12, _142 - _169, 0.0f);
    float4 _177 = _9.SampleLevel(_12, _142 + _169, 0.0f);
    float4 _182 = _9.SampleLevel(_12, _142 - _163, 0.0f);
    float _185 = _166.x;
    float _186 = _166.y;
    float _187 = _166.z;
    float _188 = _172.x;
    float _189 = _172.y;
    float _190 = _172.z;
    float _191 = _153.x;
    float _192 = _153.y;
    float _193 = _153.z;
    float _194 = _177.x;
    float _195 = _177.y;
    float _196 = _177.z;
    float _197 = _182.x;
    float _198 = _182.y;
    float _199 = _182.z;
    float _203 = (_187 * 0.5f) + ((_185 * 0.5f) + _186);
    float _207 = (_190 * 0.5f) + ((_188 * 0.5f) + _189);
    float _211 = (_193 * 0.5f) + ((_191 * 0.5f) + _192);
    float _215 = (_196 * 0.5f) + ((_194 * 0.5f) + _195);
    float _219 = (_199 * 0.5f) + ((_197 * 0.5f) + _198);
    float _242 = min(min(_185, min(_188, _194)), _197);
    float _245 = min(min(_186, min(_189, _195)), _198);
    float _248 = min(min(_187, min(_190, _196)), _199);
    float _251 = max(max(_185, max(_188, _194)), _197);
    float _254 = max(max(_186, max(_189, _195)), _198);
    float _257 = max(max(_187, max(_190, _196)), _199);
    float _290 = (max(-0.1875f, min(max(max(-(_242 * (0.25f / _251)), (1.0f - _251) * (1.0f / ((4.0f * _242) + (-4.0f)))), max(max(-(_245 * (0.25f / _254)), (1.0f - _254) * (1.0f / ((4.0f * _245) + (-4.0f)))), max(-(_248 * (0.25f / _257)), (1.0f - _257) * (1.0f / ((4.0f * _248) + (-4.0f)))))), 0.0f)) * _14_m24.x) * (((-0.5f) * clamp(abs((0.25f * (((_203 + _207) + _215) + _219)) - _211) * (1.0f / (max(max(_203, max(_207, _211)), max(_215, _219)) - min(min(_203, min(_207, _211)), min(_215, _219)))), 0.0f, 1.0f)) + 1.0f);
    float _293 = 1.0f / ((4.0f * _290) + 1.0f);
    float3 _315 = float3(((_290 * (((_185 + _188) + _197) + _194)) + _191) * _293, ((_290 * (((_186 + _189) + _198) + _195)) + _192) * _293, ((_290 * (((_187 + _190) + _199) + _196)) + _193) * _293) * _6_m20.x;
    float3 _320 = _10.SampleLevel(_12, _142, 0.0f).xyz;
    float3 _324 = _320 * (1.0f - _14_m9.z);
    bool3 _325 = bool3(_324.x > 0.300000011920928955078125f.xxx.x, _324.y > 0.300000011920928955078125f.xxx.y, _324.z > 0.300000011920928955078125f.xxx.z);
    float3 _328 = (pow(_320, 0.3300000131130218505859375f.xxx) * 1.49380004405975341796875f) - 0.699999988079071044921875f.xxx;
    float _338 = max(max(_315.x, _315.y), _315.z);
    float _342 = clamp(_338 - _14_m10.y, 0.0f, _14_m10.z);
    float2 _380 = abs(_3 - _14_m1.xy) * lerp(_14_m2.x, 1.0f, _14_m1.w);
    float _395 = _380.x * lerp(1.0f, 1.5f * clamp(_14_m2.x * 1.0499999523162841796875f, 0.0f, 1.0f), _14_m1.w);
    float2 _396 = float2(_395, clamp((_380.y * lerp(1.0f, _14_m2.x * 2.0f, _14_m1.w)) + (clamp(_14_m2.x - 2.7999999523162841796875f, 0.0f, 1.0f) * 5.0f), 0.0f, 1.0f));
    _396.x = _395 * lerp(lerp(1.0f, _6_m20.z, _14_m2.w), _6_m20.z * 0.5625f, _14_m1.w);
    float2 _404 = pow(clamp(_396, 0.0f.xx, 1.0f.xx), _14_m2.z.xx);

    // RenoDX code start: grade the native linear scene before the LUT/output transfer.
    /* Vanilla 0xA71B71C5:
float3 _423 = clamp(((log2(max((((lerp(_315, (_315 - ((_315 * (max((_14_m10.w * _342) * _342, _338 - _14_m10.x) / max(_338, 9.9999997473787516355514526367188e-05f))) * _14_m9.z)) + (float3(_325.x ? _328.x : _320.x, _325.y ? _328.y : _320.y, _325.z ? _328.z : _320.z) * _14_m11.xyz), _14_m9.x.xxx) * lerp(_14_m4.xyz, 1.0f.xxx, pow(clamp(1.0f - dot(_404, _404), 0.0f, 1.0f), _14_m2.y).xxx)) * _14_m7.w) * 5.555555820465087890625f) + 0.04799599945545196533203125f.xxx, 0.0f.xxx)) * 0.3010300099849700927734375f) * 0.24416099488735198974609375f) + 0.3860360085964202880859375f.xxx, 0.0f.xxx, 1.0f.xxx);
    float _429 = _423.z * _14_m7.z;
    float _430 = floor(_429);
    float2 _436 = ((_423.xy * _14_m7.z) * _14_m7.xy) + (_14_m7.xy * 0.5f);
    float3 _437 = float3(_436.x, _436.y, _423.z);
    _437.x = _436.x + (_430 * _14_m7.y);
    float3 _454 = lerp(_11.SampleLevel(_12, _437.xy, 0.0f).xyz, _11.SampleLevel(_12, _437.xy + float2(_14_m7.y, 0.0f), 0.0f).xyz, (_429 - _430).xxx);
    float3 _455 = _454 * 12.9200000762939453125f;
    float3 _459 = (pow(abs(_454), 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx;
    bool3 _460 = bool3(_454.x <= 0.003130800090730190277099609375f.xxx.x, _454.y <= 0.003130800090730190277099609375f.xxx.y, _454.z <= 0.003130800090730190277099609375f.xxx.z);
    */
    // Cinematic blinks retain the native colored mask before the LUT.
    bool renodx_blink = _14_m1.w != 0.f;
    float renodx_vignette_mask = pow(clamp(1.0f - dot(_404, _404), 0.0f, 1.0f), _14_m2.y);
    float renodx_vignette = renodx_blink ? 1.f : lerp(1.f, renodx_vignette_mask, VIGNETTE_STRENGTH);
    LUTSampleResult lut_sample = LUTSAMPLE(_12, _14_m7.xyz, _11, ((lerp(_315, (_315 - ((_315 * (max((_14_m10.w * _342) * _342, _338 - _14_m10.x) / max(_338, 9.9999997473787516355514526367188e-05f))) * _14_m9.z)) + (float3(_325.x ? _328.x : _320.x, _325.y ? _328.y : _320.y, _325.z ? _328.z : _320.z) * _14_m11.xyz), _14_m9.x.xxx) * (renodx_blink ? lerp(_14_m4.xyz, 1.0f.xxx, renodx_vignette_mask.xxx) : 1.0f.xxx)) * _14_m7.w));
    float3 renodx_color = shader_injection.tone_map_type == 0.f ? SDRGRADE(lut_sample) : HDRGRADE(lut_sample);
    renodx_color *= renodx_vignette;
    float3 renodx_encoded = renodx::color::srgb::EncodeSafe(renodx_color);
    // RenoDX code end
    // RenoDX code start: use the graded output and optional grain.
    /* Vanilla 0xA71B71C5:
    float3 _472 = float3(_460.x ? _455.x : _459.x, _460.y ? _455.y : _459.y, _460.z ? _455.z : _459.z) + (((frac(dot(float2(171.0f, 231.0f), _3 * _6_m0.xy).xxx * float3(0.00970873795449733734130859375f, 0.0140845067799091339111328125f, 0.010309278033673763275146484375f)) - 0.5f.xxx) * 0.0039215688593685626983642578125f.xxx) * 0.3499999940395355224609375f);
    */
    float3 _472 = renodx_encoded;
    // RenoDX code end
    _478 = float4(_472, min(_153.w, 1.0f));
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
