float3 ScaleUIPremultiplied(float3 color, float alpha, bool linear_input = false) {
  if (alpha <= 0.0f) return color;

  float3 straight_color = color / alpha;
  if (!linear_input) straight_color = renodx::color::srgb::DecodeSafe(straight_color);

  if (RENODX_SWAP_CHAIN_GAMMA_CORRECTION == renodx::draw::GAMMA_CORRECTION_GAMMA_2_2) {
    straight_color = renodx::color::correct::GammaSafe(straight_color, false, 2.2f);
  }

  straight_color *= RENODX_GRAPHICS_WHITE_NITS / RENODX_DIFFUSE_WHITE_NITS;
  return (linear_input ? straight_color : renodx::color::srgb::EncodeSafe(straight_color)) * alpha;
}
