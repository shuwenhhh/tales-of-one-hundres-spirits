extends Node2D

var dash_feedback = preload("res://scripts/dash_feedback.gd").new()
const CHEST := preload("res://assets/chapter0/encounter/chest.png")
const SPIRIT := preload("res://assets/chapter0/encounter/spirit.png")
const GIRL := preload("res://assets/chapter1/pixel/girl/pose_0.png")
const UMBRELLA := preload("res://assets/chapter1/pixel/girl/umbrella.png")
const TRANSFORM_TIME := 1.15
const FONT := preload("res://assets/chapter1/chinese.ttc")
const BOX := Rect2(565, 352, 103, 65)
const FLOOR_Y := 435.0
const JUMP_SPEED := 355.0
const GRAVITY := 940.0
const JOURNEY := preload("res://scripts/journey_state.gd")
const CANOPY := preload("res://assets/chapter0/encounter/sky_canopy.png")
const TRANSITION := preload("res://scripts/scene_transition.gd")
const LANG := preload("res://scripts/lang.gd")
const LINES: Array[String] = [
	"伞妖：哎哟。多谢！我这只脚都坐麻了。",
	"小语：你只有一只脚，还能把箱子晃得这么响？",
	"伞妖：我敲了半天呢。雨这么好，错过多可惜。",
	"小语：你一直在里面等下雨吗？",
	"伞妖：从前那家的姑娘，下雨就带我出门。搬家那天，她把我收进箱子里……我以为，只是等下一个雨天。",
	"伞妖：你看，空地上落雨了。能再撑我一次吗？",
	"小语：好。可要是下一滴在很远的地方呢？",
	"伞妖：朝那边走，按一下 Shift 就能冲刺。握紧我，别光顾着自己跑！",
	"伞妖：我来数。天上那十滴亮亮的雨，全接住才算一轮。漏了一滴，我们就从头再数。"
]

enum Phase { WAITING, RIDDLE, OPENING, JUMPING, TALKING, UNFURL, RAIN, REJOICE, ENDING, TRANSFORMING, FINISHED }
var phase := Phase.WAITING
# The slip of paper on the chest: a lantern riddle. The chest opens for the
# right answer; a wrong one is crossed out and the chest only knocks back.
const RIDDLE := "独木撑起一片天，晴天收起雨天开。（打一物）"
const GUESSES := ["蘑菇", "伞", "荷叶"]
const RIDDLE_ANSWER := 1
var crossed: Array = []
var elapsed := 0.0
var x := 125.0
var player_y := FLOOR_Y
var vy := 0.0
var facing := 1
var spirit_x := 0.0
var hop_phase := 0.0
var line := 0
const END_LINES: Array[String] = [
	"伞妖：嗒，嗒，嗒！一滴都没漏！我还记得这个声音！",
	"伞妖：以前她跑起来，雨就在我头顶上唱。刚才有那么一会儿……我又听见了。",
	"小语：下回下雨，还一起听吗？",
	"伞妖：下回？我现在就跟你走！天晴了也带上我，好不好？",
	"小语：好。晴天也一起走。"
]
const SKY_X := [497.0, 339.0, 172.0, 409.0, 561.0, 305.0, 130.0, 363.0, 540.0, 325.0]
var dash_left := 0.0
var dash_cooldown := 0.0
var dash_dir := 1
var leaving := false
var caught := 0
var drop_time := 0.0
var result_time := 0.0
var missed := false
var impact := Vector2.ZERO
var walk := preload("res://scripts/hero_walk.gd").new()
var dialogue := preload("res://scripts/dialogue_box.gd").new()
var rain_bgm := preload("res://scripts/bgm.gd").new()
var catch_audio := AudioStreamPlayer.new()
var miss_audio := AudioStreamPlayer.new()
# Each caught drop steps up a D pentatonic scale, in key with the rain music.
const CATCH_PITCH := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0, 2.25, 2.5, 3.0, 3.333]

