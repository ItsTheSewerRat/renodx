// Native SSR surface/coverage evaluation at internal scene resolution.
static float _165 = 0.f;

[[vk::binding(0, 1)]] cbuffer _6_7 : register(b0, space1)
{
    column_major float4x4 _7_m0 : packoffset(c0);
    column_major float4x4 _7_m1 : packoffset(c4);
    column_major float4x4 _7_m2 : packoffset(c8);
    column_major float4x4 _7_m3 : packoffset(c12);
    column_major float4x4 _7_m4 : packoffset(c16);
    column_major float4x4 _7_m5 : packoffset(c20);
    column_major float4x4 _7_m6 : packoffset(c24);
    column_major float4x4 _7_m7 : packoffset(c28);
    column_major float4x4 _7_m8 : packoffset(c32);
    column_major float4x4 _7_m9 : packoffset(c36);
    column_major float4x4 _7_m10 : packoffset(c40);
    float4 _7_m11 : packoffset(c44);
    column_major float4x4 _7_m12 : packoffset(c45);
    column_major float4x4 _7_m13 : packoffset(c49);
    column_major float4x4 _7_m14 : packoffset(c53);
    column_major float4x4 _7_m15 : packoffset(c57);
    column_major float4x4 _7_m16 : packoffset(c61);
    column_major float4x4 _7_m17 : packoffset(c65);
    column_major float4x4 _7_m18 : packoffset(c69);
    column_major float4x4 _7_m19 : packoffset(c73);
    column_major float4x4 _7_m20 : packoffset(c77);
    float4 _7_m21 : packoffset(c81);
};

