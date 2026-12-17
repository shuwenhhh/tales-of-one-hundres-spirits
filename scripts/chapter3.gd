extends Node2D
var feather_hud = preload("res://scripts/feather_hud.gd").new()

var dash_feedback = preload("res://scripts/dash_feedback.gd").new()

const JOURNEY := preload("res://scripts/journey_state.gd")
const BOSS := preload("res://assets/chapter3/pixel/qingyan_idle.png")
const BOSS_WALK := [preload("res://assets/chapter3/pixel/qingyan_walk_0.png"), preload("res://assets/chapter3/pixel/qingyan_walk_1.png"), preload("res://assets/chapter3/pixel/qingyan_walk_2.png")]
const BOSS_JUMP := preload("res://assets/chapter3/pixel/qingyan_jump.png")
const MOTION_BREATH: Array[Texture2D] = [
	preload("res://assets/chapter3/motion_v2/breath_00.png"),
	preload("res://assets/chapter3/motion_v2/breath_01.png"),
	preload("res://assets/chapter3/motion_v2/breath_02.png"),
	preload("res://assets/chapter3/motion_v2/breath_03.png"),
	preload("res://assets/chapter3/motion_v2/breath_04.png"),
	preload("res://assets/chapter3/motion_v2/breath_05.png"),
	preload("res://assets/chapter3/motion_v2/breath_06.png"),
	preload("res://assets/chapter3/motion_v2/breath_07.png"),
	preload("res://assets/chapter3/motion_v2/breath_08.png"),
	preload("res://assets/chapter3/motion_v2/breath_09.png"),
	preload("res://assets/chapter3/motion_v2/breath_10.png"),
	preload("res://assets/chapter3/motion_v2/breath_11.png"),
	preload("res://assets/chapter3/motion_v2/breath_12.png"),
	preload("res://assets/chapter3/motion_v2/breath_13.png"),
	preload("res://assets/chapter3/motion_v2/breath_14.png"),
	preload("res://assets/chapter3/motion_v2/breath_15.png")
]
const MOTION_JUMP: Array[Texture2D] = [
	preload("res://assets/chapter3/motion_v2/jump_00.png"),
	preload("res://assets/chapter3/motion_v2/jump_01.png"),
	preload("res://assets/chapter3/motion_v2/jump_02.png"),
	preload("res://assets/chapter3/motion_v2/jump_03.png"),
	preload("res://assets/chapter3/motion_v2/jump_04.png"),
	preload("res://assets/chapter3/motion_v2/jump_05.png"),
	preload("res://assets/chapter3/motion_v2/jump_06.png"),
	preload("res://assets/chapter3/motion_v2/jump_07.png"),
	preload("res://assets/chapter3/motion_v2/jump_08.png"),
	preload("res://assets/chapter3/motion_v2/jump_09.png"),
	preload("res://assets/chapter3/motion_v2/jump_10.png"),
	preload("res://assets/chapter3/motion_v2/jump_11.png"),
	preload("res://assets/chapter3/motion_v2/jump_12.png"),
	preload("res://assets/chapter3/motion_v2/jump_13.png"),
	preload("res://assets/chapter3/motion_v2/jump_14.png"),
	preload("res://assets/chapter3/motion_v2/jump_15.png")
]
const MOTION_WALK: Array[Texture2D] = [
	preload("res://assets/chapter3/motion_v2/walk_00.png"),
	preload("res://assets/chapter3/motion_v2/walk_01.png"),
	preload("res://assets/chapter3/motion_v2/walk_02.png"),
	preload("res://assets/chapter3/motion_v2/walk_03.png"),
	preload("res://assets/chapter3/motion_v2/walk_04.png"),
	preload("res://assets/chapter3/motion_v2/walk_05.png"),
	preload("res://assets/chapter3/motion_v2/walk_06.png"),
	preload("res://assets/chapter3/motion_v2/walk_07.png")
]
const MOTION_IDLE: Array[Texture2D] = [
	preload("res://assets/chapter3/motion_v2/idle_00.png"),
	preload("res://assets/chapter3/motion_v2/idle_01.png"),
	preload("res://assets/chapter3/motion_v2/idle_02.png"),
	preload("res://assets/chapter3/motion_v2/idle_03.png"),
	preload("res://assets/chapter3/motion_v2/idle_04.png"),
	preload("res://assets/chapter3/motion_v2/idle_05.png"),
	preload("res://assets/chapter3/motion_v2/idle_06.png"),
	preload("res://assets/chapter3/motion_v2/idle_07.png")
]
const MOTION_CALM: Array[Texture2D] = [
	preload("res://assets/chapter3/motion_v2/calm_00.png"),
	preload("res://assets/chapter3/motion_v2/calm_01.png"),
	preload("res://assets/chapter3/motion_v2/calm_02.png"),
	preload("res://assets/chapter3/motion_v2/calm_03.png"),
	preload("res://assets/chapter3/motion_v2/calm_04.png"),
	preload("res://assets/chapter3/motion_v2/calm_05.png"),
	preload("res://assets/chapter3/motion_v2/calm_06.png"),
	preload("res://assets/chapter3/motion_v2/calm_07.png"),
	preload("res://assets/chapter3/motion_v2/calm_08.png"),
	preload("res://assets/chapter3/motion_v2/calm_09.png"),
	preload("res://assets/chapter3/motion_v2/calm_10.png"),
	preload("res://assets/chapter3/motion_v2/calm_11.png"),
	preload("res://assets/chapter3/motion_v2/calm_12.png"),
	preload("res://assets/chapter3/motion_v2/calm_13.png"),
	preload("res://assets/chapter3/motion_v2/calm_14.png"),
	preload("res://assets/chapter3/motion_v2/calm_15.png")
]
const WALK_CYCLE: float = 0.8
const CALM_DURATION: float = 2.4
const BREATH_WINDUP: float = 0.64
const JUMP_ANTICIPATION: float = 0.24
const JUMP_FLIGHT: float = 0.48
const JUMP_LANDING: float = 0.28

const BOSS_BREATH := [
	preload("res://assets/chapter3/pixel/qingyan_breath_0.png"),
	preload("res://assets/chapter3/pixel/qingyan_breath_1.png"),
	preload("res://assets/chapter3/pixel/qingyan_breath_2.png"),
	preload("res://assets/chapter3/pixel/qingyan_breath_3.png"),
	preload("res://assets/chapter3/pixel/qingyan_breath_4.png"),
	preload("res://assets/chapter3/pixel/qingyan_breath_5.png"),
]
const FIRE_PURPLE_SPRITE := preload("res://assets/chapter3/pixel/foxfire_purple_flight.png")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const LANG := preload("res://scripts/lang.gd")

const FLOOR := 438.0
const WALK_SPEED := 120.0
const BOSS_X := 700.0
const BOSS_MIN_X := 110.0
const BOSS_MAX_X := 850.0
const BODY_GAP := 43.0
const MAX_BOSS_HP := 30
const MAX_PLAYER_HP := 5
const WINDUP := 0.36
const FAN_SPEED := 260.0
const FAN_SHOT_GAP := 0.28
const GROUND_WARNING := 0.85
const GROUND_ACTIVE := 0.9
const FIRE_RED := Color("d94132")
const FIRE_VIOLET := Color("9c69dc")
const FIRE_LILAC := Color("dfc7ff")

