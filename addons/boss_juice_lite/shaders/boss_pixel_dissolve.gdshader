shader_type canvas_item;
// Zero-Blur Bayer 4x4 Pixel Dissolve (Godot 4.x)
// Pure math ordered dithering + glowing burn edge - ZERO noise texture needed!
// Swap hot_color / burn_color for Fire, Frost, Poison, or Void boss deaths.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.02, 0.30) = 0.16;
uniform vec4 hot_color : source_color = vec4(1.0, 0.94, 0.45, 1.0);
uniform vec4 burn_color : source_color = vec4(1.0, 0.32, 0.08, 1.0);
uniform float vertical_bias : hint_range(-1.0, 1.0) = 0.35;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

float bayer4(vec2 p) {
	ivec2 ip = ivec2(mod(floor(p), 4.0));
	int i = ip.y * 4 + ip.x;
	const float m[16] = float[16](
		0.0/15.0,  8.0/15.0,  2.0/15.0, 10.0/15.0,
		12.0/15.0, 4.0/15.0, 14.0/15.0,  6.0/15.0,
		3.0/15.0, 11.0/15.0,  1.0/15.0,  9.0/15.0,
		15.0/15.0, 7.0/15.0, 13.0/15.0,  5.0/15.0
	);
	return m[i];
}

float hash12(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	if (progress >= 0.999) {
		discard;
	}
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.05) {
		discard;
	}
	if (progress > 0.001) {
		vec2 px = floor(UV / max(TEXTURE_PIXEL_SIZE, vec2(0.0001)));
		float base_n = bayer4(px) * 0.55 + hash12(floor(px * 0.5)) * 0.45;
		float v_grad = vertical_bias >= 0.0 ? (1.0 - UV.y) : UV.y;
		float n = mix(base_n, v_grad, abs(vertical_bias) * 0.35);
		float thr = progress * (1.0 + edge_width);
		if (n < thr - edge_width) {
			discard;
		} else if (n < thr) {
			float f = clamp((n - (thr - edge_width)) / edge_width, 0.0, 1.0);
			tex.rgb = mix(burn_color.rgb, hot_color.rgb, f);
		}
	}
	tex.rgb *= v_modulate.rgb;
	tex.a *= v_modulate.a;
	COLOR = tex;
}
