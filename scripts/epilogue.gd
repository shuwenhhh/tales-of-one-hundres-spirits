extends Node2D

# The closing story, reached from the last chapter once all four fragments are
# held. The lines come up one at a time over the night market while the four
# fragments turn into the waymark; any key moves on. Before the last line the
# player may write one wish of their own: it leaves as a paper lantern, and
# hangs in the sky of the main menu from then on.

const WISHES := preload("res://scripts/wishes.gd")
const LANG := preload("res://scripts/lang.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const STAGE := preload("res://assets/effects/scenes/stage_4.png")
const GIRL := preload("res://assets/chapter1/pixel/girl/pose_0.png")
const GROUND := 438.0
const HOLD_TIME := 1.4
const LINES := [
	"小语能看见别人看不见的东西。",
	"别人只看见一架纺车、一棵紫藤、一条山路、一个糖葫芦摊。",
	"她看见的是雨夜里纺线的婆婆，花下不敢开口的紫藤，红线尽头戴面具的人，换了一张又一张脸的纸灯。",
	"每一个，都攥着一个没能说出口的心愿。",
	"她没有替谁把心愿实现。她只是留下来，听完了。",
	"听懂一个心愿，伞就多学会一件事；也多留下一片碎片。",
	"四片碎片在伞下糊成了一盏孔明灯，亮着，等人把心愿写上去。",
	"那里还有她没到过的地方，和还没有人听过的心愿。",
	"—— 未完待续 ——",
]
const UNHEARD := "有的心愿她听懂了，有的还没有。裂着的碎片，在等她回去。"
const HOLD := 0.9
const FLOAT_TIME := 6.0

var index := 0
var heard: Array = []
# "story", "write", then "hold" (the lantern comes down into her hands and
# Space lets it go), "float" and "end".
var stage := "story"
var field: LineEdit
var wish := ""
var age := 0.0
var clock := 0.0

func _ready() -> void:
	heard = WISHES.heard()
	field = LineEdit.new()
	field.position = Vector2(250, 322)
	field.size = Vector2(460, 44)
	field.max_length = 24
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.placeholder_text = LANG.t("写在这里")
	field.add_theme_font_override("font", FONT)
	field.add_theme_font_size_override("font_size", 21)
	field.add_theme_color_override("font_color", Color("fff0cf"))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.06, 0.11, 0.8)
	box.border_color = Color(0.93, 0.86, 0.7, 0.7)
	box.set_border_width_all(1)
	for state in ["normal", "focus"]:
		field.add_theme_stylebox_override(state, box)
	field.text_submitted.connect(release)
	field.hide()
	add_child(field)

func line(number: int) -> String:
	if number == 4 and heard.size() < 4:
		return UNHEARD
	return LINES[number]

func release(text: String) -> void:
	if stage != "write":
		return
	field.hide()
	field.release_focus()
	wish = text.strip_edges()
	age = 0.0
	WISHES.hang_lantern(wish)
	stage = "hold"

func _process(delta: float) -> void:
	age += delta
	clock += delta
	if stage == "float" and age >= FLOAT_TIME:
		stage = "end"
		age = 0.0
	queue_redraw()

# The field takes the typing while a wish is being written; Esc leaves it empty.
func _input(event: InputEvent) -> void:
	if stage == "write" and event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		release("")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or age < HOLD:
		return
	if stage == "end":
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	elif stage == "hold":
		if event.physical_keycode == KEY_SPACE and age >= HOLD_TIME:
			stage = "float"
			age = 0.0
	elif stage == "story":
		age = 0.0
		if index >= LINES.size() - 2:
			stage = "write"
			field.show()
			field.grab_focus()
		else:
			index += 1