var girl: Array[Texture2D] = []
var turn_frames: Array[Texture2D] = []
var turn_time := -1.0
var call_time := 0.0
const CALLS := ["喂，小姑娘……", "回头……回头看看我嘛。", "我才不想回头呢。"]
const CALL_START := [0.0, 1.35, 3.45, 5.05]
var umbrella: Texture2D
var walk = preload("res://scripts/hero_walk.gd").new()
var silk_guard = preload("res://scripts/silk_guard.gd").new()
# Her drawn moves and the new ones (roll, spin, plunge, heavy thrust, glide), shared by the chapters.
var hero_moves = preload("res://scripts/xiaoyu_moves.gd").new()
const KeyHints := preload("res://scripts/key_hints.gd")
const SceneLayers := preload("res://scripts/scene_layers.gd")
const WishTrail := preload("res://scripts/wish_trail.gd")
const Wishes := preload("res://scripts/wishes.gd")
var inventory = preload("res://scripts/inventory_panel.gd").new()
var combat_sounds = preload("res://scripts/combat_sounds.gd").new()
var dialogue_box = preload("res://scripts/dialogue_box.gd").new()
# Conversations are shown close up, as in chapter one.
var portraits = preload("res://scripts/story_portraits.gd").new(3)
var weather = preload("res://scripts/rain_weather.gd").new()

var player := Vector2(90.0, FLOOR)
var vy := 0.0
var facing := 1
var hp := MAX_PLAYER_HP
var boss_hp := MAX_BOSS_HP
var phase := "explore"
var paused := false
var test_mode := false
var invincible := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var attack_time := 0.0
var attack_cooldown := 0.0
var attack_facing := 1
var hit_this_swing := false
var swing_played := false
var boss_flash := 0.0
var player_flash := 0.0
var hit_stop := 0.0
var hit_feedback := 0.0
var hit_position := Vector2.ZERO
var shake_time := 0.0
var feedback_clock := 0.0
var reduce_shake := false
var boss_x := BOSS_X
var boss_facing := -1
var boss_rise := 0.0
var boss_walk_clock := 0.0
var boss_last_motion := 0.0
var hug_time := 0.0
var forced_fan := false
# The sweep: every so often the fox sends a wave of foxfire rolling along the ground both
# ways from where he stands, to both walls. It is waist high: jump it, or roll through it.
const FLAMES := [preload("res://assets/effects/foxfire/flame_0.png"), preload("res://assets/effects/foxfire/flame_1.png"), preload("res://assets/effects/foxfire/flame_2.png"), preload("res://assets/effects/foxfire/flame_3.png")]
const SWEEP_FIRST := 6.0
const SWEEP_INTERVAL := 11.0
const SWEEP_WARNING := 1.1
const SWEEP_SPEED := 340.0
const SWEEP_HEIGHT := 46.0
const SWEEP_HALF_WIDTH := 18.0
const SWEEP_FLAME_SIZE := 0.5
var sweep_clock := SWEEP_INTERVAL - SWEEP_FIRST
var sweep_ready := false
var sweep_origin := 0.0
var sweep_travel := 0.0
var sweep_hit := false
var dash_start := 0.0
var dash_target := 0.0
var dash_direction := 1
var backjump_direction := -1
var boss_visible := false
var teleport_landing := 0.0
var teleport_origin := Vector2.ZERO
var teleport_direction := 1

var lines: Array[String] = []
var line_index := 0
var after_lines := "battle"

var boss_attack := "approach"
var boss_timer := 0.0
var recovery_from: String = ""
var locomotion_active: bool = false
var ending_clock: float = -1.0
var ending_rise: float = 0.0
var ending_tail: Array[Texture2D] = []
var ending_tail_duration: float = 0.0

var pattern_index := 0
# The beat after the last blow: the spirit goes down before anyone speaks.
var boss_fall = preload("res://scripts/boss_fall.gd").new()
# Qingyan's skill sets. The second half of the fight has its own, with the
# ground fires in them.
var calm_sets = preload("res://scripts/boss_sets.gd").new([
	["狐步", ["dash_windup", "fan_windup", "dash_windup"]],
	["迷踪", ["teleport_vanish", "fan_windup", "teleport_vanish"]],
	["火扇", ["fan_windup", "fan_windup", "dash_windup"]],
	["引路", ["teleport_vanish", "dash_windup", "fan_windup"]],
])
var fierce_sets = preload("res://scripts/boss_sets.gd").new([
	["燎原", ["ground_windup", "dash_windup", "fan_windup"]],
	["鬼火阵", ["fan_windup", "ground_windup", "fan_windup"]],
	["红线", ["dash_windup", "dash_windup", "ground_windup"]],
	["送客", ["fan_windup", "dash_windup", "ground_windup", "dash_windup"]],
])

# Checks run with the weighted choice they were written for; a real fight
# draws from the skill sets. A recording can ask for the sets in test mode.
var force_sets := false

func use_sets() -> bool:
	return force_sets or not test_mode
var foxfires: Array[Dictionary] = []
var fan_shots := 0
var fan_anchor := 0.0
var ground_fires: Array[float] = []
var ground_hit := false
var white_textures: Dictionary = {}

func _ready() -> void:
	add_child(dash_feedback)
	if not test_mode:
		JOURNEY.remember_chapter("res://chapter3.tscn")
		JOURNEY.apply_preferences()
		reduce_shake = bool(JOURNEY.preferences().get_value("settings", "reduce_shake", false))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var backdrop := SceneLayers.backdrop(3)
	add_child(backdrop)
	var wedding_lanterns := preload("res://scripts/wedding_lanterns.gd").new()
	wedding_lanterns.z_index = -1
	add_child(wedding_lanterns)
	for i in 6:
		girl.append(load("res://assets/chapter1/pixel/girl/pose_%d.png" % i))
	var turn_sheet := preload("res://assets/chapter3/concepts/xiaoyu_turn_sheet.png").get_image()
	var cell_width := turn_sheet.get_width() / 4
	for i in 4:
		var cell := turn_sheet.get_region(Rect2i(i * cell_width, 0, cell_width, turn_sheet.get_height()))
		var cropped := cell.get_region(cell.get_used_rect())
		var height := girl[0].get_height()
		cropped.resize(roundi(float(cropped.get_width()) * height / cropped.get_height()), height, Image.INTERPOLATE_NEAREST)
		turn_frames.append(ImageTexture.create_from_image(cropped))
	umbrella = load("res://assets/chapter1/pixel/girl/umbrella.png")
	weather.reset(Vector2(960, 540))
	walk.setup_audio(self)
	combat_sounds.setup(self)
	dialogue_box.mount(self)
	silk_guard.setup(JOURNEY.has_silk_guard())
	hero_moves.setup(self, FLOOR)
	inventory.mount(self)
	WishTrail.attach(self, 3)
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	hero_moves.key_event(event)
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: int = event.physical_keycode
	if event.is_action_pressed(&"open_inventory") and not paused and phase in ["explore", "battle", "peace"]:
		if inventory.opened:
			inventory.close()
		else:
			silk_guard.cancel()
			walk.stop_audio()
			combat_sounds.stop_all()
			inventory.present(silk_guard.enabled)
		return
	if inventory.opened:
		return
	if key == KEY_ESCAPE:
		paused = not paused
		return
	if key == KEY_Q and paused:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return
	if paused:
		return
	if phase == "peace" and key == KEY_N:
		if use_sets():
			preload("res://scripts/interlude.gd").go(get_tree(), 4)
		else:
			get_tree().change_scene_to_file("res://chapter4.tscn")
		return
	if phase == "dialogue":
		if key in [KEY_E, KEY_SPACE, KEY_ENTER]:
			if dialogue_box.reveal_or_continue():
				_next_line()
		return
	if phase == "failed":
		if key == KEY_R:
			get_tree().reload_current_scene()
		return
	if phase not in ["explore", "battle", "peace"]:
		return
	if silk_guard.handle_input(event, facing):
		if silk_guard.active():
			attack_time = 0
			dash_time = 0
			walk.stop_audio()
			combat_sounds.play("umbrella_swing")
		return
	if silk_guard.active():
		return
	if hero_moves.press(key):
		return
	if key in [KEY_SPACE, KEY_SHIFT]:
		silk_guard.interrupt_close()
	if key == KEY_SPACE and hero_moves.grounded():
		vy = -355.0
	if key == KEY_SHIFT and dash_cooldown <= 0.0:
		dash_time = 0.18
		dash_cooldown = 0.9
		invincible = maxf(invincible, 0.35)
		var direction := _horizontal_input()
		if direction != 0:
			facing = direction
		elif player.x <= 35.0 or player.x >= 925.0:
			facing = 1 if player.x <= 35.0 else -1
	if key == KEY_J and attack_cooldown <= 0.0:
		silk_guard.interrupt_close()
		attack_time = 0.31
		attack_cooldown = 0.43
		attack_facing = facing
		hit_this_swing = false
		swing_played = false

