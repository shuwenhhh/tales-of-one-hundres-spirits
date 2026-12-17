extends HBoxContainer

signal chapter_requested(scene: String)
signal story_requested(scene: String)

const JOURNEY := preload("res://scripts/journey_state.gd")
const FRIENDS := preload("res://scripts/friend_stories.gd")
const LANG := preload("res://scripts/lang.gd")
var cards: Array[Control] = []
var continue_button: Button

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	var next_scene := JOURNEY.continue_scene()
	var cleared := JOURNEY.completed_chapters()
	for index in range(FRIENDS.ENTRIES.size()):
		var entry: Dictionary = FRIENDS.ENTRIES[index]
		var complete: bool = entry.scene in cleared
		var current: bool = entry.scene == next_scene
		var known: bool = complete or current or JOURNEY.has_met(entry.scene)
		var unlock_hint := FRIENDS.text(entry, "unlock_hint")
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.set_meta("scene", entry.scene)
		card.set_meta("completed", complete)
		card.set_meta("current", current)
		card.tooltip_text = unlock_hint if not complete and not current else ""
		cards.append(card)
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("151a27")
		frame.border_color = Color("e3be77") if current else (Color("89694e") if complete else Color("424653"))
		frame.set_border_width_all(3 if current else 2)
		frame.content_margin_left = 8
		frame.content_margin_right = 8
		frame.content_margin_top = 8
		frame.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", frame)
		add_child(card)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 7)
		card.add_child(column)
		var artwork := Control.new()
		artwork.custom_minimum_size = Vector2(0, 150)
		artwork.size_flags_vertical = Control.SIZE_EXPAND_FILL
		artwork.clip_contents = true
		column.add_child(artwork)
		if known:
			var backdrop := TextureRect.new()
			backdrop.texture = entry.background
			backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			backdrop.modulate = Color(.65, .65, .7)
			artwork.add_child(backdrop)
			backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var portrait := TextureRect.new()
			portrait.texture = FRIENDS.portrait_texture(entry)
			portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			artwork.add_child(portrait)
			portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			portrait.offset_left = 10
			portrait.offset_right = -10
			portrait.offset_top = 20
			portrait.offset_bottom = -8
			if not unlock_hint.is_empty():
				portrait.offset_bottom = -32
				var name := Label.new()
				name.text = FRIENDS.text(entry, "name")
				name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				name.add_theme_font_size_override("font_size", 14)
				name.add_theme_color_override("font_color", Color("eee1c9"))
				name.add_theme_color_override("font_outline_color", Color("111824"))
				name.add_theme_constant_override("outline_size", 5)
				artwork.add_child(name)
				name.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
				name.position.y -= 27
		else:
			var hidden := Label.new()
			hidden.text = "?"
			hidden.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hidden.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			hidden.add_theme_font_size_override("font_size", 58)
			hidden.modulate = Color("747b90")
			artwork.add_child(hidden)
			hidden.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		caption(column, LANG.t("CHAPTER %02d") % [index], 12, Color("a8adbc"))
		var title := FRIENDS.text(entry, "chapter_title" if entry.has("chapter_title") else "chapter")
		var heading := caption(column, title if known or not unlock_hint.is_empty() else "???", 14, Color("eee1c9"))
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		heading.custom_minimum_size.y = 34
		var status := LANG.t("Continue here" if current else ("Completed" if complete else "Not reached"))
		if not current and not complete and not unlock_hint.is_empty():
			status = unlock_hint
		caption(column, status, 13, Color("e7c37b") if current else Color("9da3b2"))
		if current:
			continue_button = action_button(column, LANG.t("Continue"), func() -> void: chapter_requested.emit(entry.scene))
			var reserve := Control.new()
			reserve.custom_minimum_size.y = 25
			column.add_child(reserve)
		elif complete:
			var actions := VBoxContainer.new()
			actions.add_theme_constant_override("separation", 4)
			column.add_child(actions)
			action_button(actions, LANG.t("Read Story"), func() -> void: story_requested.emit(entry.scene))
			action_button(actions, LANG.t("Replay"), func() -> void: chapter_requested.emit(entry.scene))
		else:
			var space := Control.new()
			space.custom_minimum_size.y = 60
			column.add_child(space)

func caption(parent: Node, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func action_button(parent: Node, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 28
	button.add_theme_font_size_override("font_size", 13)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button
