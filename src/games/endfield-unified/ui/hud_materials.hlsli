#ifndef ENDFIELD_HUD_MATERIALS_HLSLI_
#define ENDFIELD_HUD_MATERIALS_HLSLI_
#include "./hud_visibility.hlsli"

float4 EndfieldHudSprite(Texture2D<float4> sprite_texture, SamplerState texture_sampler, float2 uv, float2 position, float4 color) {
    // RenoDX code start: hide only the matched latency-bar footprint in this shared UI material.
    float2 viewport_size = float2(shader_injection.latency_bar_viewport_width,
                                 shader_injection.latency_bar_viewport_height);
    float2 uv_pixel_size = fwidth(uv);
    uint texture_width, texture_height;
    sprite_texture.GetDimensions(texture_width, texture_height);
    // Loading-screen artwork shares this material. Only the captured HUD
    // atlases, solid accents and quest strip may receive HUD-region masks.
    bool hud_texture = (texture_width == 2048u && texture_height == 1024u)
        || (texture_width == 4u && texture_height == 4u)
        || (texture_width == 728u && texture_height == 68u);
    // The captured bar samples the 4x4 solid sprite_texture. Dialogue gradients and
    // buttons use the shared 2048x1024 atlas, even when their draw counts match.
    if (LATENCY_BAR_DRAW_OPACITY < 0.5f && all(viewport_size > 0.0f)
        && texture_width == 4 && texture_height == 4) {
        float2 bar_position = position;
        if ((uint(shader_injection.hud_draw_enabled) & 32u) != 0u) bar_position.y = viewport_size.y - bar_position.y;
        float2 screen_uv = bar_position / viewport_size;
        bool is_hud_latency_bar = screen_uv.x >= 0.005f && screen_uv.x <= 0.035f
            && screen_uv.y >= 0.95f && screen_uv.y <= 0.995f;
        bool is_transition_latency_bar = bar_position.x >= 20.0f
            && bar_position.x <= 60.0f
            && bar_position.y >= 15.0f
            && bar_position.y <= 50.0f
            && uv_pixel_size.x >= 0.1f && uv_pixel_size.y >= 0.05f;
        if (is_hud_latency_bar || is_transition_latency_bar) {
            discard;
        }
    }
    // RenoDX code end
    // RenoDX: fade only the classified gameplay HUD region; preserve premultiplied blending.
    float opacity = hud_texture ? EndfieldHudOpacity(EndfieldHudPosition(position)) : 1.f;
    // Dialogue fades use a narrow atlas strip stretched across the screen. Match
    // its derivatives, not packed UV coordinates (which change between launches).
    uint dialogue_hidden = uint(shader_injection.hud_button_hidden_mask) >> 19u;
    if (dialogue_hidden != 0u && texture_width == 2048u && texture_height == 1024u
        && shader_injection.hud_viewport_height > 0.f && shader_injection.ui_aspect_ratio > 0.f) {
        float2 screen_size = float2(shader_injection.hud_viewport_height / shader_injection.ui_aspect_ratio,
                                   shader_injection.hud_viewport_height);
        float2 screen_position = EndfieldHudPosition(position);
        float2 dx = ddx(uv), dy = ddy(uv);
        float2 span = abs(float2(dx.x, dy.y)) * float2(texture_width, texture_height) * screen_size;
        bool fade = span.x > 56.f && span.x < 64.f && span.y > 170.f && span.y < 200.f
            && abs(dx.y) < 1e-6f && abs(dy.x) < 1e-6f;
        if (fade && (screen_position.y < screen_size.y * .4f || screen_position.y > screen_size.y * .6f)) {
            if ((dialogue_hidden & 4u) != 0u && abs(screen_position.x - screen_size.x * .5f) < 1.f) {
                // Only one narrow row writes; avoid atomics over the whole fade.
                if (abs(screen_position.y - screen_size.y * .1f) < 1.f) {
                    uint previous;
                    InterlockedExchange(hud_notification_history[ENDFIELD_HUD_BUTTON_COUNT],
                        uint(shader_injection.hud_notification_tick) & 0x1FFFFFu, previous);
                }
            }
            uint fade_bit = screen_position.y < screen_size.y * .5f ? 1u : 2u;
            if ((dialogue_hidden & fade_bit) != 0u) opacity = 0.f;
        } else {
            opacity *= EndfieldDialogueNameOpacity(screen_position);
        }
    }
    // RenoDX code start: identify the pre-marker minimap background by sampled
    // content. Atlas packing changes between launches; screen layout does not.
    if (texture_width == 2048 && texture_height == 1024
        && shader_injection.hud_viewport_height > 0.f) {
        float2 dx = ddx(uv), dy = ddy(uv);
        float determinant = dx.x * dy.y - dx.y * dy.x;
        if (abs(determinant) > 1e-10f) {
            float scale = EndfieldHudScale(shader_injection.hud_viewport_height, shader_injection.ui_aspect_ratio);
            float2 logical_position = EndfieldHudPosition(position) * scale;
            if (all(logical_position > float2(50.f, 50.f))
                && all(logical_position < float2(280.f, 290.f))) {
                uint signature = 0u;
                for (uint index = 0u; index < 16u; ++index) {
                    float2 anchor = EndfieldHudPosition(
                        float2(80.f + (index % 4u) * 56.f, 80.f + (index / 4u) * 56.f) / scale);
                    float2 offset = anchor - position;
                    float4 texel = sprite_texture.SampleLevel(texture_sampler, uv + dx * offset.x + dy * offset.y, 0.f);
                    uint value = uint(round(saturate(dot(texel.rgb, float3(.333333f, .333333f, .333333f)) * texel.a) * 3.f));
                    signature |= value << (index * 2u);
                }
                if (signature == 0x143D3D00u) {
                    opacity = shader_injection.hud_minimap_opacity;
                }
            }
            // Atlas packing changes between launches. Match sampled glyph content instead.
            // Match whole sprites; large dialogue gradients cannot match these derivatives.
            if ((uint(shader_injection.hud_draw_enabled) & 30u) != 0u
                && shader_injection.ui_aspect_ratio > 0.f
                && abs(abs(dx.x) / scale - 0.00061035f) < 0.00003f
                && abs(abs(dy.y) / scale - 0.0012207f) < 0.00006f
                && abs(dx.y) < 1e-6f && abs(dy.x) < 1e-6f) {
                const uint signatures[8] = {0x0C03FFFFu, 0x31010100u, 0xFC3D0CE3u, 0x10380000u,
                                            0x030000EFu, 0x2C000000u, 0x010F3F03u, 0x28590000u};
                const float2 screen_anchors[8] = {
                    float2(75.5f, 85.5f), float2(75.5f, 40.5f),
                    float2(282.5f, 90.5f), float2(282.5f, 45.5f),
                    float2(171.5f, 90.5f), float2(171.5f, 45.5f),
                    float2(67.5f, 90.5f), float2(67.5f, 45.5f)
                };
                for (uint index = 0; index < 8; ++index) {
                    if ((uint(shader_injection.hud_draw_enabled) & (2u << (index / 2u))) == 0u) continue;
                    float2 expected = screen_anchors[index] * 0.75f;
                    if (index >= 2u) expected.x = shader_injection.hud_viewport_height / shader_injection.ui_aspect_ratio * scale - expected.x;
                    float2 logical_position = EndfieldHudPosition(position) * scale;
                    if (any(abs(logical_position - expected) > float2(40.f, 32.f))) continue;
                    uint signature = 0u;
                    for (uint sample_index = 0; sample_index < 16; ++sample_index) {
                        float2 sample_position = (expected + float2(int(sample_index % 4u) * 6 - 9,
                                                                 int(sample_index / 4u) * 6 - 9)) / scale;
                        sample_position = EndfieldHudPosition(sample_position);
                        float2 offset = sample_position - position;
                        float4 texel = sprite_texture.SampleLevel(texture_sampler, uv + dx * offset.x + dy * offset.y, 0.f);
                        uint value = uint(round(saturate(dot(texel.rgb, float3(.333333f, .333333f, .333333f)) * texel.a) * 3.f));
                        signature |= value << (sample_index * 2u);
                    }
                    if (signature == signatures[index]) {
                        opacity = 0.f;
                        break;
                    }
                }
            }
        }
    }
    // Background artwork extends beyond the text/button hit areas. Apply its
    // own coverage without enlarging hover targets or revealing the whole fade
    // when one nearby button is hovered. The title strip is a separate sprite_texture.
    float scale = EndfieldHudScale(shader_injection.hud_viewport_height, shader_injection.ui_aspect_ratio);
    float2 background_position = EndfieldHudPosition(position) * scale;
    if ((uint(shader_injection.hud_draw_enabled) & 1u) != 0u
        && background_position.x < 930.f
        && background_position.y >= 180.f && background_position.y < 630.f
        && ((texture_width == 728u && texture_height == 68u)
            || (texture_width == 2048u && texture_height == 1024u
                && (length(ddx(uv) * float2(2048.f, 1024.f)) < 0.6f * scale
                    || length(ddy(uv) * float2(2048.f, 1024.f)) < 0.6f * scale)))) {
        opacity = shader_injection.hud_quest_opacity;
    }
    // The location announcement stretches a 40-texel-wide atlas strip across
    // the screen (2400 x 500 UI units in the geometry capture). It is not HUD
    // artwork: preserve the entire strip, including where quest masks overlap.
    // Use texels per logical pixel so atlas relocation and resolution do not
    // change this classification. Ordinary HUD sprites and quest nine-slices
    // have substantially denser horizontal sampling. The Explore button's
    // nine-slice center stretches a near-constant column even further, so a
    // lower bound is also required to keep that center in the HUD mask.
    float2 atlas_dx = ddx(uv) * float2(texture_width, texture_height);
    float2 atlas_dy = ddy(uv) * float2(texture_width, texture_height);
    float horizontal_screen_texels = length(atlas_dx) * shader_injection.hud_viewport_height
        / max(shader_injection.ui_aspect_ratio, 0.001f);
    if (texture_width == 2048u && texture_height == 1024u
        && horizontal_screen_texels > 28.f && horizontal_screen_texels < 56.f
        && length(atlas_dy) > 0.6f * scale
        && abs(atlas_dx.y) < 0.001f * scale
        && abs(atlas_dy.x) < 0.001f * scale) {
        opacity = 1.f;
    }
    color *= opacity;
    // RenoDX code end

    return color;
}