func _start_call() -> void:
	boss_visible = false
	facing = 1
	vy = 0.0
	dash_time = 0.0
	attack_time = 0.0
	phase = "calling"
	walk.stop_audio()
	silk_guard.cancel()
	boss_x = clampf(player.x - 185.0, BOSS_MIN_X, BOSS_MAX_X)
	boss_facing = 1
	call_time = 0.0
func _advance_call(delta: float) -> void:
	call_time += delta
	if call_time >= CALL_START.back():
		boss_visible = true
		turn_time = call_time - float(CALL_START.back())
		if turn_time >= 0.55:
			facing = -1
		if turn_time >= 1.0:
			turn_time = -1.0
			_start_opening()

func _draw_call() -> void:
	for i in CALLS.size():
		if call_time < CALL_START[i] or call_time >= CALL_START[i + 1]:
			continue
		var alpha := smoothstep(0.0, 0.14, call_time - CALL_START[i]) * smoothstep(0.0, 0.2, CALL_START[i + 1] - call_time)
		var words := LANG.t(CALLS[i])
		var at := player - Vector2(0, 92) if i == 2 else Vector2(boss_x + 18, FLOOR - 204)
		at.x -= FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x * 0.5
		var ink := Color("d7f5ff") if i == 2 else Color("f4deff")
		draw_string_outline(FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0.06, 0.04, 0.16, alpha))
		draw_string(FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(ink, alpha))

func _start_opening() -> void:
	_start_lines([
		"青砚：怎么样？像不像人？",
		"小语：不像，不像！你是妖怪。",
		"青砚：这么快？我明明还没有摘除面具。所以，你看到那边的迎亲队伍了么？",
		"小语：看见了。怎么了？",
		"青砚：狐狸娶亲会借雨藏住行踪。人若撞见，就犯了禁忌。",
		"小语：我只是迷路了，又不是故意偷看。",
		"青砚：我知道。可你不能再往前走。",
	], "battle")

func _finish_fall() -> void:
	phase = "calming"

func _start_ending() -> void:
	_start_lines([
		"青砚：哎哟……我只是想拦住你。",
		"小语：你放火拦路，谁知道你想干什么？",
		"青砚：你已经看见婚礼了。队伍要是发现，会来找你。",
		"小语：那现在怎么办？",
		"青砚：收下喜酒，就算是婚礼的客人了。",
		"小语：你怎么知道得这么清楚？",
		"青砚：我也要去喝喜酒。轿子里的新娘，是我喜欢的人类姑娘。",
		"小语：新郎是你？",
		"青砚：可惜不是。她今天嫁给别人。",
		"小语：那你还要去？",
		"青砚：想看她一眼，也想知道她还记不记得我。",
		"小语：你很怕被忘记？",
		"青砚：只要有人记得，你就一直存在。",
		"小语：我会记得你。戴白狐面具、放火拦路的那位。",
		"青砚：……记点好事吧。我叫青砚。",
		"小语：青砚。我记住了。",
		"（青砚从袖中取出一壶酒，递给小语。）",
		"青砚：小语，送你一壶喜酒。",
		"小语：那我就收下啦。谢谢你，青砚。",
	], "peace")

func _start_lines(text: Array[String], next_phase: String) -> void:
	silk_guard.cancel()
	lines = dialogue_box.merge_lines(text)
	line_index = 0
	after_lines = next_phase
	phase = "dialogue"
	walk.stop_audio()
	dialogue_box.show_line(lines[0])
	if not test_mode and next_phase == "battle":
		JOURNEY.meet_chapter("res://chapter3.tscn", text)

func _next_line() -> void:
	if turn_time >= 0.0:
		return
	line_index += 1
	if line_index < lines.size():
		dialogue_box.show_line(lines[line_index])
	else:
		dialogue_box.hide()
		phase = after_lines
		if phase == "battle":
			boss_visible = true
			boss_attack = "approach"
			boss_timer = 0.0
		elif phase == "peace" and not test_mode:
			JOURNEY.complete_chapter("res://chapter3.tscn")

func _process(delta: float) -> void:
	feather_hud.advance(delta, hp)
	calm_sets.tick(delta)
	fierce_sets.tick(delta)
	dash_feedback.advance(delta, dash_time > 0.0, player, facing, girl[3])
	weather.advance(delta)
	hero_moves.tick(delta)
	if not paused and not inventory.opened:
		feedback_clock += delta
		if ending_clock >= 0.0:
			_advance_ending_motion(delta)
			if phase == "calming" and ending_clock >= ending_tail_duration + CALM_DURATION:
				_start_ending()
		if hit_stop <= 0.0:
			_advance_ending_motion(delta)
		if hit_stop <= 0.0:
			hit_feedback = maxf(0.0, hit_feedback - delta)
		shake_time = maxf(0.0, shake_time - delta)
	var shake_strength := pow(shake_time / 0.18, 2) if not reduce_shake else 0.0
	position = (Vector2(sin(feedback_clock * 95) * 3.0, cos(feedback_clock * 113) * 1.7) * shake_strength).round()
	if phase == "calling" and not paused and not inventory.opened:
		_advance_call(delta)
	dialogue_box.visible = phase == "dialogue" and not paused and not inventory.opened
	portraits.tick(delta, dialogue_box.visible, boss_visible, story_face(), story_face())
	if dialogue_box.visible and dialogue_box.advance_time(delta, Input.is_physical_key_pressed(KEY_CTRL)):
		_next_line()
	queue_redraw()

func _horizontal_input() -> int:
	return int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))

func _evading() -> bool:
	return dash_time > 0.0 or hero_moves.rolling