func _ready() -> void:
	rain_bgm.setup(self, "res://assets/audio/music/rain_catch.mp3", -22.0)
	for sound: AudioStreamPlayer in [catch_audio, miss_audio]:
		add_child(sound)
	catch_audio.stream = load("res://assets/audio/rain/drop_catch.wav")
	catch_audio.volume_db = -4.0
	miss_audio.stream = load("res://assets/audio/rain/drop_miss.wav")
	miss_audio.volume_db = -8.0
	add_child(dash_feedback)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	JOURNEY.remember_chapter(scene_file_path)
	JOURNEY.apply_preferences()
	walk.setup_audio(self)
	dialogue.mount(self)

func in_reach() -> bool:
	return absf(x - BOX.get_center().x) <= 105

func _unhandled_input(event: InputEvent) -> void:
	var click: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	var key: bool = event is InputEventKey and event.pressed and not event.echo
	if phase in [Phase.WAITING, Phase.RAIN, Phase.FINISHED] and event.is_action_pressed(&"jump") and player_y >= FLOOR_Y - 1.0:
		vy = -JUMP_SPEED
	if phase == Phase.RAIN and key and event.physical_keycode == KEY_SHIFT and dash_cooldown <= 0:
		dash_dir = facing
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			dash_dir = -1
		elif Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			dash_dir = 1
		dash_left = 0.18
		dash_cooldown = 0.8
	elif phase == Phase.WAITING and player_y >= FLOOR_Y - 1.0 and in_reach() and click and BOX.grow(4).has_point(make_input_local(event).position):
		phase = Phase.RIDDLE
		walk.advance(0, true)
		show_riddle()
	elif phase == Phase.RIDDLE and key and event.physical_keycode in [KEY_1, KEY_2, KEY_3]:
		var guess: int = [KEY_1, KEY_2, KEY_3].find(event.physical_keycode)
		if guess != RIDDLE_ANSWER:
			if guess not in crossed:
				crossed.append(guess)
				miss_audio.play()
			show_riddle()
			return
		catch_audio.pitch_scale = 1.5
		catch_audio.play()
		dialogue.hide()
		phase = Phase.OPENING
		elapsed = 0
		walk.advance(0, true)
		spirit_x = BOX.get_center().x + (66 if x < BOX.get_center().x else -66)
		facing = 1 if spirit_x > x else -1
	elif phase in [Phase.TALKING, Phase.ENDING] and (click or (key and event.physical_keycode in [KEY_E, KEY_SPACE])):
		if dialogue.reveal_or_continue():
			next_line()
	elif phase == Phase.FINISHED and key and event.physical_keycode == KEY_R:
		get_tree().reload_current_scene()

func show_riddle() -> void:
	dialogue.body_label.bbcode_enabled = true
	dialogue.name_label.text = LANG.t("箱盖上贴着一张灯谜")
	dialogue.name_label.add_theme_color_override("font_color", Color("e8d2aa"))
	var body := LANG.t(RIDDLE) + "\n"
	for guess in GUESSES.size():
		var row := "%d  %s" % [guess + 1, LANG.t(GUESSES[guess])]
		body += ("[color=#77747f][s]%s[/s][/color]" % row if guess in crossed else row) + "        "
	if not crossed.is_empty():
		body += "\n[font_size=14][color=#a9a39a]%s[/color][/font_size]" % LANG.t("箱子里咚咚敲了两下。好像不对。")
	dialogue.body_label.text = body
	dialogue.body_label.visible_characters = -1
	dialogue.visible = true
	dialogue._fit_height.call_deferred()

func next_line() -> void:
	line += 1
	var lines := END_LINES if phase == Phase.ENDING else LINES
	if line < lines.size():
		dialogue.show_line(lines[line])
	else:
		dialogue.hide()
		elapsed = 0
		phase = Phase.TRANSFORMING if phase == Phase.ENDING else Phase.UNFURL
		if phase == Phase.TRANSFORMING:
			walk.advance(0, false)
			JOURNEY.complete_chapter(scene_file_path, END_LINES)

