shader_type canvas_item;

uniform float breeze_clock = 0.0;
uniform float gust = 0.0;
varying vec4 vertex_tint;

void vertex() {
	vertex_tint = COLOR;
}

// Each raceme is fixed at its top and moves most at its tapered end.
vec2 flower_sway(vec2 uv, vec2 anchor, vec2 extent, float phase) {
	vec2 local = (uv - anchor) / extent;
	float sides = 1.0 - smoothstep(0.60, 1.0, abs(local.x));
	float tip = smoothstep(0.0, 0.5, local.y);
	float end = 1.0 - smoothstep(0.80, 1.0, local.y);
	float wave = sin(breeze_clock * 1.12 + phase)
		+ 0.24 * sin(breeze_clock * 0.57 + phase * 1.7);
	float amount = sides * tip * end * (1.0 + 0.35 * gust);
	return vec2(wave * 0.0020, cos(breeze_clock * 1.12 + phase) * 0.00045) * amount;
}

void fragment() {
	vec2 shift = vec2(0.0);
	shift += flower_sway(UV, vec2(0.055, 0.045), vec2(0.045, 0.20), 0.0);
	shift += flower_sway(UV, vec2(0.105, 0.135), vec2(0.040, 0.14), 0.7);
	shift += flower_sway(UV, vec2(0.150, 0.055), vec2(0.053, 0.20), 1.3);
	shift += flower_sway(UV, vec2(0.220, 0.055), vec2(0.035, 0.13), 1.9);
	shift += flower_sway(UV, vec2(0.300, 0.085), vec2(0.035, 0.13), 2.3);
	shift += flower_sway(UV, vec2(0.250, 0.205), vec2(0.045, 0.18), 0.9);
	shift += flower_sway(UV, vec2(0.325, 0.205), vec2(0.043, 0.20), 0.4);
	shift += flower_sway(UV, vec2(0.390, 0.205), vec2(0.055, 0.35), 1.0);
	shift += flower_sway(UV, vec2(0.445, 0.145), vec2(0.065, 0.13), 1.7);
	shift += flower_sway(UV, vec2(0.175, 0.330), vec2(0.045, 0.21), 2.0);
	shift += flower_sway(UV, vec2(0.115, 0.415), vec2(0.045, 0.18), 2.6);
	shift += flower_sway(UV, vec2(0.025, 0.300), vec2(0.025, 0.11), 1.4);
	// Keep dark branches and the quiet sky still while flowers catch the breeze.
	vec4 original = texture(TEXTURE, UV);
	float blossom = smoothstep(0.36, 0.52, original.r)
		* smoothstep(0.045, 0.12, original.b - original.g);
	COLOR = texture(TEXTURE, UV - shift * blossom) * vertex_tint;
	COLOR.rgb *= 1.0 - 0.42 * (1.0 - smoothstep(0.07, 0.18, UV.y));
}
