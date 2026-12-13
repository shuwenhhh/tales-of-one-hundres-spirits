extends SceneTree

var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		push_error(message)
		failures += 1

func run() -> void:
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	check(not game.battle_music.playing, "exploration is silent")
	game.retry_battle()
	game.update_battle_music(0.6)
	check(game.battle_music.playing and is_equal_approx(game.battle_music.volume_db, -16.0), "battle starts and fades in")
	game.paused = true
	game.update_battle_music(0.1)
	check(game.battle_music.stream_paused, "pause suspends the soundtrack")
	game.paused = false
	game.update_battle_music(0.1)
	check(not game.battle_music.stream_paused, "resume continues the soundtrack")
	game.hit_stop = 0.065
	game.update_battle_music(0.03)
	check(game.battle_music.playing and not game.battle_music.stream_paused, "hit stop preserves music continuity")
	game.battle_music.play(9.3)
	await create_timer(0.7).timeout
	check(game.battle_music.playing and game.battle_music.get_playback_position() < 1.5, "audio plays through the loop boundary")
	game.phase = "settling"
	game.update_battle_music(0.6)
	check(game.battle_music.playing and game.battle_music.volume_db < -20, "victory fades out gradually")
	game.update_battle_music(0.6)
	check(not game.battle_music.playing, "victory stops the soundtrack")
	game.retry_battle()
	game.update_battle_music(0.6)
	game.phase = "failed"
	game.update_battle_music(1.2)
	check(not game.battle_music.playing, "failure stops the soundtrack")
	game.retry_battle()
	check(game.battle_music.playing, "retry restarts the soundtrack")
	var player: WeakRef = weakref(game.battle_music)
	game.battle_music.stop()
	game.free()
	check(player.get_ref() == null, "scene exit frees the soundtrack player")
	quit(1 if failures else 0)
