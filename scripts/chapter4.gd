extends Node2D
var feather_hud = preload("res://scripts/feather_hud.gd").new()

var dash_feedback = preload("res://scripts/dash_feedback.gd").new()

const JOURNEY := preload("res://scripts/journey_state.gd")
const TRANSITION := preload("res://scripts/scene_transition.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const LANG := preload("res://scripts/lang.gd")

const FLOOR := 438.0
const WALK_SPEED := 120.0
const BOSS_X := 765.0
const MAX_BOSS_HP := 30
const MAX_PLAYER_HP := 5
const ATTACK_WARNING_TIME := 1.0
const RETRY_META := "chapter4_retry_battle"
const FIRE_RED := Color("d94132")
var girl: Array[Texture2D] = []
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
var portraits = preload("res://scripts/story_portraits.gd").new(4)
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
var candy_offered := false
var opening_time := 0.0
const MARKET_BACKGROUND := preload("res://assets/chapter4/rain_market.png")
var battle_quote := ""

var boss_rise := 0.0
var lines: Array[String] = []
var line_index := 0
var after_lines := "battle"
var mood := 0
# The beat after the last blow: the spirit goes down before anyone speaks.
var boss_fall = preload("res://scripts/boss_fall.gd").new()
# The Lantern Spirit's skill sets: runs of its three faces (0 rolling, 1
# bouncing, 2 rushing).
var skill_sets = preload("res://scripts/boss_sets.gd").new([
	["走马灯", ["0", "1", "2"]],
	["滚灯", ["0", "2", "0"]],
	["跳灯", ["1", "2", "1"]],
	["变脸", ["2", "1", "0", "2"]],
	["乱灯", ["2", "2", "1"]],
])

# Checks run with the weighted choice they were written for; a real fight
# draws from the skill sets. A recording can ask for the sets in test mode.
var force_sets := false

func use_sets() -> bool:
	return force_sets or not test_mode
var stage := "warning"
var elapsed := 0.0
var direction := -1
var spin := 0.0
var rush_length := 0.0
var white_textures: Dictionary = {}
const FACES := [preload("res://assets/chapter4/paper_stand.png"), preload("res://assets/chapter4/paper_sad.png"), preload("res://assets/chapter4/paper_tuck.png")]
const HAPPY_BALL := preload("res://assets/chapter4/paper_roll.png")
const ANGRY_BALL := preload("res://assets/chapter4/paper_rush.png")
const SNEAK_FRAMES := preload("res://assets/chapter4/paper_sneak.png")
const ACTIVE_TIME := [2.25, 2.4, 0.9]

func _ready() -> void:
	add_child(dash_feedback)
	if not test_mode:
		JOURNEY.remember_chapter("res://chapter4.tscn")
		JOURNEY.apply_preferences()
		reduce_shake = bool(JOURNEY.preferences().get_value("settings", "reduce_shake", false))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var backdrop := SceneLayers.backdrop(4)
	add_child(backdrop)
	for i in 6:
		girl.append(load("res://assets/chapter1/pixel/girl/pose_%d.png" % i))
	umbrella = load("res://assets/chapter1/pixel/girl/umbrella.png")
	weather.reset(Vector2(960, 540))
	walk.setup_audio(self)
	combat_sounds.setup(self)
	dialogue_box.mount(self)
	silk_guard.setup(JOURNEY.has_silk_guard())
	hero_moves.setup(self, FLOOR)
	inventory.mount(self)
	WishTrail.attach(self, 4)
	if get_tree().has_meta(RETRY_META):
		get_tree().remove_meta(RETRY_META)
		player = Vector2(BOSS_X - 84.0, FLOOR)
		phase = "battle"
		_warn()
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
	if phase == "dialogue":
		if key in [KEY_E, KEY_SPACE, KEY_ENTER]:
			if dialogue_box.reveal_or_continue():
				_next_line()
		return
	if phase == "peace" and key == KEY_E and player.x >= 890.0:
		var error := TRANSITION.start(get_tree(), "res://chapter5.tscn")
		if error != OK and error != ERR_BUSY:
			push_warning("Could not open Chapter Five: %s" % error)
		return
	if phase == "failed":
		if key == KEY_R:
			get_tree().set_meta(RETRY_META, true)
			var error: Error = get_tree().reload_current_scene()
			if error != OK:
				get_tree().remove_meta(RETRY_META)
				push_error("Could not retry Chapter Four: %s" % error)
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
		invincible = 0.35
	if key == KEY_J and attack_cooldown <= 0.0:
		silk_guard.interrupt_close()
		attack_time = 0.31
		attack_cooldown = 0.43
		attack_facing = facing
		hit_this_swing = false
		swing_played = false

func _start_opening() -> void:
	phase = "opening"
	opening_time = 0.0
	walk.stop_audio()
	silk_guard.cancel()

func _opening_dialogue() -> void:
	_start_lines([
		"纸灯妖：你……你能看到我？",
		"小语：能呀。你怎么一个人躲在这里？",
		"纸灯妖：嘘……我在偷吃糖葫芦。",
		"纸灯妖：你不会觉得我很贪吃、很讨厌吧？",
		"小语：我只是想说，我们可以——",
		"纸灯妖：不听不听！你一定讨厌我了！",
		"（纸灯妖慌慌张张地滚到小语面前，拦住了她的去路。）"
	], "battle")

func _start_ending() -> void:
	boss_x = BOSS_X
	player = Vector2(BOSS_X - 57, FLOOR)
	facing = 1
	vy = 0
	boss_rise = 0
	spin = 0
	mood = 1
	_start_lines([
		"（纸灯妖滚到车轮边，晕乎乎地停下来。糖葫芦掉在地上，山楂散了一地。）",
		"纸灯妖：……对不起。",
		"小语：你刚才为什么那么害怕？",
		"纸灯妖：我躲在这里偷吃，被你发现了……我以为你会觉得我很贪吃，很讨厌。",
		"纸灯妖：我只是个任性的小孩子。有时候开心就想笑，难过就想哭，生气了还会乱发脾气……",
		"纸灯妖：我也想让别人喜欢我。可是我不知道，怎么做才会让人喜欢。",
		"小语：开心的时候笑，难过的时候哭，都没有关系。",
		"小语：刚才你把我撞得好疼。不过，你现在愿意告诉我为什么害怕了，我很高兴。",
		"纸灯妖：那……你还愿意跟我玩吗？",
		"小语：愿意呀。下次想玩的时候，先问问我，好不好？",
		"（纸灯妖点点头，从车后拿出另一串糖葫芦，递给小语。）",
		"纸灯妖：那我们一起吃？这一串……我还没有舔过。",
		"（小语忍不住笑了。纸灯妖也跟着笑起来，两人坐在车旁，听着雨声吃糖葫芦。）"
	], "peace")

func _start_lines(text: Array[String], next_phase: String) -> void:
	silk_guard.cancel()
	lines = text
	line_index = 0
	after_lines = next_phase
	phase = "dialogue"
	walk.stop_audio()
	dialogue_box.show_line(lines[0])
	if not test_mode and next_phase == "battle":
		JOURNEY.meet_chapter("res://chapter4.tscn", lines)


func _next_line() -> void:
	line_index += 1
	if line_index < lines.size():
		dialogue_box.show_line(lines[line_index])
		if "递给小语" in lines[line_index]:
			candy_offered = true
		if after_lines == "battle":
			if "酸的。" in lines[line_index]:
				mood = 2
			elif "赶紧笑" in lines[line_index]:
				mood = 0
			elif "忘记了" in lines[line_index]:
				mood = 1
			elif "当然！" in lines[line_index]:
				mood = 0
			elif "闭嘴" in lines[line_index]:
				mood = 2
		elif "哭" in lines[line_index]:
			mood = 1
		elif "生气" in lines[line_index]:
			mood = 2
		elif "甜" in lines[line_index] or "喜欢现在" in lines[line_index]:
			mood = 0
		return
	dialogue_box.hide()
	phase = after_lines
	mood = 0
	if phase == "battle":
		_warn()
	elif not test_mode:
		JOURNEY.complete_chapter("res://chapter4.tscn", lines)
func _process(delta: float) -> void:
	feather_hud.advance(delta, hp)
	skill_sets.tick(delta)
	dash_feedback.advance(delta, dash_time > 0.0, player, facing, girl[3])
	weather.advance(delta)
	if phase == "opening" and not paused:
		opening_time += delta
		if opening_time >= 7.8:
			_opening_dialogue()
	hero_moves.tick(delta)
	if not paused and not inventory.opened:
		feedback_clock += delta
		hit_feedback = maxf(0.0, hit_feedback - delta)
		shake_time = maxf(0.0, shake_time - delta)
	var shake_strength := pow(shake_time / 0.18, 2) if not reduce_shake else 0.0
	position = (Vector2(sin(feedback_clock * 95) * 3.0, cos(feedback_clock * 113) * 1.7) * shake_strength).round()
	dialogue_box.visible = phase == "dialogue" and not paused and not inventory.opened
	portraits.tick(delta, dialogue_box.visible, true, 2 if boss_hp <= 0 else story_face(), story_face())
	if dialogue_box.visible and dialogue_box.advance_time(delta, Input.is_physical_key_pressed(KEY_CTRL)):
		_next_line()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if phase == "falling":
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
	var old_x := player.x
	if phase in ["explore", "battle", "peace"]:
		var axis := int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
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
		if phase == "explore" and boss_x - player.x <= 84.0 and player.y >= FLOOR:
			_start_opening()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	if attack_time > 0.0 and attack_time <= 0.25 and not swing_played:
		swing_played = true
		combat_sounds.play("umbrella_swing")
	dash_time = maxf(0.0, dash_time - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	invincible = maxf(0.0, invincible - delta)
	hero_moves.physics(delta)
	boss_flash = maxf(0.0, boss_flash - delta)
	player_flash = maxf(0.0, player_flash - delta)
	walk.advance(player.x - old_x, hero_moves.grounded() and attack_time <= 0.0 and dash_time <= 0.0 and phase in ["explore", "battle", "peace"])
	if phase == "battle":
		_update_attacks(delta)
		# The spin, the plunge and the heavy thrust land through the same door as her slash.
		var struck: int = hero_moves.strike(boss_x, boss_rise) if phase == "battle" else 0
		if struck > 0:
			_hit_boss(struck)
		if _umbrella_active() and not hit_this_swing and (boss_x - player.x) * attack_facing > 0.0 and absf(boss_x - player.x) < 86.0 and absf(player.y - 34 - (FLOOR - boss_rise - 26)) < 39:
			hit_this_swing = true
			_hit_boss(1)
	queue_redraw()

func _umbrella_active() -> bool:
	return attack_time > 0.08 and attack_time < 0.25


func _warn() -> void:
	stage = "warning"
	elapsed = 0
	direction = 1 if player.x > boss_x else -1
	if mood == 2:
		direction = [-1, 1].pick_random()
		if boss_x < 200 or boss_x > 760:
			direction = 1 if boss_x < 480 else -1
		rush_length = randf_range(390, 550)

func _update_attacks(delta: float) -> void:
	elapsed += delta
	if stage == "recover":
		if elapsed >= 1.0:
			mood = int(skill_sets.next()) if use_sets() else (mood + 1) % 3
			battle_quote = ["", "这张脸不好吗？！", "我明明已经变得这么完美了！"][mood]
			_warn()
		return
	if stage == "warning":
		if elapsed >= ATTACK_WARNING_TIME:
			stage = "active"
			elapsed = 0
		return
	var speed := [260.0, 145.0, rush_length][mood] as float
	boss_x += direction * speed * delta
	if boss_x < 58 or boss_x > 902:
		boss_x = clampf(boss_x, 58, 902)
		direction *= -1
	if mood != 1:
		spin += direction * speed * delta / 31
	elif mood == 1:
		boss_rise = absf(sin(elapsed * PI / 0.8)) * 106
	var center := Vector2(boss_x, FLOOR - boss_rise - 27)
	if absf(player.x - center.x) < 41 and absf(player.y - 31 - center.y) < 51:
		_damage_player(center)
	if elapsed >= float(ACTIVE_TIME[mood]):
		stage = "recover"
		elapsed = 0
		spin = 0
		boss_rise = 0

func _hit_boss(amount: int) -> void:
	if phase != "battle":
		return
	boss_hp = maxi(0, boss_hp - amount)
	boss_flash = 0.15
	_trigger_impact(Vector2(boss_x, FLOOR - boss_rise - 27))
	boss_x = clampf(boss_x + (1 if boss_x >= player.x else -1) * 17.0, 58, 902)
	if boss_hp <= 0:
		if use_sets():
			if not boss_fall.is_inside_tree():
				add_child(boss_fall)
			phase = "falling"
			stage = "recover"
			boss_rise = 0
			boss_fall.start(Vector2(boss_x, FLOOR - 30.0), boss_x - player.x, Color("ffd9a0"), _start_ending)
		else:
			_start_ending()
func _damage_player(source: Vector2 = Vector2(INF, INF)) -> void:
	if phase != "battle" or invincible > 0.0:
		return
	if silk_guard.blocks_body(player, Vector2(boss_x, FLOOR - 50) if is_inf(source.x) else source):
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
		walk.stop_audio()

func _label(value: String, at: Vector2, size := 16, color := Color("eee4d0")) -> void:
	draw_string(FONT, at, LANG.t(value), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _trigger_impact(at: Vector2) -> void:
	hit_position = at
	hit_feedback = 0.35
	hit_stop = 0.065
	shake_time = 0.18
	combat_sounds.play("umbrella_hit")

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

func _draw() -> void:
	weather.draw(self)
	if inventory.opened:
		return
	SceneLayers.draw_air(self, 4)
	if portraits.on:
		portraits.draw(self)
		return

	var sprite: Texture2D = FACES[mood]
	if phase == "battle" and stage == "active" and mood != 1:
		sprite = HAPPY_BALL if mood == 0 else ANGRY_BALL
	if boss_flash > 0:
		sprite = _white_texture(sprite)
	var squash := Vector2.ONE
	if phase == "battle" and stage == "warning":
		squash = Vector2(1.16, 0.82)
	if mood == 2 and stage == "warning" and phase == "battle":
		draw_line(Vector2(boss_x, FLOOR-3), Vector2(boss_x+direction*75, FLOOR-3), Color.SALMON, 3)
	var height := float(sprite.get_height()) * squash.y
	var center := Vector2(boss_x, FLOOR - boss_rise - height / 2)
	if phase != "explore" and (phase != "opening" or opening_time >= 3.6):
		var entrance_x := 0.0
		if phase == "opening":
			entrance_x = lerpf(90.0, 0.0, smoothstep(0.0, 1.0, clampf((opening_time - 3.6) / 3.2, 0.0, 1.0)))
		draw_set_transform(center + Vector2(entrance_x, 0) + boss_fall.offset() + Vector2(0, 8.0 * boss_fall.down()), spin + boss_fall.lean() * 2.0 - boss_fall.away * 1.2 * boss_fall.down(), squash)
		if phase == "opening" and opening_time < 6.8:
			var frame: int = int((opening_time - 3.6) * 7.5) % 6
			draw_texture_rect_region(SNEAK_FRAMES, Rect2(-34, -38, 68, 76), Rect2(frame * 68, 0, 68, 76))
		else:
			draw_texture_rect(sprite, Rect2(-sprite.get_size() / 2, sprite.get_size()), false)
		draw_set_transform(Vector2.ZERO)
	if phase == "opening":
		# Repaint the cart over the spirit so it emerges from behind the stall.
		var source_size := Vector2(MARKET_BACKGROUND.get_size())
		var cart := Rect2(807, 315, 115, 110)
		var source := Rect2(cart.position * source_size / Vector2(960, 540), cart.size * source_size / Vector2(960, 540))
		draw_texture_rect_region(MARKET_BACKGROUND, cart, source)
		if opening_time < 3.6:
			var bob := sin(opening_time * 8.0) * 3.0
			draw_line(Vector2(805, 376 + bob), Vector2(797, 396 + bob), Color("e9d2ad"), 2.0)
			for berry in 3:
				draw_circle(Vector2(804 - berry * 2.0, 377 + berry * 5.0 + bob), 4.0, Color("d94132"))
		if opening_time >= 1.6 and opening_time < 3.6:
			_label("小语：咦？谁在这辆车后面？", Vector2(470, 285), 17)
	if phase == "dialogue" and after_lines == "peace" and candy_offered:
		var candy := center + Vector2(-31, 4)
		draw_line(candy, candy + Vector2(-5, 13), Color.IVORY, 2)
		draw_circle(candy, 6, Color.HOT_PINK)
	var pose := 3 if not hero_moves.grounded() or dash_time > 0.0 else (4 if attack_time > 0.0 else 0)
	if silk_guard.active():
		pose = 4
	var texture := girl[pose]
	walk.draw_shadow(self, player, hero_moves.ground_below())
	# One of her drawn moves, body and umbrella together; otherwise her usual pose below.
	var moved: bool = hero_moves.draw(self, player, player_flash > 0.0)
	dash_feedback.paint(self)
	if player_flash > 0.0 or invincible <= 0.0 or int(invincible * 12.0) % 2 == 0:
		draw_set_transform(Vector2(roundf(player.x), roundf(player.y)), 0.0, Vector2(facing, 1))
		if not moved and not silk_guard.presenting():
			if pose == 0 and walk.walking and player_flash <= 0.0:
				walk.draw_body(self, girl[0])
			else:
				var body_texture := _white_texture(texture) if player_flash > 0.0 else texture
				draw_texture_rect(body_texture, Rect2(Vector2(-floorf(body_texture.get_width() / 2.0), -body_texture.get_height()), body_texture.get_size()), false)
		if not moved and not silk_guard.presenting():
			var grip := Vector2(21, -38) if attack_time > 0.0 else Vector2(-2, -24)
			var angle := -0.08 if attack_time > 0.0 else 0.38
			draw_set_transform(player + Vector2(grip.x * facing, grip.y), angle * facing, Vector2(facing, 1))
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
	if phase == "battle" and stage == "warning":
		_label(battle_quote, Vector2(clampf(boss_x - 72, 20, 710), FLOOR - 90), 15)
	_label("CHAPTER 4 · BORROWED SMILES", Vector2(25, 34), 18)
	feather_hud.health(self, hp, MAX_PLAYER_HP)
	if phase == "battle":
		_label(["开心 · 滚动", "伤心 · 弹跳", "生气 · 冲刺"][mood], Vector2(405, 33), 16)
		feather_hud.boss(self, float(boss_hp) / MAX_BOSS_HP)
		skill_sets.draw(self, FONT, Vector2(480, 69))
	if phase == "explore":
		_label("走近糖葫芦车旁的纸灯妖", Vector2(280, 91), 16)
	if phase == "failed":
		_label("按 R 重新挑战", Vector2(285, 253), 21)
	if phase == "peace":
		var exit_hint := "E · 走向樱花树" if player.x >= 890.0 else "沿街往右，前往第五章"
		_label(exit_hint, Vector2(360, 92), 16)
	if paused:
		_label("Paused · Esc: Resume · Q: Main Menu", Vector2(275, 258), 22)
	portraits.draw(self)

# The close-up follows the face the spirit is wearing: happy, angry, or sad.
func story_face() -> int:
	return [0, 2, 1][mood]
