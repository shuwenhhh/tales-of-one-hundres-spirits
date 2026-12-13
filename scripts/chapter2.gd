extends Node2D
var feather_hud = preload("res://scripts/feather_hud.gd").new()

var dash_feedback = preload("res://scripts/dash_feedback.gd").new()

const JOURNEY := preload("res://scripts/journey_state.gd")
const TRANSITION := preload("res://scripts/scene_transition.gd")
const NEXT_CHAPTER := "res://chapter3.tscn"
const RIGHT_EXIT_X := 925.0

const FLOOR := 448.0
const WALK_SPEED := 120.0
# Each chapter's spirit takes a few more blows than the last: 8, 12, 15, 18.
const MAX_GRIEF := 18
const MAX_PLAYER_HP := 10
const SECOND_PHASE_HALF := MAX_GRIEF / 2
const BOSS_BAR_WIDTH := 310.0
const ARENA_LEFT := 48.0
const ARENA_RIGHT := 912.0
const OPENING_GRACE := 1.2
const OPENING_SAFE_DISTANCE := 285.0
const OPENING_RETREAT_SPEED := 330.0
const INTRO_TRIGGER_DISTANCE := 160.0
const INTRO_WELL_X := 715.0
const WELL_SURFACE := Vector2(767.0, 392.0)
const WELL_CYCLE := 6.0
const CALM_BREATH_FRAME_RATE := 0.75
const WHIP_WARNING_LEAD := 0.15
const WHIP_RECOVERY := 0.5
const WHIP_LONG_REACH := 340.0
const WHIP_LOW_REACH := 340.0
const RAIN_BIND_DURATION := 0.65
const REFLECT_STAGGER := 1.0
const WHIP_AIR_REACH := 285.0
const WHIP_AIR_STANDOFF := 170.0
const WHIP_AIR_TRAVEL_FRACTION := 0.75
const VINE_SCENE := preload("res://scenes/vine_attack.tscn")
const VINE_ORIGIN_STAFF := 0
const VINE_STAGE_DONE := 4
# One-handed redraw: 192px cells, shared scale and foot anchor. Grips are real palms.
const BOSS_FRAME_FOOT_Y := 182.0
const CAST_HAND_OFFSETS := [Vector2(27,-84), Vector2(41,-107), Vector2(49,-134), Vector2(44,-131), Vector2(70,-108), Vector2(66,-86)]
const VINE_STAFF_LONG_OFFSET := Vector2(70.0, -108.0)
const VINE_STAFF_LOW_OFFSET := Vector2(27.0, -84.0)
const VINE_STAFF_AIR_OFFSET := Vector2(24.0, -90.0)
const LEAP_HAND_OFFSETS := [Vector2(21,-81), Vector2(24,-90), Vector2(25,-83), Vector2(27,-81)]
const WALK_HAND_OFFSETS := [Vector2(21,-81), Vector2(27,-81), Vector2(26,-82), Vector2(16,-82)]
const VINE_CRACK_PAUSE := 0.035
const WHIP_APPROACH_DISTANCE := 280.0
const BODY_CONTACT_RADIUS := 32.0
const BODY_SEPARATION := 42.0
const HURT_INVINCIBILITY := 1.8
const HURT_KNOCKBACK_SPEED := 265.0
const HURT_KNOCKBACK_TIME := 0.18
const HIT_COMBO_WINDOW := 1.5
const REACTION_COOLDOWN := 3.0
const CLOSE_COUNTER_HITS := 3
const CLOSE_COUNTER_TRIGGER_RANGE := 125.0
const CLOSE_COUNTER_WINDUP := 0.35
const CLOSE_COUNTER_REACH := 108.0
const CLOSE_COUNTER_RECOVERY := 0.65
const WALL_MARGIN := 85.0
const BLOSSOM_CAST_DURATION := 0.9
const BLOSSOM_RELEASE_TIME := 0.52
const BLOSSOM_GUST_DURATION := 2.4
const BLOSSOM_BURST_COUNT := 5
const BLOSSOM_SPAWN_INTERVAL := 0.18
const BLOSSOM_CAST_RECOVERY := 0.65
const BOSS_HIT_FLASH := 0.10
const BOSS_FLASH_BLEND := 0.65
const GIRL_HIT_FLASH := 0.10
const HIT_PAUSE := 0.065
const HIT_SPARK_DURATION := 0.35
const HIT_SHAKE_DURATION := 0.18
const SETTLE_PLAYER_GAP := 112.0
const SETTLE_REPOSITION_SPEED := 100.0
const PLAYER_GRAVITY := 950.0
const PLAYER_FALL_SPEED := 600.0
const BOSS_HIT_KNOCKBACK_SPEED := 230.0
const BOSS_HIT_KNOCKBACK_TIME := 0.18
const BOSS_HURT_STAGGER := 1.0
const OPEN_WINDOW_MIN := 2.5
const OPEN_WINDOW_MAX := 3.5
const BOSS_WALK_FRAME_DISTANCE := 16.0
const BOSS_BACKHOP_DURATION := 0.34
const BOSS_VAULT_DURATION := 0.58
const SAVE := "user://chapter2_memory.cfg"
const FLOWER := preload("res://assets/chapter2/wisteria/single_hand/idle.png")
const GARDEN := preload("res://assets/chapter2/wisteria/garden.png")
const FONT := preload("res://assets/chapter1/chinese.ttc")
const HELD_VINE_LEAF := preload("res://assets/chapter2/vine/vine_sprig_b.png")
const HELD_VINE_TIP := preload("res://assets/chapter2/vine/vine_tip.png")
const HELD_VINE_ROOT := preload("res://assets/chapter2/vine/vine_root.png")
const HELD_VINE_POINTS := [Vector2(0, 0), Vector2(12, 8), Vector2(25, 18), Vector2(38, 30), Vector2(42, 42), Vector2(36, 47), Vector2(27, 43)]

var girl: Array[Texture2D] = []
var girl_flash_frames: Array[Texture2D] = []
var boss_idle_frame: Texture2D
var boss_idle_flash_frame: Texture2D
var boss_dance_frames: Array[Texture2D] = []
var boss_well_frames: Array[Texture2D] = []
var encounter_clock := 0.0
var boss_dance_flash_frames: Array[Texture2D] = []
var boss_walk_frames: Array[Texture2D] = []
var boss_walk_flash_frames: Array[Texture2D] = []
var boss_leap_frames: Array[Texture2D] = []
var boss_leap_flash_frames: Array[Texture2D] = []
var boss_cast_frames: Array[Texture2D] = []
var boss_cast_flash_frames: Array[Texture2D] = []
var boss_held_hit_frame: Texture2D
var boss_held_hit_flash_frame: Texture2D
var boss_held_hit_animated := false
var umbrella: Texture2D
var x := 155.0
var y := FLOOR
var vy := 0.0
var facing := 1
var walk = preload("res://scripts/hero_walk.gd").new()
var silk_guard = preload("res://scripts/silk_guard.gd").new()
var inventory = preload("res://scripts/inventory_panel.gd").new()
var combat_sounds = preload("res://scripts/combat_sounds.gd").new()
var swing_played: bool = false
var hp := MAX_PLAYER_HP
var grief := MAX_GRIEF
var phase := "explore"
var settle_time := 0.0
var settle_player_x := 0.0
const SETTLE_DURATION := 1.6
var lines: Array[String] = []
var dialogue_box = preload("res://scripts/dialogue_box.gd").new()
# Conversations are shown close up, as in chapter one.
var portraits = preload("res://scripts/story_portraits.gd").new(2)
var line := 0
var after_lines := "battle"
var attack_time := 0.0
var attack_cooldown := 0.0
var hit_this_swing := false
var attack_up := false
const BLOOM := preload("res://scripts/bloom_burst.gd")
const FX_LAYER := preload("res://scripts/fx_layer.gd")
const KeyHints := preload("res://scripts/key_hints.gd")
const SceneLayers := preload("res://scripts/scene_layers.gd")
const WishTrail := preload("res://scripts/wish_trail.gd")
const Wishes := preload("res://scripts/wishes.gd")
const LANG := preload("res://scripts/lang.gd")
const WISTERIA := [Color("e6d2f7"), Color("b08ad8"), Color("fff0c5"), Color("8c63c0")]
const WISTERIA_PUFF := [Color("f3e8fc"), Color("a784cf")]
const BOSS_WHITE_TIME := 0.3
const POPUP_TIME := 0.7
# Extra drawn poses: ready A, ready B, struck, stagger, crouch, winded.
const REACTION_HAND_OFFSETS := [Vector2(32, -78), Vector2(37, -81), Vector2(14, -90), Vector2(4, -73), Vector2(32, -51), Vector2(0, -62)]
const READY_FRAME_RATE := 1.5
const HURT_RECOIL_TIME := 0.26
const HURT_STAGGER_TIME := 0.8
const LANDING_CROUCH_TIME := 0.16
var boss_reaction_frames: Array[Texture2D] = []
var boss_reaction_flash_frames: Array[Texture2D] = []
# A full eight-drawing walk cycle, shown in place of the four gameplay walk frames.
const STRIDE_FRAME_DISTANCE := 8.0
const STRIDE_HAND_OFFSET := Vector2(24, -76)
var boss_stride_frames: Array[Texture2D] = []
var boss_stride_flash_frames: Array[Texture2D] = []
# Her whip strike and her leap redrawn as eight key poses each, shown in place of the six
# cast and four leap frames. The palm in each whip pose, for the vine's root:
const WHIP_HAND_OFFSETS := [Vector2(34, -78), Vector2(12, -90), Vector2(-25, -91), Vector2(7, -137), Vector2(49, -117), Vector2(54, -100), Vector2(33, -49), Vector2(10, -79)]
const LEAP_NEW_HAND_OFFSETS := [Vector2(33, -78), Vector2(23, -48), Vector2(33, -78), Vector2(30, -70), Vector2(27, -122), Vector2(30, -70), Vector2(30, -60), Vector2(33, -78)]
var boss_whip_frames: Array[Texture2D] = []
var boss_leap_new_frames: Array[Texture2D] = []
var landing_time := 0.0
const BOSS_TRAIL_STATES := ["leap_rise", "leap_dive", "backhop", "vault", "opening_retreat", "hover_rise", "hover_fall", "sky_fall"]
var battle_bgm = preload("res://scripts/bgm.gd").new()
var hit_fx = preload("res://scripts/hit_spark.gd").new()
var bloom = BLOOM.new()
var cotton = preload("res://scripts/cotton_burst.gd").new()
var juice = preload("res://scripts/impact_juice.gd").new()
var fx_layer = FX_LAYER.new()
# She is painted on her own layer, where her skirt, sleeves and hair trail and sway.
var boss_layer = preload("res://scripts/cloth_layer.gd").new()
var boss_drawing: Array = []
# Xiaoyu's drawn moves: 128 x 96 frames, foot anchor (64, 88), facing right.
# Shift on the ground is a dodge roll; L whirls the open umbrella around her.
# Eight drawn key poses each: roll, spin, jump, hurt, slash_a/b/c, plunge, charge, glide.
# Frame 0 of every move is her neutral stance; the game holds the strong poses longer than the passing ones.
const MOVE_FRAME_SIZE := Vector2(128, 128)
const MOVE_FOOT := Vector2(64, 120)
const MOVE_NAMES := ["roll", "spin", "jump", "hurt", "slash_a", "slash_b", "slash_c", "plunge", "charge", "glide", "idle", "turn", "run", "walk"]
const COMBO_SLASHES := ["slash_a", "slash_b", "slash_c"]
const ATTACK_TIME := 0.31
const COMBO_WINDOW := 0.45
const HURT_TIME := 0.45
const DEFEAT_FALL_TIME := 0.6
const LAND_TIME := 0.22
const GLIDE_FALL_SPEED := 70.0
const PLUNGE_SPEED := 520.0
const PLUNGE_REACH := 56.0
const PLUNGE_LAND_TIME := 0.22
const CHARGE_READY := 0.4
const HEAVY_TIME := 0.32
const HEAVY_REACH := 120.0
var moves: Dictionary = {}
var combo_step := 0
var combo_timer := 0.0
var hurt_time := 0.0
var defeat_time := 0.0
var land_time := 0.0
var airborne := false
var gliding := false
var glide_time := 0.0
var plunging := false
var plunge_time := 0.0
var plunge_hit := false
var plunge_land := 0.0
var charge_hold := 0.0
var heavy_time := 0.0
var heavy_hit := false
# Feel: a short hop when jump is let go early, presses remembered for a moment,
# and drawings of their own for standing and turning.
const JUMP_SPEED := 355.0
const JUMP_CUT := 0.4
const INPUT_BUFFER := 0.12
const TURN_TIME := 0.22
const IDLE_FRAME_RATE := 3.2
# A finished slash lingers on its last drawing before she straightens up.
const SETTLE_TIME := 0.16
# Walking on for a moment breaks into a run.
const RUN_AFTER := 0.35
const RUN_PACE := 1.5
const RUN_FRAME_DISTANCE := 13.5
const WALK_FRAME_DISTANCE := 7.0
const MoveEffects := preload("res://scripts/move_effects.gd")
const SKID_TIME := 0.18
const SKID_SPEED := 110.0
var slash_settle := 0.0
var settled_slash := "slash_a"
var was_attacking := false
var walk_streak := 0.0
var running := false
var run_distance := 0.0
var walk_distance := 0.0
var skid_time := 0.0
const PERFECT_GUARD := 0.2
const FINISHER_REACH := 100.0
const FINISHER_STEP_SPEED := 160.0
var jump_key_down := false
var jump_cut_ready := false
var jump_buffer := 0.0
var attack_buffer := 0.0
var turn_time := 0.0
var shown_facing := 1
var was_walking := false
var idle_clock := 0.0
var move_mirror := false
# The spirit's sky moves: a gust that throws Xiaoyu high, after which the spirit hovers out
# of reach of a standing blow. A fall from the gust must be slowed with the open umbrella.
const SKY_FIRST := 7.0
const SKY_INTERVAL := 15.0
const GUST_WINDUP := 0.85
const GUST_HALF_WIDTH := 58.0
const GUST_LAUNCH := 640.0
const HARD_LANDING_SPEED := 300.0
# Low enough that a jump brings her level with the spirit.
const HOVER_HEIGHT := 92.0
const HOVER_RISE := 0.55
const HOVER_TIME := 5.5
const HOVER_FALL := 0.45
const HOVER_PETAL_EVERY := 0.4
# She hovers on whichever side of the garden Xiaoyu is on.
const HOVER_LEFT_X := 400.0
const HOVER_RIGHT_X := 560.0
const SKY_FALL_GRAVITY := 900.0
const SKY_FALL_RECOVERY := 1.6
var hover_x := HOVER_LEFT_X
var sky_fall_speed := 0.0
var blown := false
var sky_clock := SKY_INTERVAL - SKY_FIRST
var sky_ready := false
var gust_x := 0.0
var gust_blast := 0.0
var hover_petal_clock := 0.0
const ROLL_TIME := 0.48
const ROLL_SPEED := 300.0
const SPIN_TIME := 0.56
const SPIN_COOLDOWN := 1.4
const SPIN_REACH := 78.0
const SPIN_HIT_FROM := 0.12
const SPIN_HIT_UNTIL := 0.44
# Xiaoyu's move frames are kept by name in `moves`.
var rolling := false
var spin_time := 0.0
var spin_cooldown := 0.0
var spin_hit := false
# Squash, afterimages and dust for Xiaoyu; squash, lean, turns and trails for the spirit.
var motion = preload("res://scripts/actor_motion.gd").new()
var boss_motion = preload("res://scripts/sprite_motion.gd").new()
var shown_boss_state := "rest"
var shown_cast_released := false
var boss_white := 0.0
# Floating damage numbers: {"at": Vector2, "text": String, "age": float, "color": Color}
var popups: Array[Dictionary] = []
var dash_time := 0.0
var dash_cooldown := 0.0
var invincible := 0.0
var dash_invincible := 0.0
var rain_bind_time := 0.0
var reflect_stagger := 0.0
var whip_followup_pending := false
var knockback_time := 0.0
var knockback_velocity := 0.0
var battle_elapsed := 0.0
var boss_time := 0.0
var boss_state := "rest"
var boss_walk_distance := 0.0
var boss_is_walking := false
var last_attack := ""
var branch_mode := ""
var vines: Array = []
var current_vine
var boss_air_y := 0.0
var boss_target_x := 0.0
var boss_apex_x := 0.0
var boss_takeoff_x := 0.0
var opening_goal_x := 0.0
var warning_played := false
var cast_released := false
var ultimate_pending := false
var hit_streak := 0
var last_hit_at := -10.0
var reaction_cooldown := 0.0
var recovery_duration := 0.36
var open_window_time := 0.0
var boss_knockback_time := 0.0
var boss_knockback_velocity := 0.0
var boss_flash := 0.0
var girl_flash := 0.0
var impact_pause := 0.0
var boss_spark := 0.0
var girl_spark := 0.0
var boss_spark_position := Vector2.ZERO
var girl_spark_position := Vector2.ZERO
var shake_time := 0.0
var feedback_clock := 0.0
var reduce_shake := false
var leap_height := 76.0
var leap_rise_duration := 0.31
var leap_dive_duration := 0.31
var shots: Array[Dictionary] = []
var hazard_blossoms: Array[Texture2D] = []
var boss_x := INTRO_WELL_X
var boss_facing := -1
var wind_clock := 0.0
var wind_time := 0.0
var rain_clock := 0.0
var flower_bob := 0.0
var paused := false
var memory := false
var weather = preload("res://scripts/rain_weather.gd").new()
var backdrop: Sprite2D
var ambient_blossoms = preload("res://scripts/wisteria_breeze.gd").new()
var test_mode := false
# The beat after the last blow: the spirit goes down before anyone speaks.
var boss_fall = preload("res://scripts/boss_fall.gd").new()
# The Wisteria Spirit's skill sets: runs of her long whip, low whip and leap.
var skill_sets = preload("res://scripts/boss_sets.gd").new([
	["垂藤", ["long", "long", "low"]],
	["落花", ["air", "low", "long"]],
	["缠枝", ["low", "long", "low"]],
	["风起", ["long", "air", "air"]],
	["水袖", ["low", "air", "long", "long"]],
])

