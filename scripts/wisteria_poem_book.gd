extends Control

signal closed

const FONT: Font = preload("res://assets/chapter1/chinese.ttc")
const BOOK_RECT: Rect2 = Rect2(106, 362, 79, 32)
const CLOSE_RECT: Rect2 = Rect2(700, 79, 30, 30)
const SPREAD_RECT: Rect2 = Rect2(273, 78, 414, 382)
const POEM: Array[String] = ["紫藤挂云木，", "花蔓宜阳春。", "密叶隐歌鸟，", "香风留美人"]
var verse_font: SystemFont
var opened: bool = false
var nearby: bool = false
var available: bool = false
var page_clock: float = 0.0
var opening: float = 0.0
var open_count: int = 0

func mount(owner_node: Node) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "PoemBookLayer"
	layer.layer = 40
	owner_node.add_child(layer)
	layer.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	verse_font = SystemFont.new()
	verse_font.font_names = PackedStringArray(["Kaiti SC", "STKaiti", "Songti SC", "Noto Serif CJK SC"])
	verse_font.fallbacks = [FONT]
	hide()

func advance(delta: float, near_book: bool, can_read: bool) -> void:
	nearby = near_book
	available = can_read
	if nearby and available and not opened:
		page_clock += delta
	if opened:
		opening = minf(1.0, opening + delta / 0.65)
		queue_redraw()

func try_open(at: Vector2) -> bool:
	if opened or not nearby or not available or not BOOK_RECT.grow(12).has_point(at):
		return false
	opened = true
	opening = 0.0
	open_count += 1
	mouse_filter = Control.MOUSE_FILTER_STOP
	show()
	queue_redraw()
	return true

func close_book() -> void:
	if not opened:
		return
	opened = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	closed.emit()

func _input(event: InputEvent) -> void:
	if not opened:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_ESCAPE, KEY_SPACE, KEY_E]:
			close_book()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = make_input_local(event).position
		if CLOSE_RECT.has_point(point) or not SPREAD_RECT.grow(12).has_point(point):
			close_book()
	# Reading owns all input, including the click/keypress that closes it.
	get_viewport().set_input_as_handled()

func draw_world(canvas: CanvasItem) -> void:
	if not available or opened or not nearby:
		return
	var at: Vector2 = Vector2(145, 383)
	var progress: float = fposmod(page_clock, 2.8) / 1.25
	if progress < 1.0:
		var tip: float = cos(progress * PI) * 32.0
		var lift: float = sin(progress * PI) * 17.0
		var page: PackedVector2Array = PackedVector2Array([at + Vector2(0, -15), at + Vector2(tip, -20-lift), at + Vector2(tip+4, -3-lift), at + Vector2(0, 1)])
		canvas.draw_colored_polygon(page, Color("f3dfba"))
		page.append(page[0])
		canvas.draw_polyline(page, Color("96758a"), 0.8, true)
		canvas.draw_line(at + Vector2(2, -12), at + Vector2(tip * 0.7, -13-lift * 0.7), Color("b49a9d"), 0.6, true)
	var ink: Color = Color("f6e4c7")
	canvas.draw_string(FONT, Vector2(93, 347), "点击 · 读诗", HORIZONTAL_ALIGNMENT_CENTER, 106, 15, Color("342639"))
	canvas.draw_string(FONT, Vector2(92, 346), "点击 · 读诗", HORIZONTAL_ALIGNMENT_CENTER, 106, 15, ink)

func _draw() -> void:
	if not opened:
		return
	var t: float = smoothstep(0.0, 1.0, opening)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.045, 0.11, 0.80 * t))
	var half_height: float = lerpf(9.0, 176.0, t)
	var top: float = 267.0 - half_height
	var bottom: float = 267.0 + half_height
	var sheet: Rect2 = Rect2(282, top, 396, bottom-top)
	draw_rect(Rect2(sheet.position+Vector2(8, 10), sheet.size), Color(0.02, 0.01, 0.04, 0.24*t))
	# A muted silk mounting and one uncreased, warm-white paper sheet.
	draw_rect(sheet, Color("a08c96"))
	draw_rect(Rect2(290, top+6, 380, maxf(0, bottom-top-12)), Color("c5b5ab"))
	draw_rect(Rect2(300, top+18, 360, maxf(0, bottom-top-36)), Color("eee3cc"))
	# Sparse fibers are deterministic so the paper never shimmers.
	for index in 105:
		var px: float = 304.0 + fposmod(index*73.137, 351.0)
		var py: float = 113.0 + fposmod(index*43.581, 304.0)
		if py > top+20 and py < bottom-20:
			draw_line(Vector2(px, py), Vector2(px+1.0+index%4, py+0.3), Color(0.48, 0.37, 0.32, 0.055), 0.5, true)
	# Four five-character lines, read down each column from right to left.
	for column in POEM.size():
		var verse: String = POEM[column].replace("，", "").replace("。", "")
		for row in verse.length():
			var baseline: float = 165.0 + row*44.0
			if baseline-34.0 < top+24 or baseline+7 > bottom-24:
				continue
			var alpha: float = smoothstep(0.15, 0.8, t)
			var at: Vector2 = Vector2(572-column*66, baseline)
			draw_string(verse_font, at, verse.substr(row, 1), HORIZONTAL_ALIGNMENT_CENTER, 42, 35, Color(0.20, 0.16, 0.22, alpha))
	for roller_y in [top, bottom]:
		draw_line(Vector2(271, roller_y+3), Vector2(689, roller_y+3), Color(0.04, 0.02, 0.06, 0.26), 10, true)
		draw_line(Vector2(272, roller_y), Vector2(688, roller_y), Color("5b4653"), 9, true)
		draw_line(Vector2(275, roller_y-1.5), Vector2(685, roller_y-1.5), Color("9d7f80"), 2, true)
		for end_x in [270, 690]:
			draw_circle(Vector2(end_x, roller_y), 5.8, Color("5b4653"), true, -1, true)
			draw_circle(Vector2(end_x-1, roller_y-1), 2.0, Color("b59a8f"), true, -1, true)
