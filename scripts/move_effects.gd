extends RefCounted

# Drawn effects for Xiaoyu's moves: a crescent for each slash of the combo, a
# streak for the heavy thrust, a ring for the umbrella spin and a shockwave for
# the plunge landing. Each is one sprite that swells a little and fades.

const KINDS := ["slash_a", "slash_b", "slash_c", "thrust", "spin", "impact", "shock", "dust"]
# Centre of each effect relative to her feet when she faces right.
const PLACE := {
	"slash_a": Vector2(60, -50), "slash_b": Vector2(50, -60), "slash_c": Vector2(52, -56),
	"thrust": Vector2(66, -38), "spin": Vector2(0, -34), "impact": Vector2(0, 0),
	"shock": Vector2(0, -14), "dust": Vector2(0, -10),
}

static var sprites: Dictionary = {}

static func sprite(kind: String) -> Texture2D:
	if sprites.is_empty():
		for i in KINDS.size():
			sprites[KINDS[i]] = load("res://assets/effects/moves/fx_%02d.png" % i)
	return sprites[kind]

# `progress` runs 0 to 1 over the effect's life.
static func draw(canvas: CanvasItem, kind: String, foot: Vector2, facing: int, progress: float) -> void:
	var texture := sprite(kind)
	if texture == null:
		return
	var t := clampf(progress, 0.0, 1.0)
	var grow := 0.85 + 0.3 * t
	var size := texture.get_size()
	var place: Vector2 = PLACE[kind]
	canvas.draw_set_transform((foot + Vector2(place.x * facing, place.y)).round(), 0.0, Vector2(facing * grow, grow))
	canvas.draw_texture_rect(texture, Rect2(-size / 2.0, size), false, Color(1, 1, 1, 1.0 - t * t))
	canvas.draw_set_transform(Vector2.ZERO)
