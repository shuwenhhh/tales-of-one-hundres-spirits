shader_type canvas_item;
render_mode unshaded;

// Only the landscape is printed onto the paper. Characters and type are
// drawn afterwards, at their own pixel resolution.
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform float pigment : hint_range(0.0, 1.5) = 1.0;
uniform float rain : hint_range(0.0, 1.0) = 0.0;
uniform float dialogue : hint_range(0.0, 1.0) = 0.0;

float grain(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z) - 0.5;
}

float wash(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(grain(i), grain(i + vec2(1,0)), f.x),
		mix(grain(i + vec2(0,1)), grain(i + vec2(1,1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * vec2(960.0, 540.0);
	vec2 fibre = vec2(grain(floor(p)), grain(floor(p) + 81.7));
	float stain = wash(p / 7.0) + wash(p / 23.0) + wash(p / 57.0);
	vec2 bleed = (fibre * 0.43 + stain * 0.19) * pigment;
	vec3 ink = texture(scene, SCREEN_UV + bleed * SCREEN_PIXEL_SIZE).rgb;
	float density = 0.047 * fibre.x + 0.017 * fibre.y + 0.033 * stain;
	float edge = smoothstep(0.28, 0.74, length(UV - vec2(0.43, 0.44)));
	ink *= 1.0 - edge * 0.28;
	ink += density * (0.37 + ink * 0.92) * pigment;
	// Let the light fade over the lake during the rain trial. The lantern stays warm.
	float sky = (1.0 - smoothstep(0.54, 0.65, UV.x)) * (1.0 - smoothstep(0.59, 0.81, UV.y));
	ink = mix(ink, ink * vec3(0.64, 0.72, 0.86) + vec3(0.015, 0.024, 0.05), rain * sky);
	ink *= 1.0 - 0.46 * dialogue * smoothstep(0.53, 0.7, UV.y);
	COLOR = vec4(ink, 1.0);
}
