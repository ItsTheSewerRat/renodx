// Native SSR surface/coverage evaluation at internal scene resolution.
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

[[vk::binding(2, 1)]] cbuffer _13_14 : register(b2, space1)
{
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
};

[[vk::binding(3, 0)]] RWByteAddressBuffer _22 : register(u3, space0);
[[vk::binding(4, 0)]] RWByteAddressBuffer _24 : register(u4, space0);
[[vk::binding(10, 0)]] SamplerState _11 : register(s10, space0);
[[vk::binding(5, 0)]] Texture2D<float4> _15 : register(t5, space0);
[[vk::binding(6, 0)]] Texture2D<float4> _16 : register(t6, space0);
[[vk::binding(7, 0)]] Texture2D<float4> _17 : register(t7, space0);
[[vk::binding(8, 0)]] Texture2D<float4> _18 : register(t8, space0);
[[vk::binding(9, 0)]] Texture2D<uint4> _20 : register(t9, space0);
[[vk::binding(0, 0)]] [[vk::image_format("r8")]] RWTexture2D<unorm unorm float> _26 : register(u0, space0);
[[vk::binding(1, 0)]] [[vk::image_format("r8")]] RWTexture2D<unorm unorm float> _27 : register(u1, space0);
[[vk::binding(2, 0)]] [[vk::image_format("rgb10_a2")]] RWTexture2D<unorm unorm float4> _29 : register(u2, space0);

static uint3 gl_WorkGroupID;
static uint3 gl_GlobalInvocationID;
static uint gl_LocalInvocationIndex;
struct SPIRV_Cross_Input
{
    uint3 gl_WorkGroupID : SV_GroupID;
    uint3 gl_GlobalInvocationID : SV_DispatchThreadID;
    uint gl_LocalInvocationIndex : SV_GroupIndex;
};

groupshared float _30[64];

void comp_main()
{
    uint w, h; _26.GetDimensions(w,h);
    if(any(gl_GlobalInvocationID.xy >= uint2(w,h))) return;
    float4 full_size=float4(w,h,1.0f/w,1.0f/h);
    float2 _119 = (float2(gl_GlobalInvocationID.xy) + 0.5f.xx) * full_size.zw;
    float4 _123 = _16.SampleLevel(_11, _119, 0.0f);
    float _124 = _123.x;
    float4 _128 = _15.SampleLevel(_11, _119, 0.0f);
    float _129 = _128.x;
    float _310;
    float2 _311;
    float _312;
    float _313;
    if (((gl_GlobalInvocationID.x < uint(full_size.x)) && (gl_GlobalInvocationID.y < uint(full_size.y))) && (_124 != 0.0f))
    {
        float2 _160 = (_119 * 2.0f) - 1.0f.xx;
        float _161 = _160.x;
        float4 _163 = float4(_161, _160.y, _129, 1.0f);
        float _164 = -_160.y;
        _163.y = _164;
        float4 _166 = mul(_7_m6, _163);
        float4 _171 = float4(_161, _160.y, _124, 1.0f);
        float4 _172 = _171;
        _172.y = _164;
        float4 _173 = mul(_7_m6, _172);
        float3 _183 = lerp(_17.SampleLevel(_11, _119, 0.0f).xyz, _18.SampleLevel(_11, _119, 0.0f).xyz, clamp(length((_166.xyz / _166.w.xxx) - (_173.xyz / _173.w.xxx)) * 10.0f, 0.0f, 1.0f).xxx);
        float _184 = _183.z;
        float4 _187 = mul(_7_m3, _171);
        float3 _191 = _187.xyz / _187.w.xxx;
        _191.y = -_191.y;
        float2 _197 = (_183.xy * 2.0f) - 1.0f.xx;
        float _201 = 1.0f - dot(1.0f.xx, abs(_197));
        float3 _203 = float3(_197.x, _201, _197.y);
        float3 _215;
        if (_201 < 0.0f)
        {
            float2 _210 = _203.xz;
            bool2 _211 = bool2(_210.x >= 0.0f.xx.x, _210.y >= 0.0f.xx.y);
            float2 _213 = (1.0f.xx - abs(_203.zx)) * float2(_211.x ? 1.0f.xx.x : (-1.0f).xx.x, _211.y ? 1.0f.xx.y : (-1.0f).xx.y);
            _215 = float3(_213.x, _203.y, _213.y);
        }
        else
        {
            _215 = _203;
        }
        float3 _216 = normalize(_215);
        float2 _221 = _216.xz / dot(1.0f.xxx, abs(_216)).xx;
        float3 _235;
        if (_216.y <= 0.0f)
        {
            float2 _230 = _221.xy;
            bool2 _231 = bool2(_230.x >= 0.0f.xx.x, _230.y >= 0.0f.xx.y);
            float2 _233 = (1.0f.xx - abs(_221.yx)) * float2(_231.x ? 1.0f.xx.x : (-1.0f).xx.x, _231.y ? 1.0f.xx.y : (-1.0f).xx.y);
            _235 = float3(_233.x, _216.y, _233.y);
        }
        else
        {
            _235 = float3(_221.x, _216.y, _221.y);
        }
        float _266 = 1.0f / ((_9_m2.z * _124) + _9_m2.w);
        float _275 = ((1.0f - smoothstep(0.20000000298023223876953125f, 0.60000002384185791015625f, _184)) * (1.0f - clamp((abs(dot(mul(float3x3(_7_m0[0].xyz, _7_m0[1].xyz, _7_m0[2].xyz), _216), normalize(_191))) * _14_m1.z) + _14_m1.w, 0.0f, 1.0f))) * ((_184 < 0.100000001490116119384765625f) ? 1.0f : clamp((100.0f - _266) * 0.100000001490116119384765625f, 0.0f, 1.0f));
        float _298;
        if ((_20.Load(int3(int3(int2(_119 * _9_m0.xy), 0).xy, 0)).x & 4u) != 0u)
        {
            _298 = (((1.0f / ((_9_m2.z * _129) + _9_m2.w)) - _266) <= 0.0f) ? 0.0f : _275;
        }
        else
        {
            _298 = _275;
        }
        float _309;
        if (_298 >= 0.001000000047497451305389404296875f)
        {
            float _308;
            if (_184 < 0.300000011920928955078125f)
            {
                _308 = 1.0f;
            }
            else
            {
                _308 = (_184 < 0.60000002384185791015625f) ? 0.0078125f : 0.0f;
            }
            _309 = _308;
        }
        else
        {
            _309 = 0.0f;
        }
        _310 = _184;
        _311 = (_235.xz * 0.5f) + 0.5f.xx;
        _312 = _309;
        _313 = _298;
    }
    else
    {
        _310 = 0.0f;
        _311 = 0.0f.xx;
        _312 = 0.0f;
        _313 = 0.0f;
    }
    _26[gl_GlobalInvocationID.xy] = _313;
    _27[gl_GlobalInvocationID.xy] = _312;
    _29[gl_GlobalInvocationID.xy] = float4(_311, _310, 0.0f);
}

[numthreads(8, 8, 1)]
void main(SPIRV_Cross_Input stage_input)
{
    gl_WorkGroupID = stage_input.gl_WorkGroupID;
    gl_GlobalInvocationID = stage_input.gl_GlobalInvocationID;
    gl_LocalInvocationIndex = stage_input.gl_LocalInvocationIndex;
    comp_main();
}
