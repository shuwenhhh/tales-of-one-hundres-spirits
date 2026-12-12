extends Node2D

# What only Xiaoyu can see in a stage. Before and after the fight, faint
# glimmers mark clues she can look at with E. When a spirit's strength is spent
# its wish is understood: a banner names the wish and the move it teaches, and a
# fragment appears somewhere she has to walk and jump to. In the last chapter,
# four fragments open the way to the closing story.
# Chapters only add this node; it reads their state and never changes the fight.

const WISHES := preload("res://scripts/wishes.gd")
const LANG := preload("res://scripts/lang.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const REACH := 44.0
const SHARD_LIFT := 96.0
const CALM := ["explore", "peace"]

var host: Node
var chapter := 1
# Checks run the chapters in test mode, where the trail stays out of the way.
var active := true
var clock := 0.0
var announced := false
var banner: Array = []
var banner_time := 0.0
var caption := ""
var caption_at := Vector2.ZERO
var caption_time := 0.0
var found: Array = []
var owned: Array = []
var take_time := 0.0

static func attach(owner_node: Node, number: int) -> Node2D:
	var trail: Node2D = load("res://scripts/wish_trail.gd").new()
	trail.host = owner_node
	trail.chapter = number
	trail.active = not bool(owner_node.get("test_mode"))
	trail.z_index = 5
	owner_node.add_child(trail)
	return trail

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if active:
		WISHES.refresh()
		found = WISHES.saved_list("clues")
		owned = WISHES.fragments()

func entry() -> Dictionary:
	return WISHES.ENTRIES[chapter]

func hero() -> Vector2:
	if "player" in host:
		return host.player
	return Vector2(host.x, host.y)

func won() -> bool:
	return str(host.phase) == "peace" and float(host.get(WISHES.STRENGTH[chapter])) <= 0.0

func shard_at() -> Vector2:
	return Vector2(entry()["shard"], WISHES.FLOORS[chapter] - SHARD_LIFT + sin(clock * 2.0) * 5.0)

func nearest_clue() -> int:
	if str(host.phase) not in CALM:
		return -1
	var clues: Array = entry()["clues"]
	for index in clues.size():
		if absf(hero().x - float(clues[index][0])) < REACH and hero().y > WISHES.FLOORS[chapter] - 30.0:
			return index
	return -1

func announce(lines: Array, seconds := 5.5) -> void:
	banner = lines
	banner_time = seconds

func _process(delta: float) -> void:
	if not active or bool(host.get("paused")):
		return
	clock += delta
	banner_time = maxf(0.0, banner_time - delta)
	caption_time = maxf(0.0, caption_time - delta)
	take_time = maxf(0.0, take_time - delta)
	if won():
		if not announced:
			announced = true
			WISHES.understand(chapter)
			var lines := [LANG.t("心愿 · ") + LANG.t(entry()["friend"]), LANG.t(entry()["wish"])]
			if entry()["gift"] != "":
				lines.append(LANG.t("学会了 ") + LANG.t(entry()["gift"]))
			if chapter not in owned:
				lines.append(LANG.t("有什么东西在亮着。去把它拾起来。"))
			announce(lines, 7.0)
		if chapter not in owned and (hero() + Vector2(0, -34)).distance_to(shard_at()) < 34.0:
			owned.append(chapter)
			WISHES.add_to_list("fragments", chapter)
			take_time = 1.2
			var closing := LANG.t("四片合成了一枚引路符。") if owned.size() >= 4 else LANG.t("集齐四片，才能去往下一处。")
			announce([LANG.t("拾起了心愿碎片  %d / 4") % owned.size(), closing], 5.0)
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or not event.pressed or event.echo or bool(host.get("paused")):
		return
	if event.physical_keycode == KEY_E:
		var index := nearest_clue()
		if index >= 0:
			var clue: Array = entry()["clues"][index]
			caption = LANG.t(clue[1])
			caption_at = Vector2(clue[0], WISHES.FLOORS[chapter] - 120.0)
			caption_time = 6.0
			var key := "%d_%d" % [chapter, index]
			if key not in found:
				found.append(key)
				WISHES.add_to_list("clues", key)
	elif event.physical_keycode == KEY_N and chapter == 4 and won() and owned.size() >= 4:
		get_tree().change_scene_to_file("res://scenes/epilogue.tscn")

func words(text: String, at: Vector2, size: int, colour: Color, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(FONT, at + Vector2(1, 1), text, align, width, size, Color(0, 0, 0, 0.7 * colour.a))
	draw_string(FONT, at, text, align, width, size, colour)

func plate(rect: Rect2, alpha: float) -> void:
	draw_rect(rect, Color(0.05, 0.06, 0.11, 0.86 * alpha))
	draw_rect(rect, Color(0.93, 0.86, 0.7, 0.7 * alpha), false, 1.0)

func _draw() -> void:
	if not active or bool(host.get("paused")) or bool(host.get("inventory").opened if host.get("inventory") != null else false):
		return
	var floor_y: float = WISHES.FLOORS[chapter]
	var phase := str(host.phase)
	# Glimmers over the clues: brighter while unread.
	if phase in CALM:
		var clues: Array = entry()["clues"]
		for index in clues.size():
			var read: bool = ("%d_%d" % [chapter, index]) in found
			var at := Vector2(clues[index][0], floor_y - 46.0 + sin(clock * 1.7 + index * 2.0) * 4.0)
			var shine := (0.35 if read else 0.9) * (0.65 + 0.35 * sin(clock * 3.1 + index))
			for ray in 4:
				var arm := Vector2.from_angle(ray * PI * 0.5 + clock * 0.6) * (7.0 if ray % 2 == 0 else 4.0)
				draw_line(at - arm, at + arm, Color(1.0, 0.95, 0.75, shine), 1.5, true)
			draw_circle(at, 2.0, Color(1, 1, 0.9, shine))
		var near := nearest_clue()
		if near >= 0 and caption_time <= 0.0:
			words(LANG.t("[E] 看一看"), Vector2(float(clues[near][0]) - 34.0, floor_y - 74.0), 15, Color("efd9a0"))
	if caption_time > 0.0:
		var fade := minf(1.0, caption_time / 0.6)
		var width := 330.0
		var lines := FONT.get_multiline_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, width - 24.0, 15)
		var box := Rect2(clampf(caption_at.x - width * 0.5, 14.0, 946.0 - width), caption_at.y - lines.y - 20.0, width, lines.y + 20.0)
		plate(box, fade)
		draw_multiline_string(FONT, box.position + Vector2(12, 24), caption, HORIZONTAL_ALIGNMENT_LEFT, width - 24.0, 15, -1, Color(0.95, 0.92, 0.84, fade))
	# The fragment, waiting to be picked up.
	if won() and chapter not in owned:
		var at := shard_at()
		var pulse := 0.6 + 0.4 * sin(clock * 3.0)
		draw_circle(at, 22.0 + 4.0 * pulse, Color(1.0, 0.9, 0.6, 0.12 + 0.1 * pulse))
		draw_set_transform(at, sin(clock * 1.3) * 0.25, Vector2.ONE)
		WISHES.draw_quarter(self, Vector2(-7, 7), 20.0, chapter - 1, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for ray in 6:
			var arm := Vector2.from_angle(ray * TAU / 6.0 + clock) * (26.0 + 6.0 * pulse)
			draw_line(at + arm * 0.8, at + arm, Color(1, 0.96, 0.8, 0.7 * pulse), 1.5, true)
		draw_line(Vector2(at.x, floor_y - 6.0), Vector2(at.x, at.y + 26.0), Color(1.0, 0.92, 0.7, 0.12), 2.0)
	if take_time > 0.0:
		var burst := 1.0 - take_time / 1.2
		draw_arc(shard_at(), 20.0 + burst * 60.0, 0.0, TAU, 32, Color(1.0, 0.93, 0.7, 1.0 - burst), 2.5, true)
	# The four fragments, top right, once the first wish is understood.
	if not owned.is_empty() or won():
		WISHES.draw_waymark(self, Vector2(916, 112), 17.0, owned)
	if banner_time > 0.0:
		var fade := minf(1.0, banner_time / 0.7)
		var box := Rect2(250, 112, 460, 26.0 + banner.size() * 24.0)
		plate(box, fade)
		for index in banner.size():
			words(banner[index], Vector2(box.position.x, box.position.y + 28.0 + index * 24.0), 19 if index == 0 else 16,
				Color(Color("ffe0a8") if index == 0 else Color("efe6d2"), fade), box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	elif chapter == 4 and won():
		var ready := owned.size() >= 4
		var box := Rect2(250, 112, 460, 38)
		plate(box, 1.0)
		var line := LANG.t("引路符亮了 · 按 N 去往下一处") if ready else LANG.t("还差 %d 片心愿碎片 · 回到之前的地方找找") % (4 - owned.size())
		words(line, Vector2(box.position.x, box.position.y + 25.0), 16, Color("ffe0a8") if ready else Color("efe6d2"), box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
