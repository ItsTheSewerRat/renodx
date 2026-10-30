#ifndef SRC_ENSHROUDED_NATIVE_TONEMAP_HLSLI_
#define SRC_ENSHROUDED_NATIVE_TONEMAP_HLSLI_

#include "./common.hlsl"

// Shared native 336-byte constants and mapping for scene and bloom estimation.
struct _26
{
    float4 _m0;
    float3 _m1;
    float _m2;
    float3 _m3;
    float3 _m4;
    uint _m5;
};

struct _27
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

struct _28
{
    float _m0;
    uint _m1;
    uint _m2;
    uint _m3;
};

struct _30
{
    float _m0;
    float _m1;
    float _m2;
    float _m3;
    float _m4;
    float _m5;
    uint _m6;
    uint _m7;
};

struct _29
{
    int _m0;
    _30 _m1;
    float _m2;
    float _m3;
    float _m4;
    float _m5;
    float _m6;
    float _m7;
    uint _m8;
    uint _m9;
};

struct _25
{
    int _m0;
    _26 _m1;
    _27 _m2;
    _28 _m3;
    _29 _m4;
};

struct _36
{
    float4 _m0;
    float3 _m1;
    float _m2;
    float3 _m3;
    float3 _m4;
    uint _m5;
};

struct _37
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

struct _38
{
    float _m0;
    uint _m1;
    uint _m2;
    uint _m3;
};

struct _40
{
    float _m0;
    float _m1;
    float _m2;
    float _m3;
    float _m4;
    float _m5;
    uint _m6;
    uint _m7;
};

struct _39
{
    int _m0;
    _40 _m1;
    float _m2;
    float _m3;
    float _m4;
    float _m5;
    float _m6;
    float _m7;
    uint _m8;
    uint _m9;
};

struct _35
{
    int _m0;
    _36 _m1;
    _37 _m2;
    _38 _m3;
    _39 _m4;
};

static float _809 = 0.0f;

[[vk::binding(0, 0)]]
cbuffer _24_4 : register(b0, space0)
{
    float3 _4_m0 : packoffset(c0);
    uint _4_m1 : packoffset(c0.w);
    uint2 _4_m2 : packoffset(c1);
    float2 _4_m3 : packoffset(c1.z);
    float _4_m4 : packoffset(c2);
    float _4_m5 : packoffset(c2.y);
    float _4_m6 : packoffset(c2.z);
    float _4_m7 : packoffset(c2.w);
    float _4_m8 : packoffset(c3);
    float _4_m9 : packoffset(c3.y);
    float _4_m10 : packoffset(c3.z);
    float3 _4_m11 : packoffset(c4);
    float3 _4_m12 : packoffset(c5);
    float4 _4_m13 : packoffset(c6);
    float4 _4_m14 : packoffset(c7);
    _25 _4_m15 : packoffset(c8);
};