[[vk::binding(1, 1)]] cbuffer _8_9 : register(b1, space1)
{
    float4 _9_m0 : packoffset(c0);
    float4 _9_m1 : packoffset(c1);
    float4 _9_m2 : packoffset(c2);
    float4 _9_m3 : packoffset(c3);
    float4 _9_m4 : packoffset(c4);
    float4 _9_m5 : packoffset(c5);
    float4 _9_m6[6] : packoffset(c6);
    float4 _9_m7[6] : packoffset(c12);
    float4 _9_m8 : packoffset(c18);
    float4 _9_m9 : packoffset(c19);
    float4 _9_m10 : packoffset(c20);
    float4 _9_m11 : packoffset(c21);
    float4 _9_m12 : packoffset(c22);
    float4 _9_m13 : packoffset(c23);
    float4 _9_m14 : packoffset(c24);
    float4 _9_m15 : packoffset(c25);
    float _9_m16 : packoffset(c26);
    float _9_m17 : packoffset(c26.y);
    float _9_m18 : packoffset(c26.z);
    uint _9_m19 : packoffset(c26.w);
    float4 _9_m20 : packoffset(c27);
    int4 _9_m21 : packoffset(c28);
    float4 _9_m22 : packoffset(c29);
    float4 _9_m23 : packoffset(c30);
    float4 _9_m24 : packoffset(c31);
    float4 _9_m25 : packoffset(c32);
    float4 _9_m26 : packoffset(c33);
    float4 _9_m27 : packoffset(c34);
    float4 _9_m28 : packoffset(c35);
    float4 _9_m29 : packoffset(c36);
    float4 _9_m30 : packoffset(c37);
    float4 _9_m31 : packoffset(c38);
    float4 _9_m32[4] : packoffset(c39);
    float4 _9_m33[4] : packoffset(c43);
    float4 _9_m34[4] : packoffset(c47);
    float4 _9_m35[4] : packoffset(c51);
    float4 _9_m36 : packoffset(c55);
    float4 _9_m37 : packoffset(c56);
    float4 _9_m38[4] : packoffset(c57);
    float4 _9_m39[4] : packoffset(c61);
    float4 _9_m40[4] : packoffset(c65);
    float4 _9_m41 : packoffset(c69);
    float4 _9_m42 : packoffset(c70);
    float4 _9_m43 : packoffset(c71);
    float4 _9_m44 : packoffset(c72);
    float4 _9_m45 : packoffset(c73);
    float4 _9_m46 : packoffset(c74);
    float4 _9_m47 : packoffset(c75);
    float4 _9_m48 : packoffset(c76);
    float4 _9_m49 : packoffset(c77);
    float4 _9_m50 : packoffset(c78);
    float4 _9_m51 : packoffset(c79);
    float4 _9_m52 : packoffset(c80);
    float4 _9_m53 : packoffset(c81);
    float4 _9_m54 : packoffset(c82);
    float4 _9_m55 : packoffset(c83);
    float4 _9_m56 : packoffset(c84);
    float4 _9_m57 : packoffset(c85);
    float4 _9_m58 : packoffset(c86);
    float4 _9_m59 : packoffset(c87);
    float4 _9_m60 : packoffset(c88);
    float4 _9_m61 : packoffset(c89);
    float4 _9_m62 : packoffset(c90);
    float4 _9_m63 : packoffset(c91);
    float4 _9_m64 : packoffset(c92);
    float4 _9_m65 : packoffset(c93);
    float4 _9_m66 : packoffset(c94);
    float4 _9_m67 : packoffset(c95);
    float4 _9_m68 : packoffset(c96);
    float4 _9_m69 : packoffset(c97);
    float4 _9_m70 : packoffset(c98);
    float4 _9_m71 : packoffset(c99);
    float4 _9_m72 : packoffset(c100);
    float4 _9_m73 : packoffset(c101);
    float4 _9_m74 : packoffset(c102);
    float4 _9_m75 : packoffset(c103);
    float4 _9_m76 : packoffset(c104);
    float4 _9_m77 : packoffset(c105);
    float4 _9_m78 : packoffset(c106);
    float4 _9_m79 : packoffset(c107);
    float4 _9_m80 : packoffset(c108);
    float4 _9_m81 : packoffset(c109);
    float4 _9_m82 : packoffset(c110);
    float4 _9_m83 : packoffset(c111);
    float4 _9_m84 : packoffset(c112);
    float4 _9_m85 : packoffset(c113);
    float4 _9_m86 : packoffset(c114);
    float4 _9_m87 : packoffset(c115);
    float4 _9_m88 : packoffset(c116);
    float4 _9_m89 : packoffset(c117);
    float4 _9_m90 : packoffset(c118);
    float4 _9_m91 : packoffset(c119);
    float4 _9_m92 : packoffset(c120);
    float4 _9_m93 : packoffset(c121);
    float4 _9_m94 : packoffset(c122);
    float4 _9_m95 : packoffset(c123);
    float4 _9_m96 : packoffset(c124);
    float4 _9_m97 : packoffset(c125);
    float4 _9_m98 : packoffset(c126);
    float4 _9_m99 : packoffset(c127);
    float4 _9_m100 : packoffset(c128);
    float4 _9_m101 : packoffset(c129);
    float4 _9_m102[2] : packoffset(c130);
    float4 _9_m103[2] : packoffset(c132);
    float _9_m104 : packoffset(c134);
    float _9_m105 : packoffset(c134.y);
    float _9_m106 : packoffset(c134.z);
    float _9_m107 : packoffset(c134.w);
    float4 _9_m108 : packoffset(c135);
    float4 _9_m109 : packoffset(c136);
    float4 _9_m110 : packoffset(c137);
    float4 _9_m111 : packoffset(c138);
    float4 _9_m112 : packoffset(c139);
    float4 _9_m113 : packoffset(c140);
    float4 _9_m114 : packoffset(c141);
    float4 _9_m115 : packoffset(c142);
    float4 _9_m116 : packoffset(c143);
    float4 _9_m117 : packoffset(c144);
    float4 _9_m118 : packoffset(c145);
    float4 _9_m119 : packoffset(c146);
    float4 _9_m120 : packoffset(c147);
    float4 _9_m121 : packoffset(c148);
    float4 _9_m122 : packoffset(c149);
    float4 _9_m123 : packoffset(c150);
    float4 _9_m124 : packoffset(c151);
    float4 _9_m125 : packoffset(c152);
    float4 _9_m126 : packoffset(c153);
    float4 _9_m127 : packoffset(c154);
    float4 _9_m128 : packoffset(c155);
    float4 _9_m129 : packoffset(c156);
    float4 _9_m130 : packoffset(c157);
    float4 _9_m131 : packoffset(c158);
    float4 _9_m132 : packoffset(c159);
    float4 _9_m133 : packoffset(c160);
    float4 _9_m134 : packoffset(c161);
    float4 _9_m135 : packoffset(c162);
    float4 _9_m136 : packoffset(c163);
    float4 _9_m137 : packoffset(c164);
    column_major float4x4 _9_m138 : packoffset(c165);
    float4 _9_m139 : packoffset(c169);
    float4 _9_m140 : packoffset(c170);
    float4 _9_m141 : packoffset(c171);
    float4 _9_m142 : packoffset(c172);
    int4 _9_m143 : packoffset(c173);
    int4 _9_m144 : packoffset(c174);
    int4 _9_m145 : packoffset(c175);
    float4 _9_m146[32] : packoffset(c176);
};

