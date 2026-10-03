#include "./common.hlsl"
#include "./lut.hlsl"
#include "./ui.slang"

struct _24
{
    float4 _m0;
    float3 _m1;
    float _m2;
    float3 _m3;
    float3 _m4;
    uint _m5;
};

struct _25
{
    float _m0;
    float _m1;
    float _m2;
    float _m3;
    float _m4;
    uint _m5;
    uint _m6;
    uint _m7;
};

struct _26
{
    float _m0;
    uint _m1;
    uint _m2;
    uint _m3;
};

struct _23
{
    int _m0;
    _24 _m1;
    _25 _m2;
    _26 _m3;
};

cbuffer _22_4 : register(b0, space0)
{
    uint _4_m0 : packoffset(c0);
    float3 _4_m1 : packoffset(c0.y);
    float _4_m2 : packoffset(c1);
    float _4_m3 : packoffset(c1.y);
    float _4_m4 : packoffset(c1.z);
    float _4_m5 : packoffset(c1.w);
    float _4_m6 : packoffset(c2);
    float _4_m7 : packoffset(c2.y);
    float _4_m8 : packoffset(c2.z);
    float3 _4_m9 : packoffset(c3);
    float3 _4_m10 : packoffset(c4);
    float4 _4_m11 : packoffset(c5);
    float4 _4_m12 : packoffset(c6);
    _23 _4_m13 : packoffset(c7);
};

Texture2D<float4> _5 : register(t1, space0);
Texture2D<float4> _6 : register(t2, space0);
Texture2D<float4> _7 : register(t3, space0);
Texture3D<float4> _8 : register(t4, space0);
Texture2D<float4> _9 : register(t5, space0);
RWTexture2D<float4> _10 : register(u7, space0);
SamplerState _11 : register(s8, space0);

static uint3 gl_GlobalInvocationID;
struct SPIRV_Cross_Input
{
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
};

