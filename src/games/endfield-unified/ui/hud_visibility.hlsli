#ifndef ENDFIELD_HUD_VISIBILITY_HLSLI_
#define ENDFIELD_HUD_VISIBILITY_HLSLI_

#include "../shared.h"
#include "./hud_regions.h"

// Each entry is the most recent notification tick for one map/menu button.
// Atomic accesses allow the effect drawn after a button to reveal it next frame
// without CPU readback, draw replay, or a game-state hook.
#ifdef __SLANG__
[[vk::binding(0, 4)]] globallycoherent RWBuffer<uint> hud_notification_history : register(u0, space4);
#else
// DX11 pixel UAVs must follow the active render-target slots.
globallycoherent RWBuffer<uint> hud_notification_history : register(u1);
#endif

float2 EndfieldHudPosition(float2 raster_position) {
  // Orientation belongs to the render target, not the interpolated UV direction.
  if ((uint(shader_injection.hud_draw_enabled) & 32u) != 0u) {
    raster_position.y = shader_injection.hud_viewport_height - raster_position.y;
  }
  return raster_position;
}

// A detected dialogue fade stamps the existing GPU observation buffer. The short
// grace period covers low-FPS frames without reading game state or hiding menu text.
float EndfieldDialogueNameOpacity(float2 position) {
  if ((uint(shader_injection.hud_button_hidden_mask) & (1u << 21u)) == 0u
      || shader_injection.hud_viewport_height <= 0.f
      || shader_injection.ui_aspect_ratio <= 0.f) return 1.f;
  float scale = EndfieldHudScale(shader_injection.hud_viewport_height, shader_injection.ui_aspect_ratio);
  float2 centered = float2(position.x - shader_injection.hud_viewport_height / shader_injection.ui_aspect_ratio * .5f,
                           shader_injection.hud_viewport_height - position.y) * scale;
  if (abs(centered.x) > 400.f || centered.y < 160.f || centered.y > 210.f) return 1.f;
  uint observed;
  InterlockedOr(hud_notification_history[ENDFIELD_HUD_BUTTON_COUNT], 0u, observed);
  uint elapsed = (uint(shader_injection.hud_notification_tick) - observed) & 0x1FFFFFu;
  return observed != 0u && elapsed < 15u ? 0.f : 1.f;
}

float EndfieldHudOpacity(float2 position) {
  if ((uint(shader_injection.hud_draw_enabled) & 1u) == 0u
      || shader_injection.hud_viewport_height <= 0.f
      || shader_injection.ui_aspect_ratio <= 0.f) return 1.f;
  float scale = EndfieldHudScale(shader_injection.hud_viewport_height, shader_injection.ui_aspect_ratio);
  int button = EndfieldHudButton(position.x * scale, position.y * scale,
                                 shader_injection.hud_viewport_height / shader_injection.ui_aspect_ratio * scale,
                                 shader_injection.hud_viewport_height * scale, true);
  uint button_bit = button >= 0 ? (1u << uint(button)) : 0u;
  if ((uint(shader_injection.hud_button_visible_mask) & button_bit) != 0u) return 1.f;
  // Nineteen independent reveal bits fit in the existing two 24-bit float integers.
  uint revealed_buttons = ((uint(shader_injection.hud_draw_enabled) >> 6u) & 65535u)
      | ((uint(shader_injection.hud_notification_tick) >> 21u) << 16u);
  bool individually_hidden = (uint(shader_injection.hud_button_hidden_mask) & button_bit) != 0u;
  if (!individually_hidden && (revealed_buttons & button_bit) != 0u) return 1.f;
  if ((uint(shader_injection.hud_draw_enabled) & uint(EndfieldHudNotificationFlag(button))) != 0u) {
    uint last_seen;
    InterlockedOr(hud_notification_history[button], 0u, last_seen);
    uint elapsed = (uint(shader_injection.hud_notification_tick) - last_seen) & 0x1FFFFFu;
    if (last_seen != 0u && elapsed < 60u) return 1.f;
  }
  if (individually_hidden) return 0.f;
  int region = EndfieldHudRegion(position.x * scale, position.y * scale,
                                shader_injection.hud_viewport_height / shader_injection.ui_aspect_ratio * scale,
                                 shader_injection.hud_viewport_height * scale, true);
  switch (region) {
    case 0: return shader_injection.hud_quest_opacity;
    case 1: return shader_injection.hud_minimap_opacity;
    case 2: return shader_injection.hud_map_buttons_opacity;
    case 3: return shader_injection.hud_menu_buttons_opacity;
    case 4: return shader_injection.hud_utility_opacity;
    default: return 1.f;
  }
}

#endif
