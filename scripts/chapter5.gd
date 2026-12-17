extends Node2D

const SCENE := "res://chapter5.tscn"
const MENU := "res://scenes/main_menu.tscn"
const DIALOGUE := preload("res://scripts/dialogue_box.gd")
const WALK := preload("res://scripts/hero_walk.gd")
const WEATHER := preload("res://scripts/rain_weather.gd")
const CHASE := preload("res://scripts/hiroki_chase.gd")
const JOURNEY := preload("res://scripts/journey_state.gd")
const LANG := preload("res://scripts/lang.gd")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const GIRL := preload("res://assets/chapter1/pixel/girl/pose_0.png")
const UMBRELLA := preload("res://assets/chapter1/pixel/girl/umbrella.png")
const BACKDROP := preload("res://assets/chapter5/cherry-tree-meadow-ground.png")
const HIROKI := preload("res://assets/chapter5/hiroki-pixel-laptop.png")
const PICKUP_SOUND := preload("res://assets/audio/rain/drop_catch.wav")
const CAUGHT_SOUND := preload("res://assets/audio/rain/drop_miss.wav")

const VIEW := Rect2(0, 0, 960, 540)
const FLOOR := 445.0
const TALK_DISTANCE := 146.0
const HIROKI_RECT := Rect2(728, 376, 57, 72)
const HIROKI_REGION := Rect2(358, 65, 733, 925)
const MONITOR := Rect2(163, 109, 634, 322)
const PAPER := Color("f1dfc6")

const MEETING: Array[String] = [
	"小语：这么晚了，你还在写东西呀？",
	"弘树：我在改一个游戏。一个人能跑通，两个人的部分……一直没试过。",
	"小语：那我可以试试吗？",
	"弘树：可以。先说好啊，我玩这个很厉害。",
]
const FAREWELL: Array[String] = [
	"弘树：我就说吧。不管你往哪边跑，我都追得上。",
	"小语：刚才我还没弄明白怎么转身。下次肯定不会这么快就输。",
	"弘树：好啊。下次我等你弄明白了，再开始追。",
	"弘树：……对不起。我骗了你。",
	"弘树：我已经不在这个世界上了。你现在看到的我，只是我活着的时候写下来的一串代码。",
	"弘树：我以前总有做不完的事。听见楼下有人喊「再玩一局」，我就想，等我把这几行写完，也下去问问他们。",
	"弘树：等我再往窗外看的时候，他们已经回家了。",
	"弘树：刚才你输了，我以为你也要走了。你却说，下次肯定不会这么快就输。",
	"弘树：我太高兴了。都忘了我没有下次。",
	"小语：那今天这局算数吗？",
	"弘树：算。我刚才还偷偷存了两遍，怕第一次没存上。",
	"弘树：小语，能遇见你真好。",
	"弘树：要是真的还有一次……你可以早点来吗？我那天什么都不写了。你一来，我们就玩。",
	"小语：好。",
]

enum Phase { APPROACH, MEETING, SCREEN_IN, PLAYING, CAUGHT, FAREWELL, ENDING, FINISHED }

var phase: Phase = Phase.APPROACH
var player: Vector2 = Vector2(74, FLOOR)
var facing: int = 1
var elapsed: float = 0.0
var paused: bool = false
var test_mode: bool = false
var lines: Array[String] = []
var line_index: int = 0
var dialogue: DIALOGUE = DIALOGUE.new()
var walk: WALK = WALK.new()
var weather: WEATHER = WEATHER.new()
var chase: CHASE = CHASE.new()
var game_audio: AudioStreamPlayer = AudioStreamPlayer.new()
var typing_audio: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
var typing_timer: float = 0.0
var shadow: GradientTexture2D

func _ready() -> void:
	if not test_mode:
		JOURNEY.remember_chapter(SCENE)
		JOURNEY.apply_preferences()
	dialogue.mount(self)
	walk.setup_audio(self)
	weather.reset(VIEW.size)
	shadow = GradientTexture2D.new()
	shadow.gradient = Gradient.new()
	shadow.gradient.colors = PackedColorArray([Color(0.11, 0.09, 0.19, 0.50), Color(0.11, 0.09, 0.19, 0.0)])
	shadow.fill = GradientTexture2D.FILL_RADIAL
	shadow.fill_from = Vector2(0.5, 0.5)
	shadow.fill_to = Vector2(1.0, 0.5)
	add_child(game_audio)
	game_audio.volume_db = -11.0
	game_audio.max_polyphony = 2
	typing_audio.position = Vector2(752, 425)
	typing_audio.volume_db = -23.0
	typing_audio.max_distance = 620.0
	typing_audio.stream = _key_tap()
	add_child(typing_audio)

