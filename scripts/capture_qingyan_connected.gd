extends SceneTree
var game: Node2D
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://output/qingyan-connected/frames")
	game = load("res://chapter3.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.boss_visible = true
	game.boss_x = 690
	game.player = Vector2(150, game.FLOOR)
	game.boss_facing = -1
	game.invincible = 100
	game.phase = "battle"
	game._set_boss_state("approach")
	for frame in 220:
		if frame == 16:
			game._set_boss_state("fan_windup")
		if frame == 88:
			game.foxfires.clear()
			game._start_backjump(true)
		if frame == 108:
			game._set_boss_state("approach")
		if frame == 124:
			game._set_boss_state("fan_windup")
		if frame == 142:
			game.boss_hp = 1
			game._hit_boss(1)
			game.hit_stop = 0
			game.dialogue_box.hide()
		if frame < 142:
			if frame >= 16 and frame < 88 and game.boss_attack in ["approach", "recover"]:
				game.boss_timer = 0
			else:
				game._update_attacks(0.05)
		else:
			game._advance_ending_motion(0.05)
		game.hit_feedback = maxf(0.0, game.hit_feedback - 0.05)
		game.feedback_clock += 0.05
		game.weather.advance(0.05)
		if frame < 142 and FileAccess.file_exists("res://output/qingyan-connected/frames/%03d.png" % frame):
			continue
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://output/qingyan-connected/frames/%03d.png" % frame)
	game.combat_sounds.stop_all()
	game.queue_free()
	await process_frame
	quit()
