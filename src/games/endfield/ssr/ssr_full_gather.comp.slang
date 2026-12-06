// Full-resolution hit UVs already identify each pixel: no half-res parity offset.
[[vk::binding(1,0)]] Texture2D<float4> scene;
[[vk::binding(2,0)]] Texture2D<float2> hits;
[[vk::binding(3,0)]] SamplerState point_sampler;
[[vk::binding(4,0)]] SamplerState linear_sampler;
[[vk::binding(0,0)]] [[vk::image_format("r11f_g11f_b10f")]] RWTexture2D<float3> output_color;
[numthreads(8,8,1)] void main(uint3 id:SV_DispatchThreadID) {
 uint w,h; output_color.GetDimensions(w,h);
 if(any(id.xy>=uint2(w,h))) return;
 float2 uv=hits.SampleLevel(point_sampler,(float2(id.xy)+.5f)/float2(w,h),0);
 float3 color=scene.SampleLevel(linear_sampler,uv,0).rgb;
 output_color[id.xy]=color/(1.0f+max(max(color.r,color.g),color.b));
}
