extends Node2D

# Draws a character sprite with its loose parts in motion. A drawn frame moves
# as one rigid block; here the skirt hem, the sleeves and the loose hair lag
# behind the body when it moves and swing back when it stops, and drift a
# little in the breeze when it stands. Texels shift by whole steps only, so the
# pixel art stays crisp. The same pass paints the white hit flash.
# The owning scene supplies a painter that draws the sprite onto this layer.
#
# The mask assumes the Wisteria Spirit's 192 px cell: feet at y = 182, body
# axis at x = 96, about 150 px tall, drawn facing left.

const SHADER := "
shader_type canvas_item;
uniform vec2 drag = vec2(0.0);
uniform float breeze = 1.0;
uniform float flash = 0.0;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	vec2 p = UV * 192.0;
	float height = clamp((182.0 - p.y) / 150.0, 0.0, 1.0);
	float hem = smoothstep(0.03, 0.16, height) * (1.0 - smoothstep(0.18, 0.52, height));
	float side = smoothstep(14.0, 34.0, abs(p.x - 96.0));
	float loose = clamp(hem * 0.85 + side, 0.0, 1.0) * smoothstep(0.0, 0.05, height);
	float wave = sin(TIME * 2.3 + p.y * 0.09) * breeze;
	vec2 shift = floor((drag + vec2(wave, 0.0)) * loose + 0.5);
	vec4 texel = texture(TEXTURE, (p - shift) / 192.0);
	texel.rgb = mix(texel.rgb, vec3(1.0), flash);
	COLOR = texel * tint;
}
"

var painter: Callable

func _init() -> void:
	var shader := Shader.new()
	shader.code = SHADER
	var cloth := ShaderMaterial.new()
	cloth.shader = shader
	material = cloth
	# Under the owner's own drawing, where the sprite used to be painted.
	show_behind_parent = true

# `drag` is how far, in texels of the undrawn sprite, the loose cloth trails.
func pose(drag: Vector2, breeze: float, flash: float) -> void:
	var cloth := material as ShaderMaterial
	cloth.set_shader_parameter("drag", drag)
	cloth.set_shader_parameter("breeze", breeze)
	cloth.set_shader_parameter("flash", clampf(flash, 0.0, 1.0))
	queue_redraw()

func _draw() -> void:
	if painter.is_valid():
		painter.call(self)