[[vk::binding(2, 1)]] cbuffer _16_17 : register(b2, space1)
{
    float4 _17_m0 : packoffset(c0);
    float4 _17_m1 : packoffset(c1);
    float4 _17_m2 : packoffset(c2);
    float4 _17_m3 : packoffset(c3);
    float4 _17_m4 : packoffset(c4);
    float4 _17_m5 : packoffset(c5);
    float4 _17_m6 : packoffset(c6);
    float4 _17_m7 : packoffset(c7);
    float4 _17_m8 : packoffset(c8);
    float4 _17_m9 : packoffset(c9);
};

[[vk::binding(3, 1)]] cbuffer _25_26 : register(b3, space1)
{
    column_major float4x4 _26_m0 : packoffset(c0);
    float4 _26_m1 : packoffset(c4);
};

[[vk::binding(3, 0)]] RWByteAddressBuffer _32 : register(u3, space0);
[[vk::binding(4, 0)]] RWByteAddressBuffer _34 : register(u4, space0);
[[vk::binding(14, 0)]] SamplerState _11 : register(s14, space0);
[[vk::binding(15, 0)]] SamplerState _12 : register(s15, space0);
[[vk::binding(16, 0)]] SamplerState _13 : register(s16, space0);
[[vk::binding(17, 0)]] SamplerComparisonState _14 : register(s17, space0);
[[vk::binding(5, 0)]] Texture2D<float4> _18 : register(t5, space0);
[[vk::binding(6, 0)]] Texture2D<float4> _19 : register(t6, space0);
[[vk::binding(7, 0)]] Texture2D<float4> _20 : register(t7, space0);
[[vk::binding(8, 0)]] Texture2D<float4> _21 : register(t8, space0);
[[vk::binding(9, 0)]] Texture2D<uint4> _23 : register(t9, space0);
[[vk::binding(10, 0)]] Texture2D<float4> _24 : register(t10, space0);
[[vk::binding(11, 0)]] Texture3D<float4> _28 : register(t11, space0);
[[vk::binding(12, 0)]] Texture2D<float4> _29 : register(t12, space0);
[[vk::binding(13, 0)]] Texture2D<float4> _30 : register(t13, space0);
[[vk::binding(0, 0)]] [[vk::image_format("r8")]] RWTexture2D<unorm unorm float> _36 : register(u0, space0);
[[vk::binding(1, 0)]] [[vk::image_format("r8")]] RWTexture2D<unorm unorm float> _37 : register(u1, space0);
[[vk::binding(2, 0)]] [[vk::image_format("rgb10_a2")]] RWTexture2D<unorm unorm float4> _39 : register(u2, space0);

static uint3 gl_WorkGroupID;
static uint3 gl_GlobalInvocationID;
static uint gl_LocalInvocationIndex;
struct SPIRV_Cross_Input
{
    uint3 gl_WorkGroupID : SV_GroupID;
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
    uint gl_LocalInvocationIndex : SV_GroupIndex;
};

groupshared float _40[64];

