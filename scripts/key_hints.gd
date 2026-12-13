extends RefCounted

# Action tiles in the bottom-right corner of the 960x540 screen: a drawn icon,
# the key that triggers it on a small tag, and the action's name underneath.
# Each hint is [key text, action name, lit]; a lit tile shows the action in use.
# An optional fourth value, true, shows the tile dimmed: a move not yet learned.
# The icon is chosen by the action name: "Attack", "Charge", "Spin", "Guard", "Dodge" or "Roll".

const LANG := preload("res://scripts/lang.gd")
const TILE := 44.0
const STEP := 62.0
const RIGHT := 934.0
const TOP := 452.0
const IVORY := Color(0.96, 0.93, 0.82)
const GOLD := Color(1.0, 0.84, 0.45)
const INK := Color(0.13, 0.1, 0.12)

# Set while the wish trail is using the dialogue box, which sits over the tiles.
static var hidden := false

static func draw(canvas: CanvasItem, font: Font, hints: Array) -> void:
	if hidden:
		return
	for i in hints.size():
		var key_text: String = hints[i][0]
		var action: String = hints[i][1]
		var lit: bool = hints[i][2]
		# A tile in use sinks two pixels and turns gold.
		var corner := Vector2(RIGHT - TILE - STEP * (hints.size() - 1 - i), TOP + (2.0 if lit else 0.0))
		var outline := _tile(corner)
		if not lit:
			canvas.draw_colored_polygon(_tile(corner + Vector2(0, 3)), Color(0.02, 0.03, 0.06, 0.8))
		canvas.draw_colored_polygon(outline, GOLD if lit else Color(0.09, 0.11, 0.19, 0.92))
		outline.append(outline[0])
		canvas.draw_polyline(outline, Color(1.0, 0.97, 0.85) if lit else Color(IVORY, 0.75), 1.5)
		var center := corner + Vector2(TILE, TILE) * 0.5
		var ink := INK if lit else IVORY
		var accent := Color(0.75, 0.3, 0.12) if lit else GOLD
		match action:
			"Attack":
				_attack(canvas, center, ink, accent)
			"Guard":
				_guard(canvas, center, ink, accent)
			"Spin":
				_spin(canvas, center, ink, accent)
			"Charge":
				_charge(canvas, center, ink, accent)
			"Dodge", "Roll":
				_dodge(canvas, center, ink, accent)
		# Key tag on the tile's top-left corner.
		var tag_width := maxf(18.0, font.get_string_size(key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 8.0)
		var tag := Rect2(corner + Vector2(-7, -8), Vector2(tag_width, 16))
		canvas.draw_rect(tag, Color(0.93, 0.9, 0.8))
		canvas.draw_rect(tag, Color(0.1, 0.1, 0.16), false, 1.0)
		canvas.draw_string(font, tag.position + Vector2(0, 12), key_text, HORIZONTAL_ALIGNMENT_CENTER, tag_width, 11, INK)
		var locked: bool = hints[i].size() > 3 and hints[i][3]
		if locked:
			canvas.draw_colored_polygon(_tile(corner), Color(0.05, 0.06, 0.11, 0.68))
		var title := LANG.t(action)
		var title_at := Vector2(corner.x - 20.0, TOP + TILE + 18.0)
		canvas.draw_string(font, title_at + Vector2(1, 1), title, HORIZONTAL_ALIGNMENT_CENTER, TILE + 40.0, 12, Color(0, 0, 0, 0.75))
		canvas.draw_string(font, title_at, title, HORIZONTAL_ALIGNMENT_CENTER, TILE + 40.0, 12, GOLD if lit else Color(IVORY, 0.4 if locked else 1.0))

# A square with clipped corners, like the dialogue box.
static func _tile(corner: Vector2) -> PackedVector2Array:
	var cut := 5.0
	return PackedVector2Array([corner + Vector2(cut, 0), corner + Vector2(TILE - cut, 0), corner + Vector2(TILE, cut), corner + Vector2(TILE, TILE - cut),
		corner + Vector2(TILE - cut, TILE), corner + Vector2(cut, TILE), corner + Vector2(0, TILE - cut), corner + Vector2(0, cut)])

# The closed umbrella mid-swing, with the crescent it cuts through the air.
static func _attack(canvas: CanvasItem, c: Vector2, ink: Color, accent: Color) -> void:
	canvas.draw_arc(c + Vector2(-4, 4), 19.0, -2.05, -0.05, 14, Color(accent, 0.45), 5.0, true)
	canvas.draw_arc(c + Vector2(-4, 4), 19.0, -1.85, -0.25, 14, accent, 2.0, true)
	canvas.draw_line(c + Vector2(-9, 9), c + Vector2(8, -8), ink, 5.0, true)
	canvas.draw_line(c + Vector2(8, -8), c + Vector2(13, -13), ink, 1.6, true)
	canvas.draw_arc(c + Vector2(-13, 9), 4.0, 0.1, PI + 0.5, 8, ink, 2.0, true)
	for spark in [Vector2(13, 2), Vector2(4, -15)]:
		canvas.draw_rect(Rect2(c + spark - Vector2(1.5, 1.5), Vector2(3, 3)), accent)

# The open umbrella held up as a shield.
static func _guard(canvas: CanvasItem, c: Vector2, ink: Color, accent: Color) -> void:
	var dome := PackedVector2Array()
	for i in 13:
		var angle := PI + PI * i / 12.0
		dome.append(c + Vector2(cos(angle) * 16.0, 1.0 + sin(angle) * 13.0))
	# Scalloped hem.
	for point in [Vector2(10.7, -2), Vector2(5.3, 1), Vector2(0, -2), Vector2(-5.3, 1), Vector2(-10.7, -2)]:
		dome.append(c + point)
	canvas.draw_colored_polygon(dome, ink)
	for rib: float in [-8.0, 0.0, 8.0]:
		canvas.draw_line(c + Vector2(0, -12), c + Vector2(rib, 0), accent, 1.2, true)
	canvas.draw_line(c + Vector2(0, -16), c + Vector2(0, -11), ink, 1.6, true)
	canvas.draw_line(c + Vector2(0, 0), c + Vector2(0, 12), ink, 2.0, true)
	canvas.draw_arc(c + Vector2(3, 12), 3.0, 0.0, PI, 8, ink, 2.0, true)

# The open umbrella seen from above, whirling.
static func _spin(canvas: CanvasItem, c: Vector2, ink: Color, accent: Color) -> void:
	canvas.draw_circle(c, 11.0, ink)
	for rib in 8:
		canvas.draw_line(c, c + Vector2.from_angle(rib * TAU / 8.0) * 11.0, accent, 1.0, true)
	canvas.draw_circle(c, 2.0, accent)
	for turn: float in [0.0, PI]:
		canvas.draw_arc(c, 16.0, turn + 0.3, turn + 1.9, 10, accent, 2.0, true)
		var tip := c + Vector2.from_angle(turn + 1.9) * 16.0
		canvas.draw_line(tip, tip + Vector2.from_angle(turn + 0.4) * 5.0, accent, 2.0, true)
		canvas.draw_line(tip, tip + Vector2.from_angle(turn + 3.2) * 5.0, accent, 2.0, true)

# The umbrella drawn back and thrust straight ahead, with the light gathered at its tip.
static func _charge(canvas: CanvasItem, c: Vector2, ink: Color, accent: Color) -> void:
	canvas.draw_line(c + Vector2(-15, 4), c + Vector2(9, 4), ink, 5.0, true)
	canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(8, -3), c + Vector2(17, 4), c + Vector2(8, 11)]), ink)
	canvas.draw_arc(c + Vector2(-15, 8), 4.0, PI * 0.5, PI * 1.5, 8, ink, 2.0, true)
	for ring: float in [7.0, 12.0]:
		canvas.draw_arc(c + Vector2(13, 4), ring, -1.0, 1.0, 8, accent, 1.6, true)
	for streak: float in [-9.0, -4.0]:
		canvas.draw_line(c + Vector2(-14, streak), c + Vector2(-2 + streak * 0.5, streak), accent, 1.6, true)

# A burst of speed.
static func _dodge(canvas: CanvasItem, c: Vector2, ink: Color, accent: Color) -> void:
	for shift: float in [-2.0, 8.0]:
		canvas.draw_polyline(PackedVector2Array([c + Vector2(shift - 6, -10), c + Vector2(shift + 4, 0), c + Vector2(shift - 6, 10)]), ink, 3.5, true)
	for streak in [[-6.0, 9.0], [0.0, 13.0], [6.0, 9.0]]:
		canvas.draw_line(c + Vector2(-16, streak[0]), c + Vector2(-16 + streak[1] * 0.6, streak[0]), accent, 2.0, true)