func _physics_process(delta: float) -> void:
	if phase == Phase.TALKING or phase >= Phase.REJOICE:
		var beat := 0.65
		if phase == Phase.REJOICE:
			beat = 0.42
		elif phase == Phase.FINISHED and absf(spirit_x - (x - facing * 44)) > 5:
			beat = 0.48
		hop_phase = fposmod(hop_phase + delta / beat, 1.0)
	if phase not in [Phase.WAITING, Phase.RAIN, Phase.FINISHED]:
		return
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var old_x := x
	var speed := (int(right) - int(left)) * 158.0
	dash_cooldown = maxf(0, dash_cooldown - delta)
	if dash_left > 0:
		speed = dash_dir * 470.0
		dash_left = maxf(0, dash_left - delta)
	x = clampf(x + speed * delta, 20, 940)
	vy += GRAVITY * delta
	player_y += vy * delta
	if player_y >= FLOOR_Y:
		player_y = FLOOR_Y
		vy = 0.0
	walk.advance(x - old_x, player_y >= FLOOR_Y)
	if phase == Phase.FINISHED and x >= 936 and not leaving:
		leaving = TRANSITION.start(get_tree(), "res://scenes/chapter_intro.tscn") == OK
	if phase == Phase.RAIN:
		advance_rain(delta)
	if x != old_x:
		facing = 1 if x > old_x else -1

func drop_position() -> Vector2:
	return Vector2(SKY_X[caught], -8 + 98 * drop_time + 76 * drop_time * drop_time)

func advance_rain(delta: float) -> void:
	if result_time > 0:
		result_time -= delta
		if result_time <= 0:
			drop_time = 0
			if caught == SKY_X.size():
				phase = Phase.REJOICE
				player_y = FLOOR_Y
				vy = 0.0
				walk.advance(0, true)
				spirit_x = x + 52 if x < 880 else x - 52
				facing = 1 if spirit_x > x else -1
				elapsed = 0
		return
	var previous := drop_position()
	drop_time += delta
	var pos := drop_position()
	var dx := absf(pos.x - x)
	var roof_y := player_y - 87 + 19 * dx / 36
	if dx <= 36 and previous.y <= roof_y and pos.y >= roof_y:
		catch_audio.pitch_scale = CATCH_PITCH[caught % CATCH_PITCH.size()]
		catch_audio.play()
		caught += 1
		missed = false
		impact = Vector2(pos.x, roof_y)
	elif pos.y >= FLOOR_Y:
		miss_audio.play()
		missed = true
		caught = 0
		impact = Vector2(pos.x, FLOOR_Y)
	else:
		return
	result_time = 1.0 if missed else 0.53

func _process(delta: float) -> void:
	$Courtyard.advance(delta, x, phase in [Phase.UNFURL, Phase.RAIN], dialogue.visible)
	dash_feedback.advance(delta, dash_left > 0.0, Vector2(x, player_y), facing, GIRL)
	elapsed += delta
	rain_bgm.update(phase >= Phase.UNFURL and not leaving, delta)
	if phase == Phase.OPENING and elapsed >= 0.30:
		phase = Phase.JUMPING
		elapsed = 0
	elif phase == Phase.JUMPING and elapsed >= 0.82:
		phase = Phase.TALKING
		elapsed = 0
		JOURNEY.meet_chapter(scene_file_path, LINES)
		dialogue.show_line(LINES[0])
	elif phase == Phase.UNFURL and elapsed >= 0.65:
		phase = Phase.RAIN
		elapsed = 0
	elif phase == Phase.REJOICE and elapsed >= 1.0:
		phase = Phase.ENDING
		line = 0
		dialogue.show_line(END_LINES[0])
	elif phase == Phase.TRANSFORMING and elapsed >= TRANSFORM_TIME:
		phase = Phase.FINISHED
		elapsed = 0.0
	elif phase in [Phase.TALKING, Phase.ENDING] and dialogue.advance_time(delta, Input.is_physical_key_pressed(KEY_CTRL)):
		next_line()
	queue_redraw()