func _draw() -> void:
	draw_texture_rect(STAGE, Rect2(0, 0, 960, 540), false, Color(0.42, 0.42, 0.5))
	draw_rect(Rect2(0, 0, 960, 540), Color(0.03, 0.03, 0.08, 0.55))
	# Once hers is let go, the town's lanterns follow it up, far off.
	if stage in ["float", "end"]:
		var since := age + (0.0 if stage == "float" else FLOAT_TIME)
		for number in 34:
			var start := 0.4 + fposmod(number * 0.61, 5.0)
			if since < start:
				continue
			var climb := (since - start) * (18.0 + number % 5 * 5.0)
			var place := Vector2(fposmod(number * 173.7, 940.0) + 10.0 + sin(since * 0.6 + number) * 9.0, 400.0 - fposmod(number * 37.0, 60.0) - climb)
			if place.y > -30.0:
				WISHES.draw_waymark(self, place, 5.0 + number % 4 * 1.6, [1, 2, 3, 4], clampf((since - start) / 1.2, 0.0, 1.0) * 0.8)
	# Xiaoyu, under the market's lights.
	var lifted := stage in ["hold", "float", "end"]
	draw_set_transform(Vector2(480, GROUND), 0.0, Vector2(1.6, 1.6))
	draw_texture(GIRL, Vector2(-16, -65), Color(0.8, 0.8, 0.88))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The four panels drift in and close into the lantern as the story goes on.
	# With a wish on it, it comes down into her hands; Space lets it go.
	var joined := 1.0 if stage != "story" else clampf((index + minf(1.0, age)) / float(LINES.size() - 3), 0.0, 1.0)
	var centre := Vector2(480, 180)
	var radius := 56.0
	var hands := Vector2(480, GROUND - 158.0)
	var rise := 0.0
	if stage == "hold":
		var settle := smoothstep(0.0, HOLD_TIME, age)
		centre = centre.lerp(hands + Vector2(0, sin(clock * 1.6) * 2.0), settle)
		radius = lerpf(56.0, 34.0, settle)
	elif stage == "float":
		rise = age / FLOAT_TIME
		centre = hands + Vector2(sin(age * 1.1) * 34.0 * rise, -430.0 * rise * rise - 60.0 * rise)
		radius = 34.0 - 12.0 * rise
	if stage != "end":
		if joined >= 1.0:
			WISHES.draw_waymark(self, centre, radius, [1, 2, 3, 4], 1.0, heard)
		else:
			for quarter in 4:
				var away := Vector2((quarter - 1.5) * 44.0, sin(clock * 1.4 + quarter) * 4.0) * (1.0 - joined) * (1.0 - joined)
				WISHES.draw_quarter(self, centre + away, 56.0, quarter, true, 1.0, (quarter + 1) not in heard)
	if lifted and stage == "hold":
		# Her arms, up to the lantern's rim.
		for side in [-1.0, 1.0]:
			draw_line(Vector2(480 + side * 9.0, GROUND - 70.0), WISHES.lantern_point(centre, radius, side * 0.7, 1.0), Color(0.86, 0.78, 0.72, smoothstep(0.5, 1.0, age / HOLD_TIME)), 2.5, true)
	var fade := minf(1.0, age / 0.8)
	var prompt := LANG.t("按任意键继续")
	if stage == "story":
		draw_multiline_string(FONT, Vector2(160, 290), LANG.t(line(index)), HORIZONTAL_ALIGNMENT_CENTER, 640.0, 21, -1, Color(0.96, 0.92, 0.82, fade))
	elif stage == "write":
		draw_multiline_string(FONT, Vector2(160, 278), LANG.t("小语听完了四个心愿。你呢？"), HORIZONTAL_ALIGNMENT_CENTER, 640.0, 21, -1, Color(0.96, 0.92, 0.82, fade))
		draw_string(FONT, Vector2(0, 306), LANG.t("把你自己的心愿写在灯上，放它飞走。"), HORIZONTAL_ALIGNMENT_CENTER, 960.0, 15, Color(0.9, 0.86, 0.75, 0.75 * fade))
		prompt = LANG.t("回车放飞 · Esc 不写")
	elif stage == "hold":
		draw_string(FONT, Vector2(0, 150), wish, HORIZONTAL_ALIGNMENT_CENTER, 960.0, 22, Color(1.0, 0.94, 0.8, fade))
		prompt = LANG.t("按空格，放手") if age >= HOLD_TIME else ""
	elif stage == "float":
		var words_fade := clampf(1.0 - (rise - 0.45) / 0.3, 0.0, 1.0)
		draw_string(FONT, Vector2(0, 150), wish, HORIZONTAL_ALIGNMENT_CENTER, 960.0, 22, Color(1.0, 0.94, 0.8, words_fade))
		prompt = ""
	else:
		draw_multiline_string(FONT, Vector2(160, 200), LANG.t(LINES[LINES.size() - 1]), HORIZONTAL_ALIGNMENT_CENTER, 640.0, 24, -1, Color(0.96, 0.92, 0.82, fade))
		draw_string(FONT, Vector2(0, 242), LANG.t("孔明灯升上去了。它会一直亮在主菜单的夜空里。"), HORIZONTAL_ALIGNMENT_CENTER, 960.0, 15, Color(0.9, 0.86, 0.75, 0.75 * fade))
		prompt = LANG.t("按任意键返回主菜单")
	if age >= HOLD and prompt != "":
		draw_string(FONT, Vector2(0, 500), prompt, HORIZONTAL_ALIGNMENT_CENTER, 960.0, 14, Color(0.9, 0.86, 0.75, 0.45 + 0.25 * sin(clock * 3.0)))
