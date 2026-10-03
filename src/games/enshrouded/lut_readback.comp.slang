[[vk::binding(0, 0)]] Texture3D<float4> source_lut;
[[vk::binding(1, 0)]] RWStructuredBuffer<uint2> captured_lut;

[numthreads(64, 1, 1)]
void main(uint3 id : SV_DispatchThreadID) {
  uint index = id.x;
  if (index >= 35937u) return;
  uint3 cell = uint3(index % 33u, (index / 33u) % 33u, index / 1089u);
  uint4 packed = f32tof16(source_lut.Load(int4(cell, 0)));
  captured_lut[index] = uint2(packed.x | (packed.y << 16u), packed.z | (packed.w << 16u));
}