float3 ApplyVanillaToneMap(float3 color, _23 parameters) {
            float3 _513;
            switch (parameters._m0)
            {
                case 1:
                {
                    precise float _162 = 256.0f * 65536.0f;
                    precise float _163 = 1.0f / _162;
                    float _500 = min(max(max(max(color.x, color.y), color.z), _163), parameters._m1._m2);
                    precise float3 _164 = color / _500.xxx;
                    float _503 = pow(_500, parameters._m1._m0.x);
                    precise float _165 = pow(_503, parameters._m1._m0.y) * parameters._m1._m0.z;
                    precise float _166 = _165 + parameters._m1._m0.w;
                    precise float _167 = _503 / _166;
                    precise float3 _168 = pow(lerp(pow(_164, parameters._m1._m1), 1.0f.xxx, pow(_167.xxx, parameters._m1._m3)), parameters._m1._m4) * _167;
                    _513 = _168;
                    break;
                }
                case 2:
                {
                    float _457 = log2(0.00017578000552020967006683349609375f);
                    float _458 = log2(16.2917003631591796875f);
                    float3 _460 = _457.xxx;
                    precise float3 _126 = clamp(log2(mul(float3x3(float3(0.842479050159454345703125f, 0.0423282422125339508056640625f, 0.0423756539821624755859375f), float3(0.0784336030483245849609375f, 0.87846863269805908203125f, 0.0784336030483245849609375f), float3(0.079223744571208953857421875f, 0.07916612923145294189453125f, 0.8791429996490478515625f)), color)), _460, _458.xxx) - _460;
                    precise float _127 = _458 - _457;
                    precise float3 _128 = _126 / _127.xxx;
                    precise float3 _129 = _128 * _128;
                    precise float3 _130 = _129 * _129;
                    precise float3 _131 = _130 * 15.5f;
                    precise float3 _132 = _131 * _129;
                    precise float3 _133 = _130 * 40.1399993896484375f;
                    precise float3 _134 = _133 * _128;
                    precise float3 _135 = _132 - _134;
                    precise float3 _136 = _130 * 31.95999908447265625f;
                    precise float3 _137 = _135 + _136;
                    precise float3 _138 = _129 * 6.868000030517578125f;
                    precise float3 _139 = _138 * _128;
                    precise float3 _140 = _137 - _139;
                    precise float3 _141 = _129 * 0.4298000037670135498046875f;
                    precise float3 _142 = _140 + _141;
                    precise float3 _143 = _128 * 0.119099996984004974365234375f;
                    precise float3 _144 = _142 + _143;
                    precise float3 _145 = _144 - 0.002319999970495700836181640625f.xxx;
                    precise float3 _147 = _145 * 1.0f.xxx;
                    precise float3 _148 = _147 + 0.0f.xxx;
                    float3 _465 = dot(_145, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)).xxx;
                    precise float3 _149 = pow(_148, 1.14999997615814208984375f.xxx) - _465;
                    precise float3 _150 = _149 * 1.2000000476837158203125f;
                    precise float3 _151 = _465 + _150;
                    precise float3 _152 = mul(float3x3(float3(1.19687902927398681640625f, -0.0528968535363674163818359375f, -0.0529716350138187408447265625f), float3(-0.0980208814144134521484375f, 1.1519031524658203125f, -0.098043449223041534423828125f), float3(-0.099029742181301116943359375f, -0.098961174488067626953125f, 1.1510736942291259765625f)), _151);
                    float _466 = _152.x;
                    float _474;
                    do
                    {
                        if (_466 <= 0.040449999272823333740234375f)
                        {
                            precise float _155 = _466 / 12.9200000762939453125f;
                            _474 = _155;
                            break;
                        }
                        else
                        {
                            precise float _153 = _466 + 0.054999999701976776123046875f;
                            precise float _154 = _153 / 1.05499994754791259765625f;
                            _474 = pow(_154, 2.400000095367431640625f);
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float _475 = _152.y;
                    float _483;
                    do
                    {
                        if (_475 <= 0.040449999272823333740234375f)
                        {
                            precise float _158 = _475 / 12.9200000762939453125f;
                            _483 = _158;
                            break;
                        }
                        else
                        {
                            precise float _156 = _475 + 0.054999999701976776123046875f;
                            precise float _157 = _156 / 1.05499994754791259765625f;
                            _483 = pow(_157, 2.400000095367431640625f);
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float _484 = _152.z;
                    float _492;
                    do
                    {
                        if (_484 <= 0.040449999272823333740234375f)
                        {
                            precise float _161 = _484 / 12.9200000762939453125f;
                            _492 = _161;
                            break;
                        }
                        else
                        {
                            precise float _159 = _484 + 0.054999999701976776123046875f;
                            precise float _160 = _159 / 1.05499994754791259765625f;
                            _492 = pow(_160, 2.400000095367431640625f);
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    _513 = float3(_474, _483, _492);
                    break;
                }
                case 3:
                {
                    precise float3 _115 = mul(float3x3(float3(0.59719002246856689453125f, 0.354579985141754150390625f, 0.048229999840259552001953125f), float3(0.075999997556209564208984375f, 0.908339977264404296875f, 0.0156599991023540496826171875f), float3(0.0284000001847743988037109375f, 0.13382999598979949951171875f, 0.837769985198974609375f)), color);
                    precise float3 _117 = _115 + 0.02457859925925731658935546875f.xxx;
                    precise float3 _118 = _115 * _117;
                    precise float3 _119 = _118 - 9.0537003416102379560470581054688e-05f.xxx;
                    precise float3 _120 = _115 * 0.98372900485992431640625f;
                    precise float3 _121 = _120 + 0.4329510033130645751953125f.xxx;
                    precise float3 _122 = _115 * _121;
                    precise float3 _123 = _122 + 0.23808099329471588134765625f.xxx;
                    precise float3 _124 = _119 / _123;
                    _513 = clamp(mul(float3x3(float3(1.60475003719329833984375f, -0.5310800075531005859375f, -0.0736699998378753662109375f), float3(-0.10208000242710113525390625f, 1.108129978179931640625f, -0.00604999996721744537353515625f), float3(-0.00326999998651444911956787109375f, -0.07276000082492828369140625f, 1.0760200023651123046875f)), _124), 0.0f.xxx, 1.0f.xxx);
                    break;
                }
                case 4:
                {
                    precise float3 _94 = color * parameters._m2._m1;
                    precise float _95 = parameters._m2._m3 * parameters._m2._m2;
                    float3 _450 = _95.xxx;
                    precise float3 _96 = _94 + _450;
                    precise float3 _97 = color * _96;
                    precise float _98 = parameters._m2._m4 * 0.00999999977648258209228515625f;
                    float3 _451 = _98.xxx;
                    precise float3 _99 = _97 + _451;
                    float3 _452 = parameters._m2._m2.xxx;
                    precise float3 _100 = _94 + _452;
                    precise float3 _101 = color * _100;
                    precise float _102 = parameters._m2._m4 * 0.300000011920928955078125f;
                    float3 _453 = _102.xxx;
                    precise float3 _103 = _101 + _453;
                    precise float3 _104 = _99 / _103;
                    precise float3 _105 = _104 - 0.0333333313465118408203125f.xxx;
                    float3 _454 = parameters._m2._m0.xxx;
                    precise float3 _106 = _454 * parameters._m2._m1;
                    precise float3 _107 = _106 + _450;
                    precise float3 _108 = _454 * _107;
                    precise float3 _109 = _108 + _451;
                    precise float3 _110 = _106 + _452;
                    precise float3 _111 = _454 * _110;
                    precise float3 _112 = _111 + _453;
                    precise float3 _113 = _109 / _112;
                    precise float3 _114 = _113 - 0.0333333313465118408203125f.xxx;
                    precise float3 _93 = _105 / _114;
                    _513 = clamp(_93, 0.0f.xxx, 1.0f.xxx);
                    break;
                }
                case 5:
                {
                    precise float _59 = dot(color, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) * parameters._m3._m0;
                    precise float3 _62 = color * parameters._m2._m1;
                    precise float _63 = parameters._m2._m3 * parameters._m2._m2;
                    float3 _441 = _63.xxx;
                    precise float3 _64 = _62 + _441;
                    precise float3 _65 = color * _64;
                    precise float _66 = parameters._m2._m4 * 0.00999999977648258209228515625f;
                    float3 _442 = _66.xxx;
                    precise float3 _67 = _65 + _442;
                    float3 _443 = parameters._m2._m2.xxx;
                    precise float3 _68 = _62 + _443;
                    precise float3 _69 = color * _68;
                    precise float _70 = parameters._m2._m4 * 0.300000011920928955078125f;
                    float3 _444 = _70.xxx;
                    precise float3 _71 = _69 + _444;
                    precise float3 _72 = _67 / _71;
                    precise float3 _73 = _72 - 0.0333333313465118408203125f.xxx;
                    float3 _445 = parameters._m2._m0.xxx;
                    precise float3 _74 = _445 * parameters._m2._m1;
                    precise float3 _75 = _74 + _441;
                    precise float3 _76 = _445 * _75;
                    precise float3 _77 = _76 + _442;
                    precise float3 _78 = _74 + _443;
                    precise float3 _79 = _445 * _78;
                    precise float3 _80 = _79 + _444;
                    precise float3 _81 = _77 / _80;
                    precise float3 _82 = _81 - 0.0333333313465118408203125f.xxx;
                    precise float3 _61 = _73 / _82;
                    precise float3 _83 = mul(float3x3(float3(0.59719002246856689453125f, 0.354579985141754150390625f, 0.048229999840259552001953125f), float3(0.075999997556209564208984375f, 0.908339977264404296875f, 0.0156599991023540496826171875f), float3(0.0284000001847743988037109375f, 0.13382999598979949951171875f, 0.837769985198974609375f)), color);
                    precise float3 _85 = _83 + 0.02457859925925731658935546875f.xxx;
                    precise float3 _86 = _83 * _85;
                    precise float3 _87 = _86 - 9.0537003416102379560470581054688e-05f.xxx;
                    precise float3 _88 = _83 * 0.98372900485992431640625f;
                    precise float3 _89 = _88 + 0.4329510033130645751953125f.xxx;
                    precise float3 _90 = _83 * _89;
                    precise float3 _91 = _90 + 0.23808099329471588134765625f.xxx;
                    precise float3 _92 = _87 / _91;
                    _513 = lerp(clamp(_61, 0.0f.xxx, 1.0f.xxx), clamp(mul(float3x3(float3(1.60475003719329833984375f, -0.5310800075531005859375f, -0.0736699998378753662109375f), float3(-0.10208000242710113525390625f, 1.108129978179931640625f, -0.00604999996721744537353515625f), float3(-0.00326999998651444911956787109375f, -0.07276000082492828369140625f, 1.0760200023651123046875f)), _92), 0.0f.xxx, 1.0f.xxx), clamp(_59, 0.0f, 1.0f).xxx);
                    break;
                }
                default:
                {
                    _513 = color;
                    break;
                }
            }
    return _513;
}

uint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)
{
    uint2 ret;
    Tex.GetDimensions(Level, ret.x, ret.y, Param);
    return ret;
}

uint2 spvImageSize(RWTexture2D<float4> Tex, out uint Param)
{
    uint2 ret;
    Tex.GetDimensions(ret.x, ret.y);
    Param = 0u;
    return ret;
}

float3 SampleScene(int2 pixel, uint2 dimensions)
{
    int2 clamped_pixel = clamp(pixel, int2(0, 0), int2(dimensions) - 1);
    if (CUSTOM_CHROMATIC_ABERRATION == 0.0f)
    {
        return _5.Load(int3(clamped_pixel, 0)).xyz;
    }

    float2 inverse_dimensions = rcp(float2(dimensions));
    float2 uv = (float2(clamped_pixel) + 0.5f.xx) * inverse_dimensions;
    float2 radius = uv - 0.5f.xx;
    float radius_length = length(radius);
    float2 direction = radius / max(radius_length, 0.000001f);
    float2 offset = direction * inverse_dimensions * (2.0f * CUSTOM_CHROMATIC_ABERRATION * saturate(radius_length * 2.0f));
    float red = _5.SampleLevel(_11, uv + offset, 0.0f).x;
    float green = _5.SampleLevel(_11, uv, 0.0f).y;
    float blue = _5.SampleLevel(_11, uv - offset, 0.0f).z;
    return float3(red, green, blue);
}

float3 ApplyRCAS(float3 b, float3 d, float3 e, float3 f, float3 h)
{
    const float normalization = 125.0f;
    b /= normalization;
    d /= normalization;
    e /= normalization;
    f /= normalization;
    h /= normalization;

    float b_luma = renodx::color::y::from::BT709(b);
    float d_luma = renodx::color::y::from::BT709(d);
    float e_luma = renodx::color::y::from::BT709(e);
    float f_luma = renodx::color::y::from::BT709(f);
    float h_luma = renodx::color::y::from::BT709(h);
    float min_luma = renodx::math::Min(b_luma, d_luma, f_luma, h_luma);
    float max_luma = min(renodx::math::Max(b_luma, d_luma, f_luma, h_luma), 0.99f);
    float hit_min = min_luma * rcp(max(4.0f * max_luma, 0.000001f));
    float hit_max = (1.0f - max_luma) * rcp(min(4.0f * min_luma - 4.0f, -0.000001f));
    float lobe = max(-0.1875f, min(max(-hit_min, hit_max), 0.0f)) * CUSTOM_RCAS_AMOUNT;

    float noise = abs(0.5f * (b_luma + d_luma + f_luma + h_luma) - (2.0f * e_luma));
    noise = saturate(noise * rcp(max(2.0f * max(b_luma, max(d_luma, max(e_luma, max(f_luma, h_luma))))
                                     - 2.0f * min(b_luma, min(d_luma, min(e_luma, min(f_luma, h_luma)))),
                                 0.000001f)));
    lobe *= 1.0f - 0.5f * noise;

    float sharpened_luma = ((b_luma + d_luma + f_luma + h_luma) * lobe + e_luma) * rcp(4.0f * lobe + 1.0f);
    return clamp(sharpened_luma * rcp(max(e_luma, 0.000001f)), 0.0f, 4.0f) * e * normalization;
}

void comp_main()
{
    do
    {
        uint _360_dummy_parameter;
        uint2 _360 = spvImageSize(_10, _360_dummy_parameter);
        if (any(bool2(gl_GlobalInvocationID.xy.x >= _360.x, gl_GlobalInvocationID.xy.y >= _360.y)))
        {
            break;
        }
        uint _366_dummy_parameter;
        uint2 _366 = spvTextureSize(_5, 0u, _366_dummy_parameter);
        float2 _369 = float2(gl_GlobalInvocationID.xy);
        precise float2 _37 = _369 + 0.5f.xx;
        precise float2 _38 = _37 / float2(float(_366.x), float(_366.y));
        float4 _380 = _5.Load(int3(int3(int(gl_GlobalInvocationID.x), int(gl_GlobalInvocationID.y), 0).xy, 0));
        float4 _388;
        if ((_4_m0 & 256u) != 0u)
        {
            float4 _387 = _380;
            _387.w = 1.0f;
            _388 = _387;
        }
        else
        {
            _388 = _380;
        }
        bool4 _391 = any(isnan(_388)).xxxx;
        float4 _392 = float4(_391.x ? 0.0f.xxxx.x : _388.x, _391.y ? 0.0f.xxxx.y : _388.y, _391.z ? 0.0f.xxxx.z : _388.z, _391.w ? 0.0f.xxxx.w : _388.w);
        float3 _393 = _392.xyz;
        if (CUSTOM_CHROMATIC_ABERRATION != 0.0f || CUSTOM_RCAS_SHARPENING >= 1.0f)
        {
            int2 pixel = int2(gl_GlobalInvocationID.xy);
            _393 = SampleScene(pixel, _366);
            if (CUSTOM_RCAS_SHARPENING >= 1.0f && CUSTOM_RCAS_AMOUNT != 0.0f)
            {
                _393 = ApplyRCAS(
                    SampleScene(pixel + int2(0, -1), _366),
                    SampleScene(pixel + int2(-1, 0), _366),
                    _393,
                    SampleScene(pixel + int2(1, 0), _366),
                    SampleScene(pixel + int2(0, 1), _366));
            }
        }
        float3 _410;
        [branch]
        if (_4_m2 > 0.0f)
        {
            precise float3 _39 = _393 * _4_m6;
            float3 bloom_texture = _6.SampleLevel(_11, _38, 0.0f).xyz;
            if (CUSTOM_BLOOM_MODE >= 1.0f)
            {
                // Evaluate suppression at scene exposure, keeping bloom's original units.
                bloom_texture *= GetBloomDarkPixelScale(_393, bloom_texture * _4_m5);
            }
            float bloom_weight = _4_m2 * CUSTOM_BLOOM_COMPOSITE_STRENGTH * CUSTOM_BLOOM_STRENGTH;
            precise float3 _40;
            if (CUSTOM_BLOOM_MODE < 2.0f)
            {
                _40 = lerp(_39, bloom_texture, bloom_weight.xxx) * _4_m5;
            }
            else
            {
                float bloom_luminance = max(renodx::color::y::from::BT709(bloom_texture), 0.0f);
                float3 bloom_chroma = bloom_texture / max(bloom_luminance, 0.0001f);
                bloom_chroma = renodx::color::grade::Saturation(bloom_chroma, CUSTOM_BLOOM_SATURATION);
                bloom_chroma /= max(renodx::color::y::from::BT709(bloom_chroma), 0.0001f);
                float3 selective_bloom = bloom_chroma * bloom_luminance;
                float native_bloom_weight = max(_4_m2, 0.0f);
                float selective_strength = native_bloom_weight
                    * CUSTOM_BLOOM_COMPOSITE_STRENGTH
                    * CUSTOM_BLOOM_STRENGTH;
                _40 = (_39 + (selective_bloom * selective_strength)) * _4_m5;
            }
            _410 = _40;
        }
        else
        {
            _410 = _393;
        }
        float3 _514;
        bool emulate_sdr = RENODX_TONE_MAP_TYPE != 0.0f
            && (RENODX_TONE_MAP_HUE_SHIFT != 0.0f || RENODX_PER_CHANNEL_BLOWOUT_RESTORATION != 0.0f);
        if (RENODX_TONE_MAP_TYPE != 0.0f && !emulate_sdr)
        {
            _514 = _410;
        }
        else if ((_4_m0 & 64u) != 0u)
        {
            _514 = ApplyVanillaToneMap(_410, _4_m13);
        }
        else
        {
            _514 = _410;
        }
        // Use the original SDR result as the color reference.
        float3 sdr_reference = _514;
        if (emulate_sdr && (_4_m0 & 4u) != 0u)
        {
            float3 reference_log = log2(sdr_reference * _4_m1 * 5.555555820465087890625f
                + 0.04799599945545196533203125f.xxx)
                * (0.24416099488735198974609375f / log2(10.0f)) + 0.3860360085964202880859375f.xxx;
            sdr_reference = _8.SampleLevel(_11, _4_m9 + reference_log * _4_m10, 0.0f).xyz;
        }
        sdr_reference = saturate(sdr_reference);
        if (RENODX_TONE_MAP_TYPE != 0.0f) _514 = ApplySceneToneMap(_410);
        float3 _533;
        if ((_4_m0 & 4u) != 0u)
        {
            if (RENODX_TONE_MAP_TYPE != 0.0f && RENODX_COLOR_GRADE_STRENGTH == 0.0f)
            {
                _533 = _514;
            }
            else if (RENODX_TONE_MAP_TYPE != 0.0f && shader_injection.extended_lut_available != 0.0f)
            {
                _533 = LimitSceneColor(lerp(_514, SampleExtendedSceneLut(_514 * _4_m1), RENODX_COLOR_GRADE_STRENGTH));
            }
            else
            {
                // Sample an SDR copy while retaining the full HDR color.
                float lut_scale = RENODX_TONE_MAP_TYPE != 0.0f
                    ? max(1.0f, renodx::math::Max(_514)) : 1.0f;
                float3 lut_input = RENODX_TONE_MAP_TYPE != 0.0f ? GetSceneLutInput(_514, lut_scale) : _514;
                precise float3 _41 = lut_input * _4_m1;
                precise float _169 = 0.24416099488735198974609375f / log2(10.0f);
                precise float3 _170 = _41 * 5.555555820465087890625f;
                precise float3 _171 = _170 + 0.04799599945545196533203125f.xxx;
                precise float3 _172 = log2(_171) * _169;
                precise float3 _173 = _172 + 0.3860360085964202880859375f.xxx;
                precise float3 _174 = _173 * _4_m10;
                precise float3 _175 = _4_m9 + _174;
                _533 = _8.SampleLevel(_11, _175, 0.0f).xyz;
                if (RENODX_TONE_MAP_TYPE == 0.0f) _533 = saturate(_533);
                if (RENODX_TONE_MAP_TYPE != 0.0f)
                {
                    _533 = ApplySceneLutGrade(_514, lut_input, _533, lut_scale);
                }
            }
        }
        else
        {
            _533 = _514;
        }
        if (RENODX_TONE_MAP_TYPE != 0.0f)
        {
            _533 = ApplySceneReferenceGrading(_533, sdr_reference);
        }
        if (CUSTOM_VIGNETTE_STRENGTH != 0.0f)
        {
            float vignette_radius = length((_38 * 2.0f.xx) - 1.0f.xx);
            _533 *= 1.0f - (smoothstep(0.35f, 1.35f, vignette_radius) * 0.75f * CUSTOM_VIGNETTE_STRENGTH);
        }
        if (CUSTOM_GRAIN_STRENGTH != 0.0f)
        {
            _533 = renodx::effects::ApplyFilmGrain(
                _533,
                _38,
                _4_m4,
                CUSTOM_GRAIN_STRENGTH * 0.03f);
        }
        if (RENODX_TONE_MAP_TYPE != 0.0f)
        {
            _533 = PrepareSceneForUIComposite(_533);
        }
        float _541 = _392.w;
        float3 _42;
        if (RENODX_TONE_MAP_TYPE == 0.0f)
        {
            float3 _537 = pow(_533, _4_m8.xxx);
            precise float3 _176 = pow(_537, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f;
            precise float3 _177 = _176 - 0.054999999701976776123046875f.xxx;
            precise float3 _178 = _537 * 12.9200000762939453125f;
            _42 = lerp(_178, _177, step(0.003130800090730190277099609375f.xxx, _537)) * _541;
        }
        else
        {
            _42 = renodx::color::srgb::EncodeSafe(_533) * _541;
        }
        float _553;
        float3 _554;
        if ((_4_m0 & 8u) != 0u)
        {
            float4 _549 = _7.SampleLevel(_11, _38, 0.0f);
            float _550 = _549.w;
            precise float3 _43 = ScaleUIPremultiplied(_549.xyz * _550, _550);
            precise float _44 = 1.0f - _550;
            precise float3 _45 = _42 * _44;
            precise float3 _46 = _45 + _43.xyz;
            precise float _47 = _541 * _44;
            precise float _48 = _550 * _550;
            precise float _49 = _47 + _48;
            _553 = _49;
            _554 = _46;
        }
        else
        {
            _553 = _541;
            _554 = _42;
        }
        float3 _582;
        if (_4_m11.w > 0.0f)
        {
            float _567;
            if (_38.x < 0.5f)
            {
                _567 = _38.x;
            }
            else
            {
                precise float _50 = 1.0f - _38.x;
                _567 = _50;
            }
            float _573;
            if (_38.y < 0.5f)
            {
                _573 = _38.y;
            }
            else
            {
                precise float _51 = 1.0f - _38.y;
                _573 = _51;
            }
            precise float2 _52 = float2(_567, _573) * 2.0f;
            precise float4 _53 = _9.SampleLevel(_11, _52, 0.0f).xxxx * _4_m11;
            precise float _54 = 1.0f - _53.w;
            precise float3 _55 = _554 * _54;
            precise float3 _56 = _55 + _53.xyz;
            _582 = _56;
        }
        else
        {
            _582 = _554;
        }
        float3 _591;
        if (_4_m12.w > 0.0f)
        {
            precise float3 _57 = _582 + _4_m12.xyz;
            _591 = _57;
        }
        else
        {
            _591 = _582;
        }
        bool _597;
        if (((_4_m0 & 16u) != 0u) && (RENODX_TONE_MAP_TYPE == 0.0f))
        {
            _597 = _541 > 0.0f;
        }
        else
        {
            _597 = false;
        }
        float3 _605;
        if (_597)
        {
            precise float2 _179 = _369 + _4_m4.xx;
            precise float3 _181 = dot(float2(171.0f, 231.0f), _179).xxx / float3(103.0f, 71.0f, 97.0f);
            precise float3 _182 = frac(_181) - 0.5f.xxx;
            precise float3 _183 = _182 / 255.0f.xxx;
            precise float3 _58 = _591 + _183;
            _605 = _58;
        }
        else
        {
            _605 = _591;
        }
        _10[gl_GlobalInvocationID.xy] = float4(_605, _553);
        break;
    } while(false);
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    comp_main();
}
