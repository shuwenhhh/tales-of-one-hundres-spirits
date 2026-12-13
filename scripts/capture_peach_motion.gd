extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	root.size = Vector2i(960, 540)
	game.set_physics_process(false)
	game.retry_battle()
	game.battle_elapsed = 2
	game.x = 470
	game.boss_x = 590
	game.facing = 1
	game.attack_facing = 1
	game.boss_facing = -1
	DirAccess.make_dir_recursive_absolute("/private/tmp/peach-motion-frames")
	for i in 120:
		var t: float = i / 24.0
		game.branch_mode = "sweep"
		game.boss_state = "rest"
		game.boss_time = 0.0
		if t < 0.5:
			game.boss_state = "branch_prepare"
			game.boss_time = t
		elif t < 0.74:
			game.boss_state = "branch_swing"
			game.boss_time = t - 0.5
		elif t < 1.4:
			game.boss_state = "recover"
			game.boss_time = t - 0.74
		elif t < 1.76:
			game.boss_state = "turning"
			game.turn_from = -1
			game.boss_time = t - 1.4
		elif t < 2.12:
			game.boss_state = "turning"
			game.turn_from = 1
			game.boss_time = t - 1.76
		elif t < 2.72:
			game.branch_mode = "thrust"
			game.boss_state = "branch_prepare"
			game.boss_time = (t - 2.12) / 0.6 * game.thrust_windup
		elif t < 2.99:
			game.branch_mode = "thrust"
			game.boss_state = "branch_lunge"
			game.boss_time = t - 2.72
			game.boss_x = 590 - (t - 2.72) * 150
		elif t < 3.6:
			game.branch_mode = "thrust"
			game.boss_state = "recover"
			game.boss_time = t - 2.99
		elif i == 87:
			game.x = game.boss_x - 70
			game.attack_time = 0.18
			game.apply_boss_hit()
		elif i > 87:
			game.boss_state = "ouch" if game.boss_recoil > 0 else "rest"
			game._physics_process(1.0 / 24.0)
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/private/tmp/peach-motion-frames/frame%03d.png" % i)
	game.free()
	quit()
