shader_type canvas_item;

// Atlas UV-Safe 4/8-Way Pixel Outline + Combat Hit-Flash for Godot 4.x
// Prevents neighbor-frame outline bleeding on multi-frame Sprite2D sheets (hframes/vframes).
// Verified clean in Godot Engine 4.3.stable (zero custom_samplers warnings).
// License: CC0 1.0 Public Domain (Edward Lorian - Indie 2D Studio)

uniform int hframes : hint_range(1, 64) = 1;
uniform int vframes : hint_range(1, 64) = 1;
uniform float outline_width : hint_range(0.0, 4.0) = 1.0;
uniform bool eight_way = true;
uniform vec4 outline_color : source_color = vec4(0.05, 0.05, 0.09, 1.0);
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

varying vec4 v_modulate;

void vertex() {
    v_modulate = COLOR;
}

float inside_cell(vec2 uv, vec2 c_min, vec2 c_max) {
    vec2 lo = step(c_min, uv);
    vec2 hi = step(uv, c_max);
    return lo.x * lo.y * hi.x * hi.y;
}

void fragment() {
    vec2 grid = max(vec2(float(hframes), float(vframes)), vec2(1.0));
    vec2 cell_size = vec2(1.0) / grid;
    vec2 half_px = TEXTURE_PIXEL_SIZE * 0.25;
    vec2 cell_origin = floor(UV * grid) * cell_size;
    vec2 c_min = cell_origin + half_px;
    vec2 c_max = cell_origin + cell_size - half_px;

    vec4 base = texture(TEXTURE, UV) * v_modulate;
    float alpha = base.a;

    if (alpha < 0.05 && outline_width > 0.0) {
        vec2 step_uv = TEXTURE_PIXEL_SIZE * outline_width;
        vec2 u1 = UV + vec2(step_uv.x, 0.0);
        vec2 u2 = UV + vec2(-step_uv.x, 0.0);
        vec2 u3 = UV + vec2(0.0, step_uv.y);
        vec2 u4 = UV + vec2(0.0, -step_uv.y);
        float max_a = 0.0;
        max_a = max(max_a, texture(TEXTURE, clamp(u1, c_min, c_max)).a * inside_cell(u1, c_min, c_max));
        max_a = max(max_a, texture(TEXTURE, clamp(u2, c_min, c_max)).a * inside_cell(u2, c_min, c_max));
        max_a = max(max_a, texture(TEXTURE, clamp(u3, c_min, c_max)).a * inside_cell(u3, c_min, c_max));
        max_a = max(max_a, texture(TEXTURE, clamp(u4, c_min, c_max)).a * inside_cell(u4, c_min, c_max));
        if (eight_way) {
            vec2 u5 = UV + vec2(step_uv.x, step_uv.y);
            vec2 u6 = UV + vec2(-step_uv.x, step_uv.y);
            vec2 u7 = UV + vec2(step_uv.x, -step_uv.y);
            vec2 u8 = UV + vec2(-step_uv.x, -step_uv.y);
            max_a = max(max_a, texture(TEXTURE, clamp(u5, c_min, c_max)).a * inside_cell(u5, c_min, c_max));
            max_a = max(max_a, texture(TEXTURE, clamp(u6, c_min, c_max)).a * inside_cell(u6, c_min, c_max));
            max_a = max(max_a, texture(TEXTURE, clamp(u7, c_min, c_max)).a * inside_cell(u7, c_min, c_max));
            max_a = max(max_a, texture(TEXTURE, clamp(u8, c_min, c_max)).a * inside_cell(u8, c_min, c_max));
        }
        if (max_a > 0.05) {
            base = vec4(outline_color.rgb, outline_color.a * v_modulate.a);
        }
    }

    vec3 final_rgb = mix(base.rgb, flash_color.rgb, hit_flash);
    COLOR = vec4(final_rgb, base.a);
}
