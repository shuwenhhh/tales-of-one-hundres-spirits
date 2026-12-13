extends Node2D

# What only Xiaoyu can see in a stage. Nothing shows until a spirit's strength
# is spent. Then faint glimmers mark clues she can look at with E, and she has
# to work out what its wish was. Each clue she has read rules out one wrong
# guess. The right guess hears the wish and leaves a whole piece of lantern paper; a wrong
# one leaves a torn piece, which mends if she comes back and answers rightly.
# The move is taught either way. The piece waits somewhere she has to jump to.
# In the last chapter, four pieces make the sky lantern that opens the closing
# story. Everything it says is said in the same box as the chapters' dialogue,
# at the bottom of the screen; what a wish says is read in the pack.
# Chapters only add this node; it reads their state and never changes the fight.

const WISHES := preload("res://scripts/wishes.gd")
const LANG := preload("res://scripts/lang.gd")
const DIALOGUE := preload("res://scripts/dialogue_box.gd")
const KEY_HINTS := preload("res://scripts/key_hints.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const REACH := 44.0
const SHARD_LIFT := 78.0
const CALM := ["explore", "peace"]
const LINE_TIME := 5.0

var host: Node
var chapter := 1
# Checks run the chapters in test mode, where the trail stays out of the way.
var active := true
var clock := 0.0
var announced := false
var found: Array = []
var owned: Array = []
var heard: Array = []
# The fight is over and she has not answered yet.
var asking := false
# Lines waiting to be said, each [who, what], and how long the first has left.
var lines: Array = []
var line_time := 0.0
var clue_shown := -1
var clue_time := 0.0
var take_time := 0.0
var box: Control
var said := ""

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
		heard = WISHES.heard()

func _exit_tree() -> void:
	KEY_HINTS.hidden = false

func entry() -> Dictionary:
	return WISHES.ENTRIES[chapter]

func hero() -> Vector2:
	if "player" in host:
		return host.player
	return Vector2(host.x, host.y)

func won() -> bool:
	return str(host.phase) == "peace" and float(host.get(WISHES.STRENGTH[chapter])) <= 0.0

func quiet() -> bool:
	return bool(host.get("paused")) or (host.get("inventory") != null and host.get("inventory").opened)

func shard_at() -> Vector2:
	return Vector2(entry()["shard"], WISHES.FLOORS[chapter] - SHARD_LIFT + sin(clock * 2.0) * 5.0)

func nearest_clue() -> int:
	if not won():
		return -1
	var clues: Array = entry()["clues"]
	for index in clues.size():
		if absf(hero().x - float(clues[index][0])) < REACH and hero().y > WISHES.FLOORS[chapter] - 30.0:
			return index
	return -1

func tell(who: String, what: String) -> void:
	if lines.is_empty():
		line_time = LINE_TIME
	lines.append([who, what])

# Which answers the clues she has read have ruled out.
func ruled_out(answer: int) -> bool:
	return answer > 0 and ("%d_%d" % [chapter, answer - 1]) in found

func answer(choice: int) -> void:
	asking = false
	var friend := LANG.t(entry()["friend"])
	if choice == 0:
		heard.append(chapter)
		WISHES.add_to_list("heard", chapter)
		tell(friend, LANG.t(entry()["farewell"]))
		tell(LANG.t("心愿 · ") + friend, LANG.t(entry()["wish"]))
	else:
		tell(friend, LANG.t(entry()["missed"]))
		tell(LANG.t("心愿 · ") + friend, LANG.t("没能听懂它的心愿。留下的灯纸裂了一道。"))
	if chapter in owned:
		tell(LANG.t("心愿 · ") + friend, LANG.t("灯纸上的裂纹合上了。") if choice == 0 else LANG.t("多找找线索，再来见它一次。"))
		return
	if entry()["gift"] != "":
		tell(LANG.t("学会了 ") + LANG.t(entry()["gift"]), LANG.t(entry()["gift_note"]))
	tell(LANG.t("小语看见"), LANG.t("有什么东西在亮着。去把它拾起来。"))

func _process(delta: float) -> void:
	if not active or bool(host.get("paused")):
		return
	clock += delta
	clue_time = maxf(0.0, clue_time - delta)
	take_time = maxf(0.0, take_time - delta)
	if not lines.is_empty():
		line_time -= delta
		if line_time <= 0.0:
			lines.pop_front()
			line_time = LINE_TIME
	if won():
		if not announced:
			announced = true
			WISHES.understand(chapter)
			asking = chapter not in heard
			if asking:
				tell(LANG.t(entry()["friend"]), LANG.t("它不再动手了，可手里还攥着一个心愿。"))
				tell(LANG.t("小语看见"), LANG.t("四处亮起了别人看不见的东西。走过去按 E 看一看，再推断它的心愿。"))
		if not asking and chapter not in owned and (hero() + Vector2(0, -34)).distance_to(shard_at()) < 34.0:
			owned.append(chapter)
			WISHES.add_to_list("fragments", chapter)
			take_time = 1.2
			lines.clear()
			var closing := LANG.t("四片糊成了一盏孔明灯。") if owned.size() >= 4 else LANG.t("集齐四片，就能糊成一盏孔明灯。")
			tell(LANG.t("心愿碎片  %d / 4") % owned.size(), LANG.t("拾起了一片灯纸。") + closing)
	speak()
	queue_redraw()

# Everything is said in one place: the dialogue box at the bottom.
func speak() -> void:
	var who := ""
	var what := ""
	if str(host.phase) in CALM and not quiet():
		if not lines.is_empty():
			who = lines[0][0]
			what = lines[0][1]
		elif clue_time > 0.0:
			who = LANG.t("小语看见")
			what = LANG.t(entry()["clues"][clue_shown][1])
		elif asking:
			who = LANG.t("%s的心愿是什么？") % LANG.t(entry()["friend"])
			var order: Array = entry()["order"]
			for slot in 3:
				var row := "%d    %s" % [slot + 1, LANG.t(entry()["answers"][order[slot]])]
				what += ("[color=#77747f][s]%s[/s][/color]" % row if ruled_out(order[slot]) else row) + "\n"
			what += "[font_size=13][color=#a9a39a]%s[/color][/font_size]" % (LANG.t("线索 %d / 2 · 每读到一条线索，就划掉一个不对的猜测") % WISHES.clues_found(chapter))
		elif chapter == 4 and won():
			who = LANG.t("心愿碎片  %d / 4") % owned.size()
			what = LANG.t("孔明灯糊好了。按 N，带它去放飞。") if owned.size() >= 4 else LANG.t("还差 %d 片灯纸。回到之前的地方找找。") % (4 - owned.size())
	if what == "":
		if box != null:
			box.visible = false
		KEY_HINTS.hidden = false
		said = ""
		return
	if box == null:
		box = DIALOGUE.new()
		box.mount(host)
		box.body_label.bbcode_enabled = true
	KEY_HINTS.hidden = true
	box.visible = true
	box.clock = clock
	if said != who + what:
		said = who + what
		box.name_label.text = who
		box.name_label.add_theme_color_override("font_color", Color("e8d2aa"))
		box.body_label.text = what
		box.body_label.visible_characters = -1
		box._fit_height.call_deferred()
	box.queue_redraw()

# The number keys belong to the answer while it is being asked.
func _input(event: InputEvent) -> void:
	if not active or not asking or not event is InputEventKey or not event.pressed or event.echo or quiet():
		return
	var slot: int = [KEY_1, KEY_2, KEY_3].find(event.physical_keycode)
	if slot < 0 or not lines.is_empty() or clue_time > 0.0:
		return
	get_viewport().set_input_as_handled()
	var choice: int = entry()["order"][slot]
	if not ruled_out(choice):
		answer(choice)

func _unhandled_key_input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or not event.pressed or event.echo or quiet():
		return
	if event.physical_keycode == KEY_E and str(host.phase) in CALM:
		# While the trail is speaking, E is its own: the chapter does not hear it.
		if not lines.is_empty():
			lines.pop_front()
			line_time = LINE_TIME
			get_viewport().set_input_as_handled()
			return
		if clue_time > 0.0:
			clue_time = 0.0
			get_viewport().set_input_as_handled()
			return
		var index := nearest_clue()
		if index >= 0:
			get_viewport().set_input_as_handled()
			clue_shown = index
			clue_time = 7.0
			var key := "%d_%d" % [chapter, index]
			if key not in found:
				found.append(key)
				WISHES.add_to_list("clues", key)
	elif event.physical_keycode == KEY_N and chapter == 4 and won() and owned.size() >= 4:
		preload("res://scripts/scene_transition.gd").start(get_tree(), "res://scenes/epilogue.tscn")

func _draw() -> void:
	if not active or quiet():
		return
	var floor_y: float = WISHES.FLOORS[chapter]
	# Glimmers over the clues, once the fight is over: brighter while unread.
	if won():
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
		if near >= 0 and clue_time <= 0.0 and lines.is_empty():
			var at := Vector2(float(clues[near][0]) - 34.0, floor_y - 74.0)
			draw_string(FONT, at + Vector2(1, 1), LANG.t("[E] 看一看"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0, 0, 0, 0.7))
			draw_string(FONT, at, LANG.t("[E] 看一看"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("efd9a0"))
	# The piece of lantern paper, waiting to be picked up.
	if won() and not asking and chapter not in owned:
		var at := shard_at()
		var pulse := 0.6 + 0.4 * sin(clock * 3.0)
		draw_circle(at, 24.0 + 4.0 * pulse, Color(1.0, 0.85, 0.55, 0.1 + 0.08 * pulse))
		draw_circle(at, 15.0 + 3.0 * pulse, Color(1.0, 0.9, 0.6, 0.12 + 0.1 * pulse))
		draw_set_transform(at, sin(clock * 1.3) * 0.2, Vector2.ONE)
		WISHES.draw_piece(self, Vector2.ZERO, 17.0, chapter - 1, true, chapter not in heard)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_line(Vector2(at.x, floor_y - 6.0), Vector2(at.x, at.y + 30.0), Color(1.0, 0.92, 0.7, 0.1), 2.0)
	if take_time > 0.0:
		var burst := 1.0 - take_time / 1.2
		draw_arc(shard_at(), 20.0 + burst * 60.0, 0.0, TAU, 32, Color(1.0, 0.93, 0.7, 1.0 - burst), 2.5, true)
	# The lantern so far, top right, once the first piece is hers.
	if not owned.is_empty():
		WISHES.draw_waymark(self, Vector2(920, 108), 13.0, owned, 1.0, heard)