// Original 1.0 tone mapper: BT.2020 in/out, including the native HDR curve.
float3 ApplyVanillaToneMap(float3 _876, bool configure_hdr = false) {
        float3 _1162;
        if (configure_hdr || (_4_m1 & 64u) != 0u)
        {
            _35 _883;
            _883._m0 = _4_m15._m0;
            _883._m1._m0 = _4_m15._m1._m0;
            _883._m1._m1 = _4_m15._m1._m1;
            _883._m1._m2 = _4_m15._m1._m2;
            _883._m1._m3 = _4_m15._m1._m3;
            _883._m1._m4 = _4_m15._m1._m4;
            _883._m1._m5 = _4_m15._m1._m5;
            _883._m2._m0 = _4_m15._m2._m0;
            _883._m2._m1 = _4_m15._m2._m1;
            _883._m2._m2 = _4_m15._m2._m2;
            _883._m2._m3 = _4_m15._m2._m3;
            _883._m2._m4 = _4_m15._m2._m4;
            _883._m2._m5 = _4_m15._m2._m5;
            _883._m2._m6 = _4_m15._m2._m6;
            _883._m2._m7 = _4_m15._m2._m7;
            _883._m3._m0 = _4_m15._m3._m0;
            _883._m3._m1 = _4_m15._m3._m1;
            _883._m3._m2 = _4_m15._m3._m2;
            _883._m3._m3 = _4_m15._m3._m3;
            _883._m4._m0 = _4_m15._m4._m0;
            _883._m4._m1._m0 = _4_m15._m4._m1._m0;
            _883._m4._m1._m1 = _4_m15._m4._m1._m1;
            _883._m4._m1._m2 = _4_m15._m4._m1._m2;
            _883._m4._m1._m3 = _4_m15._m4._m1._m3;
            _883._m4._m1._m4 = _4_m15._m4._m1._m4;
            _883._m4._m1._m5 = _4_m15._m4._m1._m5;
            _883._m4._m1._m6 = _4_m15._m4._m1._m6;
            _883._m4._m1._m7 = _4_m15._m4._m1._m7;
            _883._m4._m2 = _4_m15._m4._m2;
            _883._m4._m3 = _4_m15._m4._m3;
            _883._m4._m4 = _4_m15._m4._m4;
            _883._m4._m5 = _4_m15._m4._m5;
            _883._m4._m6 = _4_m15._m4._m6;
            _883._m4._m7 = _4_m15._m4._m7;
            _883._m4._m8 = _4_m15._m4._m8;
            _883._m4._m9 = _4_m15._m4._m9;
            if (configure_hdr) {
                // Retain the native toe and linear fraction; rebuild the shoulder for the user peak.
                bool native_hdr_valid = _883._m4._m1._m0 > 0.0f
                    && _883._m4._m1._m3 > _883._m4._m1._m0
                    && _883._m4._m7 > 0.0f;
                float toe = native_hdr_valid ? _883._m4._m1._m0 : 0.22f;
                float linear_fraction = native_hdr_valid
                    ? saturate((_883._m4._m1._m2 - toe) / (_883._m4._m1._m3 - toe)) : 0.4f;
                if (!native_hdr_valid) {
                    _883._m4._m0 = 0;
                    _883._m4._m1._m1 = 1.33f;
                    _883._m4._m4 = 0.5f;
                    _883._m4._m5 = 0.5f;
                    _883._m4._m6 = 1.0f;
                    _883._m4._m7 = 1.0f;
                }
                _883._m0 = 6;
                // Account for native output scaling/gamma before the final nits conversion.
                float peak = pow(max(GetSceneToneMapPeak(), 0.0001f), rcp(max(_4_m10, 0.0001f)))
                    / _883._m4._m7;
                toe = min(toe, peak * 0.5f);
                _883._m4._m1._m0 = toe;
                _883._m4._m1._m2 = lerp(toe, peak, min(linear_fraction, 0.95f));
                _883._m4._m1._m3 = peak;
                _883._m4._m2 = peak * 80.0f;
            }
            float3 _1161;
            switch (_883._m0)
            {
                case 1:
                {
                    precise float _519 = 256.0f * 65536.0f;
                    precise float _520 = 1.0f / _519;
                    float _1148 = min(max(max(max(_876.x, _876.y), _876.z), _520), _883._m1._m2);
                    precise float3 _521 = _876 / _1148.xxx;
                    float _1151 = pow(_1148, _883._m1._m0.x);
                    precise float _522 = pow(_1151, _883._m1._m0.y) * _883._m1._m0.z;
                    precise float _523 = _522 + _883._m1._m0.w;
                    precise float _524 = _1151 / _523;
                    precise float3 _525 = pow(lerp(pow(_521, _883._m1._m1), 1.0f.xxx, pow(_524.xxx, _883._m1._m3)), _883._m1._m4) * _524;
                    _1161 = _525;
                    break;
                }
                case 2:
                {
                    float _1105 = log2(0.00017578000552020967006683349609375f);
                    float _1106 = log2(16.2917003631591796875f);
                    float3 _1108 = _1105.xxx;
                    precise float3 _483 = clamp(log2(mul(float3x3(float3(0.842479050159454345703125f, 0.0423282422125339508056640625f, 0.0423756539821624755859375f), float3(0.0784336030483245849609375f, 0.87846863269805908203125f, 0.0784336030483245849609375f), float3(0.079223744571208953857421875f, 0.07916612923145294189453125f, 0.8791429996490478515625f)), _876)), _1108, _1106.xxx) - _1108;
                    precise float _484 = _1106 - _1105;
                    precise float3 _485 = _483 / _484.xxx;
                    precise float3 _486 = _485 * _485;
                    precise float3 _487 = _486 * _486;
                    precise float3 _488 = _487 * 15.5f;
                    precise float3 _489 = _488 * _486;
                    precise float3 _490 = _487 * 40.1399993896484375f;
                    precise float3 _491 = _490 * _485;
                    precise float3 _492 = _489 - _491;
                    precise float3 _493 = _487 * 31.95999908447265625f;
                    precise float3 _494 = _492 + _493;
                    precise float3 _495 = _486 * 6.868000030517578125f;
                    precise float3 _496 = _495 * _485;
                    precise float3 _497 = _494 - _496;
                    precise float3 _498 = _486 * 0.4298000037670135498046875f;
                    precise float3 _499 = _497 + _498;
                    precise float3 _500 = _485 * 0.119099996984004974365234375f;
                    precise float3 _501 = _499 + _500;
                    precise float3 _502 = _501 - 0.002319999970495700836181640625f.xxx;
                    precise float3 _504 = _502 * 1.0f.xxx;
                    precise float3 _505 = _504 + 0.0f.xxx;
                    float3 _1113 = dot(_502, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)).xxx;
                    precise float3 _506 = pow(_505, 1.14999997615814208984375f.xxx) - _1113;
                    precise float3 _507 = _506 * 1.2000000476837158203125f;
                    precise float3 _508 = _1113 + _507;
                    precise float3 _509 = mul(float3x3(float3(1.19687902927398681640625f, -0.0528968535363674163818359375f, -0.0529716350138187408447265625f), float3(-0.0980208814144134521484375f, 1.1519031524658203125f, -0.098043449223041534423828125f), float3(-0.099029742181301116943359375f, -0.098961174488067626953125f, 1.1510736942291259765625f)), _508);
                    float _1114 = _509.x;
                    float _1122;
                    do
                    {
                        if (_1114 <= 0.040449999272823333740234375f)
                        {
                            precise float _512 = _1114 / 12.9200000762939453125f;
                            _1122 = _512;
                            break;
                        }
                        else
                        {
                            precise float _510 = _1114 + 0.054999999701976776123046875f;
                            precise float _511 = _510 / 1.05499994754791259765625f;
                            _1122 = pow(_511, 2.400000095367431640625f);
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float _1123 = _509.y;
                    float _1131;
                    do
                    {
                        if (_1123 <= 0.040449999272823333740234375f)
                        {
                            precise float _515 = _1123 / 12.9200000762939453125f;
                            _1131 = _515;
                            break;
                        }
                        else
                        {
                            precise float _513 = _1123 + 0.054999999701976776123046875f;
                            precise float _514 = _513 / 1.05499994754791259765625f;
                            _1131 = pow(_514, 2.400000095367431640625f);
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float _1132 = _509.z;
                    float _1140;
                    do
                    {
                        if (_1132 <= 0.040449999272823333740234375f)
                        {
                            precise float _518 = _1132 / 12.9200000762939453125f;
                            _1140 = _518;
                            break;
                        }
                        else
                        {
                            precise float _516 = _1132 + 0.054999999701976776123046875f;
                            precise float _517 = _516 / 1.05499994754791259765625f;
                            _1140 = pow(_517, 2.400000095367431640625f);
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    _1161 = float3(_1122, _1131, _1140);
                    break;
                }
                case 3:
                {
                    precise float3 _472 = mul(float3x3(float3(0.59719002246856689453125f, 0.354579985141754150390625f, 0.048229999840259552001953125f), float3(0.075999997556209564208984375f, 0.908339977264404296875f, 0.0156599991023540496826171875f), float3(0.0284000001847743988037109375f, 0.13382999598979949951171875f, 0.837769985198974609375f)), _876);
                    precise float3 _474 = _472 + 0.02457859925925731658935546875f.xxx;
                    precise float3 _475 = _472 * _474;
                    precise float3 _476 = _475 - 9.0537003416102379560470581054688e-05f.xxx;
                    precise float3 _477 = _472 * 0.98372900485992431640625f;
                    precise float3 _478 = _477 + 0.4329510033130645751953125f.xxx;
                    precise float3 _479 = _472 * _478;
                    precise float3 _480 = _479 + 0.23808099329471588134765625f.xxx;
                    precise float3 _481 = _476 / _480;
                    _1161 = clamp(mul(float3x3(float3(1.60475003719329833984375f, -0.5310800075531005859375f, -0.0736699998378753662109375f), float3(-0.10208000242710113525390625f, 1.108129978179931640625f, -0.00604999996721744537353515625f), float3(-0.00326999998651444911956787109375f, -0.07276000082492828369140625f, 1.0760200023651123046875f)), _481), 0.0f.xxx, 1.0f.xxx);
                    break;
                }
                case 4:
                {
                    precise float3 _451 = _876 * _883._m2._m1;
                    precise float _452 = _883._m2._m3 * _883._m2._m2;
                    float3 _1098 = _452.xxx;
                    precise float3 _453 = _451 + _1098;
                    precise float3 _454 = _876 * _453;
                    precise float _455 = _883._m2._m4 * 0.00999999977648258209228515625f;
                    float3 _1099 = _455.xxx;
                    precise float3 _456 = _454 + _1099;
                    float3 _1100 = _883._m2._m2.xxx;
                    precise float3 _457 = _451 + _1100;
                    precise float3 _458 = _876 * _457;
                    precise float _459 = _883._m2._m4 * 0.300000011920928955078125f;
                    float3 _1101 = _459.xxx;
                    precise float3 _460 = _458 + _1101;
                    precise float3 _461 = _456 / _460;
                    precise float3 _462 = _461 - 0.0333333313465118408203125f.xxx;
                    float3 _1102 = _883._m2._m0.xxx;
                    precise float3 _463 = _1102 * _883._m2._m1;
                    precise float3 _464 = _463 + _1098;
                    precise float3 _465 = _1102 * _464;
                    precise float3 _466 = _465 + _1099;
                    precise float3 _467 = _463 + _1100;
                    precise float3 _468 = _1102 * _467;
                    precise float3 _469 = _468 + _1101;
                    precise float3 _470 = _466 / _469;
                    precise float3 _471 = _470 - 0.0333333313465118408203125f.xxx;
                    precise float3 _450 = _462 / _471;
                    _1161 = clamp(_450, 0.0f.xxx, 1.0f.xxx);
                    break;
                }
                case 5:
                {
                    precise float _416 = dot(_876, float3(0.2125000059604644775390625f, 0.7153999805450439453125f, 0.07209999859333038330078125f)) * _883._m3._m0;
                    precise float3 _419 = _876 * _883._m2._m1;
                    precise float _420 = _883._m2._m3 * _883._m2._m2;
                    float3 _1089 = _420.xxx;
                    precise float3 _421 = _419 + _1089;
                    precise float3 _422 = _876 * _421;
                    precise float _423 = _883._m2._m4 * 0.00999999977648258209228515625f;
                    float3 _1090 = _423.xxx;
                    precise float3 _424 = _422 + _1090;
                    float3 _1091 = _883._m2._m2.xxx;
                    precise float3 _425 = _419 + _1091;
                    precise float3 _426 = _876 * _425;
                    precise float _427 = _883._m2._m4 * 0.300000011920928955078125f;
                    float3 _1092 = _427.xxx;
                    precise float3 _428 = _426 + _1092;
                    precise float3 _429 = _424 / _428;
                    precise float3 _430 = _429 - 0.0333333313465118408203125f.xxx;
                    float3 _1093 = _883._m2._m0.xxx;
                    precise float3 _431 = _1093 * _883._m2._m1;
                    precise float3 _432 = _431 + _1089;
                    precise float3 _433 = _1093 * _432;
                    precise float3 _434 = _433 + _1090;
                    precise float3 _435 = _431 + _1091;
                    precise float3 _436 = _1093 * _435;
                    precise float3 _437 = _436 + _1092;
                    precise float3 _438 = _434 / _437;
                    precise float3 _439 = _438 - 0.0333333313465118408203125f.xxx;
                    precise float3 _418 = _430 / _439;
                    precise float3 _440 = mul(float3x3(float3(0.59719002246856689453125f, 0.354579985141754150390625f, 0.048229999840259552001953125f), float3(0.075999997556209564208984375f, 0.908339977264404296875f, 0.0156599991023540496826171875f), float3(0.0284000001847743988037109375f, 0.13382999598979949951171875f, 0.837769985198974609375f)), _876);
                    precise float3 _442 = _440 + 0.02457859925925731658935546875f.xxx;
                    precise float3 _443 = _440 * _442;
                    precise float3 _444 = _443 - 9.0537003416102379560470581054688e-05f.xxx;
                    precise float3 _445 = _440 * 0.98372900485992431640625f;
                    precise float3 _446 = _445 + 0.4329510033130645751953125f.xxx;
                    precise float3 _447 = _440 * _446;
                    precise float3 _448 = _447 + 0.23808099329471588134765625f.xxx;
                    precise float3 _449 = _444 / _448;
                    _1161 = lerp(clamp(_418, 0.0f.xxx, 1.0f.xxx), clamp(mul(float3x3(float3(1.60475003719329833984375f, -0.5310800075531005859375f, -0.0736699998378753662109375f), float3(-0.10208000242710113525390625f, 1.108129978179931640625f, -0.00604999996721744537353515625f), float3(-0.00326999998651444911956787109375f, -0.07276000082492828369140625f, 1.0760200023651123046875f)), _449), 0.0f.xxx, 1.0f.xxx), clamp(_416, 0.0f, 1.0f).xxx);
                    break;
                }
                case 6:
                {
                    bool _922;
                    precise float _82 = _883._m4._m2 / 80.0f;
                    float3 _945;
                    do
                    {
                        _922 = _883._m4._m0 == 0;
                        if (_922)
                        {
                            precise float _116 = _82 * 1688.0f;
                            precise float _117 = _82 * 2146.0f;
                            precise float _118 = _116 + _117;
                            precise float _119 = _82 * 262.0f;
                            precise float _120 = _118 + _119;
                            precise float _121 = _120 / 4096.0f;
                            precise float _122 = _82 * 683.0f;
                            precise float _123 = _82 * 2951.0f;
                            precise float _124 = _122 + _123;
                            precise float _125 = _82 * 462.0f;
                            precise float _126 = _124 + _125;
                            precise float _127 = _126 / 4096.0f;
                            precise float _128 = _82 * 99.0f;
                            precise float _129 = _82 * 309.0f;
                            precise float _130 = _128 + _129;
                            precise float _131 = _82 * 3688.0f;
                            precise float _132 = _130 + _131;
                            precise float _133 = _132 / 4096.0f;
                            precise float _138 = 80.0f / 10000.0f;
                            precise float3 _139 = float3(_121, _127, _133) * _138;
                            precise float _140 = 2523.0f / 4096.0f;
                            precise float _141 = _140 * 128.0f;
                            precise float _142 = _141 * 1.0f;
                            float3 _939 = pow(abs(_139), 0.1593017578125f.xxx);
                            precise float3 _143 = _939 * 18.8515625f;
                            precise float3 _144 = 0.8359375f.xxx + _143;
                            precise float3 _145 = _939 * 18.6875f;
                            precise float3 _146 = 1.0f.xxx + _145;
                            precise float3 _147 = _144 / _146;
                            float3 _941 = pow(_147, _142.xxx);
                            precise float _134 = 2048.0f * _941.x;
                            precise float _135 = 2048.0f * _941.y;
                            precise float _136 = _134 + _135;
                            precise float _137 = _136 / 4096.0f;
                            _945 = float3(_137, _809, _809);
                            break;
                        }
                        else
                        {
                            if (_883._m4._m0 == 1)
                            {
                                precise float _83 = _82 * 0.530004024505615234375f;
                                precise float _84 = _82 * 0.355704009532928466796875f;
                                precise float _85 = _83 + _84;
                                precise float _86 = _82 * 0.0860899984836578369140625f;
                                precise float _87 = _85 + _86;
                                precise float _88 = _82 * 0.289388000965118408203125f;
                                precise float _89 = _82 * 0.525394976139068603515625f;
                                precise float _90 = _88 + _89;
                                precise float _91 = _82 * 0.15748099982738494873046875f;
                                precise float _92 = _90 + _91;
                                precise float _93 = _82 * 0.091098003089427947998046875f;
                                precise float _94 = _82 * 0.14758799970149993896484375f;
                                precise float _95 = _93 + _94;
                                precise float _96 = _82 * 0.73423397541046142578125f;
                                precise float _97 = _95 + _96;
                                precise float _106 = 80.0f / 10000.0f;
                                precise float3 _107 = float3(_87, _92, _97) * _106;
                                precise float _108 = 2523.0f / 4096.0f;
                                precise float _109 = _108 * 128.0f;
                                precise float _110 = _109 * 1.7000000476837158203125f;
                                float3 _931 = pow(abs(_107), 0.1593017578125f.xxx);
                                precise float3 _111 = _931 * 18.8515625f;
                                precise float3 _112 = 0.8359375f.xxx + _111;
                                precise float3 _113 = _931 * 18.6875f;
                                precise float3 _114 = 1.0f.xxx + _113;
                                precise float3 _115 = _112 / _114;
                                float3 _933 = pow(_115, _110.xxx);
                                precise float _98 = 0.5f * _933.x;
                                precise float _99 = 0.5f * _933.y;
                                precise float _100 = _98 + _99;
                                precise float _101 = 0.439999997615814208984375f * _100;
                                precise float _102 = 0.560000002384185791015625f * _100;
                                precise float _103 = 1.0f - _102;
                                precise float _104 = _101 / _103;
                                precise float _105 = _104 - 1.6295499671858948431690805591643e-11f;
                                _945 = float3(_105, _809, _809);
                                break;
                            }
                        }
                        _945 = 0.0f.xxx;
                        break;
                    } while(false);
                    float3 _979;
                    do
                    {
                        if (_922)
                        {
                            precise float _191 = _876.x * 1688.0f;
                            precise float _192 = _876.y * 2146.0f;
                            precise float _193 = _191 + _192;
                            precise float _194 = _876.z * 262.0f;
                            precise float _195 = _193 + _194;
                            precise float _196 = _195 / 4096.0f;
                            precise float _197 = _876.x * 683.0f;
                            precise float _198 = _876.y * 2951.0f;
                            precise float _199 = _197 + _198;
                            precise float _200 = _876.z * 462.0f;
                            precise float _201 = _199 + _200;
                            precise float _202 = _201 / 4096.0f;
                            precise float _203 = _876.x * 99.0f;
                            precise float _204 = _876.y * 309.0f;
                            precise float _205 = _203 + _204;
                            precise float _206 = _876.z * 3688.0f;
                            precise float _207 = _205 + _206;
                            precise float _208 = _207 / 4096.0f;
                            precise float _225 = 80.0f / 10000.0f;
                            precise float3 _226 = float3(_196, _202, _208) * _225;
                            precise float _227 = 2523.0f / 4096.0f;
                            precise float _228 = _227 * 128.0f;
                            precise float _229 = _228 * 1.0f;
                            float3 _972 = pow(abs(_226), 0.1593017578125f.xxx);
                            precise float3 _230 = _972 * 18.8515625f;
                            precise float3 _231 = 0.8359375f.xxx + _230;
                            precise float3 _232 = _972 * 18.6875f;
                            precise float3 _233 = 1.0f.xxx + _232;
                            precise float3 _234 = _231 / _233;
                            float3 _974 = pow(_234, _229.xxx);
                            float _975 = _974.x;
                            precise float _209 = 2048.0f * _975;
                            float _976 = _974.y;
                            precise float _210 = 2048.0f * _976;
                            precise float _211 = _209 + _210;
                            precise float _212 = _211 / 4096.0f;
                            precise float _213 = 6610.0f * _975;
                            precise float _214 = 13613.0f * _976;
                            precise float _215 = _213 - _214;
                            float _977 = _974.z;
                            precise float _216 = 7003.0f * _977;
                            precise float _217 = _215 + _216;
                            precise float _218 = _217 / 4096.0f;
                            precise float _219 = 17933.0f * _975;
                            precise float _220 = 17390.0f * _976;
                            precise float _221 = _219 - _220;
                            precise float _222 = 543.0f * _977;
                            precise float _223 = _221 - _222;
                            precise float _224 = _223 / 4096.0f;
                            _979 = float3(_212, _218, _224);
                            break;
                        }
                        else
                        {
                            if (_883._m4._m0 == 1)
                            {
                                precise float _148 = _876.x * 0.530004024505615234375f;
                                precise float _149 = _876.y * 0.355704009532928466796875f;
                                precise float _150 = _148 + _149;
                                precise float _151 = _876.z * 0.0860899984836578369140625f;
                                precise float _152 = _150 + _151;
                                precise float _153 = _876.x * 0.289388000965118408203125f;
                                precise float _154 = _876.y * 0.525394976139068603515625f;
                                precise float _155 = _153 + _154;
                                precise float _156 = _876.z * 0.15748099982738494873046875f;
                                precise float _157 = _155 + _156;
                                precise float _158 = _876.x * 0.091098003089427947998046875f;
                                precise float _159 = _876.y * 0.14758799970149993896484375f;
                                precise float _160 = _158 + _159;
                                precise float _161 = _876.z * 0.73423397541046142578125f;
                                precise float _162 = _160 + _161;
                                precise float _181 = 80.0f / 10000.0f;
                                precise float3 _182 = float3(_152, _157, _162) * _181;
                                precise float _183 = 2523.0f / 4096.0f;
                                precise float _184 = _183 * 128.0f;
                                precise float _185 = _184 * 1.7000000476837158203125f;
                                float3 _960 = pow(abs(_182), 0.1593017578125f.xxx);
                                precise float3 _186 = _960 * 18.8515625f;
                                precise float3 _187 = 0.8359375f.xxx + _186;
                                precise float3 _188 = _960 * 18.6875f;
                                precise float3 _189 = 1.0f.xxx + _188;
                                precise float3 _190 = _187 / _189;
                                float3 _962 = pow(_190, _185.xxx);
                                float _963 = _962.x;
                                precise float _163 = 0.5f * _963;
                                float _964 = _962.y;
                                precise float _164 = 0.5f * _964;
                                precise float _165 = _163 + _164;
                                precise float _166 = 0.439999997615814208984375f * _165;
                                precise float _167 = 0.560000002384185791015625f * _165;
                                precise float _168 = 1.0f - _167;
                                precise float _169 = _166 / _168;
                                precise float _170 = _169 - 1.6295499671858948431690805591643e-11f;
                                precise float _171 = 3.5239999294281005859375f * _963;
                                precise float _172 = 4.066708087921142578125f * _964;
                                precise float _173 = _171 - _172;
                                float _965 = _962.z;
                                precise float _174 = 0.542707979679107666015625f * _965;
                                precise float _175 = _173 + _174;
                                precise float _176 = 0.199075996875762939453125f * _963;
                                precise float _177 = 1.09679901599884033203125f * _964;
                                precise float _178 = _176 + _177;
                                precise float _179 = 1.29587495326995849609375f * _965;
                                precise float _180 = _178 - _179;
                                _979 = float3(_170, _175, _180);
                                break;
                            }
                        }
                        _979 = 0.0f.xxx;
                        break;
                    } while(false);
                    float _993;
                    do
                    {
                        if (_876.x < 0.0f)
                        {
                            _993 = 0.0f;
                            break;
                        }
                        float _986 = smoothstep(0.0f, _883._m4._m1._m0, _876.x);
                        precise float _235 = 1.0f - _986;
                        precise float _236 = _876.x * _883._m4._m1._m5;
                        precise float _237 = _883._m4._m1._m4 * exp(_236);
                        precise float _238 = _883._m4._m1._m3 + _237;
                        if (configure_hdr) {
                            float shoulder_range = _883._m4._m1._m3 - _883._m4._m1._m2;
                            _238 = _883._m4._m1._m3 - shoulder_range
                                * exp(-max(_876.x - _883._m4._m1._m2, 0.0f) / shoulder_range);
                        }
                        if (_876.x < _883._m4._m1._m2)
                        {
                            precise float _239 = _876.x / _883._m4._m1._m0;
                            precise float _240 = _883._m4._m1._m0 * pow(_239, _883._m4._m1._m1);
                            precise float _241 = _235 * _240;
                            precise float _242 = _986 * _876.x;
                            precise float _243 = _241 + _242;
                            _993 = _243;
                            break;
                        }
                        else
                        {
                            _993 = _238;
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float _1007;
                    do
                    {
                        if (_876.y < 0.0f)
                        {
                            _1007 = 0.0f;
                            break;
                        }
                        float _1000 = smoothstep(0.0f, _883._m4._m1._m0, _876.y);
                        precise float _244 = 1.0f - _1000;
                        precise float _245 = _876.y * _883._m4._m1._m5;
                        precise float _246 = _883._m4._m1._m4 * exp(_245);
                        precise float _247 = _883._m4._m1._m3 + _246;
                        if (configure_hdr) {
                            float shoulder_range = _883._m4._m1._m3 - _883._m4._m1._m2;
                            _247 = _883._m4._m1._m3 - shoulder_range
                                * exp(-max(_876.y - _883._m4._m1._m2, 0.0f) / shoulder_range);
                        }
                        if (_876.y < _883._m4._m1._m2)
                        {
                            precise float _248 = _876.y / _883._m4._m1._m0;
                            precise float _249 = _883._m4._m1._m0 * pow(_248, _883._m4._m1._m1);
                            precise float _250 = _244 * _249;
                            precise float _251 = _1000 * _876.y;
                            precise float _252 = _250 + _251;
                            _1007 = _252;
                            break;
                        }
                        else
                        {
                            _1007 = _247;
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float _1021;
                    do
                    {
                        if (_876.z < 0.0f)
                        {
                            _1021 = 0.0f;
                            break;
                        }
                        float _1014 = smoothstep(0.0f, _883._m4._m1._m0, _876.z);
                        precise float _253 = 1.0f - _1014;
                        precise float _254 = _876.z * _883._m4._m1._m5;
                        precise float _255 = _883._m4._m1._m4 * exp(_254);
                        precise float _256 = _883._m4._m1._m3 + _255;
                        if (configure_hdr) {
                            float shoulder_range = _883._m4._m1._m3 - _883._m4._m1._m2;
                            _256 = _883._m4._m1._m3 - shoulder_range
                                * exp(-max(_876.z - _883._m4._m1._m2, 0.0f) / shoulder_range);
                        }
                        if (_876.z < _883._m4._m1._m2)
                        {
                            precise float _257 = _876.z / _883._m4._m1._m0;
                            precise float _258 = _883._m4._m1._m0 * pow(_257, _883._m4._m1._m1);
                            precise float _259 = _253 * _258;
                            precise float _260 = _1014 * _876.z;
                            precise float _261 = _259 + _260;
                            _1021 = _261;
                            break;
                        }
                        else
                        {
                            _1021 = _256;
                            break;
                        }
                        break; // unreachable workaround
                    } while(false);
                    float3 _1047;
                    do
                    {
                        if (_922)
                        {
                            precise float _295 = _993 * 1688.0f;
                            precise float _296 = _1007 * 2146.0f;
                            precise float _297 = _295 + _296;
                            precise float _298 = _1021 * 262.0f;
                            precise float _299 = _297 + _298;
                            precise float _300 = _299 / 4096.0f;
                            precise float _301 = _993 * 683.0f;
                            precise float _302 = _1007 * 2951.0f;
                            precise float _303 = _301 + _302;
                            precise float _304 = _1021 * 462.0f;
                            precise float _305 = _303 + _304;
                            precise float _306 = _305 / 4096.0f;
                            precise float _307 = _993 * 99.0f;
                            precise float _308 = _1007 * 309.0f;
                            precise float _309 = _307 + _308;
                            precise float _310 = _1021 * 3688.0f;
                            precise float _311 = _309 + _310;
                            precise float _312 = _311 / 4096.0f;
                            precise float _317 = 80.0f / 10000.0f;
                            precise float3 _318 = float3(_300, _306, _312) * _317;
                            precise float _319 = 2523.0f / 4096.0f;
                            precise float _320 = _319 * 128.0f;
                            precise float _321 = _320 * 1.0f;
                            float3 _1041 = pow(abs(_318), 0.1593017578125f.xxx);
                            precise float3 _322 = _1041 * 18.8515625f;
                            precise float3 _323 = 0.8359375f.xxx + _322;
                            precise float3 _324 = _1041 * 18.6875f;
                            precise float3 _325 = 1.0f.xxx + _324;
                            precise float3 _326 = _323 / _325;
                            float3 _1043 = pow(_326, _321.xxx);
                            precise float _313 = 2048.0f * _1043.x;
                            precise float _314 = 2048.0f * _1043.y;
                            precise float _315 = _313 + _314;
                            precise float _316 = _315 / 4096.0f;
                            _1047 = float3(_316, _809, _809);
                            break;
                        }
                        else
                        {
                            if (_883._m4._m0 == 1)
                            {
                                precise float _262 = _993 * 0.530004024505615234375f;
                                precise float _263 = _1007 * 0.355704009532928466796875f;
                                precise float _264 = _262 + _263;
                                precise float _265 = _1021 * 0.0860899984836578369140625f;
                                precise float _266 = _264 + _265;
                                precise float _267 = _993 * 0.289388000965118408203125f;
                                precise float _268 = _1007 * 0.525394976139068603515625f;
                                precise float _269 = _267 + _268;
                                precise float _270 = _1021 * 0.15748099982738494873046875f;
                                precise float _271 = _269 + _270;
                                precise float _272 = _993 * 0.091098003089427947998046875f;
                                precise float _273 = _1007 * 0.14758799970149993896484375f;
                                precise float _274 = _272 + _273;
                                precise float _275 = _1021 * 0.73423397541046142578125f;
                                precise float _276 = _274 + _275;
                                precise float _285 = 80.0f / 10000.0f;
                                precise float3 _286 = float3(_266, _271, _276) * _285;
                                precise float _287 = 2523.0f / 4096.0f;
                                precise float _288 = _287 * 128.0f;
                                precise float _289 = _288 * 1.7000000476837158203125f;
                                float3 _1033 = pow(abs(_286), 0.1593017578125f.xxx);
                                precise float3 _290 = _1033 * 18.8515625f;
                                precise float3 _291 = 0.8359375f.xxx + _290;
                                precise float3 _292 = _1033 * 18.6875f;
                                precise float3 _293 = 1.0f.xxx + _292;
                                precise float3 _294 = _291 / _293;
                                float3 _1035 = pow(_294, _289.xxx);
                                precise float _277 = 0.5f * _1035.x;
                                precise float _278 = 0.5f * _1035.y;
                                precise float _279 = _277 + _278;
                                precise float _280 = 0.439999997615814208984375f * _279;
                                precise float _281 = 0.560000002384185791015625f * _279;
                                precise float _282 = 1.0f - _281;
                                precise float _283 = _280 / _282;
                                precise float _284 = _283 - 1.6295499671858948431690805591643e-11f;
                                _1047 = float3(_284, _809, _809);
                                break;
                            }
                        }
                        _1047 = 0.0f.xxx;
                        break;
                    } while(false);
                    precise float _73 = _979.x / _945.x;
                    precise float _74 = 1.0f - smoothstep(_883._m4._m5, _883._m4._m6, _73);
                    precise float _75 = _979.y * _74;
                    precise float _76 = _979.z * _74;
                    float3 _1084;
                    do
                    {
                        if (_922)
                        {
                            precise float _378 = 0.00860903970897197723388671875f * _75;
                            precise float _379 = _1047.x + _378;
                            precise float _380 = 0.11102999746799468994140625f * _76;
                            precise float _381 = _379 + _380;
                            precise float _382 = _1047.x - _378;
                            precise float _383 = _382 - _380;
                            precise float _384 = 0.560030996799468994140625f * _75;
                            precise float _385 = _1047.x + _384;
                            precise float _386 = 0.3206270039081573486328125f * _76;
                            precise float _387 = _385 - _386;
                            precise float _405 = 2523.0f / 4096.0f;
                            precise float _406 = _405 * 128.0f;
                            precise float _407 = _406 * 1.0f;
                            precise float _408 = 1.0f / _407;
                            float3 _1073 = pow(float3(_381, _383, _387), _408.xxx);
                            precise float3 _409 = _1073 - 0.8359375f.xxx;
                            precise float3 _410 = _1073 * 18.6875f;
                            precise float3 _411 = 18.8515625f.xxx - _410;
                            precise float3 _412 = max(_409, 0.0f.xxx) / _411;
                            precise float _413 = 1.0f / 0.1593017578125f;
                            precise float3 _414 = pow(_412, _413.xxx) * 10000.0f;
                            precise float3 _415 = _414 / 80.0f.xxx;
                            precise float _388 = 3.4366099834442138671875f * _415.x;
                            precise float _389 = 2.5064499378204345703125f * _415.y;
                            precise float _390 = _388 - _389;
                            precise float _391 = 0.069845400750637054443359375f * _415.z;
                            precise float _392 = _390 + _391;
                            precise float _394 = (-0.79132997989654541015625f) * _415.x;
                            precise float _395 = 1.98360002040863037109375f * _415.y;
                            precise float _396 = _394 + _395;
                            precise float _397 = 0.1922709941864013671875f * _415.z;
                            precise float _398 = _396 - _397;
                            precise float _400 = (-0.0259498991072177886962890625f) * _415.x;
                            precise float _401 = 0.0989136993885040283203125f * _415.y;
                            precise float _402 = _400 - _401;
                            precise float _403 = 1.1248600482940673828125f * _415.z;
                            precise float _404 = _402 + _403;
                            _1084 = float3(max(_392, 0.0f), max(_398, 0.0f), max(_404, 0.0f));
                            break;
                        }
                        else
                        {
                            if (_883._m4._m0 == 1)
                            {
                                precise float _327 = _1047.x + 1.6295499671858948431690805591643e-11f;
                                precise float _328 = 0.560000002384185791015625f * _327;
                                precise float _329 = 0.439999997615814208984375f + _328;
                                precise float _330 = _327 / _329;
                                precise float _331 = _75 * 0.13860504329204559326171875f;
                                precise float _332 = _330 + _331;
                                precise float _333 = _76 * 0.058047316968441009521484375f;
                                precise float _334 = _332 + _333;
                                precise float _336 = _75 * (-0.13860504329204559326171875f);
                                precise float _337 = _330 + _336;
                                precise float _339 = _76 * (-0.058047316968441009521484375f);
                                precise float _340 = _337 + _339;
                                precise float _342 = _75 * (-0.096019245684146881103515625f);
                                precise float _343 = _330 + _342;
                                precise float _345 = _76 * (-0.81189191341400146484375f);
                                precise float _346 = _343 + _345;
                                precise float _367 = 2523.0f / 4096.0f;
                                precise float _368 = _367 * 128.0f;
                                precise float _369 = _368 * 1.7000000476837158203125f;
                                precise float _370 = 1.0f / _369;
                                float3 _1063 = pow(float3(_334, _340, _346), _370.xxx);
                                precise float3 _371 = _1063 - 0.8359375f.xxx;
                                precise float3 _372 = _1063 * 18.6875f;
                                precise float3 _373 = 18.8515625f.xxx - _372;
                                precise float3 _374 = max(_371, 0.0f.xxx) / _373;
                                precise float _375 = 1.0f / 0.1593017578125f;
                                precise float3 _376 = pow(_374, _375.xxx) * 10000.0f;
                                precise float3 _377 = _376 / 80.0f.xxx;
                                precise float _347 = _377.x * 2.9906690120697021484375f;
                                precise float _349 = _377.y * (-2.0497419834136962890625f);
                                precise float _350 = _347 + _349;
                                precise float _351 = _377.z * 0.088977001607418060302734375f;
                                precise float _352 = _350 + _351;
                                precise float _354 = _377.x * (-1.63452494144439697265625f);
                                precise float _355 = _377.y * 3.14562702178955078125f;
                                precise float _356 = _354 + _355;
                                precise float _358 = _377.z * (-0.48303699493408203125f);
                                precise float _359 = _356 + _358;
                                precise float _361 = _377.x * (-0.0425049997866153717041015625f);
                                precise float _363 = _377.y * (-0.3779830038547515869140625f);
                                precise float _364 = _361 + _363;
                                precise float _365 = _377.z * 1.4480190277099609375f;
                                precise float _366 = _364 + _365;
                                _1084 = float3(_352, _359, _366);
                                break;
                            }
                        }
                        _1084 = 0.0f.xxx;
                        break;
                    } while(false);
                    precise float _77 = 1.0f - _883._m4._m4;
                    precise float3 _78 = float3(_993, _1007, _1021) * _77;
                    precise float3 _79 = _1084 * _883._m4._m4;
                    precise float3 _80 = _78 + _79;
                    precise float3 _81 = min(_80, _82.xxx) * _883._m4._m7;
                    _1161 = _81;
                    break;
                }
                default:
                {
                    _1161 = _876;
                    break;
                }
            }
            _1162 = _1161;
        }
        else
        {
            _1162 = _876;
        }
    return _1162;
}

float EvaluateVanillaNeutral(float x) {
    return renodx::color::y::from::BT2020(pow(max(ApplyVanillaToneMap(x.xxx), 0.0f), _4_m10.xxx));
}

groupshared float2 calibration_interval;
groupshared uint calibration_valid;
groupshared uint calibration_upper_index;
groupshared float calibration_slope_samples[2];

// All 64 lanes must participate before bounds checks: four rounds solve a 24-level bisection.
float2 CalculateVanillaBaseline(uint lane) {
    if (RENODX_TONE_MAP_TYPE == 0.0f && !HasVanillaUserGrade()) return float2(0.18f, 1.0f);
    if (lane == 0u) {
        float high = 1.0f;
        float upper = EvaluateVanillaNeutral(high);
        [loop] for (uint i = 0; i < 12 && upper < 0.18f; ++i) {
            high *= 2.0f;
            upper = EvaluateVanillaNeutral(high);
        }
        calibration_interval = float2(0.000001f, high);
        calibration_valid = isfinite(upper) && upper >= 0.18f && EvaluateVanillaNeutral(0.000001f) < 0.18f;
    }
    GroupMemoryBarrierWithGroupSync();
    if (calibration_valid == 0u) return float2(0.18f, 1.0f);
    [loop] for (uint round = 0u; round < 4u; ++round) {
        float2 interval = calibration_interval;
        [unroll] for (int bit = 5; bit >= 0; --bit) {
            precise float middle = (interval.x + interval.y) * 0.5f;
            if ((lane & (1u << bit)) != 0u) interval.x = middle;
            else interval.y = middle;
        }
        if (lane == 0u) calibration_upper_index = 63u;
        GroupMemoryBarrierWithGroupSync();
        // The final upper bound was already proven to bracket the target.
        if (lane != 63u && EvaluateVanillaNeutral(interval.y) >= 0.18f)
            InterlockedMin(calibration_upper_index, lane);
        GroupMemoryBarrierWithGroupSync();
        if (lane == calibration_upper_index) calibration_interval = interval;
        GroupMemoryBarrierWithGroupSync();
    }
    float anchor = (calibration_interval.x + calibration_interval.y) * 0.5f;
    float step_size = anchor * 0.005f;
    if (lane < 2u) {
        calibration_slope_samples[lane] = EvaluateVanillaNeutral(lane == 0u ? anchor - step_size : anchor + step_size);
    }
    GroupMemoryBarrierWithGroupSync();
    float slope = (calibration_slope_samples[1] - calibration_slope_samples[0]) / (2.0f * step_size);
    float cone = anchor * slope / 0.18f;
    return isfinite(cone) && cone > 0.0f ? float2(anchor, cone) : float2(0.18f, 1.0f);
}

// Use the same mapping for graded and ungraded LUT endpoints.
float3 ApplyConfiguredToneMap(float3 source_bt2020, float2 baseline) {
    float3 mapped;
    if (RENODX_TONE_MAP_TYPE == 0.0f) {
        float3 native_color = ApplyVanillaToneMap(ApplyVanillaUserGrade(source_bt2020, baseline.x), true);
        // Preserve native gamut/gamma order; return linear BT.709.
        if ((_4_m1 & 4096u) != 0u)
            mapped = pow(max(renodx::color::bt709::from::BT2020(native_color), 0.0f), _4_m10.xxx);
        else mapped = renodx::color::bt709::from::BT2020(pow(max(native_color, 0.0f), _4_m10.xxx));
    } else {
        mapped = ApplyPsychoV31(source_bt2020, baseline);
    }
    if (RENODX_TONE_MAP_HUE_SHIFT != 0.0f || RENODX_PER_CHANNEL_BLOWOUT_RESTORATION != 0.0f) {
        // This reference shoulder is independent of native midgray calibration.
        float3 reference = renodx::color::bt709::from::AP1(renodx::tonemap::ReinhardPiecewise(
            renodx::color::ap1::from::BT709(mapped), 2.0f, 0.18f));
        mapped = CorrectHueAndPurityMBGated(mapped,
            reference,
            RENODX_TONE_MAP_HUE_SHIFT, 0.5f, 1.0f,
            RENODX_PER_CHANNEL_BLOWOUT_RESTORATION, 1.0f);
    }
    return mapped;
}

#endif
