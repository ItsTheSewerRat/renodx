#include "./native_tonemap.hlsli"
#include "./ui.slang"

[[vk::binding(1, 0)]]
Texture2D<float4> _5 : register(t1, space0);
[[vk::binding(2, 0)]]
Texture2D<float4> _6 : register(t2, space0);
[[vk::binding(3, 0)]]
Texture2D<float4> _7 : register(t3, space0);
[[vk::binding(4, 0)]]
Texture3D<float4> _8 : register(t4, space0);
[[vk::binding(5, 0)]]
Texture2D<float4> _9 : register(t5, space0);
[[vk::binding(8, 0)]]
[vk::image_format("unknown")]
RWTexture2D<float4> _10 : register(u8, space0);
[[vk::binding(9, 0)]]
SamplerState _11 : register(s9, space0);

static uint3 gl_GlobalInvocationID;
struct SPIRV_Cross_Input
{
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
};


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
    // Calibration contains group barriers: include out-of-bounds edge lanes.
    float2 vanilla_baseline = CalculateVanillaBaseline((gl_GlobalInvocationID.y % 8u) * 8u + gl_GlobalInvocationID.x % 8u);
    do
    {
        if (any(bool2(gl_GlobalInvocationID.xy.x >= _4_m2.x, gl_GlobalInvocationID.xy.y >= _4_m2.y)))
        {
            break;
        }
        float2 _821 = float2(gl_GlobalInvocationID.xy);
        precise float2 _43 = _821 + 0.5f.xx;
        precise float2 _44 = _43 * _4_m3;
        float4 _827 = _5.SampleLevel(_11, _44, 0.0f);
        float4 _835;
        if ((_4_m1 & 256u) != 0u)
        {
            float4 _834 = _827;
            _834.w = 1.0f;
            _835 = _834;
        }
        else
        {
            _835 = _827;
        }
        bool4 _838 = any(isnan(_835)).xxxx;
        float4 _839 = float4(_838.x ? 0.0f.xxxx.x : _835.x, _838.y ? 0.0f.xxxx.y : _835.y, _838.z ? 0.0f.xxxx.z : _835.z, _838.w ? 0.0f.xxxx.w : _835.w);
        float3 _840 = _839.xyz;
        if (CUSTOM_CHROMATIC_ABERRATION != 0.0f || CUSTOM_RCAS_SHARPENING >= 1.0f) {
            uint width, height;
            _5.GetDimensions(width, height);
            uint2 dimensions = uint2(width, height);
            int2 pixel = int2(_44 * float2(dimensions));
            _840 = SampleScene(pixel, dimensions);
            if (CUSTOM_RCAS_SHARPENING >= 1.0f && CUSTOM_RCAS_AMOUNT != 0.0f)
                _840 = ApplyRCAS(SampleScene(pixel + int2(0,-1), dimensions),
                    SampleScene(pixel + int2(-1,0), dimensions), _840,
                    SampleScene(pixel + int2(1,0), dimensions), SampleScene(pixel + int2(0,1), dimensions));
        }
        float3 _857;
        [branch]
        if (_4_m4 > 0.0f)
        {
            precise float3 _45 = _840 * _4_m8;
            float3 bloom = _6.SampleLevel(_11, _44, 0.0f).xyz;
            if (CUSTOM_BLOOM_MODE == 1.0f) bloom *= GetBloomDarkPixelScale(_45 * _4_m7, bloom * _4_m7);
            if (CUSTOM_BLOOM_MODE >= 2.0f) bloom = renodx::color::grade::Saturation(bloom, CUSTOM_BLOOM_SATURATION);
            float bloom_weight = _4_m4 * CUSTOM_BLOOM_STRENGTH;
            precise float3 _46 = (CUSTOM_BLOOM_MODE >= 2.0f ? _45 + bloom * bloom_weight : lerp(_45, bloom, bloom_weight)) * _4_m7;
            _857 = _46;
        }
        else
        {
            _857 = _840;
        }
        float3 _876;
        if ((_4_m1 & 4u) != 0u)
        {
            precise float3 _47 = _857 * _4_m0;
            precise float _68 = 0.24416099488735198974609375f / log2(10.0f);
            precise float3 _69 = _47 * 5.555555820465087890625f;
            precise float3 _70 = _69 + 0.04799599945545196533203125f.xxx;
            precise float3 _71 = log2(_70) * _68;
            precise float3 _72 = _71 + 0.3860360085964202880859375f.xxx;
            precise float3 _66 = _72 * _4_m12;
            precise float3 _67 = _4_m11 + _66;
            _876 = _8.SampleLevel(_11, _67, 0.0f).xyz;
        }
        else
        {
            _876 = mul(float3x3(float3(0.627402007579803466796875f, 0.329291999340057373046875f, 0.043306000530719757080078125f), float3(0.06909500062465667724609375f, 0.9195439815521240234375f, 0.011359999887645244598388671875f), float3(0.0163940005004405975341796875f, 0.08802799880504608154296875f, 0.89557802677154541015625f)), _857);
        }
        float3 _1162;
        {
            float3 ungraded_bt2020 = renodx::color::bt2020::from::BT709(_857);
            bool bypass_lut = RENODX_COLOR_GRADE_LIGHTNESS == 0.0f && RENODX_COLOR_GRADE_STRENGTH == 0.0f;
            float3 mapped = ApplyConfiguredToneMap(bypass_lut ? ungraded_bt2020 : _876, vanilla_baseline);
            if (!bypass_lut && (RENODX_COLOR_GRADE_LIGHTNESS != 1.0f || RENODX_COLOR_GRADE_STRENGTH != 1.0f)) {
                float3 ungraded = ApplyConfiguredToneMap(ungraded_bt2020, vanilla_baseline);
                float3 reference_lab = renodx::color::oklab::from::BT709(ungraded);
                float3 graded_lab = renodx::color::oklab::from::BT709(mapped);
                graded_lab.x = lerp(reference_lab.x, graded_lab.x, RENODX_COLOR_GRADE_LIGHTNESS);
                graded_lab.yz = lerp(reference_lab.yz, graded_lab.yz, RENODX_COLOR_GRADE_STRENGTH);
                mapped = renodx::color::bt709::from::OkLab(graded_lab);
            }
            if (CUSTOM_VIGNETTE_STRENGTH != 0.0f)
                mapped *= 1.0f - smoothstep(0.35f, 1.35f, length(_44 * 2.0f - 1.0f)) * 0.75f * CUSTOM_VIGNETTE_STRENGTH;
            if (CUSTOM_GRAIN_STRENGTH != 0.0f)
                mapped = renodx::effects::ApplyFilmGrain(mapped, _44, _4_m6, CUSTOM_GRAIN_STRENGTH * 0.03f);
            _1162 = renodx::color::bt2020::from::BT709(LimitSceneColor(mapped));
        }
        float3 _1172;
        if ((_4_m1 & 4096u) != 0u)
        {
            _1172 = max(mul(float3x3(float3(1.6604959964752197265625f, -0.5876560211181640625f, -0.072839997708797454833984375f), float3(-0.124546997249126434326171875f, 1.132894992828369140625f, -0.008348000235855579376220703125f), float3(-0.01815400086343288421630859375f, -0.100597001612186431884765625f, 1.118751049041748046875f)), _1162), 0.0f.xxx);
        }
        else
        {
            _1172 = _1162;
        }
        // Native gamma was applied inside ApplyConfiguredToneMap exactly once.
        float3 _1176 = max(_1172, 0.0f);
        precise float3 _533 = pow(_1176, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f;
        precise float3 _534 = _533 - 0.054999999701976776123046875f.xxx;
        precise float3 _535 = _1176 * 12.9200000762939453125f;
        float _1180 = _839.w;
        precise float3 _48 = lerp(_535, _534, step(0.003130800090730190277099609375f.xxx, _1176)) * _1180;
        float _1192;
        float3 _1193;
        if ((_4_m1 & 8u) != 0u)
        {
            float4 _1188 = _7.SampleLevel(_11, _44, 0.0f);
            float _1189 = _1188.w;
            precise float3 _49 = ScaleUIPremultiplied(_1188.xyz * _1189, _1189);
            precise float _50 = 1.0f - _1189;
            precise float3 _51 = _48 * _50;
            precise float3 _52 = _51 + _49.xyz;
            precise float _53 = _1180 * _50;
            precise float _54 = _1189 * _1189;
            precise float _55 = _53 + _54;
            _1192 = _55;
            _1193 = _52;
        }
        else
        {
            _1192 = _1180;
            _1193 = _48;
        }
        float3 _1221;
        if (_4_m13.w > 0.0f)
        {
            float _1206;
            if (_44.x < 0.5f)
            {
                _1206 = _44.x;
            }
            else
            {
                precise float _56 = 1.0f - _44.x;
                _1206 = _56;
            }
            float _1212;
            if (_44.y < 0.5f)
            {
                _1212 = _44.y;
            }
            else
            {
                precise float _57 = 1.0f - _44.y;
                _1212 = _57;
            }
            precise float2 _58 = float2(_1206, _1212) * 2.0f;
            precise float4 _59 = _9.SampleLevel(_11, _58, 0.0f).xxxx * _4_m13;
            precise float _60 = 1.0f - _59.w;
            precise float3 _61 = _1193 * _60;
            precise float3 _62 = _61 + _59.xyz;
            _1221 = _62;
        }
        else
        {
            _1221 = _1193;
        }
        float3 _1230;
        if (_4_m14.w > 0.0f)
        {
            precise float3 _63 = _1221 + _4_m14.xyz;
            _1230 = _63;
        }
        else
        {
            _1230 = _1221;
        }
        bool _1236;
        // Native RGB dither is independent of the configurable perceptual grain.
        if ((_4_m1 & 16u) != 0u && CUSTOM_SKIP_NATIVE_DITHER < 0.5f)
        {
            _1236 = _1180 > 0.0f;
        }
        else
        {
            _1236 = false;
        }
        float3 _1244;
        if (_1236)
        {
            precise float2 _536 = _821 + _4_m6.xx;
            precise float3 _538 = dot(float2(171.0f, 231.0f), _536).xxx / float3(103.0f, 71.0f, 97.0f);
            precise float3 _539 = frac(_538) - 0.5f.xxx;
            precise float3 _540 = _539 / 255.0f.xxx;
            precise float3 _64 = _1230 + _540;
            _1244 = _64;
        }
        else
        {
            _1244 = _1230;
        }
        _10[gl_GlobalInvocationID.xy] = float4(_1244, _1192);
        break;
    } while(false);
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    comp_main();
}
