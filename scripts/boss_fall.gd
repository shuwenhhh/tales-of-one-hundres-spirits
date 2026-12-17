extends Node2D

# The beat between the last blow and the talk that follows it. The spirit is
# knocked back, sways, and sinks to the ground while what it was holding on to
# lifts off it as motes of light. Then the picture goes slowly dark, the
# chapter sets up what comes next under cover of the dark, and the light comes
# back on the conversation. Chapters start it at the final hit, bend their own
# drawing of the spirit with offset(), lean() and sink(), and are called back
# in the dark. dip() is the dark and the light alone, for any other change of
# view.

const TIME := 2.1
const DARK := 0.75
const LIGHT := 0.9
const DROP_AT := 0.95

var time := -1.0
var at := Vector2.ZERO
var away := 1.0
var tint := Color.WHITE
var done := Callable()
var fallen := false
var veil: ColorRect

func _ready() -> void:
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# Over the stage and its dialogue box, under the pack and the pause screen.
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	veil = ColorRect.new()
	veil.color = Color(0.02, 0.025, 0.05, 0.0)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# where: the middle of the spirit. side: +1 if it is to the right of Xiaoyu.
func start(where: Vector2, side: float, colour: Color, then := Callable()) -> void:
	time = 0.0
	at = where
	away = 1.0 if side >= 0.0 else -1.0
	tint = colour
	done = then
	fallen = true

# Dark, then `then`, then light again.
func dip(then := Callable()) -> void:
	time = TIME
	done = then
	fallen = false

# True from the start until the chapter has been called back.
func busy() -> bool:
	return time >= 0.0 and time < TIME + DARK

# 0 while the spirit stands, 1 while it is down. It is back on its feet by the
# time the light returns.
func down() -> float:
	if not fallen or time < 0.0 or time >= TIME + DARK:
		return 0.0
	return smoothstep(DROP_AT, DROP_AT + 0.4, time)

func struck() -> float:
	if not fallen or time < 0.0 or time >= TIME:
		return 0.0
	return smoothstep(0.0, 0.12, time) * (1.0 - smoothstep(0.5, DROP_AT, time))

func offset() -> Vector2:
	if not fallen or time < 0.0 or time >= TIME + DARK:
		return Vector2.ZERO
	return Vector2(away * 16.0 * smoothstep(0.0, 0.3, time), 0.0)

# Thrown back by the blow, swaying, then slumping forward as it goes down.
func lean() -> float:
	if not fallen or time < 0.0 or time >= TIME + DARK:
		return 0.0
	var sway := sin(time * 9.0) * 0.05 * (1.0 - smoothstep(0.4, DROP_AT, time))
	return away * (0.2 * struck() - 0.17 * down()) + sway

func sink() -> Vector2:
	var low := down()
	return Vector2(1.0 + 0.07 * low, 1.0 - 0.24 * low)

func _process(delta: float) -> void:
	if time < 0.0:
		return
	var before := time
	time += delta
	if before < TIME + DARK and time >= TIME + DARK:
		veil.color.a = 1.0
		if done.is_valid():
			done.call()
	if time < TIME:
		veil.color.a = 0.0
	elif time < TIME + DARK:
		veil.color.a = smoothstep(0.0, 1.0, (time - TIME) / DARK)
	else:
		veil.color.a = 1.0 - smoothstep(0.0, 1.0, (time - TIME - DARK) / LIGHT)
	if time >= TIME + DARK + LIGHT:
		veil.color.a = 0.0
		time = -1.0
	queue_redraw()

func _draw() -> void:
	if not fallen or time < 0.0 or time >= TIME + DARK:
		return
	# The blow: a flash over everything and a ring going out from it.
	if time < 0.3:
		draw_rect(Rect2(0, 0, 960, 540), Color(1, 1, 1, 0.5 * (1.0 - time / 0.3)))
	if time < 0.7:
		var spread := time / 0.7
		draw_arc(at, 24.0 + 150.0 * sqrt(spread), 0.0, TAU, 48, Color(tint, 0.8 * (1.0 - spread)), 3.0 * (1.0 - spread) + 1.0, true)
	# What it was holding on to lifts off it, slowly, as motes of light.
	for mote in 46:
		var born := 0.15 + fposmod(mote * 0.137, 1.6)
		if time < born:
			continue
		var age := time - born
		var life := 1.1 + fposmod(mote * 0.31, 0.7)
		if age > life:
			continue
		var along := age / life
		var start := at + Vector2(sin(mote * 2.4) * 30.0, cos(mote * 1.7) * 44.0 + 8.0)
		var place := start + Vector2(sin(age * 2.2 + mote) * 12.0 + away * 10.0 * along, -70.0 * along - 40.0 * along * along)
		var glow := sin(along * PI)
		draw_circle(place, 5.0 * glow + 1.0, Color(tint, 0.14 * glow))
		draw_circle(place, 1.8 * glow + 0.6, Color(1.0, 0.98, 0.9, 0.9 * glow))
	# Dust where it comes down.
	if time >= DROP_AT + 0.18:
		var puff := (time - DROP_AT - 0.18) / 0.7
		if puff < 1.0:
			var ground := at.y + 58.0
			for side in [-1.0, 1.0]:
				for grain in 5:
					var reach := (14.0 + grain * 9.0) * sqrt(puff)
					draw_circle(Vector2(at.x + away * 12.0 + side * reach, ground - 3.0 - grain * 1.5 * puff), (5.0 - grain * 0.6) * (1.0 - puff) + 1.0, Color(0.9, 0.9, 0.95, 0.28 * (1.0 - puff)))
