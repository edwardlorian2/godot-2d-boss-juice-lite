shader_type canvas_item;
// 2D Pixel Outline (4/8-Way) + Hit Flash + Boss Rage Glow (Godot 4.x)
// Zero external textures required. Works on Sprite2D and AnimatedSprite2D.

uniform vec4 outline_color : source_color = vec4(0.06, 0.04, 0.14, 1.0);
uniform float outline_width : hint_range(0.0, 4.0, 0.5) = 1.0;
uniform bool eight_way = true;

uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform float rage_glow : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rage_color : source_color = vec4(1.0, 0.28, 0.22, 1.0);
uniform float rage_pulse_speed : hint_range(1.0, 20.0) = 10.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec4 col = tex;

	if (outline_width > 0.0 && tex.a < 0.1) {
		vec2 px = TEXTURE_PIXEL_SIZE * outline_width;
		float a = 0.0;
		a = max(a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
		a = max(a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
		a = max(a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
		a = max(a, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
		if (eight_way) {
			a = max(a, texture(TEXTURE, UV + vec2(px.x, px.y)).a);
			a = max(a, texture(TEXTURE, UV + vec2(-px.x, px.y)).a);
			a = max(a, texture(TEXTURE, UV + vec2(px.x, -px.y)).a);
			a = max(a, texture(TEXTURE, UV + vec2(-px.x, -px.y)).a);
		}
		if (a > 0.5) {
			col = outline_color;
		}
	} else if (tex.a >= 0.1) {
		float pulse = 0.5 + 0.5 * sin(TIME * rage_pulse_speed);
		col.rgb = mix(col.rgb, rage_color.rgb, rage_glow * 0.42 * pulse);
	}

	if (col.a >= 0.1 && hit_flash > 0.0) {
		col.rgb = mix(col.rgb, flash_color.rgb, hit_flash);
	}

	col.rgb *= v_modulate.rgb;
	col.a *= v_modulate.a;
	COLOR = col;
}
