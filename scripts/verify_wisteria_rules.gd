extends SceneTree

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if ok:
		print("PASS ", message)
	else:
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

func run() -> void:
	var game = new_battle()
	game.x = 100.0
	game.start_ground_whip("long")
	var modes := [game.branch_mode]
	for frame in 400:
		game.update_boss(1.0 / 120.0)
		if modes[-1] != game.branch_mode:
			modes.append(game.branch_mode)
		if game.boss_state == "recover":
			break
	check(modes == ["long", "low"] and game.boss_state == "recover", "ground combo is normal whip then ground sweep then recovery")
	game.free()
	for mirrored in [false, true]:
		for defense in ["stand", "jump", "guard", "dash"]:
			game = new_battle()
			game.boss_x = 300.0 if mirrored else 650.0
			game.x = game.boss_x + (200 if mirrored else -200)
			game.start_ground_whip("low")
			if defense == "jump":
				game.y = game.FLOOR - 65
			if defense == "guard":
				game.silk_guard.remaining = 3.0
				game.silk_guard.facing = -1 if mirrored else 1
			if defense == "dash":
				game.dash_invincible = 3.0
			var vine = game.current_vine
			for frame in 110:
				game.update_boss(1.0 / 120.0)
			check(game.hp == game.MAX_PLAYER_HP - (0 if defense == "jump" else 1), "ground sweep %s mirrored=%s" % [defense, mirrored])
			check(vine.ground_sweep, "low attack uses grounded visual and collision")
			game.free()
	game = new_battle()
	game.grief = game.SECOND_PHASE_HALF + 1
	game.apply_boss_hit()
	check(game.grief == game.SECOND_PHASE_HALF and game.ultimate_pending, "rain queues at exactly 50 percent")
	game.update_boss(0.31)
	check(game.boss_state == "blossom_cast", "half-health rain has priority after hit reaction")
	game.apply_boss_hit()
	check(game.boss_state == "blossom_cast", "queued rain cannot vanish when casting is hit")
	game.update_boss(game.BLOSSOM_RELEASE_TIME)
	check(not game.shots.is_empty(), "half-health rain is actually emitted")
	game.shots.clear()
	game.damage_player(true, Vector2(game.x, game.y - 50))
	check(game.hp == game.MAX_PLAYER_HP - 1 and game.rain_bind_time == game.RAIN_BIND_DURATION, "flower hit both damages and binds")
	var key := InputEventKey.new()
	key.pressed = true
	for code in [KEY_J, KEY_SHIFT, KEY_SPACE, KEY_K]:
		key.physical_keycode = code
		game._unhandled_key_input(key)
	check(game.attack_time == 0 and game.dash_time == 0 and game.vy == 0 and not game.silk_guard.active(), "bind prevents attack dodge jump and guard inputs")
	game.damage_player(true, Vector2(game.x, game.y - 50))
	check(game.hp == game.MAX_PLAYER_HP - 1, "hurt protection prevents same-burst damage stacking")
	game.phase = "peace"
	game.impact_pause = 0.0
	var original_x: float = game.x
	game.knockback_time = 0.4
	game.knockback_velocity = 300
	game._physics_process(0.2)
	check(game.x == original_x, "bound heroine stays in place")
	game.knockback_time = 0
	game._physics_process(0.5)
	check(game.rain_bind_time == 0, "bind releases automatically")
	game.free()
	for mirrored in [false, true]:
		game = new_battle()
		game.boss_x = 300.0 if mirrored else 650.0
		game.x = game.boss_x + (100 if mirrored else -100)
		game.start_ground_whip("long")
		game.silk_guard.remaining = 0.6
		game.silk_guard.facing = -1 if mirrored else 1
		game.hit_streak = 2
		game._on_vine_tip_contact(Vector2(game.x, game.FLOOR - 35))
		check(game.hp == game.MAX_PLAYER_HP and game.grief == game.MAX_GRIEF - 1 and game.reflect_stagger == 1.0, "umbrella reflection damages boss and starts one-second stagger")
		check(not game.whip_followup_pending and not game.silk_guard.active(), "reflection cancels second strike and frees player to pursue")
		game.update_boss(0.4)
		game.apply_boss_hit()
		game.apply_boss_hit()
		check(game.boss_state == "ouch" and is_equal_approx(game.reflect_stagger, 0.6), "pursuit hits cannot counterattack or reset reflect timer")
		game.update_boss(0.59)
		check(game.boss_state == "ouch", "boss cannot act before reflected stagger ends")
		game.update_boss(0.02)
		check(game.reflect_stagger == 0 and game.boss_state == "rest", "boss becomes ready after one second")
		game.free()
	print("WISTERIA RULES: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