func _physics_process(delta: float) -> void:
	if phase in ["falling", "calming"]:
		hit_stop = 0.0
		player.y = move_toward(player.y, FLOOR, 520.0 * delta)
		boss_flash = maxf(0.0, boss_flash - delta)
		queue_redraw()
		return
	if paused or inventory.opened:
		walk.stop_audio()
		combat_sounds.stop_all()
		return
	silk_guard.advance(delta, phase in ["explore", "battle", "peace"])
	if hit_stop > 0.0:
		hit_stop = maxf(0.0, hit_stop - delta)
		queue_redraw()
		return
	var was_evading := _evading()
	var old_x := player.x
	if phase in ["explore", "battle", "peace"]:
		var axis := _horizontal_input()
		if silk_guard.active():
			axis = 0
			facing = silk_guard.facing
		elif axis != 0:
			silk_guard.interrupt_close()
		if hero_moves.rooted():
			axis = 0
		if axis != 0:
			facing = axis
		player.x = clampf(player.x + (axis * (410.0 if dash_time > 0.0 else WALK_SPEED * hero_moves.pace()) + hero_moves.drive()) * delta, 35.0, 925.0)
		vy = minf(vy + 950.0 * delta, 600.0)
		player.y = minf(FLOOR, player.y + vy * delta)
		if player.y >= FLOOR:
			vy = 0.0
		if phase == "battle":
			_keep_player_out_of_boss(old_x)
		if phase == "explore" and player.x >= 350.0 and player.y >= FLOOR:
			_start_call()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	if attack_time > 0.0 and attack_time <= 0.25 and not swing_played:
		swing_played = true
		combat_sounds.play("umbrella_swing")
	dash_time = maxf(0.0, dash_time - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	invincible = maxf(0.0, invincible - delta)
	hero_moves.physics(delta)
	# Resolve on the exit side before the boss can push back against the wall.
	if phase == "battle" and was_evading and not _evading():
		_keep_player_out_of_boss(player.x)
	boss_flash = maxf(0.0, boss_flash - delta)
	player_flash = maxf(0.0, player_flash - delta)
	if phase == "battle":
		# Kept here, outside the attack logic, so the fox's usual pattern is untouched.
		sweep_clock += delta
		if sweep_clock >= SWEEP_INTERVAL:
			sweep_clock = 0.0
			sweep_ready = true
	walk.advance(player.x - old_x, hero_moves.grounded() and attack_time <= 0.0 and dash_time <= 0.0 and phase in ["explore", "battle", "peace"])
	if phase == "battle":
		_update_attacks(delta)
		# The spin, the plunge and the heavy thrust land through the same door as her slash.
		var struck: int = hero_moves.strike(boss_x, boss_rise) if phase == "battle" and boss_visible else 0
		if struck > 0:
			_hit_boss(struck)
		if _umbrella_active() and not hit_this_swing and boss_visible:
			var contact := _umbrella_contact()
			if contact.is_finite():
				hit_this_swing = true
				_hit_boss(1, contact)
	queue_redraw()

func _umbrella_active() -> bool:
	return attack_time > 0.08 and attack_time < 0.25

func _attack_grip() -> Vector2:
	return player + Vector2(21 * attack_facing, -38)

func _umbrella_contact() -> Vector2:
	var base := _attack_grip()
	var tip := base + Vector2(51 * attack_facing, 0).rotated(-0.08 * attack_facing)
	var body := Rect2(boss_x - 16, FLOOR - boss_rise - 155, 32, 155)
	if body.has_point(base):
		return base
	var corners := [body.position, Vector2(body.end.x, body.position.y), body.end, Vector2(body.position.x, body.end.y)]
	var nearest := Vector2.INF
	for i in 4:
		var point = Geometry2D.segment_intersects_segment(base, tip, corners[i], corners[(i + 1) % 4])
		if point != null and base.distance_squared_to(point) < base.distance_squared_to(nearest):
			nearest = point
	return nearest

func _windup() -> float:
	return WINDUP * (0.7 if boss_hp <= MAX_BOSS_HP / 2 else 1.0)

func _set_boss_state(state: String) -> void:
	if state == "recover":
		recovery_from = boss_attack
	boss_attack = state
	boss_timer = 0.0
	if state == "approach":
		locomotion_active = false
	if state == "teleport_vanish":
		teleport_origin = Vector2(boss_x, FLOOR - 80)
		teleport_landing = player.x - facing * 130.0
		if teleport_landing < BOSS_MIN_X or teleport_landing > BOSS_MAX_X:
			teleport_landing = player.x + facing * 130.0
		teleport_landing = clampf(teleport_landing, BOSS_MIN_X, BOSS_MAX_X)
		boss_visible = false
		boss_flash = 0.0

func _start_next_attack() -> void:
	if sweep_ready:
		# A wave of foxfire across the whole floor, both ways: jump it or roll through.
		sweep_ready = false
		_set_boss_state("sweep_windup")
		return
	if forced_fan:
		forced_fan = false
		_set_boss_state("fan_windup")
		return
	var attacks := ["dash_windup", "fan_windup", "ground_windup"] if boss_hp <= MAX_BOSS_HP / 2 else ["dash_windup", "fan_windup", "teleport_vanish"]
	var chosen: String = attacks[pattern_index % attacks.size()]
	if use_sets():
		chosen = (fierce_sets if boss_hp <= MAX_BOSS_HP / 2 else calm_sets).next()
	_set_boss_state(chosen)
	if boss_attack == "ground_windup":
		_start_ground_fires()
	if boss_attack == "teleport_vanish":
		boss_visible = false
	pattern_index += 1

func _start_backjump(anti_hug := false) -> void:
	forced_fan = anti_hug
	hug_time = 0.0
	boss_facing = 1 if player.x >= boss_x else -1
	backjump_direction = -boss_facing
	if boss_x <= BOSS_MIN_X + 1.0:
		backjump_direction = 1
	elif boss_x >= BOSS_MAX_X - 1.0:
		backjump_direction = -1
	_set_boss_state("backjump")

func _hand_position() -> Vector2:
	var hand: Vector2 = Vector2(48, -140)
	if boss_attack in ["fan_windup", "fan_firing", "fan_wait"]:
		var frame: int = _breath_frame_index()
		var anchors: Array[Vector2] = [Vector2(20,-75),Vector2(20,-75),Vector2(24,-80),Vector2(28,-86),Vector2(35,-96),Vector2(44,-110),Vector2(47,-125),Vector2(49,-135),Vector2(52,-131),Vector2(59,-123),Vector2(64,-117),Vector2(60,-123),Vector2(51,-129),Vector2(38,-109),Vector2(22,-80),Vector2(20,-75)]
		hand = anchors[frame]
	return Vector2(boss_x + boss_facing * hand.x, FLOOR - boss_rise + hand.y)

func _fire_fan_shot() -> void:
	var start := _hand_position()
	var target := player + Vector2(0, -38)
	var aim := (target - start).normalized()
	if aim.length_squared() < 0.1:
		aim = Vector2(boss_facing, 0)
	var spread: float = [-0.14, 0.0, 0.14][fan_shots]
	foxfires.append({"pos": start, "velocity": aim.rotated(spread) * FAN_SPEED, "reflected": false})
	fan_shots += 1

func _ground_height() -> float:
	return 161.0 * smoothstep(0.0, 0.28, boss_timer) * (1.0 - smoothstep(0.55, GROUND_ACTIVE, boss_timer))

func _draw_ground_jet(base: Vector2) -> void:
	var h := _ground_height()
	if h < 1.0:
		return
	var sway := sin(boss_timer * 12 + base.x) * 4
	for layer in 2:
		var w := 16.0 if layer == 0 else 8.0
		var tip := h if layer == 0 else h * 0.72
		var points := PackedVector2Array()
		for offset in [Vector2(-w, 0), Vector2(-w * 0.8, -tip * 0.35), Vector2(-w, -tip * 0.66), Vector2(-w * 0.3, -tip * 0.53), Vector2(sway, -tip), Vector2(w * 0.55, -tip * 0.45), Vector2(w, -tip * 0.62), Vector2(w * 0.8, -tip * 0.2), Vector2(w, 0)]:
			points.append((base + offset).round())
		draw_colored_polygon(points, FIRE_VIOLET if layer == 0 else FIRE_LILAC)

func _start_ground_fires() -> void:
	ground_fires.clear()
	var center := clampf(player.x, 175.0, 785.0)
	for offset in [-110.0, 0.0, 110.0]:
		ground_fires.append(center + offset)
	ground_hit = false
	_set_boss_state("ground_windup")

func _update_attacks(delta: float) -> void:
	_update_foxfires(delta)
	if phase != "battle":
		return
	var old_boss_x := boss_x
	if absf(player.x - boss_x) < 78.0 and player.y > FLOOR - 65.0:
		hug_time += delta
	else:
		hug_time = 0.0
	if hug_time >= 1.5 and boss_attack in ["approach", "recover"]:
		_start_backjump(true)
	boss_timer += delta
	match boss_attack:
		"approach":
			boss_facing = 1 if player.x >= boss_x else -1
			if absf(player.x - boss_x) > 155.0 and boss_timer < WALK_CYCLE:
				locomotion_active = true
				var ease_in: float = smoothstep(0.0, 0.12, boss_timer)
				var ease_out: float = 1.0 - smoothstep(WALK_CYCLE - 0.16, WALK_CYCLE, boss_timer)
				boss_x = clampf(boss_x + boss_facing * 118.0 * ease_in * ease_out * delta, BOSS_MIN_X, BOSS_MAX_X)
			if boss_timer >= (WALK_CYCLE if locomotion_active else 0.45):
				if absf(player.x - boss_x) < 155.0:
					_start_backjump()
				else:
					_start_next_attack()
		"backjump":
			# Only the airborne portion moves the root; feet stay planted for takeoff/landing.
			var previous: float = maxf(0.0, boss_timer - delta)
			var flight_delta: float = clampf(boss_timer - JUMP_ANTICIPATION, 0.0, JUMP_FLIGHT) - clampf(previous - JUMP_ANTICIPATION, 0.0, JUMP_FLIGHT)
			boss_x = clampf(boss_x + backjump_direction * 197.0 * flight_delta, BOSS_MIN_X, BOSS_MAX_X)
			var flight: float = clampf((boss_timer - JUMP_ANTICIPATION) / JUMP_FLIGHT, 0.0, 1.0)
			boss_rise = sin(flight * PI) * 54.0
			if boss_timer >= JUMP_ANTICIPATION + JUMP_FLIGHT + JUMP_LANDING:
				boss_rise = 0.0
				_start_next_attack()
		"dash_windup":
			boss_facing = 1 if player.x >= boss_x else -1
			if boss_timer >= _windup():
				dash_direction = boss_facing
				dash_start = boss_x
				dash_target = clampf(boss_x + dash_direction * 440.0, BOSS_MIN_X, BOSS_MAX_X)
				_set_boss_state("dash")
		"dash":
			boss_x = move_toward(boss_x, dash_target, 700.0 * delta)
			if _stop_boss_at_player(old_boss_x):
				_damage_player(Vector2(old_boss_x, FLOOR - 50.0))
				_set_boss_state("recover")
			elif is_equal_approx(boss_x, dash_target):
				_set_boss_state("recover")
		"fan_windup":
			boss_facing = 1 if player.x >= boss_x else -1
			if boss_timer >= BREATH_WINDUP:
				fan_shots = 0
				fan_anchor = boss_x
				_fire_fan_shot()
				_set_boss_state("fan_firing")
		"fan_firing":
			if boss_timer >= FAN_SHOT_GAP * fan_shots:
				_fire_fan_shot()
				if fan_shots == 3:
					_set_boss_state("fan_wait")
		"fan_wait":
			boss_x = fan_anchor
			if foxfires.is_empty() and boss_timer >= 0.4:
				_set_boss_state("recover")
		"sweep_windup":
			if boss_timer >= SWEEP_WARNING:
				sweep_origin = boss_x
				sweep_travel = 30.0
				sweep_hit = false
				combat_sounds.play("silk_burst")
				_set_boss_state("sweep")
		"sweep":
			sweep_travel += SWEEP_SPEED * delta
			# Two crests, one each way. Feet above the flames clear them.
			for side: float in [-1.0, 1.0]:
				var crest := sweep_origin + side * sweep_travel
				if not sweep_hit and absf(player.x - crest) < SWEEP_HALF_WIDTH and player.y > FLOOR - SWEEP_HEIGHT:
					sweep_hit = invincible <= 0.0
					_damage_player(Vector2(crest, FLOOR - 20.0), true)
			if sweep_origin - sweep_travel < 20.0 and sweep_origin + sweep_travel > 940.0:
				_set_boss_state("recover")
		"ground_windup":
			if boss_timer >= GROUND_WARNING:
				_set_boss_state("ground_burn")
		"ground_burn":
			if not ground_hit and player.y > FLOOR - _ground_height():
				for fire_x in ground_fires:
					if absf(player.x - fire_x) < 16.0:
						ground_hit = true
						_damage_player(Vector2(fire_x, FLOOR))
						break
			if boss_timer >= GROUND_ACTIVE:
				ground_fires.clear()
				_set_boss_state("recover")
		"teleport_vanish":
			if boss_timer >= 0.3:
				_set_boss_state("teleport_preview")
		"teleport_preview":
			if boss_timer >= 0.6:
				boss_x = teleport_landing
				boss_facing = 1 if player.x >= boss_x else -1
				teleport_direction = boss_facing
				boss_visible = true
				_set_boss_state("teleport_pause")
		"teleport_pause":
			if boss_timer >= 0.6:
				foxfires.append({"pos": Vector2(boss_x + teleport_direction * 48, FLOOR - 32), "velocity": Vector2(teleport_direction * 220, 0), "reflected": false, "wave": true})
				_set_boss_state("teleport_recover")
		"teleport_recover":
			if boss_timer >= 0.9 and foxfires.is_empty():
				_set_boss_state("approach")
		"recover":
			if boss_timer >= 0.6:
				_set_boss_state("approach")
	_keep_boss_out_of_player(old_boss_x)
	if absf(boss_x - old_boss_x) > 0.01:
		boss_walk_clock += delta
		boss_last_motion = 0.0
	else:
		boss_last_motion += delta

func _keep_player_out_of_boss(old_player_x: float) -> void:
	if _evading() or not boss_visible or player.y < FLOOR - 65.0 or absf(player.x - boss_x) >= BODY_GAP:
		return
	var side := -1.0 if old_player_x < boss_x else 1.0
	player.x = clampf(boss_x + side * BODY_GAP, 35.0, 925.0)

func _keep_boss_out_of_player(old_boss_x: float) -> void:
	if _evading() or not boss_visible or player.y < FLOOR - 65.0 or absf(player.x - boss_x) >= BODY_GAP:
		return
	var side := -1.0 if old_boss_x <= player.x else 1.0
	var target := player.x + side * BODY_GAP
	if target < BOSS_MIN_X or target > BOSS_MAX_X:
		target = player.x - side * BODY_GAP
	boss_x = clampf(target, BOSS_MIN_X, BOSS_MAX_X)

func _stop_boss_at_player(old_boss_x: float) -> bool:
	if _evading() or not boss_visible or player.y < FLOOR - 65.0:
		return false
	if old_boss_x < player.x and boss_x >= player.x - BODY_GAP:
		boss_x = maxf(BOSS_MIN_X, player.x - BODY_GAP)
		return true
	if old_boss_x > player.x and boss_x <= player.x + BODY_GAP:
		boss_x = minf(BOSS_MAX_X, player.x + BODY_GAP)
		return true
	return false

func _update_foxfires(delta: float) -> void:
	for i in range(foxfires.size() - 1, -1, -1):
		var fire: Dictionary = foxfires[i]
		var pos: Vector2 = fire["pos"]
		var old := pos
		var velocity: Vector2 = fire["velocity"]
		pos += velocity * delta
		fire["pos"] = pos
		if pos.x < 0.0 or pos.x > 960.0 or pos.y < 20.0 or pos.y > 500.0:
			foxfires.remove_at(i)
			continue
		if bool(fire["reflected"]):
			var to_boss := Vector2(boss_x, FLOOR - 85.0) - pos
			if to_boss.length_squared() > 0.01:
				fire["velocity"] = to_boss.normalized() * FAN_SPEED * 1.25
			if pos.distance_to(Vector2(boss_x, FLOOR - 85.0)) < 32.0 and boss_visible:
				foxfires.remove_at(i)
				if fire.get("guard_damage", true):
					_hit_boss(1 if fire.get("silk_guard", false) else 2, pos)
				if phase != "battle":
					return
		else:
			var umbrella_center := player + Vector2(attack_facing * 36.0, -38.0)
			if silk_guard.intercepts(old, pos, player):
				fire["reflected"] = true
				fire["silk_guard"] = true
				fire["guard_damage"] = silk_guard.claim_counter()
				fire["velocity"] = (Vector2(boss_x, FLOOR - 85.0) - pos).normalized() * FAN_SPEED * 1.25
				silk_guard.deflect()
				combat_sounds.play("umbrella_hit")
			elif _umbrella_active() and not hit_this_swing and attack_facing * velocity.x < 0.0 and pos.distance_to(umbrella_center) < 30.0:
				fire["reflected"] = true
				fire["velocity"] = (Vector2(boss_x, FLOOR - 85.0) - pos).normalized() * FAN_SPEED * 1.25
				hit_this_swing = true
				combat_sounds.play("umbrella_hit")
			elif pos.distance_to(player + Vector2(0, -38)) < 22.0:
				foxfires.remove_at(i)
				_damage_player(old)

func _hit_boss(amount: int, contact := Vector2.INF) -> void:
	if phase != "battle":
		return
	boss_hp = maxi(0, boss_hp - amount)
	boss_flash = 0.15
	_trigger_impact(contact if contact.is_finite() else Vector2(boss_x, FLOOR - 65))
	boss_x = clampf(boss_x + (1 if boss_x >= player.x else -1) * 17.0, BOSS_MIN_X, BOSS_MAX_X)
	if boss_hp <= 0:
		_begin_ending_motion()
		foxfires.clear()
		ground_fires.clear()
		walk.stop_audio()
		boss_attack = "recover"
		boss_timer = 0.0
		boss_visible = true
		if use_sets():
			if not boss_fall.is_inside_tree():
				add_child(boss_fall)
			phase = "falling"
			boss_fall.start(Vector2(boss_x, FLOOR - 60.0), boss_x - player.x, Color("9fd0ff"), _finish_fall)
		else:
			_start_ending()

func _damage_player(source: Vector2 = Vector2(INF, INF), unblockable := false) -> void:
	if phase != "battle" or invincible > 0.0:
		return
	if not unblockable and silk_guard.blocks_body(player, Vector2(boss_x, FLOOR - 50) if is_inf(source.x) else source):
		silk_guard.deflect()
		combat_sounds.play("umbrella_hit")
		if silk_guard.claim_counter():
			_hit_boss(1)
		return
	silk_guard.cancel()
	hero_moves.hurt()
	hp -= 1
	player_flash = 0.15
	_trigger_impact(player + Vector2(0, -38))
	player.x = clampf(player.x + (1 if player.x >= boss_x else -1) * 24.0, 35.0, 925.0)
	invincible = 1.8
	if hp <= 0:
		phase = "failed"
		foxfires.clear()
		ground_fires.clear()
		walk.stop_audio()

func _label(value: String, at: Vector2, size := 16, color := Color("eee4d0")) -> void:
	draw_string(FONT, at, LANG.t(value), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _trigger_impact(at: Vector2) -> void:
	hit_position = at
	hit_feedback = 0.35
	hit_stop = 0.065
	shake_time = 0.18
	combat_sounds.play("umbrella_hit")

# One drawn flame standing on the floor at `x`.
func _flame(x: float, frame: int, size: float, tint: Color, flipped: bool) -> void:
	var texture: Texture2D = FLAMES[posmod(frame, FLAMES.size())]
	var extent := texture.get_size()
	draw_set_transform(Vector2(roundf(x), FLOOR + 3.0), 0.0, Vector2(-size if flipped else size, size))
	draw_texture_rect(texture, Rect2(-extent.x / 2.0, -extent.y, extent.x, extent.y), false, tint)
	draw_set_transform(Vector2.ZERO)

# The sweep: small flames kindle along the whole floor, then two waves of foxfire roll out
# from the fox, each trailing a wake of dying flames.
func _draw_sweep() -> void:
	if phase != "battle":
		return
	var tick := int(feedback_clock * 12.0)
	if boss_attack == "sweep_windup":
		var warned := clampf(boss_timer / SWEEP_WARNING, 0.0, 1.0)
		for side: float in [-1.0, 1.0]:
			var to := 940.0 if side > 0.0 else 20.0
			var reach := absf(to - boss_x) * warned
			draw_line(Vector2(boss_x, FLOOR - 1.0), Vector2(boss_x + side * reach, FLOOR - 1.0), Color(FIRE_VIOLET, 0.6), 3.0)
			for i in int(reach / 46.0):
				_flame(boss_x + side * (30.0 + i * 46.0), tick + i * 3, 0.1 + 0.1 * warned, Color(1, 1, 1, 0.85), i % 2 == 0)
		_label("Jump the flames!", Vector2(400, 122), 18, Color("ffe7bb"))
	elif boss_attack == "sweep":
		for side: float in [-1.0, 1.0]:
			var crest := sweep_origin + side * sweep_travel
			if crest < 0.0 or crest > 960.0:
				continue
			# The wake first, so the crest is drawn over it.
			for i in range(5, 0, -1):
				if sweep_travel - i * 22.0 < 30.0:
					continue
				_flame(crest - side * i * 22.0, tick + i * 2, SWEEP_FLAME_SIZE * (0.85 - i * 0.12), Color(1, 1, 1, 0.9 - i * 0.15), i % 2 == 0)
			_flame(crest, tick, SWEEP_FLAME_SIZE, Color.WHITE, side > 0.0)
			# Light on the stones under the crest.
			draw_rect(Rect2(crest - 30.0, FLOOR, 60.0, 4.0), Color(FIRE_LILAC, 0.55))

func _purple_fire(at: Vector2, direction: float, scale := 1.0) -> void:
	# The extracted orb points left; mirror it when flying to the right.
	draw_set_transform(at, 0.0, Vector2((-1.0 if direction >= 0.0 else 1.0) * scale, scale))
	draw_texture_rect(FIRE_PURPLE_SPRITE, Rect2(-15, -10, 30, 20), false)
	draw_set_transform(Vector2.ZERO)

func _white_texture(source: Texture2D) -> Texture2D:
	if white_textures.has(source):
		return white_textures[source]
	var image := source.get_image()
	image.convert(Image.FORMAT_RGBA8)
	for py in image.get_height():
		for px in image.get_width():
			var color := image.get_pixel(px, py)
			if color.a > 0.0:
				image.set_pixel(px, py, Color(1.0, 1.0, 1.0, color.a))
	var result := ImageTexture.create_from_image(image)
	white_textures[source] = result
	return result

func _breath_frame_index() -> int:
	match boss_attack:
		"fan_windup":
			return clampi(int(boss_timer / BREATH_WINDUP * 8.0), 0, 7)
		"fan_firing":
			return 8 + clampi(int(boss_timer / (FAN_SHOT_GAP * 2.0) * 3.0), 0, 2)
		"fan_wait":
			return 11 + clampi(int(boss_timer / 0.4 * 5.0), 0, 4)
	return 15

func _jump_frame_index() -> int:
	if boss_timer < JUMP_ANTICIPATION:
		return clampi(int(boss_timer / JUMP_ANTICIPATION * 4.0), 0, 3)
	if boss_timer < JUMP_ANTICIPATION + JUMP_FLIGHT:
		return 4 + clampi(int((boss_timer - JUMP_ANTICIPATION) / JUMP_FLIGHT * 8.0), 0, 7)
	return 12 + clampi(int((boss_timer - JUMP_ANTICIPATION - JUMP_FLIGHT) / JUMP_LANDING * 4.0), 0, 3)

func _joined_pose(frames: Array[Texture2D], index: int) -> Texture2D:
	# Shared drawn neutral pose: no return to the old, differently drawn sprite.
	return MOTION_IDLE[0] if index == 0 or index == frames.size() - 1 else frames[index]

func _begin_ending_motion() -> void:
	ending_tail.clear()
	ending_rise = boss_rise
	if boss_attack in ["fan_windup", "fan_firing", "fan_wait", "ground_windup", "ground_burn", "teleport_pause", "teleport_recover", "sweep", "sweep_windup"]:
		var current: Texture2D = _boss_texture()
		var frame: int = MOTION_BREATH.find(current)
		if frame < 0:
			ending_tail.append(MOTION_IDLE[0])
		elif boss_attack in ["fan_windup", "ground_windup", "teleport_pause", "sweep_windup"]:
			for i in range(frame, -1, -1):
				ending_tail.append(_joined_pose(MOTION_BREATH, i))
		else:
			for i in range(frame, 16):
				ending_tail.append(_joined_pose(MOTION_BREATH, i))
	elif boss_attack in ["backjump", "dash", "dash_windup"]:
		ending_tail.append(_boss_texture())
		for i in range(10 if ending_rise > 0.0 else 12, 16):
			ending_tail.append(_joined_pose(MOTION_JUMP, i))
	else:
		ending_tail.append(_boss_texture())
		ending_tail.append(MOTION_WALK[4] if locomotion_active else MOTION_IDLE[0])
		ending_tail.append(MOTION_IDLE[0])
	ending_tail_duration = ending_tail.size() * 0.08
	ending_clock = 0.0

func _advance_ending_motion(delta: float) -> void:
	if ending_clock < 0.0:
		return
	ending_clock += delta
	boss_rise = ending_rise * (1.0 - smoothstep(0.0, minf(0.3, ending_tail_duration), ending_clock))
	boss_flash = maxf(0.0, boss_flash - delta)

func _boss_texture() -> Texture2D:
	if ending_clock >= 0.0:
		if ending_clock < ending_tail_duration and not ending_tail.is_empty():
			return ending_tail[mini(ending_tail.size() - 1, int(ending_clock / ending_tail_duration * ending_tail.size()))]
		var calm_time: float = ending_clock - ending_tail_duration
		if calm_time < CALM_DURATION:
			return _joined_pose(MOTION_CALM, clampi(int(calm_time / CALM_DURATION * 16), 0, 15))
		return MOTION_IDLE[int((calm_time - CALM_DURATION) * 6.0) % 8]
	if phase != "battle":
		return MOTION_IDLE[int(feedback_clock * 6.0) % 8]
	if boss_attack == "backjump":
		return _joined_pose(MOTION_JUMP, _jump_frame_index())
	if boss_attack == "dash_windup":
		return _joined_pose(MOTION_JUMP, clampi(int(boss_timer / _windup() * 4), 0, 3))
	if boss_attack == "dash":
		return _joined_pose(MOTION_JUMP, 4 + int(boss_timer * 16) % 3)
	if boss_attack in ["fan_windup", "fan_firing", "fan_wait"]:
		return _joined_pose(MOTION_BREATH, _breath_frame_index())
	if boss_attack == "sweep_windup":
		return _joined_pose(MOTION_BREATH, clampi(int(boss_timer / SWEEP_WARNING * 8), 0, 7))
	if boss_attack == "sweep":
		return _joined_pose(MOTION_BREATH, 8 + clampi(int(boss_timer * 12), 0, 7))
	if boss_attack == "ground_windup":
		return _joined_pose(MOTION_BREATH, clampi(int(boss_timer / GROUND_WARNING * 8), 0, 7))
	if boss_attack == "ground_burn":
		return _joined_pose(MOTION_BREATH, 8 + clampi(int(boss_timer / GROUND_ACTIVE * 8), 0, 7))
	if boss_attack == "teleport_pause":
		return _joined_pose(MOTION_BREATH, clampi(int(boss_timer / 0.6 * 8), 0, 7))
	if boss_attack == "teleport_recover":
		return _joined_pose(MOTION_BREATH, 8 + clampi(int(boss_timer / 0.65 * 8), 0, 7))
	if boss_attack == "recover" and recovery_from == "dash":
		return _joined_pose(MOTION_JUMP, 12 + clampi(int(boss_timer / 0.4 * 4), 0, 3))
	if boss_attack == "approach" and locomotion_active:
		# Two closing poses settle both feet before the next anticipation starts.
		var sequence: Array[int] = [0,1,2,3,4,5,6,7,4,0]
		var frame: int = sequence[clampi(int(boss_timer / WALK_CYCLE * 10), 0, 9)]
		return MOTION_IDLE[0] if frame == 0 else MOTION_WALK[frame]
	return MOTION_IDLE[int(feedback_clock * 6.0) % 8]

func _draw() -> void:
	weather.draw(self)
	if inventory.opened:
		return
	SceneLayers.draw_air(self, 3)
	if portraits.on:
		portraits.draw(self)
		return
	_draw_sweep()
	if boss_attack == "teleport_vanish":
		for i in 12:
			var angle := i * TAU / 12.0
			var offset := Vector2(cos(angle), sin(angle)) * (12 + boss_timer * 140)
			draw_circle(teleport_origin + offset, 3.0, Color(FIRE_VIOLET, 1.0 - boss_timer / 0.3))
	if boss_attack == "teleport_preview":
		var marker := Vector2(teleport_landing, FLOOR - 3)
		draw_line(marker - Vector2(30, 0), marker + Vector2(30, 0), Color(FIRE_VIOLET, 0.7), 4)
		for i in 5:
			draw_circle(marker + Vector2(i * 12 - 24, -4 - sin(boss_timer * 8 + i) * 3), 2, FIRE_LILAC)
	if phase == "battle" and boss_attack == "teleport_pause" and boss_timer < 0.4:
		var trail_pose := _white_texture(MOTION_BREATH[10])
		var travel := teleport_landing - teleport_origin.x
		if absf(travel) > 1.0:
			var rect := Rect2(-trail_pose.get_width() * 0.5, -trail_pose.get_height(), trail_pose.get_width(), trail_pose.get_height())
			for i in 5:
				var along := i / 5.0
				var opacity := (0.13 + 0.24 * along) * (1.0 - smoothstep(0.0, 0.22 + along * 0.22, boss_timer))
				draw_set_transform(Vector2(roundf(teleport_origin.x + travel * along), FLOOR), 0, Vector2(signf(travel), 1))
				draw_texture_rect(trail_pose, rect, false, Color(0.48, 0.9, 0.8, opacity))
			draw_set_transform(Vector2.ZERO)
	if boss_visible:
		var boss_texture := _boss_texture()
		if boss_attack == "dash":
			var streak_y := FLOOR - boss_rise - 84.0
			draw_line(Vector2(boss_x - boss_facing * 61.0, streak_y), Vector2(boss_x - boss_facing * 18.0, streak_y), Color(1.0, 0.88, 0.78, 0.5), 3.0)
		if boss_flash > 0.0:
			boss_texture = _white_texture(boss_texture)
		draw_set_transform(Vector2(roundf(boss_x), roundf(FLOOR - boss_rise)) + boss_fall.offset(), boss_fall.lean(), Vector2(boss_facing, 1) * boss_fall.sink())
		draw_texture_rect(boss_texture, Rect2(-boss_texture.get_width() / 2.0, -boss_texture.get_height(), boss_texture.get_width(), boss_texture.get_height()), false)
		draw_set_transform(Vector2.ZERO)
	if boss_attack == "fan_windup" and boss_timer >= BREATH_WINDUP * 0.5:
		var hand := _hand_position()
		_purple_fire(hand, boss_facing, 0.3 + 0.5 * boss_timer / BREATH_WINDUP)
		draw_arc(hand, 16.0, 0, TAU, 18, Color(FIRE_LILAC, 0.25 + 0.5 * boss_timer / BREATH_WINDUP), 2.0)
	if boss_attack == "dash_windup":
		var from := Vector2(boss_x, FLOOR - 5)
		var to := from + Vector2(boss_facing * 90, 0)
		draw_line(from, to, Color(FIRE_VIOLET, 0.65), 3)
		draw_line(to, to + Vector2(-boss_facing * 12, -7), FIRE_VIOLET, 3)
	if boss_attack == "teleport_pause":
		_purple_fire(_hand_position(), teleport_direction, 0.7 + boss_timer * 1.8)
		var wave_start := Vector2(boss_x + teleport_direction * 48, FLOOR - 32)
		draw_line(wave_start, wave_start + Vector2(teleport_direction * 170, 0), Color(FIRE_VIOLET, 0.16), 32)
	if boss_attack == "teleport_recover" and boss_timer < 0.2:
		draw_line(_hand_position(), Vector2(boss_x + teleport_direction * 48, FLOOR - 32), Color(FIRE_VIOLET, (0.2 - boss_timer) * 2), 5)
	if boss_attack in ["ground_windup", "ground_burn"]:
		for fire_x in ground_fires:
			var at := Vector2(fire_x, FLOOR - 4.0)
			if boss_attack == "ground_windup":
				draw_arc(at, 18.0, 0.0, TAU, 24, Color(FIRE_VIOLET, 0.55 + 0.4 * boss_timer / (GROUND_WARNING)), 2.0)
				draw_circle(at + Vector2(-7, -3), 2.0, FIRE_LILAC)
				draw_circle(at + Vector2(7, -5), 2.0, FIRE_VIOLET)
			else:
				draw_arc(at, 21.0, 0.0, TAU, 24, Color(FIRE_VIOLET, 0.65), 3.0)
				_draw_ground_jet(Vector2(fire_x, FLOOR))
	for fire in foxfires:
		_purple_fire(fire["pos"], signf((fire["velocity"] as Vector2).x), 2.8 if fire.get("wave", false) else 2.0)
		if bool(fire["reflected"]):
			draw_circle(fire["pos"] + Vector2(-8, -7), 2.5, FIRE_LILAC)
	var pose := 3 if not hero_moves.grounded() or dash_time > 0.0 else (4 if attack_time > 0.0 else 0)
	if silk_guard.active():
		pose = 4
	var texture := girl[pose]
	if turn_time >= 0.0:
		texture = turn_frames[mini(3, int(turn_time * 4.0))]
	walk.draw_shadow(self, player, hero_moves.ground_below())
	# One of her drawn moves, body and umbrella together; otherwise her usual pose below.
	var moved: bool = turn_time < 0.0 and hero_moves.draw(self, player, player_flash > 0.0)
	dash_feedback.paint(self)
	if player_flash > 0.0 or invincible <= 0.0 or int(invincible * 12.0) % 2 == 0:
		draw_set_transform(Vector2(roundf(player.x), roundf(player.y)), 0.0, Vector2(1 if turn_time >= 0.0 else facing, 1))
		if not moved and not silk_guard.presenting():
			if pose == 0 and walk.walking and player_flash <= 0.0:
				walk.draw_body(self, girl[0])
			else:
				var body_texture := _white_texture(texture) if player_flash > 0.0 else texture
				draw_texture_rect(body_texture, Rect2(Vector2(-floorf(body_texture.get_width() / 2.0), -body_texture.get_height()), body_texture.get_size()), false)
		if not moved and not silk_guard.presenting():
			var grip := _attack_grip() if attack_time > 0.0 else player + Vector2(-2 * facing, -24)
			var weapon_facing := attack_facing if attack_time > 0.0 else facing
			var angle := -0.08 if attack_time > 0.0 else 0.38
			draw_set_transform(grip, angle * weapon_facing, Vector2(weapon_facing, 1))
			draw_texture_rect(umbrella, Rect2(-9, -4, 60, 11), false)
		draw_set_transform(Vector2.ZERO)
	silk_guard.draw(self, player)
	hero_moves.draw_effects(self, player)
	if phase in ["explore", "battle", "peace"]:
		KeyHints.draw(self, FONT, hero_moves.key_hints())
	if hit_feedback > 0.0:
		var t := 1.0 - hit_feedback / 0.35
		if t < 0.22:
			draw_line(hit_position - Vector2(10, 0), hit_position + Vector2(10, 0), Color(0.9, 1, 1), 3, true)
			draw_line(hit_position - Vector2(0, 7), hit_position + Vector2(0, 7), Color(0.9, 1, 1), 2, true)
		for i in 7:
			var ray := Vector2.from_angle(i * TAU / 7)
			var point := hit_position + ray * (5 + t * 19)
			draw_line(point, point + ray * 4, Color(0.65, 0.98, 1, 1 - t), 1.6, true)
			draw_circle(point + ray * 4, 1.3, Color(0.7, 1, 1, 1 - t), true, -1, true)
	_label("CHAPTER 3 · FOX WEDDING", Vector2(25, 34), 18)
	feather_hud.health(self, hp, MAX_PLAYER_HP)
	if phase == "battle":
		_label("Foxfire", Vector2(405, 33), 16)
		feather_hud.boss(self, float(boss_hp) / MAX_BOSS_HP)
		(fierce_sets if boss_hp <= MAX_BOSS_HP / 2 else calm_sets).draw(self, FONT, Vector2(480, 69))
	if phase == "calling":
		_draw_call()
	if phase == "failed":
		_label("Lost in the foxfire... Press R to retry", Vector2(285, 253), 21)
	if phase == "peace":
		_label("N: Chapter Four · Esc: Pause", Vector2(315, 92), 16)
	if paused:
		_label("Paused · Esc: Resume · Q: Main Menu", Vector2(275, 258), 22)
	portraits.draw(self)

# Which close-up drawing the two of them wear: calm, shaken as the fight nears, or afterwards.
func story_face() -> int:
	if boss_hp <= 0:
		return 2
	return 1 if after_lines == "battle" and line_index >= lines.size() - 2 else 0
