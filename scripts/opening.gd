extends Node2D

# The opening film, played when a new journey begins. Xiaoyu arrives in the
# rainy town with her father and mother; then, four times, the picture shows
# what everyone else sees (a silkworm, a fallen blossom, a mask, a paper
# lantern) and turns, without a cut, into what she sees there. The pictures are
# story illustrations (assets/cg) that drift slowly under rain and floating
# lights. After the title the prologue starts. Esc, Enter or Space skips it.

const LANG := preload("res://scripts/lang.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const NEXT := "res://chapter0.tscn"
const PLAIN := 6.0          # a shot of one picture
const TURNING := 8.8        # a shot that turns from one picture into another
const TURN_AT := 3.1        # when the turn begins, and how long it takes
const TURN_TIME := 1.7
const FADE := 1.5
const TITLE_TIME := 4.6
const TOP := 46.0
const BOTTOM := 494.0

# Each shot: the picture, the picture it turns into ("" for none), where the
# camera starts and ends (0..1 across what does not fit on screen), how far it
# starts and ends zoomed in, the lines over the first picture and over the second.
const SHOTS := [
	["0", "", Vector2(0.5, 0.2), Vector2(0.5, 0.75), 1.2, 1.04, ["小语跟着爸爸妈妈，搬到了一个总在下雨的地方。"], []],
	["2", "", Vector2(0.2, 0.5), Vector2(0.75, 0.4), 1.05, 1.2, ["大人们说，这里什么也没有。", "可是小语看得见。"], []],
	["3a", "3", Vector2(0.05, 0.75), Vector2(0.3, 0.45), 1.45, 1.12, ["别人眼里，纺车上只是一条蚕。"], ["小语看见的，是纺了一辈子线的蚕婆婆。"]],
	["4a", "4", Vector2(0.45, 0.9), Vector2(0.4, 0.5), 1.4, 1.1, ["别人眼里，井边只是一串落花。"], ["小语看见的，是等了很久的女孩。"]],
	["5a", "5", Vector2(0.05, 0.6), Vector2(0.35, 0.5), 1.4, 1.1, ["竹子上挂着一张狐狸面具。"], ["那是拦在路口、想把她送出去的人。"]],
	["6a", "6", Vector2(0.3, 0.95), Vector2(0.45, 0.7), 1.4, 1.12, ["摊子前搁着一盏纸灯。"], ["那是不知道该用哪张脸的小妖。"]],
	["7", "", Vector2(0.5, 0.75), Vector2(0.5, 0.35), 1.2, 1.02, ["它们各自攥着一个没能说出口的心愿。", "她撑开伞，走进雨里。"], []],
]

var pictures: Dictionary = {}
var starts: Array[float] = []
var film := 0.0
var clock := 0.0
var leaving := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for shot in SHOTS:
		starts.append(film)
		film += length(shot)
		for name in [shot[0], shot[1]]:
			if name != "" and not pictures.has(name):
				pictures[name] = load("res://assets/cg/opening_%s.jpg" % name)

func length(shot: Array) -> float:
	return PLAIN if shot[1] == "" else TURNING

func total() -> float:
	return film + TITLE_TIME

func leave() -> void:
	if leaving:
		return
	leaving = true
	if preload("res://scripts/scene_transition.gd").start(get_tree(), NEXT) != OK:
		get_tree().change_scene_to_file(NEXT)

func _process(delta: float) -> void:
	clock += delta
	if clock >= total():
		leave()
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]:
		leave()

# One illustration filling the screen between the film bars, at this moment of the shot's slow move.
func picture(shot: Array, name: String, progress: float, alpha: float) -> void:
	if alpha <= 0.0:
		return
	var texture: Texture2D = pictures[name]
	var frame := Vector2(960.0, BOTTOM - TOP)
	var eased := smoothstep(0.0, 1.0, progress)
	var zoom: float = lerpf(shot[4], shot[5], eased)
	# The part of the picture that covers the frame exactly, then zoomed in.
	var cover := minf(texture.get_width() / frame.x, texture.get_height() / frame.y)
	var view := frame * cover / zoom
	var spare := texture.get_size() - view
	var corner: Vector2 = (shot[2] as Vector2).lerp(shot[3], eased) * spare
	draw_texture_rect_region(texture, Rect2(Vector2(0, TOP), frame), Rect2(corner, view), Color(1, 1, 1, alpha))

# How far a turning shot has turned into its second picture, 0..1.
func turned(shot: Array, within: float) -> float:
	if shot[1] == "":
		return 0.0
	return smoothstep(0.0, 1.0, clampf((within - TURN_AT) / TURN_TIME, 0.0, 1.0))

# A whole shot at a moment of its own time, both of its pictures under one camera move.
func shot_picture(index: int, within: float, alpha: float) -> void:
	var shot: Array = SHOTS[index]
	var progress := (within + (FADE if index > 0 else 0.0)) / (length(shot) + FADE)
	var turn := turned(shot, within)
	picture(shot, shot[0], progress, alpha)
	if turn > 0.0:
		picture(shot, shot[1], progress, alpha * turn)

