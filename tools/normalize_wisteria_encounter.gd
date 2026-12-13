extends SceneTree

func _initialize() -> void:
	var base := "res://assets/chapter2/wisteria/encounter/"
	var source := Image.load_from_file(ProjectSettings.globalize_path(base + "source.png"))
	var cell := Vector2i(source.get_width() / 3, source.get_height() / 2)
	for frame in 6:
		var crop := source.get_region(Rect2i(Vector2i(frame % 3, frame / 3) * cell, cell))
		crop.convert(Image.FORMAT_RGBA8)
		crop.resize(152, 152, Image.INTERPOLATE_NEAREST)
		for py in 152:
			for px in 152:
				var color := crop.get_pixel(px, py)
				color.a = 1.0 if color.a >= 0.8 else 0.0
				crop.set_pixel(px, py, color)
		var result := Image.create(192, 192, false, Image.FORMAT_RGBA8)
		result.fill(Color.TRANSPARENT)
		result.blit_rect(crop, Rect2i(0, 0, 152, 152), Vector2i(24, 42))
		result.save_png(base + "well-%02d.png" % frame)
	print("Wisteria encounter: six 192px cells, shared scale and foot anchor")
	quit()
