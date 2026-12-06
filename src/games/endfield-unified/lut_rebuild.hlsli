#include "lut_transform.hlsli"
#ifdef __SLANG__
[[vk::binding(0, 0)]] Texture2D<float4> cached_grade : register(t0);
[[vk::binding(1, 0)]] RWTexture2D<float4> finished_lut : register(u0);
#else
Texture2D<float4> cached_grade : register(t0);
RWTexture2D<float4> finished_lut : register(u0);
#endif

[numthreads(8, 8, 1)]
void main(uint3 pixel : SV_DispatchThreadID) {
  uint width, height;
  finished_lut.GetDimensions(width, height);
  if (pixel.x >= width || pixel.y >= height) return;
  finished_lut[pixel.xy] = EndfieldFinishLut(cached_grade.Load(int3(pixel.xy, 0)).rgb);
}
