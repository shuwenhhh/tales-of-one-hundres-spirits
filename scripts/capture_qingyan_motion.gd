extends SceneTree
var game: Node2D
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://output/qingyan-motion/frames")
	game = load("res://chapter3.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.dialogue_box.hide()
	game.boss_visible = true
	game.boss_x = 690.0
	game.boss_facing = -1
	game.player = Vector2(220, game.FLOOR)
	game.invincible = 100.0
	game.phase = "peace"
	for frame in 150:
		if frame == 10:
			game.phase = "battle"
			game._set_boss_state("fan_windup")
		if frame >= 10 and frame < 85:
			if game.boss_attack in ["approach", "recover"]:
				game.phase = "peace"
			else:
				game._update_attacks(0.05)
		if frame == 85:
			game.foxfires.clear()
			game.phase = "battle"
			game.boss_x = 650
			game._start_backjump(true)
		if frame >= 85 and frame < 105:
			game._update_attacks(0.05)
		if frame == 105:
			game.phase = "peace"
			game.boss_rise = 0
		if frame == 120:
			game.phase = "battle"
			game.boss_facing = 1
			game.backjump_direction = -1
			game._set_boss_state("backjump")
		if frame >= 120 and frame < 140:
			game._update_attacks(0.05)
		if frame == 140:
			game.phase = "peace"
			game.boss_rise = 0
		game.feedback_clock += 0.05
		game.weather.advance(0.05)
		if frame < 85 and FileAccess.file_exists("res://output/qingyan-motion/frames/%03d.png" % frame):
			continue
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://output/qingyan-motion/frames/%03d.png" % frame)
	game.combat_sounds.stop_all()
	game.queue_free()
	await process_frame
	quit()
