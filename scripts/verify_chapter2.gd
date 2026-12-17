extends SceneTree

var checks: int = 0
var failures: int = 0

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
	check(game.boss_cast_frames.size() == 6 and game.boss_leap_new_frames.size() == 8, "Flower casting and movement frames load")
	check(game.hp == 5 and game.silk_guard.enabled, "Five feathers and umbrella reflection are available")
	var seen: Dictionary = {}
	for tick in 360:
		game._physics_process(1.0/60.0)
		seen[game.well_encounter_frame()] = true
	check(seen.size() == 6 and game.phase == "explore", "Well encounter keeps its moving introduction")
	game.x = game.INTRO_WELL_X-100.0
	game._physics_process(0.016)
	check(game.phase == "explore", "Must read the poetry book before meeting her")
	game.x = game.poem_book.BOOK_RECT.get_center().x
	game._process(0.05)
	game.poem_book.try_open(game.poem_book.BOOK_RECT.get_center())
	game.poem_book.close_book()
	game.x = game.INTRO_WELL_X-100.0
	game._physics_process(0.016)
	check(game.phase == "dialogue", "Reading then approaching starts the accusation")
	while game.phase == "dialogue":
		game.next_line()
	check(game.boss_state == "opening_retreat" and game.held_branch_visible(), "Opening displays a flowering branch")
	var hp_before: int = game.hp
	game.update_boss(0.6)
	game.damage_player(false)
	check(game.hp == hp_before and game.flower_meteors.items.is_empty(), "Opening retreat is harmless")
	game.update_boss(0.61)
	check(game.boss_state == "rest" and absf(game.boss_x-game.x) >= game.OPENING_SAFE_DISTANCE, "Opening establishes safe spacing")
	game.x = 200.0
	game.boss_x = 700.0
	game.boss_time = 0.0
	game.update_boss(0.1)
	check(game.boss_is_walking and game.boss_walk_distance > 0, "She still repositions using animated steps")
	game.start_flower_meteors()
	game.update_boss(game.METEOR_WINDUP+0.01)
	var first: Dictionary = game.flower_meteors.items[0]
	check((first.p0 as Vector2).distance_to(game.meteor_tip()) < 0.01, "Petals originate at the flower branch following the shown hand")
	check(game.boss_display_pose() in game.boss_cast_frames, "Branch release uses casting art")
	game.flower_meteors.items.clear()
	game.start_flower_meteors()
	game.update_boss(0.2)
	game.hit_streak = 0
	game.apply_boss_hit()
	check(game.boss_state == "ouch" and game.boss_flash > 0 and game.impact_pause > 0, "Spirit still reacts and pauses when struck")
	game.update_boss(0.5)
	check(game.flower_meteors.items.is_empty(), "A hit cancels a normal unreleased flower spell")
	game.boss_state = "gust_cast"
	game.boss_time = game.GUST_WINDUP-0.01
	game.gust_x = game.x
	check(game.boss_display_pose() in game.boss_cast_frames, "Gust also uses flower casting instead of whip art")
	game.update_boss(0.02)
	check(game.boss_state == "hover_rise" and game.vy < 0.0, "The existing wind-and-air umbrella interaction remains")
	game.boss_state = "rest"
	game.boss_air_y = 0.0
	game.y = game.FLOOR
	game.vy = 0.0
	game.invincible = 0.0
	game.damage_player(false, Vector2(game.x+30, game.y-35))
	check(game.hp == 4 and game.hurt_time > 0 and game.girl_flash > 0, "A petal hit retains heroine hurt animation and flash")
	game.grief = 1
	game.hit_streak = 0
	game.apply_boss_hit()
	check(game.phase == "settling" and game.flower_meteors.items.is_empty(), "Last blow clears offensive petals before the story")
	for tick in 600:
		game._process(1.0/60.0)
		game._physics_process(1.0/60.0)
		if game.phase == "dialogue":
			break
	check(game.phase == "dialogue" and game.after_lines == "peace", "Flower combat still leads into the illustrated story")
	game.boss_fall.free()
	game.free()
	await process_frame
	print("CHAPTER TWO: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
