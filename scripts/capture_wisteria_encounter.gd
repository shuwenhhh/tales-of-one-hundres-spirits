extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	root.size = Vector2i(960, 540)
	game.set_physics_process(false)
	game.set_process(false)
	game.x = 500.0
	DirAccess.make_dir_recursive_absolute("/private/tmp/wisteria-encounter")
	for i in 72:
		game.encounter_clock = i / 12.0
		game.flower_bob = game.encounter_clock
		game.weather.advance(1.0 / 12.0)
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/private/tmp/wisteria-encounter/frame%03d.png" % i)
	game.free()
	quit()
