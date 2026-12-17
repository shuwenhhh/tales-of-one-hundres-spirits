extends RefCounted

var previous_hp: int = -1
var feather_texture: Texture2D
var departing: Array[Dictionary] = []

func advance(delta: float, hp: int) -> void:
	if previous_hp >= 0 and hp < previous_hp:
		for index in range(hp, previous_hp):
			departing.append({"index": index, "time": 0.0})
	previous_hp = hp
	for item: Dictionary in departing:
		item.time += delta
	departing = departing.filter(func(item: Dictionary) -> bool: return item.time < 1.3)

func feather(canvas: CanvasItem, at: Vector2, filled: bool, alpha: float = 1.0, angle: float = 0.0) -> void:
	if filled:
		if feather_texture == null:
			feather_texture = load("res://assets/ui/health_feather_anime.png")
		if feather_texture != null:
			canvas.draw_set_transform(at, angle)
			canvas.draw_texture_rect(feather_texture, Rect2(-19, -15, 38, 30), false, Color(1, 1, 1, alpha))
			canvas.draw_set_transform(Vector2.ZERO)
			return
	# Curved anime down feather: soft pointed barbs, cool underside, fine shaft.
	var shape := PackedVector2Array([Vector2(-6, 10), Vector2(-9, 6), Vector2(-6, 6), Vector2(-10, 1), Vector2(-7, 2), Vector2(-9, -4), Vector2(-6, -2), Vector2(-6, -9), Vector2(-3, -6), Vector2(0, -13), Vector2(2, -10), Vector2(9, -17), Vector2(7, -8), Vector2(5, -4), Vector2(8, -6), Vector2(5, 1), Vector2(2, 3), Vector2(5, 2), Vector2(1, 8), Vector2(-3, 10)])
	for i in shape.size():
		shape[i] = at + shape[i].rotated(angle)
	canvas.draw_colored_polygon(shape, Color(Color("f8fcff") if filled else Color("30283f"), alpha))
	var border := PackedVector2Array(shape)
	border.append(shape[0])
	canvas.draw_polyline(border, Color(Color("a7bfd6") if filled else Color("80748f"), alpha), 1.0, true)
	if filled:
		var shaft := PackedVector2Array([Vector2(-8, 15), Vector2(-5, 8), Vector2(-2, 1), Vector2(2, -6), Vector2(8, -15)])
		for i in shaft.size():
			shaft[i] = at + shaft[i].rotated(angle)
		canvas.draw_polyline(shaft, Color(Color("c0d6e8"), alpha), 1.0, true)
		for i in 4:
			var base := Vector2(-4 + i * 2, 7 - i * 4)
			canvas.draw_line(at + base.rotated(angle), at + (base + Vector2(-4, -4)).rotated(angle), Color(Color("dcebf4"), alpha), 1.0, true)

func health(canvas: CanvasItem, hp: int, maximum: int = 5) -> void:
	for i in maximum:
		feather(canvas, Vector2(43 + i * 27, 62), i < hp)
	for item: Dictionary in departing:
		var t: float = item.time / 1.3
		var at := Vector2(43 + int(item.index) * 27, 62) + Vector2(t * 65 + sin(t * 16) * 9, -t * 65 - sin(t * PI) * 16)
		feather(canvas, at, true, 1.0 - t * t, sin(t * 19) * 0.45 - t * 0.8)

func boss(canvas: CanvasItem, ratio: float) -> void:
	var rect := Rect2(350, 44, 260, 9)
	canvas.draw_rect(rect.grow(3), Color("e0c7a0"))
	canvas.draw_rect(rect.grow(1), Color("30243e"))
	canvas.draw_rect(rect, Color("49334e"))
	canvas.draw_rect(Rect2(rect.position, Vector2(260 * clampf(ratio, 0, 1), 9)), Color("bd647b"))
	for side in [-1, 1]:
		var origin := Vector2(345 if side < 0 else 615, 48)
		canvas.draw_circle(origin, 8, Color("e0c7a0"))
		canvas.draw_circle(origin + Vector2(side * 8, 3), 5, Color("e0c7a0"))
		canvas.draw_arc(origin, 4, 0.0, PI * 1.65, 12, Color("766079"), 2)
