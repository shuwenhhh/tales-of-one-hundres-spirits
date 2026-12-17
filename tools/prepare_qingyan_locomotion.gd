extends SceneTree
func _initialize() -> void:
	var source: Image = Image.load_from_file("res://assets/chapter3/motion_v2/locomotion_atlas.png")
	print("SOURCE ", source.get_size(), " corner ", source.get_pixel(0,0))
	DirAccess.make_dir_recursive_absolute("res://assets/chapter3/motion_v2")
	source.save_png("res://assets/chapter3/motion_v2/locomotion_atlas.png")
	for i in 32:
		var cell: Image = source.get_region(Rect2i((i % 8) * 192, (i / 8) * 256, 192, 256))
		# Preserve generated transparency and snap alpha to the pixel grid.
		for y in cell.get_height():
			for x in cell.get_width():
				var c: Color = cell.get_pixel(x,y)
				c = Color(c.r, c.g, c.b, 1.0) if c.a >= 0.5 else Color(0,0,0,0)
				cell.set_pixel(x,y,c)
		var bounds: Rect2i = cell.get_used_rect()
		print(i, " bounds ", bounds)
		var foot_sum: float = 0.0
		var foot_pixels: int = 0
		for y in range(bounds.end.y - 7, bounds.end.y):
			for x in range(bounds.position.x, bounds.end.x):
				if cell.get_pixel(x,y).a > 0.5:
					foot_sum += x
					foot_pixels += 1
		var foot_center: float = foot_sum / maxi(1, foot_pixels)
		var cropped: Image = cell.get_region(bounds)
		# One fixed scale for the whole atlas; do not stretch crouches to standing height.
		cropped.resize(roundi(bounds.size.x * 0.72), roundi(bounds.size.y * 0.72), Image.INTERPOLATE_NEAREST)
		var frame: Image = Image.create(160, 192, false, Image.FORMAT_RGBA8)
		# Keep foot contact aligned; root motion belongs to the battle controller.
		frame.blit_rect(cropped, Rect2i(Vector2i.ZERO, cropped.get_size()), Vector2i(80 + roundi((bounds.position.x - foot_center) * 0.72), 192 - cropped.get_height()))
		frame.save_png("res://assets/chapter3/motion_v2/%s_%02d.png" % ["walk" if i < 8 else ("idle" if i < 16 else "calm"), i % 8 if i < 16 else i - 16])
	quit()