# Checks run with the weighted choice they were written for; a real fight
# draws from the skill sets. A recording can ask for the sets in test mode.
var force_sets := false

func use_sets() -> bool:
	return force_sets or not test_mode

func _ready() -> void:
	add_child(dash_feedback)
	if not test_mode:
		JOURNEY.remember_chapter("res://chapter2.tscn")
		JOURNEY.apply_preferences()
		reduce_shake = bool(JOURNEY.preferences().get_value("settings", "reduce_shake", false))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop = Sprite2D.new()
	backdrop.texture = GARDEN
	backdrop.centered = false
	backdrop.scale = Vector2(960.0 / GARDEN.get_width(), 540.0 / GARDEN.get_height())
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.z_index = -1
	var wind_material := ShaderMaterial.new()
	wind_material.shader = preload("res://assets/chapter2/wisteria/breeze.gdshader")
	backdrop.material = wind_material
	add_child(backdrop)
	ambient_blossoms.z_index = -1
	add_child(ambient_blossoms)
	weather.reset(Vector2(960, 540))
	walk.setup_audio(self)
	combat_sounds.setup(self)
	battle_bgm.setup(self, "res://assets/audio/music/peach_battle.mp3", -8.0)
	boss_layer.painter = draw_boss
	add_child(boss_layer)
	fx_layer.painter = draw_fx
	add_child(fx_layer)
	dialogue_box.mount(self)
	# Chapter Two follows the silk-umbrella lesson; direct chapter launches need it too.
	silk_guard.setup(true)
	inventory.mount(self)
	WishTrail.attach(self, 2)
	for i in 6:
		var pose_texture: Texture2D = load("res://assets/chapter1/pixel/girl/pose_%d.png" % i)
		girl.append(pose_texture)
		girl_flash_frames.append(make_flash_texture(pose_texture.get_image()))
	# Idle and motion now use the same native pixel scale; never resize between poses.
	var idle_image := FLOWER.get_image()
	idle_image.convert(Image.FORMAT_RGBA8)
	boss_idle_frame = ImageTexture.create_from_image(idle_image)
	boss_idle_flash_frame = make_flash_texture(idle_image, BOSS_FLASH_BLEND)
	boss_held_hit_frame = boss_idle_frame
	boss_held_hit_flash_frame = boss_idle_flash_frame
	for frame in 6:
		boss_well_frames.append(load("res://assets/chapter2/wisteria/encounter/well-%02d.png" % frame))
	for frame in 4:
		var dance_texture: Texture2D = load("res://assets/chapter2/wisteria/dance/dance-%02d.png" % frame)
		boss_dance_frames.append(dance_texture)
		boss_dance_flash_frames.append(make_flash_texture(dance_texture.get_image(), BOSS_FLASH_BLEND))
	for frame in 4:
		var walk_texture: Texture2D = load("res://assets/chapter2/wisteria/single_hand/walk-%02d.png" % frame)
		boss_walk_frames.append(walk_texture)
		boss_walk_flash_frames.append(make_flash_texture(walk_texture.get_image(), BOSS_FLASH_BLEND))
	for frame in 6:
		var cast_texture: Texture2D = load("res://assets/chapter2/wisteria/single_hand/cast-%02d.png" % frame)
		boss_cast_frames.append(cast_texture)
		boss_cast_flash_frames.append(make_flash_texture(cast_texture.get_image(), BOSS_FLASH_BLEND))
	for frame in 4:
		var leap_texture: Texture2D = load("res://assets/chapter2/wisteria/single_hand/leap-%02d.png" % frame)
		boss_leap_frames.append(leap_texture)
		boss_leap_flash_frames.append(make_flash_texture(leap_texture.get_image(), BOSS_FLASH_BLEND))
	for frame in 6:
		var reaction_texture: Texture2D = load("res://assets/chapter2/wisteria/reaction/reaction-%02d.png" % frame)
		boss_reaction_frames.append(reaction_texture)
		boss_reaction_flash_frames.append(make_flash_texture(reaction_texture.get_image(), BOSS_FLASH_BLEND))
	for move: String in MOVE_NAMES:
		var frames: Array[Texture2D] = []
		for frame in 8:
			frames.append(load("res://assets/chapter1/pixel/girl/%s/%s_%02d.png" % [move, move, frame]))
		moves[move] = frames
	for frame in 8:
		boss_whip_frames.append(load("res://assets/chapter2/wisteria/whip/whip-%02d.png" % frame))
		boss_leap_new_frames.append(load("res://assets/chapter2/wisteria/leap/leap-%02d.png" % frame))
	for frame in 8:
		var stride_texture: Texture2D = load("res://assets/chapter2/wisteria/walk/walk-%02d.png" % frame)
		boss_stride_frames.append(stride_texture)
		boss_stride_flash_frames.append(make_flash_texture(stride_texture.get_image(), BOSS_FLASH_BLEND))
	umbrella = load("res://assets/chapter1/pixel/girl/umbrella.png")
	for tint in 3:
		hazard_blossoms.append(make_hazard_blossom(tint))
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) == OK:
		memory = cfg.get_value("story", "hibiscus", false)
	if not test_mode:
		memory = memory or "res://chapter2.tscn" in JOURNEY.completed_chapters()

func make_flash_texture(source: Image, blend: float = 1.0) -> Texture2D:
	var image := source.duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	for py in image.get_height():
		for px in image.get_width():
			var color := image.get_pixel(px, py)
			image.set_pixel(px, py, Color(lerpf(color.r, 1.0, blend), lerpf(color.g, 1.0, blend), lerpf(color.b, 1.0, blend), color.a))
	return ImageTexture.create_from_image(image)

func _exit_tree() -> void:
	get_viewport().canvas_transform = Transform2D.IDENTITY

func make_hazard_blossom(tint: int) -> Texture2D:
	# Detached pea-shaped wisteria flowers, with a dark silhouette and bright lip.
	var rows: Array[String] = [
		".............", ".....dd......", "...ddhhdd....", "..dphhhhpd...",
		"..dpphhppd...", "...dppppd....", "....dgcdd....",
		"...dphhpd....", "...dpppppd...", "....dpppd....",
		".....dpd.....", "......d......", "............."
	]
	var palettes := [
		[Color("36243f"), Color("af88d4"), Color("dfc4f1")],
		[Color("3c294c"), Color("bca0e0"), Color("ead4f2")],
		[Color("392543"), Color("9771c0"), Color("d5b7ea")]
	]
	var palette: Array = palettes[tint]
	var image := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	for py in rows.size():
		for px in 13:
			var mark: String = rows[py].substr(px, 1)
			var color := Color.TRANSPARENT
			match mark:
				"d": color = palette[0]
				"p": color = palette[1]
				"h": color = palette[2]
				"c": color = Color("f1c8a0")
				"g": color = Color("fff0c5")
			image.set_pixel(px, py, color)
	return ImageTexture.create_from_image(image)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_SPACE and not event.echo:
		jump_key_down = event.pressed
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
	if key == KEY_F6:
		reduce_shake = not reduce_shake
		if not test_mode:
			JOURNEY.set_preference("reduce_shake", reduce_shake)
		return
	if phase in ["settling", "leaving"]:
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
				next_line()
		return
	if phase == "failed":
		if key == KEY_R:
			get_tree().reload_current_scene()
		return
	if key == KEY_N and phase == "peace":
		enter_next_chapter()
		return
	if rain_bind_time > 0.0:
		return
	if spin_time > 0.0:
		return
	if key == KEY_L and spin_cooldown <= 0.0 and on_ground() and dash_time <= 0.0 and not silk_guard.active() and phase in ["battle", "explore", "peace"] and Wishes.has("spin", self):
		silk_guard.interrupt_close()
		spin_time = SPIN_TIME
		spin_cooldown = SPIN_COOLDOWN
		spin_hit = false
		attack_time = 0.0
		walk.stop_audio()
		combat_sounds.play("umbrella_open")
		motion.kick(Vector2(0.9, 1.1))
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
	if key in [KEY_SPACE, KEY_SHIFT]:
		silk_guard.interrupt_close()
	if key == KEY_E and absf(x - boss_x) < 115.0 and phase == "peace":
		start_lines(["Wisteria Spirit: Do the blossoms look lovely today?", "Xiaoyu: Very lovely.", "Wisteria Spirit: Good. Next time you come, I'll look up."], "peace")
		return
	if key == KEY_SPACE:
		if on_ground():
			start_jump()
		else:
			# Pressed just before landing: jump again the moment she touches down.
			jump_buffer = INPUT_BUFFER
	if key == KEY_SHIFT and dash_cooldown <= 0.0:
		# On the ground she rolls: a little slower and longer than the air dash, untouchable throughout.
		rolling = on_ground()
		if hit_this_swing:
			# A slash that has landed can be cut short by a roll.
			attack_time = 0.0
		dash_time = ROLL_TIME if rolling else 0.18
		dash_cooldown = 0.9
		dash_invincible = ROLL_TIME + 0.1 if rolling else 0.35
	if key == KEY_J and y < ground_below() - 24.0 and not plunging and phase in ["battle", "explore", "peace"]:
		# In the air the umbrella turns point-down and she drops on it.
		silk_guard.interrupt_close()
		plunging = true
		plunge_time = 0.0
		plunge_hit = false
		gliding = false
		attack_time = 0.0
		dash_time = 0.0
		vy = PLUNGE_SPEED
		combat_sounds.play("umbrella_swing")
		return
	if key == KEY_J and heavy_time <= 0.0 and not plunging and phase in ["battle", "explore", "peace"]:
		if attack_cooldown <= 0.0:
			start_attack()
		else:
			# Pressed a touch early: swing as soon as the last slash allows.
			attack_buffer = INPUT_BUFFER

func start_jump() -> void:
	vy = -JUMP_SPEED
	jump_cut_ready = true
	jump_buffer = 0.0
	if hit_this_swing:
		attack_time = 0.0
	motion.kick(Vector2(0.86, 1.18))

