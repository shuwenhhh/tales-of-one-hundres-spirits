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

func new_battle():
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game.boss_x = 650.0
	game.x = 450.0
	return game

func dispose(game) -> void:
	game.boss_fall.free()
	game.free()

func run() -> void:
	seed(6437)
	var game: Variant
	for mirrored in [false, true]:
		game = new_battle()
		game.boss_x = 300.0 if mirrored else 650.0
		game.x = 350.0 if mirrored else 600.0
		game.hit_streak = game.CLOSE_COUNTER_HITS-1
		game.last_hit_at = game.battle_elapsed
		game.reaction_cooldown = 0.0
		game.apply_boss_hit()
		check(game.boss_state in ["backhop", "vault"] and game.counter_petals, "Close counter starts with a retreat, never an instant strike")
		var state: String = game.boss_state
		var hp_before: int = game.hp
		game.apply_boss_hit()
		check(game.boss_state == state and game.counter_petals, "Extra pursuit damage cannot erase counter's readable retreat")
		for tick in 90:
			game.update_boss(1.0/120.0)
			if game.boss_state == "meteor_cast":
				break
		check(game.boss_state == "meteor_cast" and game.meteor_pattern == "fan", "Landing starts a flower fan counter")
		check(game.flower_meteors.items.is_empty() and game.hp == hp_before, "Retreat creates space without an invisible hitbox")
		game.update_boss(game.FAN_WINDUP-0.01)
		check(game.flower_meteors.items.is_empty(), "Counter retains a full flower-charge warning after landing")
		game.update_boss(0.21)
		check(game.meteor_emitted == 3, "Counter releases only a spreading trio of petals")
		dispose(game)
	game = new_battle()
	game.grief = game.SECOND_PHASE_HALF+1
	game.apply_boss_hit()
	check(game.grief == game.SECOND_PHASE_HALF and game.ultimate_pending, "Rain queues at exactly half grief")
	game.update_boss(0.31)
	check(game.boss_state == "blossom_cast", "Half-health flower rain has priority")
	check(game.boss_display_pose() in game.boss_cast_frames, "Flower rain uses gentle casting drawings")
	game.apply_boss_hit()
	check(game.boss_state == "blossom_cast", "Rain charge survives ordinary hits")
	game.update_boss(game.BLOSSOM_RELEASE_TIME)
	check(not game.shots.is_empty(), "Half-health rain is emitted")
	game.shots.clear()
	game.damage_player(true, Vector2(game.x, game.y-50.0))
	check(game.hp == game.MAX_PLAYER_HP-1 and game.rain_bind_time == game.RAIN_BIND_DURATION, "Rain still damages and briefly roots the heroine")
	var hp: int = game.hp
	game.damage_player(true)
	check(game.hp == hp, "Hurt protection prevents stacked rain damage")
	game.rain_bind_time = 0.1
	game._physics_process(0.2) # finish hitstop before testing the root timer
	game._physics_process(0.5)
	check(game.rain_bind_time == 0.0, "Rain root releases automatically")
	dispose(game)
	for mirrored in [false, true]:
		game = new_battle()
		game.boss_x = 300.0 if mirrored else 650.0
		game.x = 700.0 if mirrored else 250.0
		var side: int = -1 if mirrored else 1
		game.facing = side
		game.silk_guard.remaining = 0.6
		game.silk_guard.facing = side
		var center: Vector2 = game.silk_guard.center(Vector2(game.x, game.y))
		game.flower_meteors.launch(center+Vector2(side*12.0, 0), center-Vector2(side*120.0, 0), 0)
		for tick in 180:
			game.advance_flower_meteors(1.0/120.0)
			if game.reflect_stagger > 0.0:
				break
		check(game.grief == game.MAX_GRIEF-1 and game.reflect_stagger == 1.0, "Returning petal damages boss and creates one-second opening")
		check(game.hp == game.MAX_PLAYER_HP and not game.silk_guard.active(), "Reflection protects heroine and frees her to pursue")
		game.update_boss(0.4)
		game.apply_boss_hit()
		game.apply_boss_hit()
		check(game.boss_state == "ouch" and is_equal_approx(game.reflect_stagger, 0.6), "Pursuit cannot reset stagger or start a counter")
		game.update_boss(0.59)
		check(game.boss_state == "ouch", "Boss cannot cast during the reflected opening")
		game.update_boss(0.02)
		check(game.reflect_stagger == 0 and game.boss_state == "rest", "Boss recovers after exactly one second")
		dispose(game)
	# Exercise full live and weighted rotations, including phase two. No old attack
	# state or vine actor may be reached, not even through a counter or sky attack.
	for sets in [false, true]:
		for fierce in [false, true]:
			game = new_battle()
			game.force_sets = sets
			game.grief = game.SECOND_PHASE_HALF if fierce else game.MAX_GRIEF
			game.invincible = 1000.0
			game.x = 220.0
			game.skill_sets.rng.seed = 64
			var states: Dictionary = {}
			var patterns: Dictionary = {}
			var only_petals: bool = true
			var correct_poses: bool = true
			for tick in 6600:
				game.update_boss(1.0/120.0)
				states[game.boss_state] = true
				if game.boss_state in ["meteor_cast", "air_cast"]:
					patterns[game.meteor_pattern] = true
					correct_poses = correct_poses and (game.boss_display_pose() in game.boss_cast_frames or game.boss_display_pose() in game.smooth_frames.jump)
				if game.boss_state in ["blossom_cast", "gust_cast"]:
					correct_poses = correct_poses and game.boss_display_pose() in game.boss_cast_frames
				for child: Node in game.get_children():
					only_petals = only_petals and child.scene_file_path != "res://scenes/vine_attack.tscn"
			check(not states.has("whip_prepare") and not states.has("whip_release") and not states.has("leap_whip"), "A full rotation never reaches a whip or sweep state")
			check(only_petals, "No vine actor is ever spawned")
			check(correct_poses, "All attack windups use flower-casting art")
			check(patterns.has("stream") and patterns.has("fan") and patterns.has("air"), "All three petal patterns appear in full rotation")
			dispose(game)
	print("WISTERIA RULES: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
