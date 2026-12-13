extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	seed(2197)
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	root.size = Vector2i(960, 540)
	game.set_physics_process(false)
	game.set_process(false)
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game.x = 450
	game.boss_x = 650
	game.start_ground_whip("long")
	var jumped := false
	DirAccess.make_dir_recursive_absolute("/private/tmp/wisteria-combo")
	for frame in 72:
		if game.branch_mode == "low" and game.boss_time >= 0.25 and not jumped:
			game.vy = -355.0
			jumped = true
		game._physics_process(1.0 / 20.0)
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/private/tmp/wisteria-combo/frame%03d.png" % frame)
	game.clear_vines()
	game.boss_state = "rest"
	game.grief = game.SECOND_PHASE_HALF
	game.wind_time = 2.0
	game.invincible = 0.0
	game.dash_invincible = 0.0
	game.y = game.FLOOR
	game.damage_player(true, Vector2(game.x, game.y - 40))
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/private/tmp/wisteria-combo/rain-bind.png")
	game.rain_bind_time = 0.0
	game.apply_boss_hit(true)
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/private/tmp/wisteria-combo/reflect-opening.png")
	game.free()
	quit()
