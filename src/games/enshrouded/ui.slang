float3 ScaleUIPremultiplied(float3 color, float alpha) {
  float ui_scale = RENODX_GRAPHICS_WHITE_NITS / RENODX_DIFFUSE_WHITE_NITS;
  if (ui_scale == 1.0f || alpha <= 0.0f) return color;

  float3 straight_color = color / alpha;
  straight_color = renodx::color::srgb::DecodeSafe(straight_color) * ui_scale;
  return renodx::color::srgb::EncodeSafe(straight_color) * alpha;
}
