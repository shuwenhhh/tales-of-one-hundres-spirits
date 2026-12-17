extends SceneTree

# Render the real chapter update, cycling only the three production petal spells.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	seed(2197)
	preload("res://scripts/lang.gd").code = "zh"
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	game.force_sets = true
	root.add_child(game)
	root.size = Vector2i(960, 540)
	game.set_physics_process(false)
	game.set_process(false)
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game.x = 260.0
	game.boss_x = 600.0
	game.boss_time = 1.0
	game.skill_sets.sets = [["花影流星", ["stream", "fan", "air"]]]
	game.skill_sets.reset()
	DirAccess.make_dir_recursive_absolute("/private/tmp/wisteria-petal-only")
	DirAccess.make_dir_recursive_absolute("res://art_review/chapter2/petal_only")
	for frame in 260:
		game._physics_process(1.0/20.0)
		game._process(1.0/20.0)
		await process_frame
		await RenderingServer.frame_post_draw
		var picture: Image = root.get_texture().get_image()
		picture.save_png("/private/tmp/wisteria-petal-only/frame%03d.png" % frame)
		if frame in [25, 90, 155]:
			picture.save_png("res://art_review/chapter2/petal_only/pattern-%03d.png" % frame)
	game.boss_fall.free()
	game.free()
	print("PETAL-ONLY COMBAT CAPTURED")
	quit()
