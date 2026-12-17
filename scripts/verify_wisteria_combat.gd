extends SceneTree

var failures: int = 0
var checks: int = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	seed(2197)
	for pattern: String in ["stream", "fan", "air"]:
		for mirrored in [false, true]:
			for dodge in [false, true]:
				var game = load("res://chapter2.tscn").instantiate()
				game.test_mode = true
				root.add_child(game)
				game.set_process(false)
				game.set_physics_process(false)
				game.phase = "battle"
				game.battle_elapsed = 3.0
				game.boss_x = 300.0 if mirrored else 660.0
				game.x = 720.0 if mirrored else 240.0
				if pattern == "air":
					game.start_boss_leap()
				else:
					game.start_flower_meteors(pattern)
				var aim: Vector2 = game.meteor_aim
				var air_shots: int = 0
				var launched: int = 0
				var committed: bool = true
				if dodge:
					game.x += 180.0 if mirrored else -180.0
				for frame in 660:
					game.update_boss(1.0/120.0)
					committed = committed and game.meteor_aim == aim
					if game.meteor_emitted > launched:
						air_shots += game.meteor_emitted-launched if game.boss_air_y < -60.0 else 0
						launched = game.meteor_emitted
					if game.boss_state == "rest":
						game.boss_time = -100.0
				check(committed, "Committed aim stays fixed: %s mirrored=%s dodge=%s" % [pattern, mirrored, dodge])
				check(launched == 3, "Exactly three petals: %s" % pattern)
				check(game.hp == game.MAX_PLAYER_HP-(0 if dodge else 1), "Standing takes one hit; moving off the committed aim avoids it: %s mirrored=%s dodge=%s hp=%d" % [pattern, mirrored, dodge, game.hp])
				check(game.rain_bind_time == 0.0, "Regular petals never apply the rain root")
				if pattern == "air":
					check(air_shots == 3, "Airborne petals all leave her branch before landing")
				check(game.boss_idle_frame.get_size() == game.boss_cast_frames[0].get_size(), "Cast preserves character scale")
				game.boss_fall.free()
				game.free()
				await process_frame
	print("WISTERIA COMBAT: %d checks, %d failures across stream/fan/air, left/right and stand/dodge" % [checks, failures])
	quit(1 if failures else 0)
