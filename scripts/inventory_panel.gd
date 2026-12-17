extends Control

const FONT := preload("res://assets/chapter1/chinese.ttc")
const LANG := preload("res://scripts/lang.gd")
const OPEN_ART := preload("res://assets/ui/silk_umbrella_open.png")
const CLOSED_ART := preload("res://assets/chapter1/girl_handdrawn/umbrella.png")
const WISHES := preload("res://scripts/wishes.gd")
const JOURNEY := preload("res://scripts/journey_state.gd")
const IVORY := Color("e7dbc3")
# Two pages: what she carries, and the wishes she has come to understand.
var page := 0
var header: Label
var content: HBoxContainer
var page_hint: Label
var fragments: Array = []
var heard_wishes: Array = []
# The panel chosen on the wish page: 0-3, 4 for the flame, -1 for none.
var chosen := -1
var opened: bool = false
var item_button: Button
var item_art: TextureRect
var title: Label
var description: Label
var quote: Label
var use_label: Label
var rules: Label
var close_button: Button

func mount(owner_node: Node) -> void:
	var layer := CanvasLayer.new()
	layer.name = "InventoryLayer"
	layer.layer = 60
	owner_node.add_child(layer)
	layer.add_child(self)
	if not InputMap.has_action(&"open_inventory"):
		InputMap.add_action(&"open_inventory")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_B
		InputMap.action_add_event(&"open_inventory", key)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif CJK SC", "SimSun", "Songti SC", "Georgia", "serif"])
	serif.fallbacks = [FONT]
	var styling := Theme.new()
	styling.default_font = serif
	styling.default_font_size = 17
	styling.set_color("font_color", "Label", IVORY)
	theme = styling
	header = Label.new()
	header.text = LANG.t("随身之物")
	header.add_theme_font_size_override("font_size", 26)
	add_child(header)
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.anchor_left = .085
	header.offset_top = 48
	content = HBoxContainer.new()
	content.add_theme_constant_override("separation", 68)
	add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.anchor_left = .17
	content.anchor_right = .88
	content.anchor_top = .21
	content.anchor_bottom = .82
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = .85
	content.add_child(left)
	item_button = Button.new()
	item_button.custom_minimum_size = Vector2(180, 220)
	item_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for style_name in ["normal", "hover", "pressed", "focus"]:
		item_button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	left.add_child(item_button)
	item_art = TextureRect.new()
	item_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item_button.add_child(item_art)
	item_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	item_art.offset_left = 20
	item_art.offset_right = -20
	item_art.offset_top = 10
	item_art.offset_bottom = -10
	var equipped := Label.new()
	equipped.text = LANG.t("已装备")
	equipped.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	equipped.modulate = Color(.75, .74, .77)
	left.add_child(equipped)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	content.add_child(right)
	title = _label(right, "", 28)
	description = _label(right, "", 17)
	quote = _label(right, "", 18)
	quote.size_flags_vertical = Control.SIZE_EXPAND_FILL
	use_label = _label(right, "", 23)
	use_label.modulate = Color("e6c895")
	rules = _label(right, "", 17)
	close_button = Button.new()
	close_button.text = LANG.t("B / Esc · 关闭")
	close_button.add_theme_font_size_override("font_size", 15)
	close_button.add_theme_color_override("font_color", IVORY)
	for style_name in ["normal", "hover", "pressed", "focus"]:
		close_button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	add_child(close_button)
	close_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	close_button.offset_left = -200
	close_button.offset_right = -45
	close_button.offset_top = -58
	close_button.offset_bottom = -25
	close_button.pressed.connect(close)
	page_hint = Label.new()
	page_hint.add_theme_font_size_override("font_size", 15)
	add_child(page_hint)
	page_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	page_hint.offset_left = 48
	page_hint.offset_top = -52
	page_hint.offset_bottom = -25
	item_button.focus_neighbor_bottom = item_button.get_path_to(close_button)
	close_button.focus_neighbor_top = close_button.get_path_to(item_button)
	item_button.focus_next = item_button.get_path_to(close_button)
	close_button.focus_next = close_button.get_path_to(item_button)
	resized.connect(queue_redraw)
	visible = false