func rain(alpha: float) -> void:
	for index in 90:
		var seed_value := fposmod(sin(index * 12.9898) * 43758.5453, 1.0)
		var x := fposmod(seed_value * 1100.0 - clock * (60.0 + 40.0 * seed_value), 1100.0) - 60.0
		var y := fposmod(seed_value * 7919.0 + clock * (560.0 + 280.0 * seed_value), 600.0) - 30.0
		draw_line(Vector2(x, y), Vector2(x - 5.0, y + 20.0), Color(0.85, 0.9, 1.0, (0.12 + 0.16 * seed_value) * alpha), 1.0)

# The small lights only Xiaoyu sees: they gather when a picture turns.
func lights(alpha: float) -> void:
	for index in 26:
		var seed_value := fposmod(sin(index * 78.233) * 43758.5453, 1.0)
		var x := fposmod(seed_value * 960.0 + sin(clock * 0.4 + index) * 40.0, 960.0)
		var y := BOTTOM - fposmod(seed_value * 3571.0 + clock * (9.0 + 14.0 * seed_value), BOTTOM - TOP)
		var glow := (0.35 + 0.65 * maxf(0.0, sin(clock * (0.8 + seed_value) + index * 2.1))) * alpha
		draw_circle(Vector2(x, y), 5.0, Color(1.0, 0.93, 0.7, 0.1 * glow))
		draw_circle(Vector2(x, y), 1.6, Color(1.0, 0.97, 0.85, 0.75 * glow))

func line(text: String, y: float, size: int, alpha: float) -> void:
	if alpha <= 0.0:
		return
	for shade in [Vector2(1, 1), Vector2(-1, 1), Vector2(0, 2)]:
		draw_string(FONT, Vector2(shade.x, y + shade.y), text, HORIZONTAL_ALIGNMENT_CENTER, 960.0, size, Color(0, 0, 0, 0.7 * alpha))
	draw_string(FONT, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 960.0, size, Color(0.98, 0.94, 0.84, alpha))

# Lines come up one after another across their span of the shot and leave together.
func lines(texts: Array, since: float, span: float) -> void:
	var each := (span - 1.2) / maxf(1.0, texts.size())
	for row in texts.size():
		var age := since - 0.4 - row * each
		line(LANG.t(texts[row]), BOTTOM - 44.0 + row * 30.0 - (texts.size() - 1) * 30.0, 21, clampf(age / 0.8, 0.0, 1.0) * clampf((span - 0.2 - since) / 0.6, 0.0, 1.0))

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.02, 0.02, 0.05))
	var last := SHOTS.size() - 1
	if clock < film:
		var index := last
		while index > 0 and clock < starts[index]:
			index -= 1
		var shot: Array = SHOTS[index]
		var within := clock - starts[index]
		var span := length(shot)
		shot_picture(index, within, 1.0)
		# The next shot comes up through the end of this one, already moving.
		if within > span - FADE and index < last:
			var rising := (within - (span - FADE)) / FADE
			shot_picture(index + 1, rising * FADE - FADE, smoothstep(0.0, 1.0, rising))
		# A breath of light as the ordinary thing gives way to what she sees.
		var turn := turned(shot, within)
		draw_rect(Rect2(0, TOP, 960, BOTTOM - TOP), Color(1.0, 0.96, 0.85, 0.22 * sin(turn * PI)))
		for band in 8:
			draw_rect(Rect2(0, BOTTOM - 96.0 + band * 12.0, 960, 12), Color(0.02, 0.02, 0.06, 0.07 * (band + 1)))
		rain(1.0)
		lights(1.0 + 1.5 * sin(turn * PI))
		if shot[1] == "":
			lines(shot[6], within, span - FADE * 0.5)
		else:
			lines(shot[6], within, TURN_AT + 0.4)
			lines(shot[7], within - TURN_AT - TURN_TIME * 0.6, span - TURN_AT - TURN_TIME * 0.6 - FADE * 0.5)
		draw_rect(Rect2(0, 0, 960, 540), Color(0.02, 0.02, 0.05, maxf(0.0, 1.0 - clock / 1.4)))
	else:
		var since := clock - film
		var show := minf(1.0, since / 1.2) * clampf((TITLE_TIME - since) / 0.9, 0.0, 1.0)
		picture(SHOTS[last], SHOTS[last][0], 1.0, 1.0 - 0.6 * minf(1.0, since / 1.2))
		draw_rect(Rect2(0, 0, 960, 540), Color(0.02, 0.02, 0.05, clampf(1.0 - (TITLE_TIME - since) / 0.9, 0.0, 1.0)))
		rain(1.0)
		lights(1.0)
		line(LANG.t("百灵物语"), 250.0, 48, show)
		if LANG.is_zh():
			line("TALES OF A HUNDRED SPIRITS", 292.0, 17, show * 0.85)
	# Film bars, and how to skip.
	draw_rect(Rect2(0, 0, 960, TOP), Color(0.02, 0.02, 0.05))
	draw_rect(Rect2(0, BOTTOM, 960, 540.0 - BOTTOM), Color(0.02, 0.02, 0.05))
	draw_string(FONT, Vector2(0, 524), LANG.t("Esc · 跳过"), HORIZONTAL_ALIGNMENT_RIGHT, 936.0, 13, Color(0.9, 0.86, 0.75, 0.5))
