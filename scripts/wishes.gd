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
# answers: what the wish might be, guessed once the fight is over. The first is
# the wish; each clue she has read rules out one of the others (clue 0 the
# second answer, clue 1 the third). order: how they are listed on screen.
const ENTRIES := {
	1: {
		"friend": "婆婆", "wish": "想看一眼茧外面的天。",
		"gift": "K · 撑伞防御", "gift_note": "婆婆缝进伞里的蚕丝，能挡住迎面而来的东西。",
		"clues": [[300.0, "积水里映出的不是月亮，是一只小小的白茧。"], [540.0, "石板缝里卡着一根丝，细得别人看不见，一直连到纺车上。"]],
		"shard": 250.0,
		"answers": ["想看一眼茧外面的天。", "想找个地方躲一躲雨。", "想把这一辈子的线纺完。"], "order": [1, 0, 2],
		"farewell": "婆婆抬起头。雨丝落在她脸上，她笑了。", "missed": "婆婆点点头，没有说话。她想要的好像不是这个。",
	},
	2: {
		"friend": "紫藤妖", "wish": "想把那句没说出口的邀请说出来。",
		"gift": "L · 伞旋", "gift_note": "像花串被风吹开那样，把伞旋成一圈。",
		"clues": [[150.0, "石凳上摊着一本诗集，翻开的那页被花瓣压着，像有人特意留的。"], [890.0, "竹门虚掩着。门外的石阶上没有脚印，很久没有人来过了。"]],
		"shard": 430.0,
		"answers": ["想把那句没说出口的邀请说出来。", "想一个人安安静静地待着。", "想离开这座园子。"], "order": [2, 1, 0],
		"farewell": "她说得很慢。说完，一整架紫藤都开了。", "missed": "花串垂了下去。那句话，她还是没能说出口。",
	},
	3: {
		"friend": "青砚", "wish": "想把走错路的人平安送出去。",
		"gift": "长按 J · 蓄力突刺", "gift_note": "像狐火那样先收住，再一下子点出去。",
		"clues": [[180.0, "亭子里摆着两只酒杯。一只是满的，另一只从来没有人动过。"], [640.0, "石灯下压着一截红线，线头朝着山下，像在给谁指路。"]],
		"shard": 500.0,
		"answers": ["想把走错路的人平安送出去。", "想找个人陪他把酒喝完。", "想让闯进来的人迷路。"], "order": [0, 2, 1],
		"farewell": "他把面具推到头顶，第一次走在了前面。", "missed": "他摇了摇头，重新把面具戴正。",
	},
	4: {
		"friend": "纸灯妖", "wish": "想记起自己原本喜欢什么。",
		"gift": "", "gift_note": "最后一片碎片。",
		"clues": [[100.0, "摊上挂满了笑脸面具。最里面那张没有画五官，落了一层灰。"], [600.0, "锅里还冒着热气，却没有摊主。案上摆着两只碗，一只是空的。"]],
		"shard": 330.0,
		"answers": ["想记起自己原本喜欢什么。", "想画出一张最讨人喜欢的脸。", "想把摊子上的东西都卖掉。"], "order": [1, 2, 0],
		"farewell": "它想了很久，小声说：糖葫芦。原来它一直记得。", "missed": "它笑着换了一张脸。可哪一张都不是它自己。",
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

# Older saves can contain torn pieces from the former quiz.
static func heard() -> Array:
	var result: Array = saved_list("heard")
	for chapter in fragments():
		if chapter not in result:
			result.append(chapter)
	return result

static func clue_read(chapter: int, index: int) -> bool:
	return ("%d_%d" % [chapter, index]) in saved_list("clues")

# Wishes the player wrote at the end of the story, newest last.
static func lanterns() -> Array:
	return saved_list("lanterns")

static func hang_lantern(text: String) -> void:
	var cfg := JOURNEY.load_progress()
	var raw: Variant = cfg.get_value("wishes", "lanterns", [])
	var entries: Array = raw if raw is Array else []
	entries.append(text)
	cfg.set_value("wishes", "lanterns", entries.slice(-6))
	JOURNEY.save_progress(cfg)

static func clues_found(chapter: int) -> int:
	var found := 0
	for entry in saved_list("clues"):
		if str(entry).begins_with("%d_" % chapter):
			found += 1
	return found

# The four fragments are the four paper panels of a sky lantern; together they
# make the lantern that carries a wish up at the end. Drawn the same in the
# stage, in the pack, in the closing story and over the main menu.
const PAPER := [Color("f4e9ff"), Color("f6cfe6"), Color("c4e2ff"), Color("ffe6b4")]

# A point on the lantern: across from -1 (left) to 1, down from 0 (crown) to 1.
static func lantern_half(radius: float, down: float) -> float:
	# A rounded crown, widest at the shoulder, drawing in towards the open mouth.
	if down < 0.3:
		var back := 1.0 - down / 0.3
		return radius * 0.8 * sqrt(1.0 - 0.72 * back * back)
	return radius * (0.8 - 0.27 * pow((down - 0.3) / 0.7, 1.3))

static func lantern_point(centre: Vector2, radius: float, across: float, down: float) -> Vector2:
	var crown := radius * 0.2 * (1.0 - across * across) * pow(1.0 - down, 4.0)
	return centre + Vector2(across * lantern_half(radius, down), radius * (-1.1 + 2.2 * down) - crown)

# One panel. cracked: the wish was not heard, and the paper is torn.
static func draw_quarter(canvas: CanvasItem, centre: Vector2, radius: float, quarter: int, lit: bool, glow := 1.0, cracked := false) -> void:
	var left := quarter * 0.5 - 1.0
	var right := left + 0.5
	var points := PackedVector2Array()
	var colours := PackedColorArray()
	var path: Array = []
	for step in 5:
		path.append([lerpf(left, right, step / 4.0), 0.0])
	for step in range(1, 9):
		path.append([right, step / 8.0])
	path.append([left, 1.0])
	for step in range(7, 0, -1):
		path.append([left, step / 8.0])
	for place in path:
		points.append(lantern_point(centre, radius, place[0], place[1]))
		# The paper is warmest near the flame at the bottom.
		colours.append(Color(PAPER[quarter].lerp(Color("ffb04e"), 0.2 + 0.6 * place[1]), 0.96 * glow) if lit else Color(0.55, 0.57, 0.68, 0.16 * glow))
	canvas.draw_polygon(points, colours)
	points.append(points[0])
	canvas.draw_polyline(points, Color(1.0, 0.96, 0.84, 0.9 * glow) if lit else Color(0.82, 0.82, 0.9, 0.32 * glow), maxf(1.0, radius * 0.022), true)
	if lit and cracked:
		var middle := (left + right) * 0.5
		var tear := PackedVector2Array()
		var bends := [0.0, 0.07, -0.04, 0.05, -0.02]
		for step in bends.size():
			tear.append(lantern_point(centre, radius, middle + bends[step], 0.1 + 0.1 * step))
		canvas.draw_polyline(tear, Color(0.25, 0.16, 0.2, 0.6 * glow), maxf(1.0, radius * 0.022))

# A single panel on its own, centred where it is drawn.
static func draw_piece(canvas: CanvasItem, at: Vector2, radius: float, quarter: int, lit: bool, cracked := false) -> void:
	draw_quarter(canvas, at - Vector2((quarter * 0.5 - 0.75) * radius * 0.67, 0), radius, quarter, lit, 1.0, cracked)

# The whole lantern. heard_list: the wishes answered rightly; left out, no panel
# is drawn torn. With all four panels it is lit from inside.
static func draw_waymark(canvas: CanvasItem, centre: Vector2, radius: float, owned: Array, glow := 1.0, heard_list: Variant = null) -> void:
	var whole := owned.size() >= 4
	if whole:
		canvas.draw_circle(centre, radius * 2.1, Color(1.0, 0.75, 0.4, 0.07 * glow))
		canvas.draw_circle(centre, radius * 1.5, Color(1.0, 0.8, 0.45, 0.1 * glow))
	for quarter in 4:
		draw_quarter(canvas, centre, radius, quarter, (quarter + 1) in owned, glow, heard_list != null and (quarter + 1) not in heard_list)
	var rim_left := lantern_point(centre, radius, -1.0, 1.0)
	var rim_right := lantern_point(centre, radius, 1.0, 1.0)
	canvas.draw_line(rim_left, rim_right, Color(0.62, 0.42, 0.26, (0.95 if whole else 0.45) * glow), maxf(1.0, radius * 0.06))
	if whole:
		var wick := centre + Vector2(0, radius * 1.24)
		canvas.draw_line(rim_left, wick, Color(0.62, 0.42, 0.26, 0.7 * glow), 1.0, true)
		canvas.draw_line(rim_right, wick, Color(0.62, 0.42, 0.26, 0.7 * glow), 1.0, true)
		canvas.draw_circle(wick, radius * 0.16, Color(1.0, 0.7, 0.3, 0.55 * glow))
		canvas.draw_circle(wick + Vector2(0, -radius * 0.04), radius * 0.09, Color(1.0, 0.95, 0.75, glow))