func _label(parent: Control, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func present(unlocked: bool) -> void:
	item_art.texture = OPEN_ART if unlocked else CLOSED_ART
	title.text = LANG.t("婆婆送的伞" if unlocked else "随身的伞")
	description.text = LANG.t("婆婆亲手缝上的蚕丝衬里。" if unlocked else "陪小语走进雨夜的一把旧伞。")
	quote.text = LANG.t("“这一带一直不算安全，\n拿着这个。”" if unlocked else "伞面有些磨薄了。")
	use_label.text = LANG.t("K · 撑伞" if unlocked else "J · 挥伞")
	rules.text = LANG.t("防御正面攻击\n反弹迎面弹幕\n\n仅短暂生效，收伞后稍歇再用。\n背后仍会受到伤害" if unlocked else "挥动雨伞进行攻击。")
	WISHES.refresh()
	fragments = WISHES.fragments()
	heard_wishes = WISHES.heard()
	opened = true
	show()
	turn_to(0)
	item_button.grab_focus()
	queue_redraw()

func turn_to(next: int) -> void:
	page = next
	chosen = -1
	content.visible = page == 0
	header.text = LANG.t("随身之物" if page == 0 else "心愿")
	page_hint.text = LANG.t("A / D · 翻到心愿" if page == 0 else "A / D · 翻回随身之物    W / S · 选灯纸")
	if page == 0:
		item_button.grab_focus()
	queue_redraw()

func close() -> void:
	opened = false
	hide()

func _input(event: InputEvent) -> void:
	if not opened:
		return
	if event is InputEventKey or event is InputEventJoypadButton:
		if event.is_action_pressed(&"open_inventory") or event.is_action_pressed(&"ui_cancel"):
			close()
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT, KEY_TAB]:
			turn_to(1 - page)
			get_viewport().set_input_as_handled()
		elif page == 1 and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_W, KEY_S, KEY_UP, KEY_DOWN]:
			chosen = posmod(chosen + (1 if event.physical_keycode in [KEY_S, KEY_DOWN] else -1), 5) if chosen >= 0 else 0
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif not event.is_action(&"ui_focus_next") and not event.is_action(&"ui_focus_prev") and not event.is_action(&"ui_accept") and not event.is_action(&"ui_up") and not event.is_action(&"ui_down"):
			get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(.035, .04, .075, .91))
	var color := Color(IVORY, .8)
	for corner in [Vector2(22, 22), Vector2(size.x - 22, 22), Vector2(22, size.y - 22), Vector2(size.x - 22, size.y - 22)]:
		var direction := Vector2(1 if corner.x < size.x / 2 else -1, 1 if corner.y < size.y / 2 else -1)
		for inset in [0.0, 3.0]:
			var origin: Vector2 = corner + direction * inset
			draw_polyline(PackedVector2Array([origin + Vector2(direction.x * 28, 0), origin, origin + Vector2(0, direction.y * 23)]), color, 1, true)
	if page == 1:
		_draw_wishes()
		return
	draw_line(Vector2(size.x * .51, size.y * .20), Vector2(size.x * .51, size.y * .80), Color(IVORY, .3), 1)
	if is_instance_valid(item_button):
		var rect := item_button.get_global_rect().grow(-4)
		for corner in [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]:
			var direction := Vector2(1 if corner.x < rect.get_center().x else -1, 1 if corner.y < rect.get_center().y else -1)
			draw_polyline(PackedVector2Array([corner + Vector2(direction.x * 8, 0), corner, corner + Vector2(0, direction.y * 8)]), color, 1, true)

# The wish page: the sky lantern her fragments make. Nothing is written on the
# page until a panel is chosen, by clicking it or with W / S; the fifth thing to
# choose is the flame, which holds the wish the player wrote themselves.
func lantern_centre() -> Vector2:
	return Vector2(size.x * 0.3, size.y * 0.47)

func lantern_radius() -> float:
	return size.y * 0.2

func _gui_input(event: InputEvent) -> void:
	if page != 1 or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var centre := lantern_centre()
	var radius := lantern_radius()
	if event.position.distance_to(centre + Vector2(0, radius * 1.24)) < radius * 0.3:
		chosen = 4
	else:
		var down: float = (event.position.y - (centre.y - radius * 1.34)) / (radius * 2.44)
		var across: float = (event.position.x - centre.x) / WISHES.lantern_half(radius, clampf(down, 0.0, 1.0))
		chosen = clampi(int((across + 1.0) * 2.0), 0, 3) if down >= 0.0 and down <= 1.0 and absf(across) <= 1.0 else -1
	accept_event()
	queue_redraw()