func start_attack() -> void:
	silk_guard.interrupt_close()
	# Presses in quick succession walk through a three-slash combo: a level slash, a rising
	# slash that reaches higher, and a finishing chop that steps in and reaches further.
	combo_step = (combo_step + 1) % COMBO_SLASHES.size() if combo_timer > 0.0 else 0
	combo_timer = ATTACK_TIME + COMBO_WINDOW
	attack_time = 0.31
	attack_cooldown = 0.43
	attack_buffer = 0.0
	attack_up = Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	hit_this_swing = false
	swing_played = false

func meet_wisteria() -> void:
	if phase != "explore":
		return
	dash_time = 0.0
	attack_time = 0.0
	start_lines([
		"Xiaoyu: I think there's someone in the well.",
		"Wisteria Spirit: Shh... Don't wrinkle the water.",
		"Xiaoyu: Is that his reflection?",
		"Wisteria Spirit: He used to come here every day to read poetry.",
		"Xiaoyu: Did you ever speak to him?",
		"Wisteria Spirit: No. I kept waiting for the blossoms to look a little lovelier.",
		"Xiaoyu: But he isn't coming back, is he?",
		"Wisteria Spirit: Just a little longer. When the water settles, he'll be here.",
	], "battle")

func start_lines(text: Array[String], next: String) -> void:
	silk_guard.cancel()
	walk.advance(0.0, false)
	lines = dialogue_box.merge_lines(text)
	line = 0
	after_lines = next
	phase = "dialogue"
	shots.clear()
	dialogue_box.show_line(lines[0])
	if not test_mode:
		if next == "battle":
			JOURNEY.meet_chapter("res://chapter2.tscn", text)
		elif next == "peace" and grief <= 0:
			JOURNEY.complete_chapter("res://chapter2.tscn", text)

func next_line() -> void:
	line += 1
	if line < lines.size():
		dialogue_box.show_line(lines[line])
	else:
		dialogue_box.hide()
		phase = after_lines
		if phase == "battle":
			begin_battle()
		if phase == "peace":
			memory = true
			var cfg := ConfigFile.new()
			cfg.set_value("story", "hibiscus", true)
			if not test_mode:
				cfg.save(SAVE)

func begin_battle() -> void:
	skill_sets.reset()
	clear_vines()
	rain_bind_time = 0.0
	reflect_stagger = 0.0
	whip_followup_pending = false
	dash_invincible = 0.0
	battle_elapsed = 0.0
	boss_time = 0.0
	boss_walk_distance = 0.0
	boss_is_walking = false
	last_attack = ""
	branch_mode = ""
	open_window_time = 0.0
	boss_state = "opening_retreat"
	boss_air_y = 0.0
	reaction_cooldown = OPENING_GRACE + 0.4
	boss_facing = -1 if x < boss_x else 1
	var away := -boss_facing
	var gap := maxf(0.0, OPENING_SAFE_DISTANCE - absf(x - boss_x))
	opening_goal_x = clampf(boss_x + away * gap, ARENA_LEFT, ARENA_RIGHT)
	if absf(opening_goal_x - x) < OPENING_SAFE_DISTANCE:
		opening_goal_x = clampf(x - away * OPENING_SAFE_DISTANCE, ARENA_LEFT, ARENA_RIGHT)

func _process(delta: float) -> void:
	feather_hud.advance(delta, hp)
	skill_sets.tick(delta)
	if not paused and not inventory.opened:
		ambient_blossoms.advance(delta)
		(backdrop.material as ShaderMaterial).set_shader_parameter("breeze_clock", ambient_blossoms.clock)
	dash_feedback.advance(delta, dash_time > 0.0, Vector2(x, y), facing, girl[3])
	weather.advance(delta)
	battle_bgm.update(phase == "battle", delta, paused or inventory.opened)
	var frozen: bool = paused or inventory.opened
	fx_layer.visible = not frozen
	boss_layer.visible = not inventory.opened
	if not frozen:
		hit_fx.advance(delta)
		bloom.advance(delta)
		cotton.advance(delta)
		juice.advance(delta)
		boss_white = maxf(0.0, boss_white - delta)
		for i in range(popups.size() - 1, -1, -1):
			popups[i].age += delta
			if popups[i].age >= POPUP_TIME:
				popups.remove_at(i)
		var moved: String = motion.advance(delta, Vector2(roundf(x), roundf(y)), facing, not on_ground(), dash_time > 0.0 and not rolling)
		if moved != "":
			cotton.dust(Vector2(x, y), -facing if moved == "dash" else 0.0)
		animate_boss(delta)
	juice.apply(self, reduce_shake)
	if phase == "failed" and not frozen:
		defeat_time += delta
	feedback_clock += delta
	shake_time = maxf(0.0, shake_time - delta)
	var strength := pow(shake_time / HIT_SHAKE_DURATION, 2.0) if not reduce_shake else 0.0
	var offset := Vector2(sin(feedback_clock * 95.0) * 3.0, cos(feedback_clock * 113.0) * 1.7) * strength
	get_viewport().canvas_transform = Transform2D(0.0, offset.round())
	queue_redraw()
	dialogue_box.visible = phase == "dialogue" and not paused and not inventory.opened
	portraits.tick(delta, dialogue_box.visible, true, story_face(), story_face())
	if portraits.on:
		boss_layer.visible = false
	if dialogue_box.visible and dialogue_box.advance_time(delta, Input.is_physical_key_pressed(KEY_CTRL)):
		next_line()

