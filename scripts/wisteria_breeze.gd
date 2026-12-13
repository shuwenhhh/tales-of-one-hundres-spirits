extends Node2D

# Decorative petals are deliberately separate from damaging combat blossoms.
const SOURCES: Array[Vector2] = [Vector2(56, 99), Vector2(145, 125), Vector2(243, 176), Vector2(378, 236), Vector2(159, 247), Vector2(296, 155), Vector2(430, 101)]
const TINTS: Array[Color] = [Color("cfb0d5"), Color("b49acb"), Color("e4c3d9")]
var clock: float = 0.0

func advance(delta: float) -> void:
	clock += delta
	queue_redraw()

func petal_position(index: int) -> Vector2:
	var lifetime: float = 20.0 + float(index % 3) * 2.0
	var age: float = fposmod(clock + float(index) * 3.1, lifetime)
	var drift: float = 3.0 * age + 8.0 * (sin(age * 0.65 + index) - sin(float(index)))
	return SOURCES[index] + Vector2(drift, age * (13.0 + float(index % 3)))

func _draw() -> void:
	for index in SOURCES.size():
		var lifetime: float = 20.0 + float(index % 3) * 2.0
		var age: float = fposmod(clock + float(index) * 3.1, lifetime)
		var point: Vector2 = petal_position(index)
		var opacity: float = smoothstep(0.0, 1.7, age) * (1.0 - smoothstep(412.0, 448.0, point.y))
		opacity *= 1.0 - smoothstep(lifetime - 3.0, lifetime, age)
		var tint: Color = TINTS[index % TINTS.size()]
		tint.a = opacity * 0.76
		var flutter: float = 0.40 + 0.60 * absf(sin(age * 1.7 + index))
		draw_set_transform(point, sin(age * 0.9 + index) * 0.85, Vector2(flutter, 1.0))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -2.7), Vector2(1.7, -0.8), Vector2(1.1, 1.4), Vector2(-0.5, 2.2), Vector2(-1.6, -0.5)]), tint)
	draw_set_transform(Vector2.ZERO)
