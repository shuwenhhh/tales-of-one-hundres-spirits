extends SceneTree

var failures: int = 0
var count: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	count += 1
	if not ok:
		failures += 1
		push_error(message)

func battle():
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game.x = 220.0
	game.boss_x = 720.0
	return game

func run() -> void:
	for side in [-1, 1]:
		var game = battle()
		game.boss_x = 720.0 if side == -1 else 240.0
		game.x = 220.0 if side == -1 else 740.0
		game.start_flower_meteors()
		var aim: Vector2 = game.meteor_aim
		game.x += 35.0
		game.update_boss(0.67)
		check(game.flower_meteors.items.is_empty(), "No damage before cast warning")
		game.update_boss(0.02)
		check(game.meteor_emitted == 1, "First flower releases after warning")
		game.update_boss(0.40)
		check(game.meteor_emitted == 3, "Three flowers release with spacing")
		check(game.meteor_aim == aim, "Attack commits aim instead of following heroine")
		var first: Dictionary = game.flower_meteors.items[0]
		check((first.position.x - first.p0.x) * side > 0 and first.position.y < first.p0.y, "Flowers lift and fly in correct mirrored direction")
		game.update_boss(0.77)
		check(game.boss_state == "recover", "Caster gives an attack opening")
		game.free()
	for side in [-1, 1]:
		var game = battle()
		game.boss_x = 720.0 if side == -1 else 240.0
		game.x = 220.0 if side == -1 else 740.0
		game.facing = -side
		game.silk_guard.remaining = 0.6
		game.silk_guard.facing = -side
		var center: Vector2 = game.silk_guard.center(Vector2(game.x, game.y))
		game.flower_meteors.launch(center + Vector2(-side * 12.0, 0), center + Vector2(side * 120, 0), 0)
		game.advance_flower_meteors(0.016)
		var shot: Dictionary = game.flower_meteors.items[0]
		check(shot.reflected and shot.counter, "Umbrella reflects incoming flower")
		check(game.hp == game.MAX_PLAYER_HP, "Reflection protects heroine")
		for tick in 180:
			game.advance_flower_meteors(1.0 / 120.0)
			if game.reflect_stagger > 0:
				break
		check(game.grief == game.MAX_GRIEF - 1 and game.reflect_stagger == 1.0, "Reflected flower damages boss and staggers for one second")
		game.free()
	var game = battle()
	var center: Vector2 = Vector2(game.x, game.y - 35.0)
	game.flower_meteors.launch(center - Vector2(90, 0), center, 0)
	var shot: Dictionary = game.flower_meteors.items[0]
	shot.age = 2.0
	shot.velocity = Vector2(600, 0)
	game.advance_flower_meteors(0.3)
	check(game.hp == game.MAX_PLAYER_HP - 1, "Swept core cannot tunnel through heroine")
	check(not shot.alive and game.rain_bind_time == 0, "Flower core hits once without rain bind")
	game.advance_flower_meteors(0.1)
	check(game.hp == game.MAX_PLAYER_HP - 1, "Fading tail deals no repeated damage")
	game.flower_meteors.items.clear()
	game.flower_meteors.launch(Vector2(600, 140), Vector2(300, 200), 0)
	game.paused = true
	game._physics_process(0.5)
	check(game.flower_meteors.items[0].age == 0, "Pause freezes projectiles")
	game.paused = false
	game.inventory.opened = true
	game._physics_process(0.5)
	check(game.flower_meteors.items[0].age == 0, "Inventory freezes projectiles")
	game.inventory.opened = false
	game.phase = "peace"
	game.advance_flower_meteors(0.01)
	check(game.flower_meteors.items.is_empty(), "Projectiles clear when fight ends")
	game.free()
	game = battle()
	game.force_sets = true
	game.skill_sets.current = 0
	game.skill_sets.step = 0
	game.x = 480.0
	game.boss_time = 1.0
	game.update_boss(0.016)
	check(game.boss_state == "meteor_cast", "Live skill set selects flower magic")
	game.free()
	print("FLOWER METEORS: %d checks, %d failures" % [count, failures])
	quit(1 if failures else 0)