func _physics_process(delta: float) -> void:
	if paused or phase == "leaving" or inventory.opened:
		queue_redraw()
		walk.stop_audio()
		combat_sounds.stop_all()
		return
	silk_guard.advance(delta, phase in ["explore", "battle", "peace"])
	if impact_pause > 0.0:
		impact_pause = maxf(0.0, impact_pause - delta)
		queue_redraw()
		return
	boss_flash = maxf(0.0, boss_flash - delta)
	girl_flash = maxf(0.0, girl_flash - delta)
	boss_spark = maxf(0.0, boss_spark - delta)
	girl_spark = maxf(0.0, girl_spark - delta)
	flower_bob += delta
	rain_bind_time = maxf(0.0, rain_bind_time - delta)
	dash_invincible = maxf(0.0, dash_invincible - delta)
	if well_encounter_active():
		encounter_clock = fmod(encounter_clock + delta, WELL_CYCLE)
	if phase == "settling":
		settle_time += delta
		# The last umbrella strike may land in midair. Let Xiaoyu finish the fall
		# and step clear before the dialogue freezes her pose.
		vy = minf(vy + PLAYER_GRAVITY * delta, PLAYER_FALL_SPEED)
		y = minf(FLOOR, y + vy * delta)
		if y >= FLOOR:
			vy = 0.0
		var step_from := x
		x = move_toward(x, settle_player_x, SETTLE_REPOSITION_SPEED * delta)
		walk.advance(x - step_from, y >= FLOOR)
		facing = 1 if x < boss_x else -1
		boss_facing = -1 if x < boss_x else 1
		if settle_time >= SETTLE_DURATION and y >= FLOOR and absf(x - settle_player_x) <= 1.0:
			if not boss_fall.busy():
				settled_talk()
		queue_redraw()
		return
	var previous_x := x
	if phase not in ["dialogue", "failed"]:
		if rain_bind_time > 0.0:
			walk.stop_audio()
		elif knockback_time > 0.0:
			x = clampf(x + knockback_velocity * delta, 32.0, 925.0)
			knockback_time = maxf(0.0, knockback_time - delta)
		else:
			var direction := int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
			if silk_guard.active():
				direction = 0
				facing = silk_guard.facing
			elif spin_time > 0.0 or heavy_time > 0.0 or plunge_land > 0.0:
				direction = 0
			elif rolling and dash_time > 0.0:
				# A roll is committed to the way she was facing.
				direction = facing
			elif direction != 0:
				silk_guard.interrupt_close()
			if direction != 0:
				facing = direction
			var dash_speed := ROLL_SPEED if rolling else 410.0
			var walk_speed := WALK_SPEED * (0.4 if charge_hold > 0.08 else (RUN_PACE if running else 1.0))
			x = clampf(x + direction * (dash_speed if dash_time > 0 else walk_speed) * delta, 32.0, 925.0)
			if heavy_time > HEAVY_TIME - 0.12:
				# The heavy thrust carries her forward.
				x = clampf(x + facing * 150.0 * delta, 32.0, 925.0)
			if attack_time > ATTACK_TIME - 0.1 and combo_step == 2 and not attack_up:
				# The finishing chop steps in.
				x = clampf(x + facing * FINISHER_STEP_SPEED * delta, 32.0, 925.0)
		# Letting go of jump on the way up cuts the rise short: a tap is a hop.
		if jump_cut_ready and vy < 0.0 and not jump_key_down:
			vy *= JUMP_CUT
			jump_cut_ready = false
		if vy >= 0.0:
			jump_cut_ready = false
		vy = minf(vy + PLAYER_GRAVITY * delta, PLAYER_FALL_SPEED)
		# Holding jump while falling opens the umbrella and slows the fall.
		gliding = false
		if gliding:
			vy = minf(vy, GLIDE_FALL_SPEED)
			glide_time += delta
		else:
			glide_time = 0.0
		if plunging:
			vy = PLUNGE_SPEED
			plunge_time += delta
		var surface := ground_below()
		var fall_speed := vy
		y += vy * delta
		if vy >= 0.0 and y >= surface:
			y = surface
			vy = 0.0
		y = minf(y, FLOOR)
		if airborne and y >= surface and vy == 0.0:
			var came_down_hard: bool = blown and not gliding and fall_speed > HARD_LANDING_SPEED
			blown = false
			if plunging:
				plunging = false
				plunge_land = PLUNGE_LAND_TIME
				cotton.dust(Vector2(x - 8.0, y), -1.0)
				cotton.dust(Vector2(x + 8.0, y), 1.0)
				motion.kick(Vector2(1.2, 0.82))
				combat_sounds.play("umbrella_block")
			elif came_down_hard:
				hard_landing()
			else:
				land_time = LAND_TIME
				motion.kick(Vector2(1.16, 0.84))
		airborne = not on_ground()
		jump_buffer = maxf(0.0, jump_buffer - delta)
		attack_buffer = maxf(0.0, attack_buffer - delta)
		var free_to_act: bool = phase in ["battle", "explore", "peace"] and knockback_time <= 0.0 and spin_time <= 0.0 and heavy_time <= 0.0 and not silk_guard.active()
		if jump_buffer > 0.0 and not airborne and free_to_act:
			start_jump()
		if attack_buffer > 0.0 and attack_cooldown <= 0.0 and not plunging and free_to_act:
			start_attack()
		# Turning round and stopping short are moves of their own, not instant cuts.
		var plain: bool = not airborne and attack_time <= 0.0 and dash_time <= 0.0 and free_to_act and plunge_land <= 0.0 and charge_hold <= 0.0
		if facing != shown_facing:
			shown_facing = facing
			if plain:
				turn_time = TURN_TIME
		var walking_now: bool = plain and absf(x - previous_x) > 0.5
		# Walk on for a moment and she breaks into a run; stopping from a run is a skid.
		walk_streak = walk_streak + delta if walking_now and turn_time <= 0.0 else 0.0
		var was_running := running
		running = walk_streak >= RUN_AFTER
		if running:
			run_distance += absf(x - previous_x)
		elif walking_now:
			walk_distance += absf(x - previous_x)
		elif was_running and plain:
			skid_time = SKID_TIME
			cotton.dust(Vector2(x + facing * 10.0, FLOOR), float(facing))
		if skid_time > 0.0 and plain and not walking_now:
			x = clampf(x + facing * SKID_SPEED * skid_time / SKID_TIME * delta, 32.0, 925.0)
			skid_time = maxf(0.0, skid_time - delta)
		else:
			skid_time = 0.0
		var attacking := attack_time > 0.0
		if was_attacking and not attacking and not airborne:
			slash_settle = SETTLE_TIME
			settled_slash = "slash_b" if attack_up else COMBO_SLASHES[combo_step]
		was_attacking = attacking
		slash_settle = maxf(0.0, slash_settle - delta) if plain and not walking_now else 0.0
		was_walking = walking_now
		if walking_now:
			idle_clock = 0.0
		else:
			idle_clock += delta
		turn_time = maxf(0.0, turn_time - delta)
		# Keep holding J after a swing to coil up; letting go releases a heavy thrust.
		var holding_strike: bool = Input.is_physical_key_pressed(KEY_J) and not airborne and attack_time <= 0.0 and heavy_time <= 0.0 and spin_time <= 0.0 and dash_time <= 0.0 and plunge_land <= 0.0 and not silk_guard.active() and phase in ["battle", "explore", "peace"] and Wishes.has("charge", self)
		if holding_strike:
			charge_hold += delta
		else:
			if charge_hold >= CHARGE_READY and not airborne and not Input.is_physical_key_pressed(KEY_J) and knockback_time <= 0.0:
				heavy_time = HEAVY_TIME
				heavy_hit = false
				combat_sounds.play("umbrella_swing")
				motion.kick(Vector2(1.18, 0.88))
			charge_hold = 0.0
	if phase == "peace" and grief <= 0 and x >= RIGHT_EXIT_X and (Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT) or (dash_time > 0 and facing > 0)):
		enter_next_chapter()
		return
	if phase == "explore" and absf(x - boss_x) < INTRO_TRIGGER_DISTANCE and y >= FLOOR - 1.0:
		facing = 1 if x < boss_x else -1
		meet_wisteria()
		queue_redraw()
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	if attack_time > 0.0 and attack_time <= 0.25 and not swing_played:
		swing_played = true
		combat_sounds.play("umbrella_swing")
	var dash_active := dash_time > 0.0
	dash_time = maxf(0.0, dash_time - delta)
	if dash_time <= 0.0 or not on_ground():
		rolling = false
	spin_time = maxf(0.0, spin_time - delta)
	combo_timer = maxf(0.0, combo_timer - delta)
	hurt_time = maxf(0.0, hurt_time - delta)
	land_time = maxf(0.0, land_time - delta)
	plunge_land = maxf(0.0, plunge_land - delta)
	heavy_time = maxf(0.0, heavy_time - delta)
	spin_cooldown = maxf(0.0, spin_cooldown - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	invincible = maxf(0.0, invincible - delta)
	walk.advance(x - previous_x, on_ground() and attack_time <= 0.0 and dash_time <= 0.0 and spin_time <= 0.0)
	if phase == "battle" and battle_elapsed >= OPENING_GRACE:
		sky_clock += delta
		if sky_clock >= SKY_INTERVAL:
			sky_clock = 0.0
			sky_ready = true
		gust_blast = maxf(0.0, gust_blast - delta)
		# The plunging umbrella strikes whatever is under it, then she bounces clear.
		if (plunging or plunge_land > PLUNGE_LAND_TIME - 0.05) and not plunge_hit and absf(x - boss_x) < PLUNGE_REACH and y > FLOOR + boss_air_y - 150.0:
			plunge_hit = true
			# A clean bounce off her gives the dash back, to keep the pressure on.
			dash_cooldown = 0.0
			invincible = maxf(invincible, 0.35)
			if plunging:
				plunging = false
				vy = -300.0
			apply_boss_hit()
			if phase != "battle":
				queue_redraw()
				return
		# The heavy thrust reaches further and bites twice as deep.
		var thrust_for := HEAVY_TIME - heavy_time
		if heavy_time > 0.0 and not heavy_hit and thrust_for >= 0.06 and thrust_for <= 0.2 and (boss_x - x) * facing > 0.0 and absf(x - boss_x) < HEAVY_REACH and (boss_air_y > -40.0 or level_with_boss()):
			heavy_hit = true
			if grief > 1:
				grief -= 1
				popups.append({"at": Vector2(boss_x + randf_range(-18.0, 18.0), FLOOR - 172.0 + boss_air_y), "text": "-1", "age": 0.0})
			apply_boss_hit()
			if phase != "battle":
				queue_redraw()
				return
	if phase == "battle":
		# The whirling canopy strikes once, on whichever side she stands.
		var spun := SPIN_TIME - spin_time
		if spin_time > 0.0 and not spin_hit and spun >= SPIN_HIT_FROM and spun <= SPIN_HIT_UNTIL and battle_elapsed >= OPENING_GRACE and absf(x - boss_x) < SPIN_REACH and (boss_air_y > -60.0 or level_with_boss()):
			spin_hit = true
			apply_boss_hit()
			if phase != "battle":
				queue_redraw()
				return
		# A landed umbrella hit cancels the pending attack before its hitbox runs.
		# The second slash of the combo rises and the third steps in, so each reaches differently.
		var slash_reach := 58.0 if attack_up else (FINISHER_REACH if combo_step == 2 else 85.0)
		var slash_ceiling := -105.0 if attack_up or combo_step == 1 else -35.0
		if attack_time > 0.09 and attack_time < 0.25 and not hit_this_swing and battle_elapsed >= OPENING_GRACE and (boss_x - x) * facing > 0 and absf(x - boss_x) < slash_reach and ((boss_air_y > slash_ceiling and y > FLOOR - 100.0) or level_with_boss()):
			apply_boss_hit()
			if combo_step == 2 and not attack_up:
				# The finisher lands heavier.
				impact_pause = HIT_PAUSE * 1.7
				juice.punch(boss_spark_position, 1.2, false)
		if phase != "battle":
			queue_redraw()
			return
		update_boss(delta)
		if not dash_active and boss_air_y > -55.0 and y > FLOOR - 95.0 and absf(x - boss_x) < BODY_SEPARATION:
			if boss_state in ["rest", "whip_release", "leap_dive", "vault"] and battle_elapsed >= OPENING_GRACE and invincible <= 0.0 and absf(x - boss_x) < BODY_CONTACT_RADIUS:
				damage_player(false)
			x = clampf(boss_x - BODY_SEPARATION if x <= boss_x else boss_x + BODY_SEPARATION, 32.0, 925.0)
	queue_redraw()

# What is said once the water is still.
func settled_talk() -> void:
	if phase != "settling":
		return
	walk.advance(0.0, false)
	start_lines([
		"Wisteria Spirit: The water's stirred... This time, I can't make him stay.",
		"Xiaoyu: What did you want to tell him?",
		"Wisteria Spirit: Please come again tomorrow night.",
		"Wisteria Spirit: But I always stayed behind the tree.",
		"Xiaoyu: I can sit with you for a while.",
		"Wisteria Spirit: ...What's your name?",
		"Xiaoyu: Xiaoyu.",
		"Wisteria Spirit: Take care on the road, Xiaoyu.",
	], "peace")

func enter_next_chapter() -> void:
	if phase == "leaving" or grief > 0:
		return
	phase = "leaving"
	silk_guard.cancel()
	walk.stop_audio()
	combat_sounds.stop_all()
	var error: Error = preload("res://scripts/interlude.gd").go(get_tree(), 3, _chapter_transition_failed) if use_sets() else TRANSITION.start(get_tree(), NEXT_CHAPTER, _chapter_transition_failed)
	if error != OK:
		_chapter_transition_failed(error)

func _chapter_transition_failed(error: Error) -> void:
	phase = "peace"
	push_warning("Chapter transition failed: %s" % error)

func apply_boss_hit(reflected: bool = false) -> void:
	hit_this_swing = true
	var from_sky: bool = boss_state in ["hover", "hover_rise", "hover_fall", "sky_fall"]
	var armored: bool = not reflected and (boss_state == "blossom_cast" or (reflect_stagger <= 0.0 and branch_mode == "close" and is_instance_valid(current_vine) and current_vine.stage in [current_vine.Stage.WARNING, current_vine.Stage.EXTENDING, current_vine.Stage.HOLDING]))
	boss_held_hit_frame = current_boss_pose()
	boss_held_hit_flash_frame = flash_frame_for_boss_pose(boss_held_hit_frame)
	boss_held_hit_animated = boss_state != "rest" or boss_is_walking
	boss_is_walking = false
	# An interrupted spell retracts immediately and can no longer hit Xiaoyu.
	if not armored:
		whip_followup_pending = false
		for vine in vines:
			if is_instance_valid(vine):
				vine.interrupt()
	warning_played = false
	combat_sounds.stop("silk_charge")
	var grief_before: int = grief
	grief -= 1
	if grief_before > SECOND_PHASE_HALF and grief <= SECOND_PHASE_HALF:
		ultimate_pending = true
	combat_sounds.play("umbrella_hit")
	boss_flash = BOSS_HIT_FLASH
	boss_spark = HIT_SPARK_DURATION
	boss_spark_position = umbrella_hit_position() if attack_time > 0.0 and not silk_guard.active() else silk_guard.center(Vector2(x, y))
	impact_pause = HIT_PAUSE
	shake_time = HIT_SHAKE_DURATION
	var final_blow := grief <= 0
	boss_white = BOSS_WHITE_TIME
	# The struck drawing already leans back; the spring only adds a small jolt.
	boss_motion.recoil(0.7 if final_blow else 0.45)
	boss_motion.flick(Vector2(facing * 80.0, -20.0))
	popups.append({"at": Vector2(boss_x + randf_range(-18.0, 18.0), FLOOR - 150.0 + boss_air_y), "text": "-1", "age": 0.0})
	hit_fx.burst(boss_spark_position, facing, final_blow)
	bloom.burst(boss_spark_position, WISTERIA, 30 if final_blow else 12, 340.0, Vector2(facing, -0.5))
	cotton.burst(boss_spark_position + Vector2(facing * 10.0, 0.0), 50.0 if final_blow else 30.0, WISTERIA_PUFF)
	juice.punch(boss_spark_position, 1.4 if final_blow else 0.8, false)
	if not armored and (not from_sky or grief <= 0):
		boss_air_y = 0.0
	if from_sky and grief > 0 and not reflected:
		boss_state = "sky_fall"
		boss_time = 0.0
		sky_fall_speed = -150.0
		boss_knockback_time = BOSS_HIT_KNOCKBACK_TIME
		boss_knockback_velocity = BOSS_HIT_KNOCKBACK_SPEED * 0.5 * (1.0 if boss_x >= x else -1.0)
		return
	if grief <= 0:
		clear_vines()
		if not test_mode:
			JOURNEY.complete_chapter("res://chapter2.tscn")
		phase = "settling"
		settle_time = 0.0
		if use_sets():
			if not boss_fall.is_inside_tree():
				add_child(boss_fall)
			boss_fall.start(Vector2(boss_x, FLOOR - 62.0), boss_x - x, Color("d9b3e6"), settled_talk)
		var preferred_side := -1.0 if x <= boss_x else 1.0
		settle_player_x = boss_x + preferred_side * SETTLE_PLAYER_GAP
		if settle_player_x < 32.0 or settle_player_x > 925.0:
			settle_player_x = boss_x - preferred_side * SETTLE_PLAYER_GAP
		settle_player_x = clampf(settle_player_x, 32.0, 925.0)
		boss_state = "rest"
		boss_time = 0.0
		boss_facing = -1 if x < boss_x else 1
		attack_time = 0.0
		attack_up = false
		dash_time = 0.0
		knockback_time = 0.0
		silk_guard.cancel()
		walk.advance(0.0, false)
		warning_played = false
		cast_released = false
		open_window_time = 0.0
		boss_knockback_time = 0.0
		reflect_stagger = 0.0
		rain_bind_time = 0.0
		shots.clear()
		wind_time = 0.0
		(backdrop.material as ShaderMaterial).set_shader_parameter("gust", 0.0)
		walk.stop_audio()
		return
	if grief_before > SECOND_PHASE_HALF and grief <= SECOND_PHASE_HALF:
		ultimate_pending = true
	if reflected:
		reflect_stagger = REFLECT_STAGGER
		boss_state = "ouch"
		branch_mode = ""
		boss_time = 0.0
		hit_streak = 0
		boss_knockback_time = 0.0
		open_window_time = 0.0
		boss_spark_position = Vector2(boss_x, FLOOR + boss_air_y - 75.0)
		return
	# Follow-up hits deal damage without triggering a counter or refreshing the
	# guaranteed one-second opening created by a successful umbrella reflection.
	if reflect_stagger > 0.0:
		return
	# The counter has poise: extra hits still hurt, but cannot erase its warning or sweep.
	if armored:
		return
	if battle_elapsed - last_hit_at <= HIT_COMBO_WINDOW:
		hit_streak += 1
	else:
		hit_streak = 1
	last_hit_at = battle_elapsed
	if hit_streak >= CLOSE_COUNTER_HITS and absf(boss_x - x) <= CLOSE_COUNTER_TRIGGER_RANGE:
		hit_streak = 0
		reaction_cooldown = REACTION_COOLDOWN
		boss_knockback_time = 0.0
		boss_facing = -1 if x < boss_x else 1
		clear_vines()
		start_ground_whip("close")
	elif hit_streak >= CLOSE_COUNTER_HITS and reaction_cooldown <= 0.0:
		hit_streak = 0
		reaction_cooldown = REACTION_COOLDOWN
		boss_knockback_time = 0.0
		boss_facing = -1 if x < boss_x else 1
		var room_behind := boss_x - ARENA_LEFT if boss_facing > 0 else ARENA_RIGHT - boss_x
		if room_behind <= 125.0:
			start_boss_escape("vault", clampf(x + boss_facing * 80.0, ARENA_LEFT, ARENA_RIGHT))
		else:
			start_boss_escape("backhop", clampf(boss_x - boss_facing * 120.0, ARENA_LEFT, ARENA_RIGHT))
	else:
		boss_state = "ouch"
		branch_mode = ""
		boss_time = 0.0
		boss_target_x = boss_x
		boss_knockback_time = BOSS_HIT_KNOCKBACK_TIME
		boss_knockback_velocity = BOSS_HIT_KNOCKBACK_SPEED * (1.0 if boss_x >= x else -1.0)

func current_boss_pose() -> Texture2D:
	if boss_state == "ouch":
		return boss_held_hit_frame
	if boss_state == "rest":
		if boss_is_walking:
			return boss_walk_frames[int(boss_walk_distance / BOSS_WALK_FRAME_DISTANCE) % boss_walk_frames.size()]
		return boss_idle_frame
	if boss_state in ["whip_prepare", "whip_release", "leap_whip"]:
		return boss_cast_frames[vine_pose_frame()]
	if boss_state in ["leap_rise", "leap_dive", "backhop", "vault", "opening_retreat"]:
		var frame := 0
		if boss_state == "leap_rise":
			frame = 1
		elif boss_state == "leap_dive":
			frame = 2 if boss_time < leap_dive_duration * 0.75 else 3
		else:
			var duration := 0.8 if boss_state == "opening_retreat" else (BOSS_BACKHOP_DURATION if boss_state == "backhop" else BOSS_VAULT_DURATION)
			frame = mini(int(boss_time / duration * 4.0), 3)
		return boss_leap_frames[frame]
	if boss_state == "blossom_cast":
		return boss_cast_frames[mini(int(boss_time / BLOSSOM_CAST_DURATION * 3.0), 2)]
	return boss_idle_frame

# What to draw: the gameplay pose, or one of the extra reaction drawings where
# the fight would otherwise hold a single frame. Presentation only.
# Which of the eight whip poses the vine's progress calls for.
func boss_whip_frame() -> int:
	if not is_instance_valid(current_vine):
		return 0
	var vine = current_vine
	if vine.stage == vine.Stage.WARNING:
		var wound: float = vine.elapsed / maxf(vine.warning_duration, 0.01)
		return 0 if wound < 0.2 else (1 if wound < 0.45 else (2 if wound < 0.75 else 3))
	if vine.stage == vine.Stage.EXTENDING:
		return 4 if vine.elapsed < vine.warning_duration + vine.extend_duration * 0.5 else 5
	if vine.stage == vine.Stage.HOLDING:
		return 5
	if vine.stage == vine.Stage.RELAXING:
		var relax_at: float = vine.snap_time() + vine.hold_duration
		return 6 if vine.elapsed < relax_at + vine.relax_duration * 0.6 else 7
	return 7 if vine.stage == vine.Stage.RETRACTING else 0

func boss_display_pose() -> Texture2D:
	if phase != "battle":
		return current_boss_pose()
	if boss_state in ["whip_prepare", "whip_release", "leap_whip"]:
		return boss_whip_frames[boss_whip_frame()]
	if boss_state == "blossom_cast":
		return boss_whip_frames[mini(int(boss_time / BLOSSOM_CAST_DURATION * 3.0), 2)]
	if boss_state == "gust_cast":
		return boss_whip_frames[mini(int(boss_time / GUST_WINDUP * 4.0), 3)]
	if boss_state == "hover_rise":
		return boss_leap_new_frames[2 if boss_time < HOVER_RISE * 0.4 else 3]
	if boss_state == "hover":
		return boss_leap_new_frames[4]
	if boss_state == "hover_fall":
		return boss_leap_new_frames[5]
	if boss_state == "sky_fall":
		return boss_reaction_frames[2] if boss_time < 0.25 else boss_reaction_frames[3]
	if boss_state == "leap_rise":
		return boss_leap_new_frames[2 if boss_time < leap_rise_duration * 0.35 else 3]
	if boss_state == "leap_dive":
		return boss_leap_new_frames[5]
	if boss_state in ["backhop", "vault", "opening_retreat"]:
		var hop_for := 0.8 if boss_state == "opening_retreat" else (BOSS_BACKHOP_DURATION if boss_state == "backhop" else BOSS_VAULT_DURATION)
		var hopped := boss_time / hop_for
		return boss_leap_new_frames[2 if hopped < 0.2 else (3 if hopped < 0.55 else (5 if hopped < 0.85 else 6))]
	var ready: Texture2D = boss_reaction_frames[int(flower_bob * READY_FRAME_RATE) % 2]
	if boss_state == "ouch":
		if boss_time < HURT_RECOIL_TIME:
			return boss_reaction_frames[2]
		return boss_reaction_frames[3] if boss_time < HURT_STAGGER_TIME else ready
	if boss_state in ["recover", "rest"] and landing_time > 0.0:
		return boss_leap_new_frames[6]
	if boss_state == "recover":
		return boss_reaction_frames[5] if open_window_time > 0.0 else ready
	if boss_state == "rest":
		return boss_stride_frames[int(boss_walk_distance / STRIDE_FRAME_DISTANCE) % boss_stride_frames.size()] if boss_is_walking else ready
	return current_boss_pose()

func flash_frame_for_boss_pose(pose: Texture2D) -> Texture2D:
	var reaction := boss_reaction_frames.find(pose)
	if reaction >= 0:
		return boss_reaction_flash_frames[reaction]
	var stride := boss_stride_frames.find(pose)
	if stride >= 0:
		return boss_stride_flash_frames[stride]
	var index := boss_walk_frames.find(pose)
	if index >= 0:
		return boss_walk_flash_frames[index]
	index = boss_cast_frames.find(pose)
	if index >= 0:
		return boss_cast_flash_frames[index]
	index = boss_leap_frames.find(pose)
	if index >= 0:
		return boss_leap_flash_frames[index]
	index = boss_dance_frames.find(pose)
	if index >= 0:
		return boss_dance_flash_frames[index]
	return boss_idle_flash_frame

func start_boss_escape(kind: String, target: float) -> void:
	boss_state = kind
	branch_mode = "vault" if kind == "vault" else ""
	boss_time = 0.0
	boss_takeoff_x = boss_x
	boss_target_x = target
	# A corner escape only repositions her. Every attack originates in her hand.

func start_boss_leap() -> void:
	boss_state = "leap_rise"
	branch_mode = "air"
	last_attack = "air"
	boss_time = 0.0
	boss_takeoff_x = boss_x
	boss_facing = -1 if x < boss_x else 1
	leap_height = randf_range(70.0, 96.0)
	leap_rise_duration = randf_range(0.28, 0.38)
	leap_dive_duration = randf_range(0.28, 0.38)
	boss_target_x = clampf(x - boss_facing * WHIP_AIR_STANDOFF + randf_range(-22.0, 22.0), ARENA_LEFT, ARENA_RIGHT)
	boss_target_x = clampf(boss_target_x, boss_x - 215.0, boss_x + 215.0)
	boss_apex_x = lerpf(boss_takeoff_x, boss_target_x, WHIP_AIR_TRAVEL_FRACTION)
	# Commit once to the player's body and the planned apex palm. No homing in flight.
	var apex_hand := Vector2(boss_apex_x + boss_facing * VINE_STAFF_LONG_OFFSET.x, FLOOR - leap_height + VINE_STAFF_LONG_OFFSET.y)
	spawn_vine(VINE_ORIGIN_STAFF, WHIP_AIR_REACH, Vector2(x, y - 35.0), VINE_STAFF_AIR_OFFSET, apex_hand)

func start_ground_whip(kind: String) -> void:
	whip_followup_pending = kind == "long"
	boss_state = "whip_prepare"
	branch_mode = kind
	last_attack = kind
	boss_time = 0.0
	boss_facing = -1 if x < boss_x else 1
	warning_played = false
	var reach := WHIP_LOW_REACH if kind == "low" else WHIP_LONG_REACH
	if kind == "close":
		reach = CLOSE_COUNTER_REACH
	var target := Vector2(x, FLOOR - 6.0 if kind == "low" else y - 35.0)
	spawn_vine(VINE_ORIGIN_STAFF, reach, target, CAST_HAND_OFFSETS[0])
	if kind == "low":
		current_vine.ground_sweep = true
		current_vine.tip_contact.disconnect(_on_vine_tip_contact)
		current_vine.tip_contact.connect(_on_vine_tip_contact.bind(true))
		current_vine.max_length = WHIP_LOW_REACH
		current_vine.direction = Vector2(boss_facing * 0.45, 0.89).normalized()
		current_vine.warning_duration = 0.4
	if kind == "long":
		current_vine.relax_duration = 0.12
		current_vine.retract_duration = 0.12
	if kind == "close":
		current_vine.warning_duration = CLOSE_COUNTER_WINDUP

func spawn_vine(mode: int, reach: float, target: Vector2, staff_offset: Vector2, planned_release: Vector2 = Vector2(INF, INF)) -> void:
	var marker: Marker2D = $VineOrigin
	marker.position = Vector2(boss_x + boss_facing * staff_offset.x, FLOOR + boss_air_y + staff_offset.y)
	var vine: Variant = VINE_SCENE.instantiate()
	vine.origin_mode = mode
	vine.max_length = reach
	var release_origin := Vector2(boss_x + boss_facing * VINE_STAFF_LONG_OFFSET.x, FLOOR + boss_air_y + VINE_STAFF_LONG_OFFSET.y)
	if not is_inf(planned_release.x):
		release_origin = planned_release
	if mode == VINE_ORIGIN_STAFF:
		# Pick the length once, before motion: reaching past the locked target never stretches a segment.
		vine.max_length = minf(reach, maxf(80.0, release_origin.distance_to(target) * (1.0 + vine.overshoot_ratio)))
	add_child(vine)
	vine.begin(marker.global_position, target, boss_facing, FLOOR)
	if mode == VINE_ORIGIN_STAFF:
		vine.hand_marker = marker
		vine.direction = (target - release_origin).normalized()
	vine.tip_contact.connect(_on_vine_tip_contact)
	vine.cracked.connect(_on_vine_crack)
	vines.append(vine)
	current_vine = vine

func _on_vine_tip_contact(source: Vector2, ground_sweep: bool = false) -> void:
	if phase == "battle" and invincible <= 0.0:
		damage_player(false, source, ground_sweep)

func _on_vine_crack() -> void:
	combat_sounds.play("silk_shot")
	impact_pause = maxf(impact_pause, VINE_CRACK_PAUSE)

func vine_pose_frame() -> int:
	if is_instance_valid(current_vine):
		if current_vine.ground_sweep:
			return 0 if current_vine.stage in [current_vine.Stage.WARNING, current_vine.Stage.RETRACTING, VINE_STAGE_DONE] else 5
		if current_vine.stage == current_vine.Stage.WARNING:
			if current_vine.elapsed < current_vine.warning_duration * 0.25:
				return 0
			if current_vine.elapsed < current_vine.warning_duration * 0.55:
				return 1
			return 2
		if current_vine.stage == current_vine.Stage.EXTENDING:
			return 3 if current_vine.elapsed < current_vine.warning_duration + current_vine.extend_duration * 0.6 else 4
		if current_vine.stage == current_vine.Stage.HOLDING:
			return 4
		if current_vine.stage == current_vine.Stage.RELAXING:
			var relax_at: float = current_vine.snap_time() + current_vine.hold_duration
			return 5 if current_vine.elapsed < relax_at + current_vine.relax_duration * 0.7 else 0
		if current_vine.stage == current_vine.Stage.RETRACTING:
			return 0
	return 0

func boss_hand_offset() -> Vector2:
	var shown_pose := boss_display_pose()
	var reaction := boss_reaction_frames.find(shown_pose)
	if reaction >= 0:
		return REACTION_HAND_OFFSETS[reaction]
	if shown_pose in boss_stride_frames:
		return STRIDE_HAND_OFFSET
	var whip_pose := boss_whip_frames.find(shown_pose)
	if whip_pose >= 0:
		return WHIP_HAND_OFFSETS[whip_pose]
	var leap_pose := boss_leap_new_frames.find(shown_pose)
	if leap_pose >= 0:
		return LEAP_NEW_HAND_OFFSETS[leap_pose]
	var offset := VINE_STAFF_LOW_OFFSET
	if boss_state == "ouch":
		var cast_frame := boss_cast_frames.find(boss_held_hit_frame)
		var leap_frame := boss_leap_frames.find(boss_held_hit_frame)
		var walk_frame := boss_walk_frames.find(boss_held_hit_frame)
		if cast_frame >= 0:
			offset = CAST_HAND_OFFSETS[cast_frame]
		elif leap_frame >= 0:
			offset = LEAP_HAND_OFFSETS[leap_frame]
		elif walk_frame >= 0:
			offset = WALK_HAND_OFFSETS[walk_frame]
	elif boss_state in ["whip_prepare", "whip_release", "leap_whip"]:
		var frame := vine_pose_frame()
		offset = CAST_HAND_OFFSETS[frame]
	elif boss_state == "blossom_cast":
		offset = CAST_HAND_OFFSETS[mini(int(boss_time / BLOSSOM_CAST_DURATION * 3.0), 2)]
	elif boss_state == "rest" and boss_is_walking:
		offset = WALK_HAND_OFFSETS[int(boss_walk_distance / BOSS_WALK_FRAME_DISTANCE) % boss_walk_frames.size()]
	elif boss_state in ["leap_rise", "leap_dive", "backhop", "vault", "opening_retreat"]:
		var frame := boss_leap_frames.find(current_boss_pose())
		if frame >= 0:
			offset = LEAP_HAND_OFFSETS[frame]
	return offset

# Her palm on screen, following the squash, lean and turn the body is drawn with.
func boss_hand_position() -> Vector2:
	var offset := boss_hand_offset()
	return Vector2(boss_x, FLOOR + boss_air_y) + boss_motion.place(Vector2(boss_facing * offset.x, offset.y), -boss_facing)

func update_vine_marker() -> void:
	$VineOrigin.position = boss_hand_position()

func clear_vines() -> void:
	for vine in vines:
		if is_instance_valid(vine):
			vine.queue_free()
	vines.clear()
	current_vine = null

func advance_vines(delta: float) -> void:
	update_vine_marker()
	for i in range(vines.size() - 1, -1, -1):
		if not is_instance_valid(vines[i]) or vines[i].stage == VINE_STAGE_DONE:
			vines.remove_at(i)
		else:
			var guard_center := Vector2(INF, INF)
			var low: bool = vines[i].ground_sweep
			if not low and silk_guard.blocks_body(Vector2(x, y), Vector2(boss_x, FLOOR + boss_air_y - 50.0)):
				guard_center = silk_guard.center(Vector2(x, y))
			var body_center := Vector2(x, y - 8.0 if low else y - 35.0)
			if low and y < FLOOR - 28.0:
				body_center = Vector2(INF, INF)
			vines[i].advance(delta, body_center, guard_center, 30.0)
	update_vine_marker()
	for vine in vines:
		if is_instance_valid(vine) and vine.stage != VINE_STAGE_DONE:
			vine.sync_hand()

func choose_boss_attack(distance: float, player_airborne: bool, fierce: bool) -> String:
	var options := ["long", "air"]
	var weights := [6.0, 3.6 if player_airborne else (2.2 if distance >= 170.0 else 1.0)]
	if fierce:
		weights[1] *= 1.25
	var total := 0.0
	for i in options.size():
		if options[i] == last_attack:
			weights[i] *= 0.12
		total += weights[i]
	var roll := randf() * total
	for i in options.size():
		roll -= weights[i]
		if roll < 0.0 and weights[i] > 0.0:
			return options[i]
	return "long"

func update_boss(delta: float) -> void:
	var elapsed_before := battle_elapsed
	boss_is_walking = false
	battle_elapsed += delta
	reaction_cooldown = maxf(0.0, reaction_cooldown - delta)
	open_window_time = maxf(0.0, open_window_time - delta)
	var was_reflected: bool = reflect_stagger > 0.0
	reflect_stagger = maxf(0.0, reflect_stagger - delta)
	boss_time += delta
	if boss_knockback_time > 0.0:
		boss_x = clampf(boss_x + boss_knockback_velocity * delta, ARENA_LEFT, ARENA_RIGHT)
		boss_knockback_time = maxf(0.0, boss_knockback_time - delta)
	if elapsed_before < OPENING_GRACE:
		if boss_state == "opening_retreat":
			boss_x = move_toward(boss_x, opening_goal_x, OPENING_RETREAT_SPEED * minf(delta, OPENING_GRACE - elapsed_before))
			boss_air_y = -38.0 * sin(PI * clampf(boss_time / 0.8, 0.0, 1.0))
		if battle_elapsed >= OPENING_GRACE:
			boss_state = "rest"
			boss_time = 0.0
			boss_air_y = 0.0
		return
	if boss_state == "opening_retreat":
		boss_state = "rest"
		boss_time = 0.0
		boss_air_y = 0.0
	var fierce := grief <= SECOND_PHASE_HALF
	if was_reflected:
		if reflect_stagger <= 0.0:
			boss_state = "rest"
			boss_time = 0.0
		# Existing rain can continue; AI and counter choices remain locked below.
	if ultimate_pending and reflect_stagger <= 0.0 and boss_state in ["rest", "recover", "ouch"] and boss_time >= 0.3:
		clear_vines()
		whip_followup_pending = false
		boss_state = "blossom_cast"
		branch_mode = "blossom"
		boss_time = 0.0
		cast_released = false
		ultimate_pending = false
	if boss_state == "rest":
		boss_facing = -1 if x < boss_x else 1
		var cornered_left := boss_x < ARENA_LEFT + WALL_MARGIN and x > boss_x
		var cornered_right := boss_x > ARENA_RIGHT - WALL_MARGIN and x < boss_x
		if sky_ready:
			# She calls up a gust under Xiaoyu, then takes to the air herself.
			sky_ready = false
			boss_state = "gust_cast"
			branch_mode = "gust"
			boss_time = 0.0
			gust_x = x
			combat_sounds.play("silk_charge")
		elif reaction_cooldown <= 0.0 and (cornered_left or cornered_right):
			var landing := x + 80.0 if cornered_left else x - 80.0
			start_boss_escape("vault", clampf(landing, ARENA_LEFT, ARENA_RIGHT))
			reaction_cooldown = REACTION_COOLDOWN
		elif fierce and (ultimate_pending or wind_clock >= 6.0):
			boss_state = "blossom_cast"
			branch_mode = "blossom"
			boss_time = 0.0
			cast_released = false
			ultimate_pending = false
		elif absf(boss_x - x) > WHIP_APPROACH_DISTANCE:
			var walk_from := boss_x
			boss_x = move_toward(boss_x, x - boss_facing * WHIP_APPROACH_DISTANCE, (155.0 if fierce else 130.0) * delta)
			var walked := absf(boss_x - walk_from)
			boss_is_walking = walked > 0.0
			boss_walk_distance += walked
		if boss_state == "rest" and boss_time >= (0.38 if fierce else 0.52) and absf(boss_x - x) <= WHIP_LONG_REACH:
			var next_mode: String = skill_sets.next() if use_sets() else choose_boss_attack(absf(boss_x - x), y < FLOOR - 35.0, fierce)
			if next_mode == "air":
				start_boss_leap()
			else:
				start_ground_whip(next_mode)
	elif boss_state == "whip_prepare":
		# The aim is committed; the root follows the currently drawn hand pose.
		if not warning_played:
			if is_instance_valid(current_vine) and boss_time >= current_vine.warning_duration - WHIP_WARNING_LEAD:
				warning_played = true
				combat_sounds.play("silk_charge")
		if is_instance_valid(current_vine) and boss_time >= current_vine.warning_duration:
			boss_state = "whip_release"
			boss_time = 0.0
			combat_sounds.stop("silk_charge")
			combat_sounds.play("silk_shot")
	elif boss_state == "whip_release" and (not is_instance_valid(current_vine) or current_vine.stage == VINE_STAGE_DONE):
		if whip_followup_pending:
			start_ground_whip("low")
		else:
			boss_state = "recover"
			boss_time = 0.0
			recovery_duration = CLOSE_COUNTER_RECOVERY if branch_mode == "close" else WHIP_RECOVERY
	elif boss_state == "blossom_cast":
		if not cast_released and boss_time >= BLOSSOM_RELEASE_TIME:
			cast_released = true
			wind_time = BLOSSOM_GUST_DURATION
			wind_clock = 0.0
			rain_clock = 0.0
			for blossom in BLOSSOM_BURST_COUNT:
				spawn_tree_petal(float(blossom) * 9.0)
		if boss_time >= BLOSSOM_CAST_DURATION:
			boss_state = "recover"
			boss_time = 0.0
			open_window_time = 0.0
			recovery_duration = BLOSSOM_CAST_RECOVERY
	elif boss_state == "gust_cast":
		if boss_time >= GUST_WINDUP:
			combat_sounds.stop("silk_charge")
			combat_sounds.play("petal_gust")
			gust_blast = 0.45
			bloom.burst(Vector2(gust_x, FLOOR - 20.0), WISTERIA, 40, 520.0, Vector2.UP)
			if absf(x - gust_x) < GUST_HALF_WIDTH and y > FLOOR - 190.0:
				# Caught in it: thrown high, and the way down is hers to manage.
				vy = -GUST_LAUNCH
				y -= 2.0
				blown = true
				plunging = false
				spin_time = 0.0
				heavy_time = 0.0
				attack_time = 0.0
				silk_guard.cancel()
			boss_state = "hover_rise"
			boss_time = 0.0
			boss_takeoff_x = boss_x
			hover_x = HOVER_LEFT_X if x < 480.0 else HOVER_RIGHT_X
	elif boss_state == "hover_rise":
		var lifted := clampf(boss_time / HOVER_RISE, 0.0, 1.0)
		boss_air_y = -HOVER_HEIGHT * sin(lifted * PI * 0.5)
		boss_x = lerpf(boss_takeoff_x, hover_x, lifted)
		if lifted >= 1.0:
			boss_state = "hover"
			boss_time = 0.0
			hover_petal_clock = 0.0
	elif boss_state == "hover":
		# Out of reach from the ground: she drifts above the high ledge and sheds blossoms.
		boss_air_y = -HOVER_HEIGHT + sin(boss_time * 2.2) * 7.0
		boss_facing = -1 if x < boss_x else 1
		hover_petal_clock += delta
		if hover_petal_clock >= HOVER_PETAL_EVERY:
			hover_petal_clock = 0.0
			spawn_tree_petal(0.0)
		if boss_time >= HOVER_TIME:
			boss_state = "hover_fall"
			boss_time = 0.0
	elif boss_state == "sky_fall":
		# Struck out of the air: she drops, and lands winded.
		sky_fall_speed += SKY_FALL_GRAVITY * delta
		boss_air_y = minf(0.0, boss_air_y + sky_fall_speed * delta)
		if boss_air_y >= 0.0:
			boss_state = "recover"
			boss_time = 0.0
			open_window_time = SKY_FALL_RECOVERY
			recovery_duration = open_window_time
	elif boss_state == "hover_fall":
		var sunk := clampf(boss_time / HOVER_FALL, 0.0, 1.0)
		boss_air_y = -HOVER_HEIGHT * pow(1.0 - sunk, 2.0)
		if sunk >= 1.0:
			boss_air_y = 0.0
			boss_state = "recover"
			boss_time = 0.0
			open_window_time = randf_range(OPEN_WINDOW_MIN, OPEN_WINDOW_MAX)
			recovery_duration = open_window_time
	elif boss_state in ["backhop", "vault"]:
		var duration := BOSS_BACKHOP_DURATION if boss_state == "backhop" else BOSS_VAULT_DURATION
		var escape := clampf(boss_time / duration, 0.0, 1.0)
		boss_x = lerpf(boss_takeoff_x, boss_target_x, escape)
		boss_air_y = -(48.0 if boss_state == "backhop" else 105.0) * sin(PI * escape)
		if escape >= 1.0:
			boss_air_y = 0.0
			boss_state = "recover"
			boss_time = 0.0
			recovery_duration = 0.2
	elif boss_state == "leap_rise":
		var rise := clampf(boss_time / leap_rise_duration, 0.0, 1.0)
		boss_air_y = -leap_height * sin(rise * PI * 0.5)
		boss_x = lerpf(boss_takeoff_x, boss_apex_x, sin(rise * PI * 0.5))
		if rise >= 1.0:
			boss_state = "leap_whip"
			boss_time = 0.0
			boss_takeoff_x = boss_x
	elif boss_state == "leap_whip":
		# The arc reaches the locked target before the landing animation starts.
		boss_air_y = -leap_height
		if not is_instance_valid(current_vine) or current_vine.stage in [current_vine.Stage.RELAXING, current_vine.Stage.RETRACTING, VINE_STAGE_DONE]:
			boss_state = "leap_dive"
			boss_time = 0.0
	elif boss_state == "leap_dive":
		var dive := clampf(boss_time / leap_dive_duration, 0.0, 1.0)
		boss_air_y = -leap_height * pow(1.0 - dive, 2.0)
		boss_x = lerpf(boss_takeoff_x, boss_target_x, dive)
		if dive >= 1.0:
			boss_air_y = 0.0
			boss_state = "recover"
			boss_time = 0.0
			open_window_time = randf_range(OPEN_WINDOW_MIN, OPEN_WINDOW_MAX)
			recovery_duration = open_window_time
	elif boss_state in ["recover", "ouch"]:
		boss_air_y = 0.0
		if reflect_stagger > 0.0:
			pass
		elif boss_state == "ouch" and boss_time >= BOSS_HURT_STAGGER and open_window_time > 0.0:
			boss_state = "recover"
			boss_time = 0.0
		elif (boss_state == "ouch" and boss_time >= BOSS_HURT_STAGGER) or (boss_state == "recover" and open_window_time <= 0.0 and (recovery_duration >= OPEN_WINDOW_MIN or boss_time >= recovery_duration)):
			boss_state = "rest"
			boss_time = 0.0
	advance_vines(delta)
	# Summoned petals continue falling while she resumes close-range attacks.
	if fierce:
		if wind_time <= 0.0 and boss_state != "blossom_cast":
			wind_clock += delta
		wind_time = maxf(0.0, wind_time - delta)
		if wind_time > 0.0:
			rain_clock += delta
			if rain_clock >= BLOSSOM_SPAWN_INTERVAL:
				rain_clock = 0.0
				spawn_tree_petal(0.0)
	(backdrop.material as ShaderMaterial).set_shader_parameter("gust", 1.0 if wind_time > 0.0 else 0.12 * sin(flower_bob * 1.4))
	for i in range(shots.size() - 1, -1, -1):
		var s := shots[i]
		var old := Vector2(s.x, s.y)
		s.x += s.vx * delta
		if s.kind == "rain" or s.get("reflected", false):
			s.y += s.vy * delta
			s.angle += delta * 2.8
		s.life -= delta
		var current := Vector2(s.x, s.y)
		if s.get("reflected", false):
			var target := Vector2(boss_x, FLOOR + boss_air_y - 70)
			if Geometry2D.get_closest_point_to_segment(target, old, current).distance_to(target) < 35:
				shots.remove_at(i)
				if s.get("guard_damage", false):
					apply_boss_hit()
					return
				continue
		elif silk_guard.intercepts(old, current, Vector2(x, y)):
			var velocity := (Vector2(boss_x, FLOOR + boss_air_y - 70) - current).normalized() * 340.0
			s.reflected = true
			# Only an umbrella opened just in time sends the petal back with force.
			s.guard_damage = silk_guard.elapsed <= PERFECT_GUARD and silk_guard.claim_counter()
			s.vx = velocity.x
			s.vy = velocity.y
			silk_guard.deflect()
			combat_sounds.play("umbrella_hit")
			continue
		if s.life <= 0 or s.x < -20 or s.y > FLOOR + 12.0:
			shots.remove_at(i)
			continue
		if not s.get("reflected", false) and absf(x - s.x) < 16.0 and absf((y - 28.0) - s.y) < 28.0:
			if invincible <= 0.0:
				damage_player(true, old)
			if phase == "failed":
				break
			shots.remove_at(i)

func spawn_tree_petal(x_offset: float) -> void:
	var start_x := randf_range(35.0, 390.0) + x_offset
	var start_y := randf_range(10.0, 145.0)
	var fall_speed := randf_range(120.0, 170.0)
	var landing_x := clampf(x + randf_range(-55.0, 55.0), 36.0, 920.0)
	var flight_time := (FLOOR - start_y - 28.0) / fall_speed
	shots.append({"x": start_x, "y": start_y, "vx": clampf((landing_x - start_x) / flight_time, -150.0, 260.0), "vy": fall_speed, "angle": randf_range(0.0, TAU), "life": 5.0, "kind": "rain", "variant": randi_range(0, 2)})

func damage_player(from_flower: bool, source: Vector2 = Vector2(INF, INF), ground_sweep: bool = false) -> void:
	if phase == "battle" and battle_elapsed < OPENING_GRACE:
		return
	# A vine can cross Xiaoyu's body before its tip callback runs. Guard against its
	# caster's side, not the tip's final position behind the umbrella.
	var guard_threat := Vector2(boss_x, FLOOR + boss_air_y - 50) if not from_flower or is_inf(source.x) else source
	if phase == "battle" and not ground_sweep and silk_guard.blocks_body(Vector2(x, y), guard_threat):
		silk_guard.deflect()
		combat_sounds.play("umbrella_hit")
		var perfect: bool = silk_guard.elapsed <= PERFECT_GUARD
		hit_fx.burst(silk_guard.center(Vector2(x, y)), facing, perfect, true)
		motion.kick(Vector2(0.88, 1.08))
		if not is_inf(source.x) and silk_guard.claim_counter():
			apply_boss_hit(not from_flower)
			# Let the heroine immediately move and attack into the reflect opening.
			silk_guard.remaining = 0.0
			silk_guard.closing = 0.12
		return
	if invincible > 0.0 or (dash_invincible > 0.0 and not ground_sweep):
		return
	silk_guard.cancel()
	spin_time = 0.0
	hurt_time = HURT_TIME
	plunging = false
	gliding = false
	heavy_time = 0.0
	charge_hold = 0.0
	hp -= 1
	girl_flash = GIRL_HIT_FLASH
	girl_spark = HIT_SPARK_DURATION
	var hit_from := boss_x if is_inf(source.x) else source.x
	girl_spark_position = Vector2(x + (8.0 if hit_from > x else -8.0), y - 38.0)
	impact_pause = HIT_PAUSE
	shake_time = HIT_SHAKE_DURATION
	combat_sounds.play("silk_burst")
	popups.append({"at": Vector2(x - 16.0, y - 78.0), "text": "-1 ●", "age": 0.0, "color": Color(1.0, 0.82, 0.45)})
	motion.kick(Vector2(0.82, 1.18))
	juice.punch(Vector2(x, y - 32.0), 0.6, false)
	var away := 1.0 if from_flower else (-1.0 if x <= boss_x else 1.0)
	knockback_velocity = away * HURT_KNOCKBACK_SPEED
	knockback_time = HURT_KNOCKBACK_TIME
	if not from_flower:
		x = clampf(x + away * 12.0, 32.0, 925.0)
	invincible = HURT_INVINCIBILITY
	if from_flower:
		rain_bind_time = RAIN_BIND_DURATION
		attack_time = 0.0
		dash_time = 0.0
		dash_invincible = 0.0
		knockback_time = 0.0
	if hp <= 0:
		phase = "failed"
		rain_bind_time = 0.0
		shots.clear()

func label(text: String, at: Vector2, size := 16, color := Color("e8e5ea")) -> void:
	draw_string(FONT, at, LANG.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

# Presentation only: state changes become squash, lean, dust and afterimages,
# so the handful of drawn frames flow into each other. Gameplay never reads this.
func animate_boss(delta: float) -> void:
	var fighting := phase == "battle"
	var foot := Vector2(roundf(boss_x), roundf(FLOOR + boss_air_y))
	if boss_state != shown_boss_state:
		var was := shown_boss_state
		shown_boss_state = boss_state
		if fighting:
			match boss_state:
				"leap_rise", "backhop", "vault", "opening_retreat":
					# Push off the ground: stretch tall and kick up dust.
					boss_motion.kick(Vector2(0.8, 1.22))
					cotton.dust(Vector2(boss_x, FLOOR), 0.0)
				"leap_whip":
					boss_motion.kick(Vector2(1.1, 0.92))
				"leap_dive":
					boss_motion.kick(Vector2(0.9, 1.12))
				"whip_prepare":
					boss_motion.kick(Vector2(0.95, 1.06))
				"whip_release":
					# The arm snaps out and the body follows it.
					boss_motion.kick(Vector2(1.1, 0.93))
					boss_motion.shove(0.07)
					boss_motion.flick(Vector2(boss_facing * 45.0, 0.0))
				"blossom_cast":
					boss_motion.kick(Vector2(0.92, 1.1))
			if was in ["leap_dive", "backhop", "vault", "opening_retreat", "hover_fall", "sky_fall"] and boss_state in ["recover", "rest"]:
				# Landing: crouch and flatten, then spring back up through dust and petals.
				landing_time = LANDING_CROUCH_TIME
				boss_motion.kick(Vector2(1.24, 0.78))
				cotton.dust(Vector2(boss_x - 10.0, FLOOR), -1.0)
				cotton.dust(Vector2(boss_x + 10.0, FLOOR), 1.0)
				bloom.burst(Vector2(boss_x, FLOOR - 6.0), WISTERIA, 10, 210.0, Vector2.UP)
	if fighting and cast_released and not shown_cast_released:
		# The spell leaves her raised hand.
		boss_motion.kick(Vector2(1.1, 0.92))
		bloom.burst(Vector2(boss_x, FLOOR - 150.0), WISTERIA, 26, 300.0, Vector2.UP)
	shown_cast_released = cast_released
	landing_time = maxf(0.0, landing_time - delta)
	var goal := 0.0
	if fighting:
		match boss_state:
			"whip_prepare":
				goal = -0.06
			"whip_release":
				goal = 0.05
			"leap_rise":
				goal = 0.09
			"leap_dive":
				goal = 0.11
			"vault":
				goal = 0.12
			"backhop", "opening_retreat":
				goal = -0.09
			"ouch":
				goal = 0.0
			"recover":
				# Winded after a big move: this is the opening to strike.
				goal = 0.0
			"rest":
				goal = 0.035 if boss_is_walking else 0.0
	boss_motion.lean_goal = goal
	boss_motion.advance(delta, -boss_facing, foot, fighting and boss_state in BOSS_TRAIL_STATES)

# The surface under her feet. The garden is level ground.
func ground_below() -> float:
	return FLOOR

# True when her body and the spirit's are at the same height, on the ground or in the air.
func level_with_boss() -> bool:
	return absf((y - 40.0) - (FLOOR + boss_air_y - 75.0)) < 62.0

func on_ground() -> bool:
	return y >= ground_below() - 0.1

# She came down from the gust without her umbrella open.
func hard_landing() -> void:
	motion.kick(Vector2(1.3, 0.7))
	cotton.dust(Vector2(x - 10.0, y), -1.0)
	cotton.dust(Vector2(x + 10.0, y), 1.0)
	shake_time = HIT_SHAKE_DURATION
	if invincible > 0.0 or phase != "battle":
		return
	hp -= 1
	hurt_time = HURT_TIME
	girl_flash = GIRL_HIT_FLASH
	impact_pause = HIT_PAUSE
	invincible = HURT_INVINCIBILITY
	combat_sounds.play("silk_burst")
	popups.append({"at": Vector2(x - 16.0, y - 78.0), "text": "-1 ●", "age": 0.0, "color": Color(1.0, 0.82, 0.45)})
	if hp <= 0:
		phase = "failed"
		shots.clear()

# One of Xiaoyu's drawn move frames, or null where her usual poses apply.
# `from`..`to` are the frames of an eight-pose move that `progress` (0-1) runs through evenly.
func move_frame_at(move: String, progress: float, from: int = 1, to: int = 7) -> Texture2D:
	return moves[move][clampi(from + int(progress * float(to - from + 1)), from, to)]

# A move played with hand-set timing: `frames[i]` shows until `until[i]` seconds have passed.
# Quick through the wind-up, a long hold on the extreme pose, then an easy recovery.
func move_frame_timed(move: String, elapsed: float, frames: Array, until: Array) -> Texture2D:
	for i in until.size():
		if elapsed < until[i]:
			return moves[move][frames[i]]
	return moves[move][frames[-1]]

func xiaoyu_move_frame() -> Texture2D:
	move_mirror = false
	if moves.is_empty():
		return null
	if phase == "failed":
		return move_frame_timed("hurt", defeat_time, [5, 6, 7], [0.14, 0.32])
	if hurt_time > 0.0:
		return move_frame_timed("hurt", HURT_TIME - hurt_time, [1, 2, 3, 4], [0.05, 0.16, 0.26])
	if silk_guard.presenting():
		return null
	if spin_time > 0.0:
		return move_frame_at("spin", 1.0 - spin_time / SPIN_TIME, 0, 6)
	if rolling and dash_time > 0.0:
		return move_frame_at("roll", 1.0 - dash_time / ROLL_TIME, 1, 7)
	if plunging:
		# Turn the umbrella over, then hold the dive.
		return moves["plunge"][2] if plunge_time < 0.08 else moves["plunge"][3 + int(plunge_time * 12.0) % 2]
	if plunge_land > 0.0:
		return move_frame_timed("plunge", PLUNGE_LAND_TIME - plunge_land, [6, 7], [0.14])
	if heavy_time > 0.0:
		return move_frame_timed("charge", HEAVY_TIME - heavy_time, [4, 5, 6, 7], [0.04, 0.18, 0.25])
	if dash_time > 0.0:
		return null
	if attack_time > 0.0:
		var slash: String = "slash_b" if attack_up else COMBO_SLASHES[combo_step]
		# The rising slash's sixth drawing has the umbrella open; it is skipped.
		var recover := 5 if slash == "slash_b" else 6
		return move_frame_timed(slash, ATTACK_TIME - attack_time, [1, 2, 3, 4, 5, recover, 7], [0.02, 0.04, 0.06, 0.09, 0.2, 0.26])
	if slash_settle > 0.0:
		return moves[settled_slash][7]
	if charge_hold > 0.08:
		# Sink into the stance, then tremble while the charge is held.
		if charge_hold < 0.22:
			return moves["charge"][1]
		return moves["charge"][2 + int(charge_hold * 12.0) % 2]
	if gliding:
		if glide_time < 0.1:
			return moves["glide"][1 if glide_time < 0.05 else 2]
		return moves["glide"][3 + int((glide_time - 0.1) * 8.0) % 5]
	if not on_ground():
		if vy < -200.0:
			return moves["jump"][2]
		if vy < -60.0:
			return moves["jump"][3]
		return moves["jump"][4 if vy < 90.0 else 5]
	if land_time > 0.0:
		return moves["jump"][6 if land_time > LAND_TIME * 0.4 else 7]
	if phase not in ["battle", "explore", "peace"]:
		return moves["idle"][int(feedback_clock * IDLE_FRAME_RATE) % 8]
	if turn_time > 0.0:
		# Twist to face the viewer the old way round, then unwind into the new facing.
		var turned := 1.0 - turn_time / TURN_TIME
		move_mirror = turned < 0.6
		return moves["turn"][[1, 2, 3, 2, 1][mini(int(turned * 5.0), 4)]]
	if skid_time > 0.0:
		return moves["run"][7]
	if running:
		return moves["run"][1 + int(run_distance / RUN_FRAME_DISTANCE) % 6]
	if walk.walking:
		return moves["walk"][1 + int(walk_distance / WALK_FRAME_DISTANCE) % 6]
	return moves["idle"][int(idle_clock * IDLE_FRAME_RATE) % 8]

# The drawn effect that goes with her move in progress: a crescent for each slash, a streak
# for the heavy thrust, a ring for the spin, a shockwave where the plunge lands.
func draw_move_effects(foot: Vector2) -> void:
	var swung := ATTACK_TIME - attack_time
	if attack_time > 0.0 and swung >= 0.07 and swung <= 0.22:
		MoveEffects.draw(self, "slash_b" if attack_up else COMBO_SLASHES[combo_step], foot, facing, (swung - 0.07) / 0.15)
	var thrust_for := HEAVY_TIME - heavy_time
	if heavy_time > 0.0 and thrust_for >= 0.04 and thrust_for <= 0.24:
		MoveEffects.draw(self, "thrust", foot, facing, (thrust_for - 0.04) / 0.2)
	var spun := SPIN_TIME - spin_time
	if spin_time > 0.0 and spun >= 0.1 and spun <= 0.46:
		# The ring flips with each half turn, so it reads as whirling.
		MoveEffects.draw(self, "spin", foot, 1 if int(spun * 12.0) % 2 == 0 else -1, (spun - 0.1) / 0.5)
	if plunge_land > 0.0:
		MoveEffects.draw(self, "shock", foot, facing, 1.0 - plunge_land / PLUNGE_LAND_TIME)

# The gust: a ring of petals gathers on the ground under her, then the column goes up.
func draw_gust() -> void:
	if phase != "battle":
		return
	if boss_state == "gust_cast":
		var gathered := clampf(boss_time / GUST_WINDUP, 0.0, 1.0)
		draw_set_transform(Vector2(roundf(gust_x), FLOOR + 1.0), 0.0, Vector2(1.0, 0.26))
		draw_arc(Vector2.ZERO, GUST_HALF_WIDTH, 0.0, TAU, 36, Color(0.9, 0.8, 1.0, 0.25 + 0.5 * gathered), 3.0)
		draw_arc(Vector2.ZERO, GUST_HALF_WIDTH * (1.0 - gathered * 0.6), flower_bob * 6.0, flower_bob * 6.0 + 4.0, 20, Color(1.0, 0.95, 1.0, 0.7), 2.0)
		draw_set_transform(Vector2.ZERO)
		for petal in 7:
			var turn := flower_bob * (5.0 + gathered * 6.0) + petal * TAU / 7.0
			var lift := fmod(flower_bob * 60.0 + petal * 23.0, 70.0) * gathered
			draw_rect(Rect2(roundf(gust_x + cos(turn) * GUST_HALF_WIDTH * 0.8), roundf(FLOOR - 4.0 - lift + sin(turn) * 5.0), 3.0, 3.0), Color("d9c2f0"))
	if gust_blast > 0.0:
		var fade := gust_blast / 0.45
		for streak in 9:
			var offset := (streak - 4) * GUST_HALF_WIDTH / 4.5
			var rise := (1.0 - fade) * 260.0 + streak * 13.0
			draw_line(Vector2(gust_x + offset, FLOOR - rise), Vector2(gust_x + offset * 0.8, FLOOR - rise - 70.0), Color(0.93, 0.85, 1.0, 0.75 * fade), 2.0)

func draw_boss(canvas: CanvasItem) -> void:
	if boss_drawing.is_empty():
		return
	boss_motion.draw(canvas, boss_drawing[0], boss_drawing[0], boss_drawing[1], boss_drawing[2], boss_drawing[3], boss_drawing[4], boss_drawing[5])

func draw_fx(canvas: CanvasItem) -> void:
	bloom.draw(canvas)
	hit_fx.draw(canvas)

func umbrella_pose() -> Dictionary:
	var grip := Vector2(8, -55) if attack_up else Vector2(21, -38)
	var angle := -1.05 if attack_up else -0.08
	var pivot := Vector2(x + grip.x * facing, y + grip.y)
	var aim := Vector2(cos(angle) * facing, sin(angle))
	return {"pivot": pivot, "angle": angle, "tip": pivot + aim * 51.0}

func umbrella_hit_position() -> Vector2:
	var weapon := umbrella_pose()
	var start: Vector2 = weapon.pivot
	var tip: Vector2 = weapon.tip
	var body := Rect2(Vector2(boss_x - 40.0, FLOOR + boss_air_y - 132.0), Vector2(80.0, 132.0))
	if body.has_point(start):
		return start
	var corners := [body.position, Vector2(body.end.x, body.position.y), body.end, Vector2(body.position.x, body.end.y)]
	var nearest := INF
	var contact := tip
	for i in 4:
		var point: Variant = Geometry2D.segment_intersects_segment(start, tip, corners[i], corners[(i + 1) % 4])
		if point != null and start.distance_squared_to(point) < nearest:
			nearest = start.distance_squared_to(point)
			contact = point
	if nearest < INF:
		return contact
	return Vector2(clampf(tip.x, body.position.x, body.end.x), clampf(tip.y, body.position.y, body.end.y))

func draw_hit_spark(center: Vector2, time_left: float, color: Color) -> void:
	var t := 1.0 - clampf(time_left / HIT_SPARK_DURATION, 0.0, 1.0)
	var outline := Color(0.23, 0.28, 0.42, 0.75 * (1.0 - t))
	if t < 0.22:
		draw_line(center - Vector2(10, 0), center + Vector2(10, 0), outline, 5.0, true)
		draw_line(center - Vector2(0, 7), center + Vector2(0, 7), outline, 4.0, true)
		draw_line(center - Vector2(10, 0), center + Vector2(10, 0), color, 3.0, true)
		draw_line(center - Vector2(0, 7), center + Vector2(0, 7), color, 2.0, true)
	for i in 7:
		var ray := Vector2.from_angle(i * TAU / 7.0)
		var point := center + ray * (5.0 + t * 19.0)
		var faded := Color(color.r, color.g, color.b, color.a * (1.0 - t))
		draw_line(point, point + ray * 4.0, outline, 3.0, true)
		draw_line(point, point + ray * 4.0, faded, 1.6, true)
		draw_circle(point + ray * 4.0, 1.3, faded, true, -1.0, true)

func held_vine_visible() -> bool:
	if phase != "battle" or grief <= 0:
		return false
	for vine in vines:
		if is_instance_valid(vine) and vine.stage != VINE_STAGE_DONE:
			return false
	return true

func draw_held_vine() -> void:
	if not held_vine_visible():
		return
	var root := boss_hand_position().round()
	var points := PackedVector2Array()
	for i in HELD_VINE_POINTS.size():
		var bend: Vector2 = HELD_VINE_POINTS[i]
		var sway := sin(flower_bob * 2.8 - i * 0.4) * 1.7 * float(i) / float(HELD_VINE_POINTS.size() - 1)
		points.append((root + Vector2(boss_facing * (bend.x + sway), bend.y)).round())
	for i in range(points.size() - 1):
		var weight := 1.0 - float(i) / float(points.size() - 1)
		draw_line(points[i], points[i + 1], Color("494451"), 2.0 + 4.0 * weight, false)
		draw_line(points[i], points[i + 1], Color("858878"), 1.0 + 2.5 * weight, false)
	for station in [2, 4]:
		var tangent := points[station + 1] - points[station]
		draw_set_transform(points[station], snappedf(tangent.angle(), PI / 12.0))
		draw_texture(HELD_VINE_LEAF, Vector2(-1, -8))
	var tail := points[-1] - points[-2]
	draw_set_transform(points[-1], snappedf(tail.angle(), PI / 12.0))
	draw_texture(HELD_VINE_TIP, Vector2(0, -3))
	draw_set_transform(root, 0.0)
	draw_texture(HELD_VINE_ROOT, Vector2(-3, -5))
	draw_set_transform(Vector2.ZERO)

func well_encounter_active() -> bool:
	return phase == "explore" or (phase == "dialogue" and after_lines == "battle")

func well_encounter_frame() -> int:
	if encounter_clock < 1.2:
		return 0
	if encounter_clock < 2.0:
		return 1
	if encounter_clock < 2.7:
		return 2
	if encounter_clock < 3.5:
		return 3
	if encounter_clock < 4.3:
		return 4
	return 5 if encounter_clock < 5.2 else 0

func draw_encounter_water() -> void:
	# Ripples belong to the well water, not to the arena floor or the actor.
	draw_set_transform(WELL_SURFACE, 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 29, Color(0.24, 0.22, 0.38, 0.92))
	for stripe in 5:
		var shine := 0.3 + 0.15 * sin(encounter_clock * 2.0 + stripe)
		draw_line(Vector2(-3 - stripe % 2, -9 + stripe * 4), Vector2(3 + stripe % 2, -9 + stripe * 4), Color(1.0, 0.84, 0.65, shine), 1.5)
	for ring in 2:
		var age: float = encounter_clock - 2.7 - ring * 0.35
		if age >= 0.0 and age < 2.0:
			draw_arc(Vector2(-2, 0), 3.0 + age * 11.0, 0, TAU, 40, Color(0.86, 0.75, 1.0, (1.0 - age / 2.0) * 0.75), 1.5)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if grief > 0:
		weather.draw(self)
	if inventory.opened:
		return
	if portraits.on:
		portraits.draw(self)
		return
	draw_gust()
	var calm_pose := phase in ["explore", "dialogue", "settling", "peace", "leaving"]
	var at_well: bool = well_encounter_active()
	var pose_tex: Texture2D = boss_display_pose()
	if at_well:
		pose_tex = boss_well_frames[well_encounter_frame()]
		draw_encounter_water()
	elif calm_pose:
		pose_tex = boss_dance_frames[0 if int(floor(flower_bob * CALM_BREATH_FRAME_RATE)) % 2 == 0 else 3]
	var boss_tex: Texture2D = flash_frame_for_boss_pose(pose_tex) if boss_flash > 0.0 else pose_tex
	var boss_h := float(boss_tex.get_height())
	var boss_w := float(boss_tex.get_width())
	# The shadow shrinks as she leaves the ground.
	var lift := clampf(-boss_air_y / 100.0, 0.0, 1.0)
	draw_set_transform(Vector2(roundf(boss_x), FLOOR + 1.0), 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, lerpf(22.0, 12.0, lift), Color(0.13, 0.1, 0.21, lerpf(0.33, 0.2, lift)))
	draw_set_transform(Vector2.ZERO)
	draw_held_vine()
	# She never stands frozen: calm breathing in peace, a fighter's breathing in
	# battle, deeper while winded, and a small bob with each step.
	var breath := sin(flower_bob * 2.1)
	var breeze := sin(flower_bob * 1.3) if calm_pose else 0.0
	var swell := Vector2(1.0 + breath * 0.004, 1.0 + breath * 0.006)
	var step_bob := 0.0
	if not calm_pose:
		if boss_state == "recover" and open_window_time > 0.0:
			breath = sin(flower_bob * 5.2)
			swell = Vector2(1.0 - breath * 0.012, 1.0 + breath * 0.018)
		elif boss_state in ["rest", "recover", "ouch"]:
			breath = sin(flower_bob * 3.4)
			swell = Vector2(1.0 - breath * 0.005, 1.0 + breath * 0.009)
		else:
			swell = Vector2.ONE
		if boss_state == "rest" and boss_is_walking:
			step_bob = -2.0 * absf(sin(boss_walk_distance / (STRIDE_FRAME_DISTANCE * 4.0) * PI))
	if at_well:
		swell = Vector2.ONE
		breeze = 0.0
	var boss_rect := Rect2(roundf(-boss_w / 2), -BOSS_FRAME_FOOT_Y, boss_w, boss_h)
	# The cloth layer paints her, with the hit flash: solid white on the blow, then fading.
	boss_drawing = [pose_tex, 1 if at_well else -boss_facing, Vector2(roundf(boss_x), roundf(FLOOR + boss_air_y + step_bob)), boss_rect, swell, breeze * 0.006]
	var whiten := maxf(BOSS_FLASH_BLEND if boss_flash > 0.0 else 0.0, minf(1.0, boss_white / BOSS_WHITE_TIME * 1.6))
	boss_layer.pose(boss_motion.local_drag(), 1.0, whiten)
	if phase == "peace" and absf(x - boss_x) < 115.0:
		label("[E] Listen", Vector2(boss_x - 40, 292), 16, Color("ffe7bb"))
	if phase in ["battle", "settling"]:
		for s in shots:
			var blossom: Texture2D = hazard_blossoms[int(s.get("variant", 0)) % hazard_blossoms.size()]
			var scale_size := 1.65 + float(int(s.get("variant", 0))) * 0.12
			draw_set_transform(Vector2(roundf(s.x), roundf(s.y)), snappedf(s.angle, PI / 12.0), Vector2(scale_size, scale_size))
			draw_texture(blossom, Vector2(-6.5, -6.5))
		draw_set_transform(Vector2.ZERO)
	if phase == "settling":
		var calm := clampf(settle_time / SETTLE_DURATION, 0.0, 1.0)
		for ring in 2:
			var radius := (30.0 - ring * 11.0) * (1.0 - calm)
			if radius > 1.0:
				draw_arc(Vector2(774, 388), radius, 0.0, TAU, 28, Color(0.87, 0.92, 1.0, 0.55 * (1.0 - calm)), 1.0)
	var pose := 3 if not on_ground() or dash_time > 0 else (4 if attack_time > 0 else 0)
	if silk_guard.active():
		pose = 4
	var tex := girl[pose]
	var foot := Vector2(roundf(x), roundf(y))
	walk.draw_shadow(self, foot, ground_below())
	for ghost in motion.ghosts:
		# Fading afterimages trail behind a dash.
		var ghost_size := girl[3].get_size()
		draw_set_transform(ghost.foot, 0.0, Vector2(ghost.facing, 1))
		draw_texture_rect(girl[3], Rect2(Vector2(-floorf(ghost_size.x / 2), -ghost_size.y), ghost_size), false, motion.ghost_color(ghost))
	draw_set_transform(Vector2.ZERO)
	dash_feedback.paint(self)
	if girl_flash > 0.0 or invincible <= 0.0 or int(invincible * 14) % 2 == 0:
		# Mirror body and weapon together around the same foot anchor.
		# Her moves are whole drawings, body and umbrella together; the first half of a turn
		# is still drawn facing the old way.
		var move_frame: Texture2D = xiaoyu_move_frame()
		draw_set_transform(foot, 0.0, Vector2((-facing if move_mirror else facing) * motion.squash.x, motion.squash.y))
		if move_frame != null:
			draw_texture_rect(move_frame, Rect2(-MOVE_FOOT, MOVE_FRAME_SIZE), false, Color(4, 4, 4) if girl_flash > 0.0 else Color.WHITE)
		elif not silk_guard.presenting():
			if pose == 0 and walk.walking and girl_flash <= 0.0:
				walk.draw_body(self, girl[0])
			else:
				var body_tex: Texture2D = girl_flash_frames[pose] if girl_flash > 0.0 else tex
				var size := body_tex.get_size()
				draw_texture_rect(body_tex, Rect2(Vector2(-floorf(size.x / 2), -size.y), size), false)
		if move_frame == null and not silk_guard.presenting():
			var weapon := umbrella_pose() if attack_time > 0.0 else {"pivot": foot + Vector2(-2 * facing, -24), "angle": 0.38}
			draw_set_transform((weapon.pivot as Vector2).round(), weapon.angle * facing, Vector2(facing, 1))
			draw_texture_rect(umbrella, Rect2(-9, -4, 60, 11), false)
		draw_set_transform(Vector2.ZERO)
		if move_frame == null and attack_time > 0.20 and attack_time < 0.28 and not silk_guard.presenting():
			var thrust := umbrella_pose()
			var aim := (thrust.tip as Vector2) - (thrust.pivot as Vector2)
			for i in 3:
				var side := aim.normalized().orthogonal() * float(i - 1) * 3.0
				draw_line(thrust.pivot + aim.normalized() * 25.0 + side, thrust.pivot + aim.normalized() * 47.0 + side, Color(0.68, 0.94, 1.0, 0.5), 1.1, true)
	silk_guard.draw(self, foot)
	draw_move_effects(foot)
	if boss_spark > 0.0:
		draw_hit_spark(boss_spark_position, boss_spark, Color(0.9, 1.0, 1.0))
	if girl_spark > 0.0:
		draw_hit_spark(girl_spark_position, girl_spark, Color("f9c4d4"))
	cotton.draw(self)
	for popup in popups:
		# Damage numbers pop up large, then float upward and fade.
		var floated: float = popup.age / POPUP_TIME
		var popup_at: Vector2 = popup.at + Vector2(0, -46.0 * (1.0 - pow(1.0 - floated, 2.0)))
		var popup_size: int = 34 if popup.age < 0.08 else 26
		label(popup.text, popup_at + Vector2(2, 2), popup_size, Color(0.15, 0.02, 0.05, 1.0 - floated))
		label(popup.text, popup_at, popup_size, Color(popup.get("color", Color(1.0, 0.32, 0.26)), 1.0 - floated * floated))
	label("CHAPTER 2 · WISTERIA RAIN", Vector2(28, 35), 17)
	if grief > 0:
		feather_hud.health(self, hp, MAX_PLAYER_HP)
	if phase in ["explore", "battle", "peace"]:
		KeyHints.draw(self, FONT, [["J", "Attack", attack_time > 0.0], ["J+", "Charge", heavy_time > 0.0 or charge_hold >= CHARGE_READY, not Wishes.has("charge", self)],
			["L", "Spin", spin_time > 0.0, not Wishes.has("spin", self)], ["K", "Guard", silk_guard.active(), not silk_guard.enabled], ["Shift", "Roll", dash_time > 0.0]])
	if phase == "battle":
		label("Wisteria Spirit's Grief · %d%%" % roundi(100.0 * grief / MAX_GRIEF), Vector2(395, 34), 16)
		feather_hud.boss(self, float(grief) / MAX_GRIEF)
		skill_sets.draw(self, FONT, Vector2(480, 70))
		if branch_mode == "low" and boss_state == "whip_prepare":
			label("贴地扫 · 跳起躲开", Vector2(clampf(boss_x - 75, 30, 760), FLOOR - 166), 15, Color("f3d1ff"))
		if boss_state == "blossom_cast":
			label("藤花雨", Vector2(boss_x - 28, FLOOR - 166), 16, Color("f3d1ff"))
		if reflect_stagger > 0.0:
			label("反弹成功 · 追击", Vector2(clampf(boss_x - 65, 30, 760), FLOOR - 166), 15, Color("ffe7bb"))
		if rain_bind_time > 0.0:
			label("定身", Vector2(x - 15, y - 88), 15, Color("f3d1ff"))
			for ring in 3:
				draw_arc(Vector2(x, y - 5 - ring * 9), 12 + ring * 2, 0.2, TAU - 0.2, 20, Color(0.77, 0.52, 0.93, 0.85), 2)
	if phase == "failed":
		label("Petals cover the path... Press R to retry", Vector2(270, 270), 22)
	if phase == "peace":
		label("Memory recorded · N: Chapter Three · Esc: Pause", Vector2(290, 95), 16, Color("ffe0b0"))
	if paused:
		label("Paused · Esc: Resume · Q: Main Menu", Vector2(275, 255), 22)
	portraits.draw(self)

# Which close-up drawing the two of them wear: calm, shaken as the fight nears, or afterwards.
func story_face() -> int:
	if grief <= 0:
		return 2
	return 1 if after_lines == "battle" and line >= lines.size() - 2 else 0