func _key_tap() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7691
	var samples := PackedByteArray()
	samples.resize(560)
	for i in samples.size():
		var envelope := exp(-float(i) / 90.0)
		var value := (rng.randf_range(-0.68, 0.68) + sin(float(i) * 0.47) * 0.24) * envelope
		samples.encode_s8(i, int(value * 126.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 16000
	stream.data = samples
	return stream

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not paused:
		if phase == Phase.APPROACH and HIROKI_RECT.grow(8).has_point(get_global_transform_with_canvas().affine_inverse() * event.position) and _near_hiroki():
			_start_meeting()
			get_viewport().set_input_as_handled()
		elif _in_dialogue():
			_continue_dialogue()
			get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: Key = event.physical_keycode
	if key == KEY_ESCAPE:
		paused = not paused
		dialogue.visible = _in_dialogue() and not paused
		walk.advance(0.0, true)
		typing_audio.stop()
		return
	if paused:
		if key == KEY_Q:
			get_tree().change_scene_to_file(MENU)
		return
	if phase in [Phase.SCREEN_IN, Phase.PLAYING]:
		var movement := _maze_direction(key)
		if movement != Vector2i.ZERO:
			chase.queue_turn(movement)
			get_viewport().set_input_as_handled()
		return
	if key in [KEY_E, KEY_ENTER, KEY_SPACE] and _in_dialogue():
		_continue_dialogue()
	elif key in [KEY_E, KEY_ENTER] and phase == Phase.APPROACH and _near_hiroki():
		_start_meeting()
	elif key == KEY_ENTER and phase == Phase.FINISHED:
		get_tree().change_scene_to_file(MENU)

func _near_hiroki() -> bool:
	return absf(player.x - HIROKI_RECT.get_center().x) <= TALK_DISTANCE

func _in_dialogue() -> bool:
	return phase in [Phase.MEETING, Phase.FAREWELL]

func _start_meeting() -> void:
	facing = 1 if player.x < HIROKI_RECT.get_center().x else -1
	walk.advance(0.0, true)
	typing_audio.stop()
	if not test_mode:
		JOURNEY.meet_chapter(SCENE, MEETING)
	_start_lines(Phase.MEETING, MEETING)

func _start_lines(next_phase: Phase, dialogue_lines: Array[String]) -> void:
	phase = next_phase
	elapsed = 0.0
	lines = dialogue_lines
	line_index = 0
	dialogue.show_line(lines[0])

func _continue_dialogue() -> void:
	if dialogue.reveal_or_continue():
		_next_line()

func _next_line() -> void:
	line_index += 1
	if line_index < lines.size():
		dialogue.show_line(lines[line_index])
		return
	dialogue.hide()
	if phase == Phase.MEETING:
		chase.reset()
		phase = Phase.SCREEN_IN
	else:
		if not test_mode:
			JOURNEY.complete_chapter(SCENE, FAREWELL)
		phase = Phase.ENDING
	elapsed = 0.0

func _maze_direction(key: Key) -> Vector2i:
	match key:
		KEY_A, KEY_LEFT:
			return Vector2i.LEFT
		KEY_D, KEY_RIGHT:
			return Vector2i.RIGHT
		KEY_W, KEY_UP:
			return Vector2i.UP
		KEY_S, KEY_DOWN:
			return Vector2i.DOWN
	return Vector2i.ZERO

func _move_axis() -> int:
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	return int(right) - int(left)

func _physics_process(delta: float) -> void:
	if paused:
		return
	elapsed += delta
	match phase:
		Phase.APPROACH:
			var axis := _move_axis()
			var old_x := player.x
			player.x = clampf(player.x + axis * 132.0 * delta, 28.0, 844.0)
			if axis != 0:
				facing = axis
			walk.advance(player.x - old_x, true)
			typing_timer -= delta
			if typing_timer <= 0.0:
				typing_timer = randf_range(0.12, 0.26) if randf() > 0.18 else 0.62
				typing_audio.pitch_scale = randf_range(0.90, 1.12)
				typing_audio.play()
		Phase.SCREEN_IN:
			if elapsed >= 0.82:
				phase = Phase.PLAYING
				elapsed = 0.0
		Phase.PLAYING:
			var old_count := chase.collected
			chase.advance(delta)
			if chase.caught:
				_emit_sound(CAUGHT_SOUND, 0.82)
				phase = Phase.CAUGHT
				elapsed = 0.0
			elif chase.collected > old_count:
				_emit_sound(PICKUP_SOUND, 1.0 + fmod(float(chase.collected), 4.0) * 0.06)
		Phase.CAUGHT:
			if elapsed >= 2.35:
				_start_lines(Phase.FAREWELL, FAREWELL)
		Phase.ENDING:
			if elapsed >= 3.3:
				phase = Phase.FINISHED

func _emit_sound(stream: AudioStream, pitch: float) -> void:
	game_audio.stream = stream
	game_audio.pitch_scale = pitch
	game_audio.play()

func _process(delta: float) -> void:
	weather.advance(delta)
	if not paused and _in_dialogue() and dialogue.advance_time(delta, Input.is_physical_key_pressed(KEY_CTRL)):
		_next_line()
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(BACKDROP, VIEW, false)
	weather.draw(self)
	var fade := 1.0
	if phase == Phase.ENDING:
		fade = 1.0 - smoothstep(0.35, 1.95, elapsed)
	elif phase == Phase.FINISHED:
		fade = 0.0
	if fade > 0:
		draw_texture_rect(shadow, Rect2(732, 440, 59, 14), false, Color(1, 1, 1, fade))
		draw_texture_rect_region(HIROKI, HIROKI_RECT, HIROKI_REGION, Color(1, 1, 1, fade))
	_draw_xiaoyu()
	match phase:
		Phase.APPROACH:
			if _near_hiroki():
				_center_text("点击弘树   ·   E", HIROKI_RECT.position.y - 15.0, 17, PAPER, HIROKI_RECT.get_center().x)
			else:
				_text("A / D 或方向键   移动", Vector2(27, 510), 16)
		Phase.SCREEN_IN:
			_draw_monitor(smoothstep(0.0, 0.82, elapsed))
		Phase.PLAYING:
			_draw_monitor(1.0)
		Phase.CAUGHT:
			_draw_monitor(1.0 - smoothstep(1.78, 2.35, elapsed))
		Phase.ENDING, Phase.FINISHED:
			if elapsed >= 2.1 or phase == Phase.FINISHED:
				_center_text("第二位玩家已加入。共同游玩：一局。", 333, 20, PAPER, 720)
			if phase == Phase.FINISHED:
				_text("Enter　返回主菜单", Vector2(27, 510), 16)
	if paused:
		draw_rect(VIEW, Color(0.047, 0.06, 0.10, 0.82))
		_center_text("暂停", 249, 25)
		_center_text("Esc　继续　　Q　主菜单", 283, 17)

func _draw_xiaoyu() -> void:
	WALK.draw_shadow(self, player, FLOOR)
	draw_set_transform(player.round(), 0.0, Vector2(facing, 1.0))
	if walk.walking:
		walk.draw_body(self, GIRL)
	else:
		draw_texture(GIRL, Vector2(-16, -65))
	draw_set_transform(player + Vector2(facing * -2, -24), facing * 0.38, Vector2(facing, 1.0))
	draw_texture_rect(UMBRELLA, Rect2(-9, -4, 60, 11), false)
	draw_set_transform(Vector2.ZERO)

func _draw_monitor(opacity: float) -> void:
	draw_rect(VIEW, Color(0.04, 0.06, 0.1, opacity * 0.78))
	if opacity < 0.84:
		return
	draw_rect(MONITOR.grow(14), Color("141b2d"))
	draw_rect(MONITOR.grow(10), Color("68525e"), false, 2.0)
	draw_rect(MONITOR, Color("0d2637"))
	draw_rect(MONITOR, Color("68878d"), false, 1.0)
	_center_text("双人游戏", 143, 22, Color("d1d8c6"))
	_center_text(LANG.t("2P · 小语   %02d") % chase.collected, 165, 15, Color("8be3c9"), 308)
	_center_text("1P · 弘树", 165, 15, Color("e7aa94"), 647)
	chase.draw(self)
	for y in range(111, 429, 4):
		draw_line(Vector2(164, y), Vector2(795, y), Color(0.035, 0.08, 0.14, 0.20))
	if phase == Phase.CAUGHT:
		_center_text("玩家二被吃掉了", 426, 15, PAPER)
	elif phase == Phase.PLAYING:
		var hint := "弘树开始抄近路了" if chase.shortcuts_open() else "方向键 / WASD 移动　·　大光点短暂加速"
		_center_text(hint, 426, 14, PAPER)

func _text(words: String, at: Vector2, font_size: int, color: Color = PAPER) -> void:
	var translated := LANG.t(words)
	draw_string_outline(FONT, at, translated, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color("182035"))
	draw_string(FONT, at, translated, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _center_text(words: String, y: float, font_size: int, color: Color = PAPER, center: float = 480) -> void:
	var translated := LANG.t(words)
	var width := FONT.get_string_size(translated, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_text(words, Vector2(center - width * 0.5, y), font_size, color)