float4 EndfieldHudMaskedSprite(float2 mask_uv, float2 position, float4 color) {
    // RenoDX code start: classify the complete native mask instead of cutting
    // its map image and soft border at a second, approximate circular mask.
    float2 mask_dx = ddx(mask_uv);
    float2 mask_dy = ddy(mask_uv);
    float determinant = mask_dx.x * mask_dy.y - mask_dx.y * mask_dy.x;
    float2 hud_position = position;
    if (abs(determinant) > 1e-10f) {
        float2 delta = 0.5f - mask_uv;
        hud_position += float2(delta.x * mask_dy.y - delta.y * mask_dy.x,
                               mask_dx.x * delta.y - mask_dx.y * delta.x) / determinant;
    }
    color *= EndfieldHudOpacity(EndfieldHudPosition(hud_position));
    // RenoDX code end

    return color;
}

float4 EndfieldHudNotificationSprite(Texture2D<float4> sprite_texture, float2 uv, float2 position, float4 color) {
    // RenoDX code start: recognize the small orange notification pulse before
    // hiding it. Use its projected sprite center so a badge crossing a hit-area
    // edge cannot notify two neighboring buttons.
    uint hud_flags = uint(shader_injection.hud_draw_enabled);
    float2 visibility_position = position;
    if ((hud_flags & 1u) != 0u
        && shader_injection.hud_viewport_height > 0.f && shader_injection.ui_aspect_ratio > 0.f) {
        uint texture_width, texture_height;
        sprite_texture.GetDimensions(texture_width, texture_height);
        float2 dx = ddx(uv), dy = ddy(uv);
        float determinant = dx.x * dy.y - dx.y * dy.x;
        if (texture_width == 64u && texture_height == 64u && abs(determinant) > 1e-10f) {
            float scale = EndfieldHudScale(shader_injection.hud_viewport_height, shader_injection.ui_aspect_ratio);
            float2 delta = 0.5f.xx - uv;
            float2 center = position
                + float2(dy.y * delta.x - dy.x * delta.y, dx.x * delta.y - dx.y * delta.x) / determinant;
            float2 extent = float2(length(float2(dy.y, -dx.y)), length(float2(-dy.x, dx.x))) / abs(determinant) * scale;
            float2 logical_center = EndfieldHudPosition(center) * scale;
            int button = EndfieldHudButton(logical_center.x, logical_center.y,
                shader_injection.hud_viewport_height / shader_injection.ui_aspect_ratio * scale,
                                 shader_injection.hud_viewport_height * scale);
            if (button >= 0 && all(extent >= 5.f) && all(extent <= 100.f)) {
                // All pixels, including the transparent fringe, belong to the
                // same button even when the badge crosses a region boundary.
                visibility_position = center;
                if ((hud_flags & uint(EndfieldHudNotificationFlag(button))) != 0u
                    && color.a > 0.02f && color.r > color.g * 1.3f && color.g > color.b * 1.5f) {
                    uint previous_tick;
                    InterlockedExchange(hud_notification_history[button], uint(shader_injection.hud_notification_tick) & 0x1FFFFFu, previous_tick);
                }
            }
        }
    }
    // RenoDX code end
    // RenoDX: fade only the classified gameplay HUD region; preserve premultiplied blending.
    color *= EndfieldHudOpacity(EndfieldHudPosition(visibility_position));

    return color;
}

#endif
