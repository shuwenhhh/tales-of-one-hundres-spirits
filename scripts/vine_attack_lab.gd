extends Node2D

# Keep the existing lab scene address usable; its attack is now flower magic.
var game
var slow: bool = false
var paused: bool = false
var pattern: String = "stream"
var caption: Label

func _ready() -> void:
	game = preload("res://chapter2.tscn").instantiate()
	game.test_mode = true
	add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.invincible = 1000.0
	caption = Label.new()
	caption.position = Vector2(280, 35)
	caption.add_theme_color_override("font_color", Color("fff0d9"))
	add_child(caption)
	restart()

func restart() -> void:
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game.boss_air_y = 0.0
	game.boss_x = 670.0
	game.x = 340.0
	game.flower_meteors.items.clear()
	if pattern == "air":
		game.start_boss_leap()
	else:
		game.start_flower_meteors(pattern)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			slow = not slow
		if event.physical_keycode == KEY_P:
			paused = not paused
		if event.physical_keycode == KEY_R:
			restart()
		if event.physical_keycode in [KEY_1, KEY_2, KEY_3]:
			pattern = ["stream", "fan", "air"][event.physical_keycode-KEY_1]
			restart()

func _process(delta: float) -> void:
	if not paused:
		var step: float = delta*(0.25 if slow else 1.0)
		game.update_boss(step)
		game._process(step)
		if game.boss_state == "rest":
			restart()
	caption.text = "%s | %s\n1 stream / 2 fan / 3 air | Space speed | P pause | R restart" % [pattern, game.boss_state]

func set_pose(at_time: float) -> void:
	paused = true
	restart()
	var elapsed: float = 0.0
	while elapsed < at_time-0.00001:
		var step: float = minf(1.0/240.0, at_time-elapsed)
		game.update_boss(step)
		game._process(step)
		elapsed += step
	game.queue_redraw()
