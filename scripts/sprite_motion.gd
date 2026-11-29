extends RefCounted

# Presentation-only motion for a frame-animated character, to bridge the gaps
# between a small number of drawn frames: squash and stretch that springs back,
# a lean that overshoots and settles, a quick turn instead of an instant mirror,
# a short blend from the previous frame into the next, a hurt shudder, and
# afterimages while leaping. Gameplay never reads any of this.

const BLEND_TIME := 0.09
const TURN_TIME := 0.16
const GHOST_LIFE := 0.24
const GHOST_EVERY := 0.04
const GHOST_TINT := Color(0.78, 0.62, 1.0)

var squash := Vector2.ONE
# Radians, positive leans toward the way the character faces.
var lean := 0.0
var lean_speed := 0.0
var lean_goal := 0.0
var shudder := 0.0
var clock := 0.0
var shown: Texture2D
var previous: Texture2D
var blend := 0.0
# Mirror scale being shown, moving between -1 and 1 while turning.
var side := 1.0
# False until advance() runs; scripted checks that never animate get the plain pose.
var live := false
var ghosts: Array[Dictionary] = []
var ghost_clock := 0.0
# Loose cloth and hair: how far, in screen pixels, they trail behind the body.
# It follows the body's speed through a soft spring, so it overshoots and swings back.
const DRAG_PER_SPEED := 0.02
const DRAG_LIMIT := 5.0
var drag := Vector2.ZERO
var drag_speed := Vector2.ZERO
var last_foot := Vector2.INF
# Where the body was last drawn: [origin, angle, scale].
var last_pose: Array = [Vector2.ZERO, 0.0, Vector2.ONE]

# Push the body out of shape; it springs back on its own.
func kick(shape: Vector2) -> void:
	squash = shape

# Throw the lean forward (positive) or back (negative); it swings and settles.
func shove(amount: float) -> void:
	# Scaled so `amount` is roughly the peak lean in radians.
	lean_speed += amount * 24.0

# Struck: snap back, shudder, and compress.
func recoil(strength := 1.0) -> void:
	lean_speed = -3.4 * strength
	shudder = minf(1.0, strength)
	squash = Vector2(0.86, 1.14)

# Throw the loose cloth and hair in a direction, in screen pixels per second.
func flick(push: Vector2) -> void:
	drag_speed += push

# The trail in the undrawn sprite's own space, for the cloth shader.
func local_drag() -> Vector2:
	return Vector2(drag.x * signf(width()), drag.y * 0.5)

func advance(delta: float, flip: float, foot: Vector2, trail: bool) -> void:
	clock += delta
	var speed := Vector2.ZERO
	if last_foot != Vector2.INF and delta > 0.0 and foot.distance_to(last_foot) < 60.0:
		speed = (foot - last_foot) / delta
	last_foot = foot
	var goal := (-speed * DRAG_PER_SPEED).limit_length(DRAG_LIMIT)
	drag_speed += ((goal - drag) * 140.0 - drag_speed * 9.0) * delta
	drag = (drag + drag_speed * delta).limit_length(DRAG_LIMIT * 1.6)
	squash = squash.lerp(Vector2.ONE, 1.0 - exp(-11.0 * delta))
	# Damped spring: a little overshoot, settled within about a third of a second.
	lean_speed += ((lean_goal - lean) * 190.0 - lean_speed * 15.0) * delta
	lean += lean_speed * delta
	shudder = maxf(0.0, shudder - delta * 4.5)
	blend = maxf(0.0, blend - delta / BLEND_TIME)
	side = move_toward(side, flip, 2.0 * delta / TURN_TIME) if live else flip
	live = true
	for i in range(ghosts.size() - 1, -1, -1):
		ghosts[i].age += delta
		if ghosts[i].age >= GHOST_LIFE:
			ghosts.remove_at(i)
	if trail and shown != null:
		ghost_clock -= delta
		if ghost_clock <= 0.0:
			ghost_clock = GHOST_EVERY
			ghosts.append({"texture": shown, "foot": foot, "angle": angle(), "scale": scale(), "age": 0.0})
	else:
		ghost_clock = 0.0

func clear() -> void:
	ghosts.clear()
	squash = Vector2.ONE
	lean = 0.0
	lean_speed = 0.0
	lean_goal = 0.0
	shudder = 0.0
	blend = 0.0
	previous = null
	drag = Vector2.ZERO
	drag_speed = Vector2.ZERO
	last_foot = Vector2.INF

# Mirror scale to draw with: thins to a sliver in the middle of a turn.
func width() -> float:
	return (1.0 if side >= 0.0 else -1.0) * maxf(0.14, absf(side))

func scale() -> Vector2:
	return Vector2(width() * squash.x, squash.y)

func angle() -> float:
	return -lean * signf(width())

# A point on the body, given relative to the foot in the undrawn pose, moved
# to where the pose now puts it. `flip` is the settled mirror scale (1 or -1).
func place(local: Vector2, flip: float) -> Vector2:
	if not live:
		return local
	var turned := Vector2(local.x * width() / flip * squash.x, local.y * squash.y)
	return turned.rotated(angle())

# `texture` is what to paint now (it may be a flash frame); `plain` names the pose.
func draw(canvas: CanvasItem, texture: Texture2D, plain: Texture2D, flip: float, foot: Vector2, rect: Rect2, extra := Vector2.ONE, tilt := 0.0) -> void:
	if not live:
		side = flip
	if plain != shown:
		if shown != null:
			previous = shown
			blend = 1.0
		shown = plain
	for ghost in ghosts:
		var fade: float = 1.0 - ghost.age / GHOST_LIFE
		canvas.draw_set_transform(ghost.foot, ghost.angle, ghost.scale)
		canvas.draw_texture_rect(ghost.texture, rect, false, Color(GHOST_TINT, 0.42 * fade * fade))
	var jitter := Vector2(sin(clock * 120.0) * 5.0, cos(clock * 93.0) * 2.0) * shudder
	last_pose = [(foot + jitter).round(), angle() + tilt, scale() * extra]
	canvas.draw_set_transform(last_pose[0], last_pose[1], last_pose[2])
	canvas.draw_texture_rect(texture, rect, false)
	if blend > 0.0 and previous != null:
		# The outgoing frame lingers for a few frames, like a drawn smear.
		canvas.draw_texture_rect(previous, rect, false, Color(1, 1, 1, 0.55 * blend))
	canvas.draw_set_transform(Vector2.ZERO)