func _draw() -> void:
	var pivot := Vector2(BOX.get_center().x, BOX.end.y)
	if phase in [Phase.WAITING, Phase.RIDDLE]:
		var angle := sin(elapsed * 20) * (0.028 + 0.018 * sin(elapsed * 4))
		draw_set_transform(pivot, angle)
		draw_texture_rect(CHEST, Rect2(-BOX.size.x / 2, -BOX.size.y, BOX.size.x, BOX.size.y), false)
		# The riddle, on a slip of red paper pasted across the lid.
		draw_set_transform(pivot + Vector2(8, -BOX.size.y + 20), angle - 0.12)
		draw_rect(Rect2(-9, -15, 18, 30), Color("b8402f"))
		draw_rect(Rect2(-9, -15, 18, 30), Color("e9c98a"), false, 1.0)
		for stroke in 4:
			draw_line(Vector2(-4, -10 + stroke * 6), Vector2(4, -10 + stroke * 6), Color("f3dca6"), 1.5)
		draw_set_transform(Vector2.ZERO)
	else:
		var opening := smoothstep(0.0, 0.30, elapsed) if phase == Phase.OPENING else 1.0
		var lid_height := 14 + 20 * opening
		var lid := Rect2(BOX.position.x + 2, BOX.position.y + 14 - lid_height, 99, lid_height)
		draw_texture_rect_region(CHEST, lid, Rect2(2, 0, 174, 25))
		draw_rect(Rect2(lid.position + Vector2(6, 4), Vector2(87, maxf(1, lid_height - 8))), Color("422f34").darkened(0.15))
		draw_rect(Rect2(BOX.position + Vector2(3, 9), Vector2(97, 10)), Color("2c2230"))
		if phase == Phase.JUMPING:
			var t := clampf(elapsed / 0.82, 0, 1)
			var foot := Vector2(lerpf(pivot.x, spirit_x, t), lerpf(BOX.position.y + 63, FLOOR_Y, t) - 102 * sin(PI * t))
			draw_spirit(foot, t)
		draw_texture_rect_region(CHEST, Rect2(BOX.position + Vector2(0, 17), Vector2(103, 48)), Rect2(0, 30, 179, 84))
		if phase in [Phase.TALKING, Phase.REJOICE, Phase.ENDING]:
			var air := minf(hop_phase / 0.78, 1.0)
			var arc := 4.0 * air * (1.0 - air)
			var height := 25.0 if phase == Phase.REJOICE else (16.0 if walk.walking else 8.0)
			var foot := Vector2(spirit_x, FLOOR_Y - arc * height)
			var squash := sin(PI * clampf((hop_phase - 0.78) / 0.22, 0, 1))
			walk.draw_shadow(self, foot, FLOOR_Y)
			draw_spirit(foot, 1, 1.0 + 0.045 * arc - 0.09 * squash)
	walk.draw_shadow(self, Vector2(x, player_y), FLOOR_Y)
	dash_feedback.paint(self)
	draw_set_transform(Vector2(roundf(x), roundf(player_y)), 0, Vector2(facing, 1))
	if walk.walking:
		walk.draw_body(self, GIRL)
	else:
		draw_texture(GIRL, Vector2(-16, -65))
	draw_set_transform(Vector2.ZERO)
	if phase == Phase.TRANSFORMING:
		draw_transformation()
	elif phase == Phase.FINISHED:
		draw_held_umbrella(held_grip(), 1.0)
	if phase in [Phase.UNFURL, Phase.RAIN]:
		draw_rain_game()
	if phase == Phase.WAITING or phase == Phase.FINISHED:
		var hint := "A / D 或 ← →  走近木箱"
		if phase == Phase.FINISHED:
			hint = "伞妖加入同行   ·   向右进入第一章"
		elif in_reach():
			hint = "点击晃动的木箱，看看上面的灯谜"
		draw_string(FONT, Vector2(0, 507), LANG.t(hint), HORIZONTAL_ALIGNMENT_CENTER, 960, 16, Color("efdfc6"))

func held_grip() -> Vector2:
	var grip: Vector2 = walk.carry_grip() if walk.walking else Vector2(-2, -24)
	return Vector2(x + grip.x * facing, FLOOR_Y + grip.y)