void comp_main()
{
    uint w, h; _36.GetDimensions(w,h);
    if(any(gl_GlobalInvocationID.xy >= uint2(w,h))) return;
    float4 full_size=float4(w,h,1.0f/w,1.0f/h);
    float2 _177 = (float2(gl_GlobalInvocationID.xy) + 0.5f.xx) * full_size.zw;
    float4 _181 = _19.SampleLevel(_11, _177, 0.0f);
    float _182 = _181.x;
    float4 _186 = _18.SampleLevel(_11, _177, 0.0f);
    float _187 = _186.x;
    float _719;
    float2 _720;
    float _721;
    float _722;
    if (((gl_GlobalInvocationID.x < uint(full_size.x)) && (gl_GlobalInvocationID.y < uint(full_size.y))) && (_182 != 0.0f))
    {
        float2 _218 = (_177 * 2.0f) - 1.0f.xx;
        float _219 = _218.x;
        float4 _221 = float4(_219, _218.y, _187, 1.0f);
        float _222 = -_218.y;
        _221.y = _222;
        float4 _224 = mul(_7_m6, _221);
        float4 _229 = float4(_219, _218.y, _182, 1.0f);
        float4 _230 = _229;
        _230.y = _222;
        float4 _231 = mul(_7_m6, _230);
        float3 _241 = lerp(_20.SampleLevel(_11, _177, 0.0f).xyz, _21.SampleLevel(_11, _177, 0.0f).xyz, clamp(length((_224.xyz / _224.w.xxx) - (_231.xyz / _231.w.xxx)) * 10.0f, 0.0f, 1.0f).xxx);
        float _242 = _241.z;
        float4 _245 = mul(_7_m3, _229);
        float3 _249 = _245.xyz / _245.w.xxx;
        float _251 = -_249.y;
        float3 _252 = _249;
        _252.y = _251;
        float2 _255 = (_241.xy * 2.0f) - 1.0f.xx;
        float _259 = 1.0f - dot(1.0f.xx, abs(_255));
        float3 _261 = float3(_255.x, _259, _255.y);
        float3 _273;
        if (_259 < 0.0f)
        {
            float2 _268 = _261.xz;
            bool2 _269 = bool2(_268.x >= 0.0f.xx.x, _268.y >= 0.0f.xx.y);
            float2 _271 = (1.0f.xx - abs(_261.zx)) * float2(_269.x ? 1.0f.xx.x : (-1.0f).xx.x, _269.y ? 1.0f.xx.y : (-1.0f).xx.y);
            _273 = float3(_271.x, _261.y, _271.y);
        }
        else
        {
            _273 = _261;
        }
        float3 _274 = normalize(_273);
        float4 _278 = _30.SampleLevel(_12, _177, 0.0f);
        float4 _285 = mul(_7_m1, float4(_249.x, _251, _249.z, 1.0f));
        float3 _286 = _285.xyz;
        float _287 = dot(_274, float3(0.0f, -1.0f, 0.0f));
        float3 _343;
        float3 _344;
        [branch]
        if (_9_m124.x > 0.5f)
        {
            float _314 = abs(_274.x);
            float _316 = abs(_274.y);
            float _318 = abs(_274.z);
            float3 _323 = float3(_314, _316, _318) * (1.0f / ((_314 + _316) + _318));
            float4 _336 = _28.SampleLevel(_13, _286 * _9_m127.x, 0.0f);
            float _337 = _336.x;
            _343 = float3(_337, _165, _165);
            _344 = ((((float3(0.0f, 0.0f, 1.0f) * _323.x) + (float3(0.70710599422454833984375f, 0.0f, 0.70710599422454833984375f) * _323.y)) + (float3(1.0f, 0.0f, 0.0f) * _323.z)) * ((_337 * 2.0f) - 1.0f)) * lerp(_9_m127.z, _9_m127.y, smoothstep(0.699999988079071044921875f, 0.949999988079071044921875f, abs(_287)));
        }
        else
        {
            _343 = 0.0f.xxx;
            _344 = 0.0f.xxx;
        }
        float4 _358 = mul(_26_m0, float4((_286 + ((((_274 * _9_m131.z) * _9_m123.x) + (float3(0.0f, 1.0f, 0.0f) * _9_m123.y)) * ((1.0f - clamp(_287, 0.0f, 0.89999997615814208984375f)) * clamp(smoothstep(0.20000000298023223876953125f, 0.100000001490116119384765625f, _287), 0.100000001490116119384765625f, 1.0f)))) + _344, 1.0f));
        float2 _361 = (_358.xy * 0.5f) + 0.5f.xx;
        float4 _362 = float4(_361.x, _361.y, _358.z, _358.w);
        _362.y = 1.0f - _361.y;
        float _383;
        [branch]
        if (_9_m124.y > 0.5f)
        {
            _383 = _24.SampleCmpLevelZero(_14, (_362.xy + _26_m1.xy).xy, max(_358.z, 0.00048828125f));
        }
        else
        {
            _383 = 1.0f;
        }
        float _387 = clamp(_274.y, 0.0f, 1.0f);
        float2 _390 = _285.xz;
        float2 _395 = abs(_390 - _7_m11.xz);
        float _404 = lerp(lerp(_9_m128.w, 1.0f, _387) * _383, 1.0f, smoothstep(0.699999988079071044921875f * _9_m120.w, 0.75f * _9_m120.w, max(_395.x, _395.y)));
        float2 _409 = _278.xy * (1.0f - _404);
        float _410 = _409.x;
        float3 _586;
        float _587;
        [branch]
        if (_9_m129.y > 0.00048828125f)
        {
            float _422 = 1.0f - clamp((length(_286 - _7_m11.xyz) - 15.0f) * 0.014999999664723873138427734375f, 0.0f, 1.0f);
            float _441 = smoothstep(min(_9_m126.w, 0.9900000095367431640625f), _9_m126.w, clamp(smoothstep(max((_9_m121.z * 0.300000011920928955078125f) + 0.68599998950958251953125f, 0.9700000286102294921875f), 0.9900000095367431640625f, _387) + (smoothstep(0.990999996662139892578125f, 1.0f, _387) * step(0.617999970912933349609375f, (_343.x * 0.20000000298023223876953125f) + 0.800000011920928955078125f)), 0.0f, 1.0f));
            float3 _584;
            float _585;
            [branch]
            if (_441 > 0.00048828125f)
            {
                float2 _448 = (-_390) * _9_m126.xy;
                float2 _450 = frac(_448);
                float2 _495;
                [branch]
                if (_9_m125.y > 0.00048828125f)
                {
                    float _460 = frac(sin(dot(fmod(floor(_448), 1024.0f.xx), float2(12.98980045318603515625f, 78.233001708984375f))) * 43758.546875f);
                    float _473 = floor(frac(_9_m125.x + _460) * (_9_m126.z * _9_m126.z));
                    float _475 = 1.0f / _9_m126.z;
                    _495 = ((_29.SampleLevel(_12, frac((lerp(_450, _450.yx, step(_460, 0.5f).xx) * _475) + float2(_475 * fmod(_473, _9_m126.z), _475 * ((_9_m126.z - 1.0f) - floor(_473 * _475)))), 0.0f).xy * 2.0f) * _9_m125.y) - _9_m125.y.xx;
                }
                else
                {
                    _495 = 0.0f.xx;
                }
                float2 _534;
                [branch]
                if (_9_m125.w > 0.00048828125f)
                {
                    float4 _519 = _29.SampleLevel(_13, (_448 + float2(0.0f, _9_m125.z)) + ((float2(_343.x, 1.0f) * 0.5f) - 0.5f.xx), 0.0f);
                    float4 _523 = _29.SampleLevel(_13, (_448 - float2(_9_m125.z, 0.0f)) - ((float2(1.0f, 1.0f - _343.x) * 0.5f) - 0.5f.xx), 0.0f);
                    float4 _529 = (((float4(_519.z, _519.w, _523.z, _523.w) * 2.0f) * _9_m125.w) - _9_m125.w.xxxx) * _343.x;
                    _534 = _495 + (_529.xy + _529.zw);
                }
                else
                {
                    _534 = _495;
                }
                float _542 = (((_343.x * 0.699999988079071044921875f) + (_242 * 0.300000011920928955078125f)) * clamp((_242 - 0.100000001490116119384765625f) * 100.0f, 0.0f, 1.0f)) * 0.617999970912933349609375f;
                float _546 = smoothstep(min(_542, 0.9900000095367431640625f), clamp(_542 + 0.60000002384185791015625f, 0.0f, 1.0f), _9_m126.w);
                float _557 = _9_m120.x * _441;
                float3 _567 = float3(_534, max(0.00048828125f, sqrt(1.0f - clamp(dot(_534, _534), 0.0f, 1.0f))));
                float3 _573 = (_567 * rsqrt(max(1.1754943508222875079687365372222e-38f, dot(_567, _567)))).yzx * float3(1.0f, 1.0f, -1.0f);
                _584 = lerp(_274, _573, (((_557 * _546) * _404) * _422).xxx);
                _585 = max((smoothstep(0.0f, 0.123599998652935028076171875f, (_557 * clamp(lerp((_9_m126.w * (1.0f - _343.x)) * 0.5f, 1.0f, _546) + (smoothstep(0.60000002384185791015625f, 1.0f, _9_m126.w) * 0.60000002384185791015625f), 0.0f, 1.0f)) * _573.y) * _404) * _422, 0.0f);
            }
            else
            {
                _584 = _274;
                _585 = 0.0f;
            }
            _586 = _584;
            _587 = _585;
        }
        else
        {
            _586 = _274;
            _587 = 0.0f;
        }
        float _588 = 1.0f - _242;
        float _622 = (1.0f - lerp(_588, clamp(clamp(lerp(0.89999997615814208984375f, 0.60000002384185791015625f, clamp(clamp((_588 * _9_m120.z) + _9_m120.y, 0.0f, 1.0f) + ((_587 * 0.100000001490116119384765625f) * _242), 0.0f, 1.0f)) + lerp(-0.60000002384185791015625f, 0.4000000059604644775390625f, sqrt(_588)), 0.0f, 1.0f), _588, 0.9900000095367431640625f), ((_9_m120.x * clamp(2.0f - _9_m120.x, 0.0f, 1.0f)) * (1.0f - smoothstep(0.20000000298023223876953125f, 0.5f, dot(_586, float3(0.0f, -1.0f, 0.0f))))) * (1.0f - _410))) * lerp(1.0f, 0.100000001490116119384765625f, max(_587, smoothstep(0.0f, 0.0500000007450580596923828125f, 0.0f)));
        float _625 = lerp(lerp(min(1.0f, _622), _622, min(_278.x, _278.y)), _242, _410);
        float2 _630 = _586.xz / dot(1.0f.xxx, abs(_586)).xx;
        float3 _644;
        if (_586.y <= 0.0f)
        {
            float2 _639 = _630.xy;
            bool2 _640 = bool2(_639.x >= 0.0f.xx.x, _639.y >= 0.0f.xx.y);
            float2 _642 = (1.0f.xx - abs(_630.yx)) * float2(_640.x ? 1.0f.xx.x : (-1.0f).xx.x, _640.y ? 1.0f.xx.y : (-1.0f).xx.y);
            _644 = float3(_642.x, _586.y, _642.y);
        }
        else
        {
            _644 = float3(_630.x, _586.y, _630.y);
        }
        float _675 = 1.0f / ((_9_m2.z * _182) + _9_m2.w);
        float _684 = ((1.0f - smoothstep(0.20000000298023223876953125f, 0.60000002384185791015625f, _625)) * (1.0f - clamp((abs(dot(mul(float3x3(_7_m0[0].xyz, _7_m0[1].xyz, _7_m0[2].xyz), _586), normalize(_252))) * _17_m1.z) + _17_m1.w, 0.0f, 1.0f))) * ((_625 < 0.100000001490116119384765625f) ? 1.0f : clamp((100.0f - _675) * 0.100000001490116119384765625f, 0.0f, 1.0f));
        float _707;
        if ((_23.Load(int3(int3(int2(_177 * _9_m0.xy), 0).xy, 0)).x & 4u) != 0u)
        {
            _707 = (((1.0f / ((_9_m2.z * _187) + _9_m2.w)) - _675) <= 0.0f) ? 0.0f : _684;
        }
        else
        {
            _707 = _684;
        }
        float _718;
        if (_707 >= 0.001000000047497451305389404296875f)
        {
            float _717;
            if (_625 < 0.300000011920928955078125f)
            {
                _717 = 1.0f;
            }
            else
            {
                _717 = (_625 < 0.60000002384185791015625f) ? 0.0078125f : 0.0f;
            }
            _718 = _717;
        }
        else
        {
            _718 = 0.0f;
        }
        _719 = _625;
        _720 = (_644.xz * 0.5f) + 0.5f.xx;
        _721 = _718;
        _722 = _707;
    }
    else
    {
        _719 = 0.0f;
        _720 = 0.0f.xx;
        _721 = 0.0f;
        _722 = 0.0f;
    }
    _36[gl_GlobalInvocationID.xy] = _722;
    _37[gl_GlobalInvocationID.xy] = _721;
    _39[gl_GlobalInvocationID.xy] = float4(_720, _719, 0.0f);
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_WorkGroupID = stage_input.gl_WorkGroupID;
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    gl_LocalInvocationIndex = stage_input.gl_LocalInvocationIndex;
    comp_main();
}
