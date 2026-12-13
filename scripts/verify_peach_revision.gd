extends SceneTree

var checks: int = 0
var failures: int = 0
var game

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failures += 1
		return
	checks += 1
	print("PASS ", message)

func run() -> void:
	game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.retry_battle()
	check(game.motion_frames.sweep.size() == 8 and game.motion_frames.thrust.size() == 6 and game.motion_frames.turn.size() == 6 and game.motion_frames.hurt.size() == 4, "all 24 animation frames load")
	game.battle_elapsed = 2.0
	game.boss_state = "branch_swing"
	game.branch_mode = "sweep"
	game.apply_boss_hit()
	check(game.current_motion().clip == "hurt", "committed strike visibly reacts to a hit")
	game._physics_process(0.03)
	check(game.boss_recoil == 0.28 and game.current_motion().frame == 0, "hit stop holds the first recoil frame")
	game.hit_stop = 0.0
	game.boss_recoil = 0.2
	game.x = game.boss_x - 55
	game.boss_facing = -1
	game.boss_time = 0.05
	game.update_boss(0.01)
	check(game.hp == 6, "recoil suppresses the hidden branch hitbox")
	game.boss_recoil = 0.06
	check(game.current_motion().frame == 3, "recoil reaches the recovery frame")
	game.boss_recoil = 0.0
	game.boss_state = "rest"
	game.x = game.boss_x + 80
	game.update_boss(0.01)
	check(game.current_motion().clip == "turn" and game.boss_facing == -1, "turn animation starts before facing switches")
	game.update_boss(0.37)
	check(game.boss_facing == 1 and game.boss_state == "rest", "turn finishes in the new direction")
	game.retry_battle()
	game.battle_elapsed = 2.0
	game.boss_state = "recover"
	game.boss_time = 0.0
	game.x = game.boss_x - 10
	game._physics_process(0.016)
	check(game.hp == 6 and absf(game.x - game.boss_x) >= 48, "body contact separates without damage")
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_SHIFT
	game.facing = 1
	game._unhandled_key_input(key)
	var origin: float = game.x
	for tick in 15:
		game._physics_process(1.0 / 60.0)
	check(game.x > game.boss_x and game.x - origin > 95, "stationary Shift input crosses boss without a movement key")
	check(game.hp == 6, "dash remains invulnerable")
	game.retry_battle()
	game.battle_elapsed = 2.0
	game.boss_state = "recover"
	game.apply_boss_hit()
	check(game.grief == 92 and game.boss_flash > 0 and game.hit_stop == 0.065, "confirmed hit changes grief and starts feedback")
	var before: float = game.boss_time
	game._physics_process(0.03)
	check(game.boss_time == before, "hit stop freezes boss clock")
	game.paused = true
	before = game.hit_stop
	game._physics_process(0.2)
	check(game.hit_stop == before, "pause preserves hit stop")
	game.paused = false
	game.hit_stop = 0
	game.grief = 52
	game.apply_boss_hit()
	check(game.phase_two and game.boss_state == "phase_shift", "crossing 50 forces phase transition")
	game.apply_boss_hit()
	check(game.grief == 44, "transition cannot be interrupted or damaged")
	for tick in 73:
		game.update_boss(1.0 / 60.0)
	check(game.wind_time > 7.9 and game.shots.size() == 1, "transition summons eight second rain")
	check(game.shots[0].warning > 0, "rain announces landing before falling")
	game.spawn_tree_petal(0)
	check(absf(game.shots[0].x - game.shots[1].x) >= 90, "rain lanes leave a safe gap")
	game.invincible = 0
	game.damage_player(true)
	check(game.hp == 6 and game.freeze_time == 1, "rain sticks without health damage")
	key.physical_keycode = KEY_J
	game.attack_time = 0
	game._unhandled_key_input(key)
	check(game.attack_time == 0, "stuck blocks attacks")
	game.damage_player(false)
	check(game.hp == 5 and game.hit_stop == 0.09 and game.freeze_time == 1, "branch can hurt stuck player without extending stuck")
	game.hit_stop = 0
	game.x = 100
	game.boss_x = 800
	game.shots.clear()
	game._physics_process(1.01)
	check(game.freeze_time == 0 and game.invincible > 0, "stuck exit grants safety")
	game.retry_battle()
	game.battle_elapsed = 2
	game.boss_state = "recover"
	game.grief = 36
	game.apply_boss_hit()
	check(game.grief == 30 and game.phase == "settling" and game.shots.is_empty(), "30 grief stops combat peacefully")
	check(game.boss_state == "recover" and game.attack_time == 0.0, "victory clears both characters' attack poses")
	game.hit_stop = 0
	game._physics_process(0.7)
	check(game.boss_state == "rest" and game.current_motion().clip == "idle", "victory recovers into relaxed idle")
	game.phase = "peace"
	game.boss_state = "branch_swing"
	game.flower_bob = 0
	check(game.current_motion().clip == "idle", "peace ignores stale attack state")
	var idle_frames: Dictionary = {}
	for tick in 156:
		game._physics_process(1.0 / 60.0)
		idle_frames[game.current_motion().frame] = true
	check(idle_frames.size() == 6, "peace cycles through all breathing and blink frames")
	game.phase = "dialogue"
	check(game.current_motion().clip == "idle", "dialogue keeps relaxed idle")
	game.paused = true
	var idle_clock: float = game.flower_bob
	game._physics_process(0.2)
	check(game.flower_bob == idle_clock, "pause freezes idle animation")
	game.paused = false
	game.retry_battle()
	check(game.hp == 6 and game.grief == 100 and game.phase == "battle" and game.freeze_time == 0, "retry resets directly into battle")
	game.battle_elapsed = 2
	game.boss_state = "rest"
	game.x = 620
	game.boss_x = 700
	game.invincible = 100
	var observed: Dictionary = {}
	for tick in 1800:
		game._physics_process(1.0 / 60.0)
		observed[game.branch_mode] = true
	check(observed.has("toss") and observed.has("sweep") and observed.has("thrust"), "all three grounded attacks occur")
	game.combat_sounds.stop_all()
	game.impact_body.stop()
	game.free()
	print("PEACH REVISION: ", checks, " checks completed")
	quit(1 if failures > 0 else 0)
