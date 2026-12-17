extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, description: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + description)

func run() -> void:
	var game = load("res://chapter3.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	check(game.phase == "explore", "chapter loads")
	check(game.BOSS_WALK.size() == 3 and game.BOSS_JUMP != null and game.BOSS_BREATH.size() == 6 and game.FIRE_PURPLE_SPRITE != null, "walk, jump, breath and violet foxfire sprites load")
	check(game.player.x < game.boss_x and game.facing == 1 and game.boss_facing == -1 and not game.boss_visible, "hero enters from left while fox hides on right")
	game.player.x = 349.0
	game._physics_process(0.016)
	check(game.phase == "explore", "opening waits until hero approaches from left")
	game.player.x = 350.0
	game.player.y = game.FLOOR - 80.0
	game._physics_process(0.016)
	check(game.phase == "explore", "opening does not freeze heroine in midair")
	game.player.y = game.FLOOR
	game._physics_process(0.016)
	check(game.phase == "calling" and not game.boss_visible, "unseen call on landing")
	game._process(4.0)
	check(not game.dialogue_box.visible and not game.boss_visible and game.facing == 1, "refusal in scene")
	game._process(1.2)
	check(game.boss_visible and game.boss_x < game.player.x and not game.dialogue_box.visible, "fox appears before dialogue")
	game._process(1.0)
	check(game.phase == "dialogue" and game.dialogue_box.visible and game.lines[0].begins_with("青砚：怎么样"), "dialogue after turn")
	check(not "|".join(game.lines).contains("（") and "|".join(game.lines).contains("犯了禁忌"), "opening without narration")
	for i in game.lines.size():
		game._next_line()
	check(game.phase == "battle" and game.boss_visible and game.facing == -1, "hero turns right toward fox before battle")
	var start_x: float = game.boss_x
	game._update_attacks(0.25)
	check(game.boss_x > start_x, "boss walks left toward player")
	game._start_next_attack()
	check(game.boss_attack == "dash_windup", "first pattern is dash")
	game._update_attacks(game.WINDUP - 0.01)
	check(game.boss_attack == "dash_windup", "dash waits for white flash")
	game._update_attacks(0.02)
	check(game.boss_attack == "dash", "dash starts after configured windup")
	var dash_origin: float = game.boss_x
	game.player.y = game.FLOOR - 100.0
	game._update_attacks(0.2)
	check(game.boss_x - dash_origin > 100.0 and game.hp == game.MAX_PLAYER_HP, "leftward dash travels and jump avoids hit")
	game.player = Vector2(220, game.FLOOR)
	game.boss_x = 690
	game.hug_time = 0
	game.forced_fan = false
	game._set_boss_state("fan_windup")
	game._update_attacks(game.BREATH_WINDUP - 0.01)
	check(game.foxfires.is_empty(), "fan has prefire warning")
	game._update_attacks(0.02)
	check(game.foxfires.size() == 1 and game.boss_attack == "fan_firing", "fan fires first foxfire after warning")
	game._update_attacks(0.27)
	check(game.foxfires.size() == 1, "fan waits between shots")
	game._update_attacks(0.02)
	check(game.foxfires.size() == 2, "fan fires second foxfire separately")
	game._update_attacks(0.24)
	check(game.foxfires.size() == 2, "fan waits before third shot")
	game._update_attacks(0.04)
	check(game.foxfires.size() == 3 and game.boss_attack == "fan_wait", "fan finishes all three shots before waiting")
	game._update_attacks(0.7)
	check(game.boss_attack == "fan_wait", "next move waits while foxfires remain active")
	game.foxfires.clear()
	game._update_attacks(0.02)
	check(game.boss_attack == "recover", "fan begins recovery after foxfires resolve")
	var hand: Vector2 = game._hand_position()
	var spawned_at_hand := true
	for fire in game.foxfires:
		spawned_at_hand = spawned_at_hand and fire.velocity.length() >= 259.0
	check(spawned_at_hand and hand.x > 0, "foxfires launch from hand at readable speed")
	game.foxfires.clear()
	game.facing = -1
	game.player.x = 540.0
	game._set_boss_state("teleport_vanish")
	game._update_attacks(0.3)
	game._update_attacks(0.6)
	check(game.boss_attack == "teleport_pause" and game.boss_x > game.player.x and game.boss_visible, "teleport appears behind player")
	game._update_attacks(0.59)
	check(game.boss_attack == "teleport_pause", "teleport visibly charges for 0.6 seconds")
	game._update_attacks(0.02)
	check(game.boss_attack == "teleport_recover" and game.foxfires.size() == 1, "teleport releases visible flame wave")
	game.foxfires.clear()
	game.boss_hp = 4
	check(is_equal_approx(game._windup(), game.WINDUP * 0.7), "half health reduces windup by 30 percent")
	game._set_boss_state("fan_windup")
	game._update_attacks(game.BREATH_WINDUP + 0.01)
	check(game.foxfires.size() == 1, "half health breath preserves complete anticipation")
	game.foxfires.clear()
	game.forced_fan = false
	game.pattern_index = 2
	game._start_next_attack()
	check(game.boss_attack == "ground_windup" and game.ground_fires.size() == 3, "phase two replaces teleport with three ground fires")
	var ground_gap: float = game.ground_fires[1] - game.ground_fires[0]
	check(is_equal_approx(ground_gap, 110.0), "ground fires leave clear dodge gaps")
	var hp_before_ground: int = game.hp
	game._update_attacks(0.4)
	check(game.boss_attack == "ground_windup" and game.hp == hp_before_ground, "ground fire warns without early damage")
	game._update_attacks(0.46)
	check(game.boss_attack == "ground_burn", "ground fire starts after warning")
	game.player.x = (game.ground_fires[0] + game.ground_fires[1]) * 0.5
	game._update_attacks(0.3)
	check(game.hp == hp_before_ground and is_equal_approx(game._ground_height(), 161.0), "gap is safe at full fox height")
	game.player.y = game.FLOOR - 100.0
	game._update_attacks(game.GROUND_ACTIVE + 0.01)
	check(game.boss_attack == "recover" and game.ground_fires.is_empty() and game.hp == hp_before_ground, "jump clears ground fire until it ends")
	game.player = Vector2(game.boss_x + 35.0, game.FLOOR)
	game._set_boss_state("recover")
	game.hug_time = 1.49
	game._update_attacks(0.02)
	check(game.boss_attack == "backjump" and game.forced_fan, "hugging triggers backjump and fan")
	game._update_attacks(game.JUMP_ANTICIPATION + game.JUMP_FLIGHT + game.JUMP_LANDING + 0.01)
	check(game.boss_attack == "fan_windup", "backjump leads into fan")
	game._set_boss_state("recover")
	game.player.x = game.boss_x - 40.0
	game.attack_facing = 1
	game.attack_time = 0.18
	game.hit_this_swing = false
	game.foxfires.clear()
	game.foxfires.append({"pos": game.player + Vector2(36, -38), "velocity": Vector2(-390, 0), "reflected": false})
	game._update_foxfires(0.01)
	check(game.foxfires[0].reflected, "J reflects fan foxfire")
	var old_hp: int = game.boss_hp
	game.foxfires[0].pos = Vector2(game.boss_x, game.FLOOR - 85.0)
	game._update_foxfires(0.001)
	check(game.boss_hp == old_hp - 2 and game.hit_stop > 0.0 and game.boss_flash > 0.0, "reflected hit flashes and stops")
	game.hit_stop = 0.0
	game.invincible = 0.0
	game.player = Vector2(game.boss_x + 5.0, game.FLOOR)
	var old_player_hp: int = game.hp
	game._damage_player()
	check(game.hp == old_player_hp - 1 and game.player_flash > 0.0 and game.hit_stop > 0.0, "player hit flashes and stops")
	game.hit_stop = 0.0
	game.invincible = 999.0
	game.boss_hp = game.MAX_BOSS_HP
	game.foxfires.clear()
	game._set_boss_state("approach")
	game.boss_last_motion = 0.0
	var longest_idle := 0.0
	var observed := {}
	for i in 800:
		game._update_attacks(0.016)
		longest_idle = maxf(longest_idle, game.boss_last_motion)
		observed[game.boss_attack] = true
	check(longest_idle <= 4.0, "boss allows readable teleport charge and recovery")
	check(observed.has("backjump") and observed.has("dash") and observed.has("fan_windup") and observed.has("teleport_pause"), "movement and all three attacks cycle")
	game.boss_hp = 1
	game._hit_boss(1)
	check(game.phase == "dialogue" and game.after_lines == "peace" and game.foxfires.is_empty(), "victory starts ending dialogue and clears foxfires")
	check("|".join(game.lines).contains("收下喜酒") and "|".join(game.lines).contains("送你一壶喜酒"), "ending resolves taboo through the gift of wedding wine")
	check("|".join(game.lines).contains("喜欢的人类姑娘") and "|".join(game.lines).contains("她今天嫁给别人") and "|".join(game.lines).contains("只要有人记得，你就一直存在") and "|".join(game.lines).contains("我记住了"), "ending links the human bride to the memory theme")
	for i in game.lines.size():
		game._next_line()
	check(game.phase == "peace", "finishing ending dialogue completes the scene")
	var signatures: Dictionary = {}
	for tex in game.MOTION_BREATH + game.MOTION_JUMP:
		check(tex.get_size() == Vector2(160,192), "animation frame has fixed canvas")
		signatures[hash(tex.get_image().get_data())] = true
	check(signatures.size() == 32, "all thirty-two poses are distinct drawings")
	game.phase = "battle"
	game.boss_x = 690
	game.player = Vector2(220, game.FLOOR)
	game.hug_time = 0
	game._start_backjump(true)
	game._update_attacks(0.2)
	check(game.boss_x == 690 and game.boss_rise == 0 and game._jump_frame_index() == 3, "takeoff crouch keeps feet planted")
	game._update_attacks(0.2)
	check(game.boss_rise > 0 and game.boss_x > 690, "jump travels only after push-off")
	game._update_attacks(0.35)
	check(absf(game.boss_rise) < 0.01 and game.boss_attack == "backjump" and game._jump_frame_index() >= 12, "landing stays planted through compression poses")
	game._update_attacks(0.26)
	check(game.boss_attack == "fan_windup", "next attack waits until landing finishes")
	var new_frames_valid: bool = true
	var new_signatures: Dictionary = {}
	for tex in game.MOTION_WALK + game.MOTION_IDLE + game.MOTION_CALM:
		var sprite: Image = tex.get_image()
		new_frames_valid = new_frames_valid and tex.get_size() == Vector2(160,192) and sprite.get_used_rect().end.y == 192
		new_signatures[hash(sprite.get_data())] = true
	check(new_frames_valid and new_signatures.size() == 32, "new poses are distinct and share canvas and foot baseline")
	game.ending_clock = -1.0
	check(game.MOTION_WALK.size() == 8 and game.MOTION_IDLE.size() == 8 and game.MOTION_CALM.size() == 16, "walk idle and calm sequences load")
	check(game._joined_pose(game.MOTION_BREATH, 15) == game._joined_pose(game.MOTION_JUMP, 15) and game._joined_pose(game.MOTION_JUMP, 15) == game.MOTION_IDLE[0], "breath and landing share exact neutral endpoint")
	game._set_boss_state("approach")
	game.boss_x = 690
	game._update_attacks(0.3)
	check(game._boss_texture() in game.MOTION_WALK and game.boss_attack == "approach", "walking uses the new matching frame set")
	game._update_attacks(0.2)
	check(game.boss_attack == "approach", "walk completes its closing steps before next attack")
	game._set_boss_state("fan_firing")
	game.boss_timer = 0.25
	var before_ending: Texture2D = game._boss_texture()
	game.boss_hp = 1
	game._hit_boss(1)
	check(game._boss_texture() == before_ending, "victory starts on the exact interrupted pose")
	game._advance_ending_motion(game.ending_tail_duration + 0.8)
	check(game._boss_texture() in game.MOTION_CALM, "ending plays the drawn calming gesture")
	game._advance_ending_motion(3.0)
	check(game._boss_texture() in game.MOTION_IDLE, "ending settles into matching breathing loop")
	var shift := InputEventKey.new()
	shift.physical_keycode = KEY_SHIFT
	shift.pressed = true
	for direction in [1, -1]:
		var arena = load("res://chapter3.tscn").instantiate()
		arena.test_mode = true
		root.add_child(arena)
		arena.set_physics_process(false)
		arena.set_process(false)
		arena.phase = "battle"
		arena.boss_visible = true
		arena.player.x = 35.0 if direction == 1 else 925.0
		arena.boss_x = arena.BOSS_MIN_X if direction == 1 else arena.BOSS_MAX_X
		arena.facing = -direction
		arena.boss_attack = "fan_windup"
		arena.boss_timer = -2.0
		var origin: float = arena.boss_x
		arena._unhandled_key_input(shift)
		for frame in 33:
			arena._physics_process(1.0 / 60.0)
			if frame == 15:
				check(not arena._stop_boss_at_player(origin), "boss rush cannot pin a rolling player")
				arena._damage_player()
		check((arena.player.x - origin) * direction >= arena.BODY_GAP and is_equal_approx(arena.boss_x, origin), "roll escapes corner without moving fox")
		check(arena.hp == arena.MAX_PLAYER_HP and not arena._evading(), "roll protects through contact and ends")
		var exit_x: float = arena.player.x
		arena.player.x = origin + direction * 5
		arena._keep_player_out_of_boss(exit_x)
		check(is_equal_approx(arena.player.x, origin + direction * arena.BODY_GAP), "walking blocked after roll")
		arena.queue_free()
	game.combat_sounds.stop_all()
	game.walk.stop_audio()
	await create_timer(0.3).timeout
	game.queue_free()
	await process_frame
	print("Chapter 3 fox boss: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

