extends SceneTree
var failures: int = 0
var checks: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func run() -> void:
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game.x = 225.0
	game.boss_x = 715.0
	game.invincible = 1000.0
	check(game.smooth_frames.jump.size() == 16 and game.smooth_frames.turn.size() == 8, "24 independent frame files load")
	for art: Texture2D in game.smooth_frames.jump+game.smooth_frames.turn:
		var im: Image = art.get_image()
		check(im.get_size() == Vector2i(192,192) and im.get_used_rect().has_area(), "Native-sized nonempty pixel frame")
		check(im.get_pixel(0,0).a == 0.0, "Frame background is transparent")
	game.start_boss_leap()
	check(game.boss_state == "leap_prepare" and game.boss_air_y == 0.0, "Knee bend precedes takeoff")
	var seen: Dictionary = {}
	var old_state: String = game.boss_state
	var old_y: float = game.boss_air_y
	var smooth_path: bool = true
	for tick in 480:
		game._physics_process(1.0/120.0)
		game._process(1.0/120.0)
		var frame: int = game.smooth_jump_index()
		if frame >= 0:
			seen[frame] = true
		if game.boss_state == old_state and game.boss_state == "leap_rise":
			smooth_path = smooth_path and game.boss_air_y <= old_y+0.001
		if game.boss_state == old_state and game.boss_state == "leap_dive":
			smooth_path = smooth_path and game.boss_air_y >= old_y-0.001
		old_state = game.boss_state
		old_y = game.boss_air_y
	check(seen.size() == 16, "All 16 drawn takeoff, cast and landing frames are exercised")
	check(smooth_path and game.boss_air_y == 0.0, "Rise and descent follow smooth monotonic arcs and return to the floor")
	game.boss_state = "rest"
	game.boss_facing = -1
	game._process(0.5)
	var turn_seen: Dictionary = {0:true}
	game.boss_facing = 1
	var no_squeeze: bool = true
	for tick in 60:
		game._process(1.0/120.0)
		turn_seen[game.smooth_frames.turn_index()] = true
		no_squeeze = no_squeeze and is_equal_approx(absf(game.boss_motion.width()), 1.0)
	check(turn_seen.size() == 8 and not game.smooth_frames.turning, "Turn visits all eight perspectives and finishes")
	check(no_squeeze, "Turning never narrows the character into a sliver")
	game.boss_facing = -1
	game._process(0.13)
	var before: float = game.smooth_frames.progress
	game.boss_facing = 1
	game._process(1.0/120.0)
	check(absf(game.smooth_frames.progress-before) < 0.03, "Changing direction mid-turn reverses smoothly without restarting")
	game.paused = true
	before = game.smooth_frames.progress
	game._process(0.5)
	check(game.smooth_frames.progress == before, "Pause freezes animation progression")
	game.paused = false
	game.apply_boss_hit()
	game._process(0.02)
	check(game.boss_display_pose() in game.boss_reaction_frames, "Hit reaction takes priority over turning")
	game.boss_fall.free()
	game.free()
	await process_frame
	print("WISTERIA MOTION: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
