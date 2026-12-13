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
	game.phase = "peace"
	game.boss_state = "branch_swing"
	game.x = 660
	game.boss_x = 590
	game.boss_facing = 1
	game.facing = -1
	DirAccess.make_dir_recursive_absolute("/private/tmp/peach-idle-frames")
	for i in 52:
		game.flower_bob = i / 20.0
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/private/tmp/peach-idle-frames/frame%03d.png" % i)
	game.free()
	quit()
