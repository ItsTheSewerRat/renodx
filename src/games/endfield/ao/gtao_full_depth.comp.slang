// Native EC406FCE depth linearization and radius-weighted mip reduction,
// evaluated at scene resolution. Edge lanes participate in every group barrier.
[[vk::binding(0, 1)]] cbuffer Camera { float4 camera[3]; }
[[vk::binding(1, 1)]] cbuffer AO { float4 ao[5]; }
[[vk::binding(5, 0)]] Texture2D<float> scene_depth;
[[vk::binding(0, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> mip0;
[[vk::binding(1, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> mip1;
[[vk::binding(2, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> mip2;
[[vk::binding(3, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> mip3;
[[vk::binding(4, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> mip4;
groupshared float tile[8][8];
float Reduce(float4 d) {
  float radius = 0.75f * ao[0].x * ao[0].y;
  float falloff = max(ao[0].z * radius, 1e-6f);
  float farthest = max(max(d.x, d.y), max(d.z, d.w));
  float4 weights = saturate((farthest - d) * (-1.0f / falloff) + radius * (1.0f - ao[0].z) / falloff + 1.0f);
  return dot(weights, d) / max(dot(weights, 1.0f.xxxx), 1e-6f);
}
[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID, uint3 lane : SV_GroupThreadID) {
  uint w, h; mip0.GetDimensions(w, h);
  uint2 p = id.xy * 2u;
  float4 d;
  [unroll] for (uint i = 0; i < 4; ++i) {
    uint2 q = p + uint2(i & 1u, i >> 1u);
    float z = scene_depth.Load(int3(min(q, uint2(w, h) - 1u), 0));
    d[i] = clamp(rcp(camera[2].z * z + camera[2].w), 0.0f, 3.402823466e+38f);
    if (all(q < uint2(w, h))) mip0[q] = d[i];
  }
  float reduced = Reduce(d);
  if (all(id.xy < uint2(w, h) / 2u)) mip1[id.xy] = reduced;
  tile[lane.x][lane.y] = reduced;
  GroupMemoryBarrierWithGroupSync();
  [unroll] for (uint step = 2u; step <= 8u; step *= 2u) {
    if (all(lane.xy % step == 0u)) {
      uint x = lane.x, y = lane.y, halfstep = step / 2u;
      reduced = Reduce(float4(tile[x][y], tile[x + halfstep][y], tile[x][y + halfstep], tile[x + halfstep][y + halfstep]));
      uint2 q = id.xy / step;
      if (all(q < uint2(w, h) / (step * 2u))) {
        if (step == 2u) mip2[q] = reduced;
        else if (step == 4u) mip3[q] = reduced;
        else mip4[q] = reduced;
      }
    }
    // All reads complete before lanes overwrite the shared values.
    GroupMemoryBarrierWithGroupSync();
    if (all(lane.xy % step == 0u)) tile[lane.x][lane.y] = reduced;
    GroupMemoryBarrierWithGroupSync();
  }
}
