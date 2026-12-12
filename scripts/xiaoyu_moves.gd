extends RefCounted

# Xiaoyu's drawn moves, shared by the chapters: eight key poses each for her
# idle, turn, jump, roll, hurt, three-slash combo, umbrella spin, plunge,
# charged thrust and glide, with the timing that holds the strong poses.
#
# A chapter keeps its own movement, attack and damage rules. It tells this
# helper about key presses, calls physics() each step and draw() when painting
# her, and asks strike() whether one of the new moves has just connected.
# The helper reads and writes the chapter's own variables by name; `names`
# maps the usual names to a chapter's own where they differ.

const Wishes := preload("res://scripts/wishes.gd")
const FRAME_SIZE := Vector2(128, 128)
const FOOT := Vector2(64, 120)
const MOVE_NAMES := ["roll", "spin", "jump", "hurt", "slash_a", "slash_b", "slash_c", "plunge", "charge", "glide", "idle", "turn", "run", "walk"]
const COMBO_SLASHES := ["slash_a", "slash_b", "slash_c"]
const PLAYABLE := ["explore", "battle", "peace"]
const COMBO_WINDOW := 0.45
const HURT_TIME := 0.45
const LAND_TIME := 0.22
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
const EFFECTS := preload("res://scripts/move_effects.gd")
const SKID_TIME := 0.18
const SKID_SPEED := 110.0
const GLIDE_FALL_SPEED := 70.0
const PLUNGE_SPEED := 520.0
const PLUNGE_REACH := 56.0
const PLUNGE_LAND_TIME := 0.22
const CHARGE_READY := 0.4
const HEAVY_TIME := 0.32
const HEAVY_REACH := 120.0
const HEAVY_LUNGE_SPEED := 150.0
const SPIN_TIME := 0.56
const SPIN_COOLDOWN := 1.4
const SPIN_REACH := 78.0
const SPIN_HIT_FROM := 0.12
const SPIN_HIT_UNTIL := 0.44

var host: Node
var floor_y := 438.0
var attack_total := 0.31
var names := {"attack_time": "attack_time", "attack_cooldown": "attack_cooldown", "dash_time": "dash_time", "dash_cooldown": "dash_cooldown", "invincible": "invincible"}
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
var spin_time := 0.0
var spin_cooldown := 0.0
var spin_hit := false
# The roll is a move of its own: longer than the chapter's dash, so each drawing
# is held long enough to read, and committed to the way she faces.
const ROLL_TIME := 0.5
const ROLL_SPEED := 300.0
var rolling := false
var roll_time := 0.0
var jump_key_down := false
var jump_cut_ready := false
var jump_buffer := 0.0
var turn_time := 0.0
var shown_facing := 0
var idle_clock := 0.0
var mirror := false
var settle_time := 0.0
var settled_slash := "slash_a"
var was_attacking := false
var walk_streak := 0.0
var running := false
var run_distance := 0.0
var walk_distance := 0.0
var skid_time := 0.0
var last_x := 0.0

func setup(owner_node: Node, ground: float, attack_length := 0.31, renamed := {}) -> void:
	host = owner_node
	floor_y = ground
	attack_total = attack_length
	for key: String in renamed:
		names[key] = renamed[key]
	for move: String in MOVE_NAMES:
		var frames: Array[Texture2D] = []
		for frame in 8:
			frames.append(load("res://assets/chapter1/pixel/girl/%s/%s_%02d.png" % [move, move, frame]))
		moves[move] = frames

func read(name: String) -> float:
	return float(host.get(names[name]))

func write(name: String, value: float) -> void:
	host.set(names[name], value)

# The surface under her feet. Every arena is level ground.
func ground_below() -> float:
	return floor_y

func grounded() -> bool:
	return (host.player as Vector2).y >= ground_below() - 0.1

