[[vk::binding(1, 0)]] Texture2D<float> input_ao;
[[vk::binding(0, 0)]] [[vk::image_format("r8")]] RWTexture2D<unorm float> output_ao;
[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
  uint w, h; output_ao.GetDimensions(w, h);
  if (all(id.xy < uint2(w, h))) output_ao[id.xy] = input_ao.Load(int3(id.xy, 0));
}
