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
	game.x = 510
	game.boss_x = 590
	game.facing = 1
	game.attack_facing = 1
	game.boss_facing = -1
	game.boss_state = "recover"
	game.attack_time = 0.18
	game.apply_boss_hit()
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/private/tmp/peach-impact-revised.png")
	game.hit_stop = 0
	game.boss_flash = 0
	game.impact_time = 0
	game.phase_two = true
	game.grief = 44
	game.wind_time = 8
	game.boss_state = "branch_prepare"
	game.boss_time = 0.3
	game.warning_played = true
	game.attack_time = 0
	game.freeze_time = 0.8
	game.spawn_tree_petal(0)
	game.sticky_patches.append({"x": game.x, "life": 3.0})
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/private/tmp/peach-rain-revised.png")
	game.free()
	quit()