func _draw_wishes() -> void:
	var font := get_theme_default_font()
	var centre := lantern_centre()
	var radius := lantern_radius()
	WISHES.draw_waymark(self, centre, radius, fragments, 1.0, heard_wishes)
	# The chosen panel is ringed; the flame is ringed when it is the one chosen.
	if chosen >= 0 and chosen < 4:
		var ring := PackedVector2Array()
		var left := chosen * 0.5 - 1.0
		for step in 9:
			ring.append(WISHES.lantern_point(centre, radius, left, step / 8.0))
		for step in 9:
			ring.append(WISHES.lantern_point(centre, radius, left + 0.5, 1.0 - step / 8.0))
		ring.append(ring[0])
		draw_polyline(ring, Color("ffe7a8"), 2.5, true)
	elif chosen == 4:
		draw_arc(centre + Vector2(0, radius * 1.24), radius * 0.26, 0.0, TAU, 32, Color("ffe7a8"), 2.0, true)
	if fragments.size() < 4:
		draw_circle(centre + Vector2(0, radius * 1.24), radius * 0.07, Color(IVORY, 0.25))
	draw_string(font, Vector2(centre.x - 150.0, centre.y + radius * 1.72), LANG.t("心愿碎片  %d / 4") % fragments.size(), HORIZONTAL_ALIGNMENT_CENTER, 300.0, 17, Color(IVORY, 0.85))
	draw_line(Vector2(size.x * .51, size.y * .20), Vector2(size.x * .51, size.y * .80), Color(IVORY, .3), 1)
	var left_edge := size.x * 0.56
	var width := size.x * 0.33
	var top := size.y * 0.27
	if chosen < 0:
		draw_multiline_string(font, Vector2(left_edge, top + 60.0), LANG.t("每听懂一个心愿，就留下一片灯纸。\n四片糊成一盏孔明灯。\n\n点一片灯纸，看看上面写了什么。"), HORIZONTAL_ALIGNMENT_LEFT, width, 17, -1, Color(IVORY, 0.6))
		return
	var name := ""
	var rows: Array = []
	if chosen == 4:
		name = LANG.t("灯芯")
		var own: Array = WISHES.lanterns()
		var written: String = str(own[own.size() - 1]) if not own.is_empty() else ""
		rows.append([written if written != "" else LANG.t("这里留给你自己的心愿。\n等四片灯纸糊好了，再写上去。"), 19, Color("e6c895") if written != "" else Color(IVORY, 0.55)])
	else:
		var chapter := chosen + 1
		var entry: Dictionary = WISHES.ENTRIES[chapter]
		var met: bool = JOURNEY.has_met(WISHES.SCENES[chapter]) or WISHES.cleared(chapter)
		var known: bool = WISHES.cleared(chapter)
		name = LANG.t(entry["friend"]) if met else "？？？"
		if chapter in heard_wishes:
			rows.append([LANG.t(entry["wish"]), 20, Color("e6c895")])
		elif known:
			rows.append([LANG.t("没能听懂。多找找线索，再去见它一次。"), 18, Color(IVORY, 0.6)])
		else:
			rows.append([LANG.t("还没有听懂它的心愿。"), 18, Color(IVORY, 0.5)])
		if known and entry["gift"] != "":
			rows.append([LANG.t("学会了 ") + LANG.t(entry["gift"]), 21, Color("e6c895")])
			rows.append([LANG.t(entry["gift_note"]), 16, Color(IVORY, 0.8)])
		rows.append([LANG.t("线索 %d / 2") % WISHES.clues_found(chapter), 15, Color(IVORY, 0.6)])
		if known and chapter not in fragments:
			rows.append([LANG.t("这片灯纸还留在那里。"), 15, Color(IVORY, 0.6)])
	draw_string(font, Vector2(left_edge, top), name, HORIZONTAL_ALIGNMENT_LEFT, width, 28, IVORY)
	var y := top + 44.0
	for row in rows:
		draw_multiline_string(font, Vector2(left_edge, y), row[0], HORIZONTAL_ALIGNMENT_LEFT, width, row[1], -1, row[2])
		y += font.get_multiline_string_size(row[0], HORIZONTAL_ALIGNMENT_LEFT, width, row[1]).y + 16.0
