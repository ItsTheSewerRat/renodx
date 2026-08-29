[shader("vertex")]
void main(uint id : SV_VertexID,
          out float4 position : SV_Position,
          [[vk::location(0)]] out float2 uv : TEXCOORD0) {
  uv.x = (id == 1) ? 2.0f : 0.0f;
  uv.y = (id == 2) ? 2.0f : 0.0f;
  position = float4(uv * float2(2.0f, -2.0f) + float2(-1.0f, 1.0f), 0.0f, 1.0f);
}
