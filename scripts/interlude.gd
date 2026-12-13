extends Node2D

# The road between two chapters. The place she is walking into shows dimly
# behind the chapter's name and a line about the way there, with the sky
# lantern as far as she has pieced it together. It moves on by itself, or at
# once on a key. The dark before and after it is the chapter transition's.

const WISHES := preload("res://scripts/wishes.gd")
const LANG := preload("res://scripts/lang.gd")
const TRANSITION := preload("res://scripts/scene_transition.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const SCENE := "res://scenes/interlude.tscn"
const HOLD := 6.5
const ROADS := {
	2: ["CHAPTER 2 · WISTERIA RAIN", "雨还在下。伞里多了一层蚕丝。\n小语顺着石阶往下走，闻到了花香。"],
	3: ["CHAPTER 3 · FOX WEDDING", "紫藤的花落了一路。\n山道上亮起一串红灯笼，像是谁家在办喜事。"],
	4: ["CHAPTER 4 · BORROWED SMILES", "下了山，雨里飘来糖的味道。\n镇口的夜市还没有散。"],
}

# The chapter being walked into; set by the chapter being left.
static var upcoming := 2

var clock := 0.0
var leaving := false
var stage: Texture2D
var owned: Array = []
var heard: Array = []

# Leave `tree`'s chapter for the road to chapter `next`.
static func go(tree: SceneTree, next: int, on_failure := Callable()) -> Error:
	upcoming = next
	return TRANSITION.start(tree, SCENE, on_failure)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stage = load("res://assets/effects/scenes/stage_%d.png" % upcoming)
	owned = WISHES.fragments()
	heard = WISHES.heard()

func _process(delta: float) -> void:
	clock += delta
	if clock >= HOLD and not leaving:
		leave()
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and clock > 1.2:
		leave()

func leave() -> void:
	if leaving:
		return
	leaving = TRANSITION.start(get_tree(), "res://chapter%d.tscn" % upcoming) == OK

func _draw() -> void:
	# The place ahead, far off in the rain: dim, and drifting slowly closer.
	var drift := 1.04 + 0.03 * minf(1.0, clock / HOLD)
	var size := Vector2(960, 540) * drift
	draw_texture_rect(stage, Rect2((Vector2(960, 540) - size) * 0.5, size), false, Color(0.3, 0.3, 0.4))
	draw_rect(Rect2(0, 0, 960, 540), Color(0.02, 0.025, 0.06, 0.62))
	for drop in 70:
		var fall := fposmod(drop * 61.7 + clock * (230.0 + drop % 6 * 20.0), 560.0)
		var across := fposmod(drop * 211.3 - fall * 0.05, 960.0)
		draw_line(Vector2(across, fall), Vector2(across + 0.5, fall - 9.0), Color(0.8, 0.85, 0.95, 0.1), 1.0, true)
	var road: Array = ROADS[upcoming]
	var title_in := smoothstep(0.3, 1.3, clock)
	var words_in := smoothstep(1.2, 2.4, clock)
	WISHES.draw_waymark(self, Vector2(480, 150), 40.0, owned, title_in, heard)
	draw_string(FONT, Vector2(0, 268), LANG.t(road[0]), HORIZONTAL_ALIGNMENT_CENTER, 960.0, 30, Color(0.96, 0.9, 0.78, title_in))
	draw_line(Vector2(400, 288), Vector2(560, 288), Color(0.96, 0.9, 0.78, 0.4 * title_in), 1.0)
	draw_multiline_string(FONT, Vector2(160, 330), LANG.t(road[1]), HORIZONTAL_ALIGNMENT_CENTER, 640.0, 18, -1, Color(0.9, 0.87, 0.8, words_in))
