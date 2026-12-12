extends Node2D

# The closing story, reached from the last chapter once all four fragments are
# held. The lines come up one at a time over the night market while the four
# fragments turn into the waymark; any key moves on, and the last one returns
# to the main menu.

const WISHES := preload("res://scripts/wishes.gd")
const LANG := preload("res://scripts/lang.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const STAGE := preload("res://assets/effects/scenes/stage_4.png")
const LINES := [
	"小语能看见别人看不见的东西。",
	"别人只看见一架纺车、一棵紫藤、一条山路、一个糖葫芦摊。",
	"她看见的是雨夜里纺线的婆婆，花下不敢开口的紫藤，红线尽头戴面具的人，换了一张又一张脸的纸灯。",
	"每一个，都攥着一个没能说出口的心愿。",
	"她没有替谁把心愿实现。她只是留下来，听完了。",
	"听懂一个心愿，伞就多学会一件事；也多留下一片碎片。",
	"四片碎片在伞下合成了一枚引路符，亮着，指向雨停的方向。",
	"那里还有她没到过的地方，和还没有人听过的心愿。",
	"—— 未完待续 ——",
]
const HOLD := 0.9

var index := 0
var age := 0.0
var clock := 0.0

func _process(delta: float) -> void:
	age += delta
	clock += delta
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or age < HOLD:
		return
	if index >= LINES.size() - 1:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return
	index += 1
	age = 0.0

func _draw() -> void:
	draw_texture_rect(STAGE, Rect2(0, 0, 960, 540), false, Color(0.42, 0.42, 0.5))
	draw_rect(Rect2(0, 0, 960, 540), Color(0.03, 0.03, 0.08, 0.55))
	# The four fragments drift in and close into the waymark as the story goes on.
	var joined := clampf((index + minf(1.0, age)) / float(LINES.size() - 3), 0.0, 1.0)
	var centre := Vector2(480, 170)
	for quarter in 4:
		var away := Vector2.from_angle(-PI * 0.25 + quarter * PI * 0.5) * 70.0 * (1.0 - joined) * (1.0 - joined)
		WISHES.draw_quarter(self, centre + away + Vector2(0, sin(clock * 1.4 + quarter) * 3.0), 54.0, quarter, true)
	if joined >= 1.0:
		var pulse := 0.5 + 0.5 * sin(clock * 2.0)
		draw_arc(centre, 64.0 + 6.0 * pulse, 0.0, TAU, 48, Color(1.0, 0.93, 0.7, 0.35 + 0.3 * pulse), 2.0, true)
	var fade := minf(1.0, age / 0.8)
	var text := LANG.t(LINES[index])
	var last := index == LINES.size() - 1
	draw_multiline_string(FONT, Vector2(160, 330), text, HORIZONTAL_ALIGNMENT_CENTER, 640.0, 24 if last else 21, -1, Color(0.96, 0.92, 0.82, fade))
	if age >= HOLD:
		var prompt := LANG.t("按任意键返回主菜单") if last else LANG.t("按任意键继续")
		draw_string(FONT, Vector2(0, 500), prompt, HORIZONTAL_ALIGNMENT_CENTER, 960.0, 14, Color(0.9, 0.86, 0.75, 0.45 + 0.25 * sin(clock * 3.0)))
