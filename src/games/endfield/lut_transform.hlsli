#ifndef ENDFIELD_LUT_TRANSFORM_HLSLI
#define ENDFIELD_LUT_TRANSFORM_HLSLI
#include "common.hlsl"

// Input is the game's graded AP1 value at the native tone-curve boundary.
float4 EndfieldFinishLut(float3 _497) {
#ifdef __SLANG__
  float3 _508 = clamp((_497 * ((_497 * 2.7850849628448486328125f) + 0.107772000133991241455078125f.xxx)) * clamp(1.0f.xxx / ((_497 * ((_497 * 2.9360449314117431640625f) + 0.887121975421905517578125f.xxx)) + 0.806888997554779052734375f.xxx), 9.9999997473787516355514526367188e-05f.xxx, 10000.0f.xxx), 0.0f.xxx, 1.0f.xxx);
#else
  float3 _508 = min(1.f.xxx, (_497 * (_497 * 2.78508496f + 0.107772f)) *
      max(1e-4f.xxx, 1.f / (_497 * (_497 * 2.93604493f + 0.887121975f) + 0.806888998f)));
#endif
  if (RENODX_TONE_MAP_TYPE >= 2.f) {
    _508 = renodx::color::ap1::from::BT709(
        ApplyPsychoVGrading(renodx::color::bt709::from::AP1(_497)));
  } else if (RENODX_TONE_MAP_TYPE != 0.f) {
    float3 renodx_per_channel = float3(ACESLikeScalar(_497.x), ACESLikeScalar(_497.y), ACESLikeScalar(_497.z));
    float renodx_luminance = renodx::color::y::from::BT709(_497);
    float3 renodx_luminance_color = renodx::color::correct::Luminance(_497, renodx_luminance, ACESLikeScalar(renodx_luminance));
    _508 = ApplyMBLowHueThenHighHueAndPurity(renodx_luminance_color, _497, renodx_per_channel);
  }
  // RenoDX code end
  // Preserve native saturation and conversion after the selected tone curve.
  float3 _512 = mul(float3x3(float3(1.70505154132843017578125f, -0.621790707111358642578125f, -0.083258680999279022216796875f), float3(-0.13025714457035064697265625f, 1.140802860260009765625f, -0.010548190213739871978759765625f), float3(-0.02400326915085315704345703125f, -0.128968775272369384765625f, 1.15297162532806396484375f)), lerp(dot(_508, float3(0.2722289860248565673828125f, 0.674081981182098388671875f, 0.0536894984543323516845703125f)).xxx, _508, 0.930000007152557373046875f.xxx));
  // RenoDX code start: preserve the existing feature control.
  /* Vanilla 0xE49A4F8C:
      return float4(clamp(lerp(_512, clamp(_512 / max(max(max(_512.x, _512.y), _512.z), 9.9999997473787516355514526367188e-06f).xxx, 0.0f.xxx, 1.0f.xxx), clamp((dot(_497, float3(0.2722289860248565673828125f, 0.674081981182098388671875f, 0.0536894984543323516845703125f)) - 0.5f) * 0.666666686534881591796875f, 0.0f, 1.0f).xxx), 0.0f.xxx, 1.0f.xxx), 1.0f);
  */
  if (RENODX_TONE_MAP_TYPE == 0.f) {
    return float4(clamp(lerp(_512, clamp(_512 / max(max(max(_512.x, _512.y), _512.z), 9.9999997473787516355514526367188e-06f).xxx, 0.0f.xxx, 1.0f.xxx), clamp((dot(_497, float3(0.2722289860248565673828125f, 0.674081981182098388671875f, 0.0536894984543323516845703125f)) - 0.5f) * 0.666666686534881591796875f, 0.0f, 1.0f).xxx), 0.0f.xxx, 1.0f.xxx), 1.0f);
  } else {
    return float4(_512, 1.f);
  }
  // RenoDX code end
}
#endif
