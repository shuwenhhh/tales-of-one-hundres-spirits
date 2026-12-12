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
	opened = true
	show()
	turn_to(0)
	item_button.grab_focus()
	queue_redraw()

func turn_to(next: int) -> void:
	page = next
	content.visible = page == 0
	header.text = LANG.t("随身之物" if page == 0 else "心愿")
	page_hint.text = LANG.t("A / D · 翻到心愿" if page == 0 else "A / D · 翻回随身之物")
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

# The wish list: one row for each spirit, and the waymark their fragments make.
func _draw_wishes() -> void:
	var font := get_theme_default_font()
	var left := size.x * 0.1
	var width := size.x * 0.56
	var top := size.y * 0.2
	var row := size.y * 0.155
	draw_string(font, Vector2(left, top - 14.0), LANG.t("小语看得见别人看不见的东西。听懂一个心愿，就留下一片碎片。"), HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.8, 15, Color(IVORY, 0.7))
	for chapter in [1, 2, 3, 4]:
		var entry: Dictionary = WISHES.ENTRIES[chapter]
		var y: float = top + 22.0 + (chapter - 1) * row
		var met: bool = JOURNEY.has_met(WISHES.SCENES[chapter])
		var known: bool = WISHES.cleared(chapter)
		var held: bool = chapter in fragments
		WISHES.draw_quarter(self, Vector2(left + 10.0, y + 30.0), 22.0, chapter - 1, held)
		var text_at := left + 52.0
		draw_string(font, Vector2(text_at, y + 18.0), LANG.t(entry["friend"]) if met else "？？？", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, IVORY if met else Color(IVORY, 0.45))
		var wish := LANG.t(entry["wish"]) if known else LANG.t("还没有听懂它的心愿。")
		draw_string(font, Vector2(text_at, y + 42.0), wish, HORIZONTAL_ALIGNMENT_LEFT, width - 52.0, 16, Color("e6c895") if known else Color(IVORY, 0.45))
		var notes := LANG.t("线索 %d / 2") % WISHES.clues_found(chapter)
		if known and entry["gift"] != "":
			notes += "    " + LANG.t("学会了 ") + LANG.t(entry["gift"])
		if known and not held:
			notes += "    " + LANG.t("碎片还留在那里")
		draw_string(font, Vector2(text_at, y + 62.0), notes, HORIZONTAL_ALIGNMENT_LEFT, width - 52.0, 13, Color(IVORY, 0.6))
		draw_line(Vector2(left, y + 74.0), Vector2(left + width, y + 74.0), Color(IVORY, 0.14), 1)
	var centre := Vector2(size.x * 0.82, size.y * 0.46)
	WISHES.draw_waymark(self, centre, 66.0, fragments)
	draw_string(font, Vector2(centre.x - 120.0, centre.y + 104.0), LANG.t("心愿碎片  %d / 4") % fragments.size(), HORIZONTAL_ALIGNMENT_CENTER, 240.0, 18, IVORY)
	var closing := LANG.t("四片合成了一枚引路符。") if fragments.size() >= 4 else LANG.t("集齐四片，才能去往下一处。")
	draw_string(font, Vector2(centre.x - 160.0, centre.y + 130.0), closing, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 13, Color("e6c895"))