func draw_held_umbrella(grip: Vector2, opacity: float) -> void:
	draw_set_transform(grip.round(), 0.38 * facing, Vector2(facing, 1))
	var size: Vector2 = UMBRELLA.get_size()
	draw_texture_rect(UMBRELLA, Rect2(Vector2(-size.x * 0.15, -size.y * 0.5), size), false, Color(1, 1, 1, opacity))
	draw_set_transform(Vector2.ZERO)

func draw_transformation() -> void:
	var t: float = clampf(elapsed / TRANSFORM_TIME, 0.0, 1.0)
	var blend: float = smoothstep(0.30, 0.65, t)
	var destination: Vector2 = held_grip()
	var foot: Vector2 = Vector2(spirit_x, FLOOR_Y).lerp(destination, smoothstep(0.0, 1.0, t))
	foot.y -= sin(PI * t) * 100.0
	if blend < 1.0:
		draw_set_transform(foot, -facing * t * 0.5, Vector2(facing, 1) * lerpf(1.0, 0.6, blend))
		draw_texture_rect(SPIRIT, Rect2(-26, -62, 52, 62), false, Color(1, 1, 1, 1.0 - blend))
		draw_set_transform(Vector2.ZERO)
	if blend > 0.0:
		draw_held_umbrella(foot, blend)
	for i in 6:
		var angle: float = i * TAU / 6.0 + t * 2.0
		var point: Vector2 = foot + Vector2.from_angle(angle) * (12.0 + sin(PI * t) * 18.0)
		draw_circle(point, 1.5, Color(0.95, 0.85, 0.6, sin(PI * t) * 0.7))

func draw_spirit(foot: Vector2, progress: float, stretch: float = 1.0) -> void:
	var emerging := smoothstep(0, 0.18, progress)
	draw_set_transform(foot, 0, Vector2((1 if spirit_x >= x else -1) / stretch, stretch))
	draw_texture_rect(SPIRIT, Rect2(-26, -62 * emerging, 52, 62 * emerging), false)
	draw_set_transform(Vector2.ZERO)


func draw_rain_game() -> void:
	var spread := smoothstep(0.0, 0.55, elapsed) if phase == Phase.UNFURL else 1.0
	draw_set_transform(Vector2(roundf(x), roundf(player_y) - 87))
	draw_line(Vector2.ZERO, Vector2(facing * 8, 52), Color("765338"), 3)
	draw_set_transform(Vector2(roundf(x), roundf(player_y) - 87), 0, Vector2(maxf(.1, spread), 1))
	draw_texture_rect(CANOPY, Rect2(-42,-2,84,30), false)
	draw_set_transform(Vector2.ZERO)
	if phase != Phase.RAIN:
		return
	if result_time > 0:
		var t := 1 - result_time / (1.0 if missed else 0.53)
		for i in 5:
			var offset := Vector2((i-2)*12*t, -40*t + 65*t*t - sin(i)*4*t)
			draw_circle(impact + offset, 2.1-t, Color(.77,.90,1,1-t))
	else:
		var pos := drop_position()
		var tail := Vector2(1.2, -9.0 - drop_time * 6)
		draw_line(pos, pos + tail * 1.6, Color(.75,.84,.99,.22), 1.2, true)
		# Keep the catchable drop legible against both the moon and the dark pine.
		var drop := PackedVector2Array([pos + tail, pos + Vector2(3.7, -3), pos + Vector2(2.7, 1),
			pos + Vector2(0, 2.5), pos + Vector2(-3, 1), pos + Vector2(-3.6, -3), pos + tail])
		draw_polyline(drop, Color("323053"), 2.8, true)
		draw_colored_polygon(drop, Color("9ceaff"))
		draw_line(pos + Vector2(-1, -6), pos + Vector2(-1, 0), Color("fffacb"), 1.8, true)
	var hint := "左右移动   ·   Shift 冲刺"
	if result_time > 0 and missed:
		hint = "漏接了，再来一轮！"
	draw_string(FONT, Vector2(0, 507), "%s     %d / %d" % [LANG.t(hint),caught,SKY_X.size()], HORIZONTAL_ALIGNMENT_CENTER, 960, 16, Color("efdfc6"))