# The same four tiles in every chapter; the guard is shown locked until the silk umbrella is hers.
func key_hints() -> Array:
	return [
		["J", "Attack", read("attack_time") > 0.0], ["J+", "Charge", heavy_time > 0.0 or charge_hold >= CHARGE_READY, not Wishes.has("charge", host)],
		["L", "Spin", spin_time > 0.0, not Wishes.has("spin", host)],
		["K", "Guard", host.silk_guard.active(), not host.silk_guard.enabled], ["Shift", "Roll", read("dash_time") > 0.0 or rolling],
	]

func playable() -> bool:
	return str(host.phase) in PLAYABLE

# Every key event, before the chapter filters them: tracks whether jump is held.
func key_event(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_SPACE and not event.echo:
		jump_key_down = event.pressed

# A key press the chapter is about to act on. True means this helper used it up.
func press(key: int) -> bool:
	if spin_time > 0.0 or heavy_time > 0.0:
		return true
	var guarding: bool = host.silk_guard.active()
	if key == KEY_L:
		if spin_cooldown <= 0.0 and grounded() and read("dash_time") <= 0.0 and not guarding and playable() and Wishes.has("spin", host):
			host.silk_guard.interrupt_close()
			spin_time = SPIN_TIME
			spin_cooldown = SPIN_COOLDOWN
			spin_hit = false
			write("attack_time", 0.0)
			host.combat_sounds.play("umbrella_open")
		return true
	if key == KEY_SPACE and not grounded():
		# Pressed just before landing: jump again the moment she touches down.
		jump_buffer = INPUT_BUFFER
	if key == KEY_SHIFT and read("dash_cooldown") <= 0.0:
		# On the ground the dash is a roll.
		rolling = grounded()
		roll_time = ROLL_TIME if rolling else 0.0
	if key == KEY_J:
		if plunging:
			return true
		if (host.player as Vector2).y < ground_below() - 24.0 and playable():
			# In the air the umbrella turns point-down and she drops on it.
			host.silk_guard.interrupt_close()
			plunging = true
			plunge_time = 0.0
			plunge_hit = false
			gliding = false
			write("attack_time", 0.0)
			write("dash_time", 0.0)
			host.vy = PLUNGE_SPEED
			host.combat_sounds.play("umbrella_swing")
			return true
		if read("attack_cooldown") <= 0.0:
			# Presses in quick succession walk through the three slashes.
			combo_step = (combo_step + 1) % COMBO_SLASHES.size() if combo_timer > 0.0 else 0
			combo_timer = attack_total + COMBO_WINDOW
	return false

# True while a move plants her feet; the chapter should ignore left and right.
func rooted() -> bool:
	return spin_time > 0.0 or heavy_time > 0.0 or plunge_land > 0.0 or rolling

# Sideways speed a move adds on its own: the heavy thrust carries her forward,
# and stopping from a run slides a little.
func drive() -> float:
	if heavy_time > HEAVY_TIME - 0.12:
		return HEAVY_LUNGE_SPEED * float(host.facing)
	if rolling:
		# A chapter that moves its own dash carries her first; the roll takes over after it.
		if "dash_speed" in host and read("dash_time") > 0.0:
			return 0.0
		return ROLL_SPEED * float(host.facing) * clampf(roll_time / (ROLL_TIME * 0.45), 0.35, 1.0)
	return SKID_SPEED * float(host.facing) * skid_time / SKID_TIME

# How much faster than a walk she is moving: the chapter multiplies its walking speed by this.
func pace() -> float:
	return RUN_PACE if running else 1.0

# Once per physics step, after the chapter has moved her and run its own timers.
func physics(delta: float) -> void:
	var at: Vector2 = host.player
	var vy: float = host.vy
	var was_airborne := airborne
	airborne = not grounded()
	var free: bool = playable() and not host.silk_guard.active()
	# Letting go of jump on the way up cuts the rise short: a tap is a hop.
	if airborne and not was_airborne and vy < 0.0 and jump_key_down:
		jump_cut_ready = true
	if jump_cut_ready and vy < 0.0 and not jump_key_down:
		vy *= JUMP_CUT
		jump_cut_ready = false
	if vy >= 0.0:
		jump_cut_ready = false
	# Holding jump while falling opens the umbrella and slows the fall.
	gliding = at.y < ground_below() - 6.0 and vy > 40.0 and not plunging and free and Input.is_physical_key_pressed(KEY_SPACE)
	if gliding:
		vy = minf(vy, GLIDE_FALL_SPEED)
		glide_time += delta
	else:
		glide_time = 0.0
	if plunging:
		if airborne:
			vy = PLUNGE_SPEED
			plunge_time += delta
		else:
			plunging = false
			plunge_land = PLUNGE_LAND_TIME
			host.combat_sounds.play("umbrella_block")
	elif was_airborne and not airborne:
		land_time = LAND_TIME
	jump_buffer = maxf(0.0, jump_buffer - delta)
	if jump_buffer > 0.0 and not airborne and free and not rooted():
		vy = -JUMP_SPEED
		jump_buffer = 0.0
		jump_cut_ready = jump_key_down
	host.vy = vy
	# Keep holding J after a swing to coil up; letting go releases a heavy thrust.
	var busy: bool = read("attack_time") > 0.0 or read("dash_time") > 0.0 or rooted()
	if Input.is_physical_key_pressed(KEY_J) and not airborne and not busy and free and Wishes.has("charge", host):
		charge_hold += delta
	else:
		if charge_hold >= CHARGE_READY and not airborne and not busy and free and not Input.is_physical_key_pressed(KEY_J):
			heavy_time = HEAVY_TIME
			heavy_hit = false
			host.combat_sounds.play("umbrella_swing")
		charge_hold = 0.0
	roll_time = maxf(0.0, roll_time - delta)
	if airborne or (read("attack_time") > 0.0 and read("dash_time") <= 0.0):
		# A jump or a slash cuts the roll short.
		roll_time = 0.0
	rolling = roll_time > 0.0
	if rolling:
		# Nothing touches her until she is back on her feet.
		write("invincible", maxf(read("invincible"), 0.12))
	# Turning round is a move of its own, not an instant mirror.
	var plain: bool = not airborne and not busy and free and charge_hold <= 0.0
	if shown_facing == 0:
		shown_facing = host.facing
	if int(host.facing) != shown_facing:
		shown_facing = host.facing
		if plain:
			turn_time = TURN_TIME
	idle_clock = 0.0 if host.walk.walking else idle_clock + delta
	# Walk on for a moment and she breaks into a run; stopping from a run is a skid.
	var stepping: bool = host.walk.walking and plain and turn_time <= 0.0
	walk_streak = walk_streak + delta if stepping else 0.0
	var was_running := running
	running = walk_streak >= RUN_AFTER
	if running:
		run_distance += absf(at.x - last_x)
	elif stepping:
		walk_distance += absf(at.x - last_x)
	elif was_running and plain:
		skid_time = SKID_TIME
	last_x = at.x
	skid_time = maxf(0.0, skid_time - delta) if plain and not stepping else 0.0
	var attacking := read("attack_time") > 0.0
	if was_attacking and not attacking and not airborne:
		settle_time = SETTLE_TIME
		settled_slash = "slash_b" if host.get("attack_up") == true else COMBO_SLASHES[combo_step]
	was_attacking = attacking
	settle_time = maxf(0.0, settle_time - delta) if plain and not stepping else 0.0
	turn_time = maxf(0.0, turn_time - delta)
	spin_time = maxf(0.0, spin_time - delta)
	spin_cooldown = maxf(0.0, spin_cooldown - delta)
	combo_timer = maxf(0.0, combo_timer - delta)
	hurt_time = maxf(0.0, hurt_time - delta)
	land_time = maxf(0.0, land_time - delta)
	plunge_land = maxf(0.0, plunge_land - delta)
	heavy_time = maxf(0.0, heavy_time - delta)

# Damage one of the new moves deals to the boss this step: 0, 1 or 2.
# `boss_lift` is how far the boss is off the ground.
func strike(boss_x: float, boss_lift: float) -> int:
	var at: Vector2 = host.player
	var gap := absf(at.x - boss_x)
	var spun := SPIN_TIME - spin_time
	if spin_time > 0.0 and not spin_hit and spun >= SPIN_HIT_FROM and spun <= SPIN_HIT_UNTIL and gap < SPIN_REACH and boss_lift < 60.0:
		spin_hit = true
		return 1
	if (plunging or plunge_land > PLUNGE_LAND_TIME - 0.05) and not plunge_hit and gap < PLUNGE_REACH and at.y > floor_y - boss_lift - 150.0:
		plunge_hit = true
		# A clean bounce off the boss gives the dash back and a moment of safety.
		write("dash_cooldown", 0.0)
		write("invincible", maxf(read("invincible"), 0.35))
		if plunging:
			plunging = false
			host.vy = -300.0
		return 1
	var thrust_for := HEAVY_TIME - heavy_time
	if heavy_time > 0.0 and not heavy_hit and thrust_for >= 0.06 and thrust_for <= 0.2 and (boss_x - at.x) * float(host.facing) > 0.0 and gap < HEAVY_REACH and boss_lift < 40.0:
		heavy_hit = true
		return 2
	return 0

# She has just been hurt: every move in progress is dropped and she reels.
func hurt() -> void:
	hurt_time = HURT_TIME
	spin_time = 0.0
	roll_time = 0.0
	rolling = false
	plunging = false
	gliding = false
	heavy_time = 0.0
	charge_hold = 0.0

# Once per rendered frame: the fall after a defeat keeps its own clock.
func tick(delta: float) -> void:
	defeat_time = defeat_time + delta if str(host.phase) == "failed" else 0.0

func timed(move: String, elapsed: float, frames: Array, until: Array) -> Texture2D:
	for i in until.size():
		if elapsed < until[i]:
			return moves[move][frames[i]]
	return moves[move][frames[-1]]

func spread(move: String, progress: float, from: int, to: int) -> Texture2D:
	return moves[move][clampi(from + int(progress * float(to - from + 1)), from, to)]

# The drawing for this moment, or null where the chapter's own poses apply.
func frame() -> Texture2D:
	mirror = false
	if moves.is_empty():
		return null
	if str(host.phase) == "failed":
		return timed("hurt", defeat_time, [5, 6, 7], [0.14, 0.32])
	if hurt_time > 0.0:
		return timed("hurt", HURT_TIME - hurt_time, [1, 2, 3, 4], [0.05, 0.16, 0.26])
	if host.silk_guard.presenting():
		return null
	var at: Vector2 = host.player
	var vy: float = host.vy
	var attack := read("attack_time")
	var dash := read("dash_time")
	if spin_time > 0.0:
		return spread("spin", 1.0 - spin_time / SPIN_TIME, 0, 6)
	if rolling:
		# Lunge, dive, over, over, onto her feet, crouch, rise: the tumble is quick and the landing is held.
		return timed("roll", ROLL_TIME - roll_time, [1, 2, 3, 4, 5, 6, 7], [0.05, 0.12, 0.2, 0.28, 0.36, 0.44])
	if plunging:
		return moves["plunge"][2] if plunge_time < 0.08 else moves["plunge"][3 + int(plunge_time * 12.0) % 2]
	if plunge_land > 0.0:
		return timed("plunge", PLUNGE_LAND_TIME - plunge_land, [6, 7], [0.14])
	if heavy_time > 0.0:
		return timed("charge", HEAVY_TIME - heavy_time, [4, 5, 6, 7], [0.04, 0.18, 0.25])
	if dash > 0.0:
		return null
	if attack > 0.0:
		var rising: bool = host.get("attack_up") == true
		var slash: String = "slash_b" if rising else COMBO_SLASHES[combo_step]
		# The rising slash's sixth drawing has the umbrella open; it is skipped.
		var recover := 5 if slash == "slash_b" else 6
		var pace := attack_total / 0.31
		return timed(slash, attack_total - attack, [1, 2, 3, 4, 5, recover, 7], [0.02 * pace, 0.04 * pace, 0.06 * pace, 0.09 * pace, 0.2 * pace, 0.26 * pace])
	if settle_time > 0.0:
		return moves[settled_slash][7]
	if charge_hold > 0.08:
		if charge_hold < 0.22:
			return moves["charge"][1]
		return moves["charge"][2 + int(charge_hold * 12.0) % 2]
	if gliding:
		if glide_time < 0.1:
			return moves["glide"][1 if glide_time < 0.05 else 2]
		return moves["glide"][3 + int((glide_time - 0.1) * 8.0) % 5]
	if not grounded():
		if vy < -200.0:
			return moves["jump"][2]
		if vy < -60.0:
			return moves["jump"][3]
		return moves["jump"][4 if vy < 90.0 else 5]
	if land_time > 0.0:
		return moves["jump"][6 if land_time > LAND_TIME * 0.4 else 7]
	if turn_time > 0.0 and playable():
		# Twist to face the viewer the old way round, then unwind into the new facing.
		var turned := 1.0 - turn_time / TURN_TIME
		mirror = turned < 0.6
		return moves["turn"][[1, 2, 3, 2, 1][mini(int(turned * 5.0), 4)]]
	if skid_time > 0.0:
		return moves["run"][7]
	if running:
		return moves["run"][1 + int(run_distance / RUN_FRAME_DISTANCE) % 6]
	if host.walk.walking:
		return moves["walk"][1 + int(walk_distance / WALK_FRAME_DISTANCE) % 6]
	return moves["idle"][int(idle_clock * IDLE_FRAME_RATE) % 8]

# The drawn effect that goes with the move in progress: a crescent for each slash, a streak
# for the heavy thrust, a ring for the spin, a shockwave where the plunge lands.
func draw_effects(canvas: CanvasItem, foot: Vector2) -> void:
	var side := int(host.facing)
	var pace := attack_total / 0.31
	var swung := attack_total - read("attack_time")
	if read("attack_time") > 0.0 and swung >= 0.07 * pace and swung <= 0.22 * pace:
		var slash: String = "slash_b" if host.get("attack_up") == true else COMBO_SLASHES[combo_step]
		EFFECTS.draw(canvas, slash, foot, side, (swung - 0.07 * pace) / (0.15 * pace))
	var thrust_for := HEAVY_TIME - heavy_time
	if heavy_time > 0.0 and thrust_for >= 0.04 and thrust_for <= 0.24:
		EFFECTS.draw(canvas, "thrust", foot, side, (thrust_for - 0.04) / 0.2)
	var spun := SPIN_TIME - spin_time
	if spin_time > 0.0 and spun >= 0.1 and spun <= 0.46:
		# The ring flips with each half turn, so it reads as whirling.
		EFFECTS.draw(canvas, "spin", foot, 1 if int(spun * 12.0) % 2 == 0 else -1, (spun - 0.1) / 0.5)
	if plunge_land > 0.0:
		EFFECTS.draw(canvas, "shock", foot, side, 1.0 - plunge_land / PLUNGE_LAND_TIME)

# Paints her current move at `foot`. False means the chapter should draw her usual pose.
func draw(canvas: CanvasItem, foot: Vector2, flash := false) -> bool:
	var texture := frame()
	if texture == null:
		return false
	var side := -int(host.facing) if mirror else int(host.facing)
	canvas.draw_set_transform(foot.round(), 0.0, Vector2(side, 1))
	canvas.draw_texture_rect(texture, Rect2(-FOOT, FRAME_SIZE), false, Color(4, 4, 4) if flash else Color.WHITE)
	canvas.draw_set_transform(Vector2.ZERO)
	return true
