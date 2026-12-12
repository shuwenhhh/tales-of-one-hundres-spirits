extends RefCounted

# The thread through the whole journey. Xiaoyu sees what other people cannot.
# Each spirit she faces is holding on to a wish; when the fight is over she has
# understood it. Understanding a wish leaves two things behind: a new way to use
# her umbrella, and a fragment she has to go and pick up. Things only she can see
# are scattered through each stage as clues. Four fragments make the waymark
# that opens the road to the next place.

const JOURNEY := preload("res://scripts/journey_state.gd")
const SCENES := {1: "res://chapter1.tscn", 2: "res://chapter2.tscn", 3: "res://chapter3.tscn", 4: "res://chapter4.tscn"}
# The chapter whose wish teaches each move.
const TAUGHT_BY := {"guard": 1, "spin": 2, "charge": 3}
# The variable that holds each spirit's remaining strength.
const STRENGTH := {1: "resolve", 2: "grief", 3: "boss_hp", 4: "boss_hp"}
const FLOORS := {1: 429.0, 2: 448.0, 3: 438.0, 4: 438.0}

# friend: who holds the wish. wish: the wish, once understood. gift: the move it
# teaches. clues: [x on the floor, what Xiaoyu sees there]. shard: where the
# fragment waits, as x on the floor; it hangs a jump above the ground.
const ENTRIES := {
	1: {
		"friend": "婆婆", "wish": "想看一眼茧外面的天。",
		"gift": "K · 撑伞防御", "gift_note": "婆婆缝进伞里的蚕丝，能挡住迎面而来的东西。",
		"clues": [[300.0, "积水里映出的不是月亮，是一只小小的白茧。"], [540.0, "石板缝里卡着一根丝，细得别人看不见，一直连到纺车上。"]],
		"shard": 250.0,
	},
	2: {
		"friend": "紫藤妖", "wish": "想把那句没说出口的邀请说出来。",
		"gift": "L · 伞旋", "gift_note": "像花串被风吹开那样，把伞旋成一圈。",
		"clues": [[150.0, "石凳上摊着一本诗集，翻开的那页被花瓣压着，像有人特意留的。"], [890.0, "竹门虚掩着。门外的石阶上没有脚印，很久没有人来过了。"]],
		"shard": 430.0,
	},
	3: {
		"friend": "青砚", "wish": "想把走错路的人平安送出去。",
		"gift": "长按 J · 蓄力突刺", "gift_note": "像狐火那样先收住，再一下子点出去。",
		"clues": [[180.0, "亭子里摆着两只酒杯。一只是满的，另一只从来没有人动过。"], [640.0, "石灯下压着一截红线，线头朝着山下，像在给谁指路。"]],
		"shard": 500.0,
	},
	4: {
		"friend": "纸灯妖", "wish": "想记起自己原本喜欢什么。",
		"gift": "", "gift_note": "最后一片碎片。",
		"clues": [[100.0, "摊上挂满了笑脸面具。最里面那张没有画五官，落了一层灰。"], [600.0, "锅里还冒着热气，却没有摊主。案上摆着两只碗，一只是空的。"]],
		"shard": 330.0,
	},
}

static var cleared_cache: Array[String] = []
static var cache_ready := false
# Wishes understood since the game started, known before the save file is.
static var understood: Dictionary = {}

static func refresh() -> void:
	cleared_cache = JOURNEY.completed_chapters()
	cache_ready = true

static func chapter_of(host: Node) -> int:
	return JOURNEY.ORDER.find(host.scene_file_path)

static func cleared(chapter: int) -> bool:
	if not cache_ready:
		refresh()
	return understood.has(chapter) or SCENES[chapter] in cleared_cache

# Whether she knows a move yet, in the chapter this node is. A later chapter
# always has what the earlier ones taught; checks and previews have everything.
static func has(ability: String, host: Node) -> bool:
	if bool(host.get("test_mode")):
		return true
	var teacher: int = TAUGHT_BY[ability]
	return chapter_of(host) > teacher or cleared(teacher)

static func understand(chapter: int) -> void:
	understood[chapter] = true

static func saved_list(key: String) -> Array:
	var raw: Variant = JOURNEY.load_progress().get_value("wishes", key, [])
	return raw if raw is Array else []

static func add_to_list(key: String, entry: Variant) -> void:
	var cfg := JOURNEY.load_progress()
	var raw: Variant = cfg.get_value("wishes", key, [])
	var entries: Array = raw if raw is Array else []
	if entry in entries:
		return
	entries.append(entry)
	cfg.set_value("wishes", key, entries)
	var error := JOURNEY.save_progress(cfg)
	if error != OK:
		push_warning("Could not save the wish list: %s" % error)

static func fragments() -> Array:
	return saved_list("fragments")

static func clues_found(chapter: int) -> int:
	var found := 0
	for entry in saved_list("clues"):
		if str(entry).begins_with("%d_" % chapter):
			found += 1
	return found

# A fragment: one quarter of the waymark, lit or waiting. Drawn the same in the
# stage, in the pack and in the closing story.
static func draw_quarter(canvas: CanvasItem, centre: Vector2, radius: float, quarter: int, lit: bool, glow := 1.0) -> void:
	var from := -PI * 0.5 + quarter * PI * 0.5
	var points := PackedVector2Array([centre + Vector2.from_angle(from + PI * 0.25) * radius * 0.08])
	for step in 9:
		points.append(centre + Vector2.from_angle(from + 0.05 + (PI * 0.5 - 0.1) * step / 8.0) * radius)
	var colours := [Color("e9e2ff"), Color("d9b3e6"), Color("9fd0ff"), Color("ffd9a0")]
	canvas.draw_colored_polygon(points, Color(colours[quarter], 0.95 * glow) if lit else Color(0.5, 0.52, 0.6, 0.22))
	points.append(points[0])
	canvas.draw_polyline(points, Color(1.0, 0.97, 0.85, glow) if lit else Color(0.8, 0.8, 0.85, 0.35), 1.2)

static func draw_waymark(canvas: CanvasItem, centre: Vector2, radius: float, owned: Array, glow := 1.0) -> void:
	for quarter in 4:
		draw_quarter(canvas, centre, radius, quarter, (quarter + 1) in owned, glow)
