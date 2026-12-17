extends RefCounted

const TURN_DURATION: float = 0.42
const PREPARE_DURATION: float = 0.22
const JUMP_HANDS: Array[Vector2] = [Vector2(34,-71),Vector2(32,-62),Vector2(24,-54),Vector2(23,-47),Vector2(26,-73),Vector2(30,-87),Vector2(33,-93),Vector2(40,-99),Vector2(49,-101),Vector2(54,-100),Vector2(48,-89),Vector2(41,-85),Vector2(35,-68),Vector2(31,-58),Vector2(32,-63),Vector2(35,-71)]
# These are raw screen-space palm offsets in an atlas that really turns left -> right.
const TURN_HANDS: Array[Vector2] = [Vector2(-40,-73),Vector2(-32,-72),Vector2(-28,-71),Vector2(-24,-71),Vector2(23,-71),Vector2(34,-73),Vector2(32,-73),Vector2(34,-73)]
var jump: Array[Texture2D] = []
var turn: Array[Texture2D] = []
var progress: float = 0.0
var turning: bool = false

func _init() -> void:
	for index in 16:
		# Formatted frame paths are all checked by verify_wisteria_motion.gd.
		# lint:ignore missing_resource
		jump.append(load("res://assets/chapter2/wisteria/motion_smooth/jump/jump-%02d.png" % index))
	for index in 8:
		# lint:ignore missing_resource
		turn.append(load("res://assets/chapter2/wisteria/motion_smooth/turn/turn-%02d.png" % index))

func advance(delta: float, facing: int, allowed: bool) -> void:
	var target: float = 0.0 if facing < 0 else 1.0
	if not allowed:
		progress = target
	else:
		progress = move_toward(progress, target, delta/TURN_DURATION)
	turning = not is_equal_approx(progress, target)

func turn_index() -> int:
	return clampi(roundi(progress*7.0), 0, 7)

func turn_hand() -> Vector2:
	var t: float = progress*7.0
	var index: int = clampi(floori(t), 0, 7)
	return TURN_HANDS[index].lerp(TURN_HANDS[mini(index+1, 7)], t-index)

func jump_index(state: String, time: float, duration: float, landing: float) -> int:
	match state:
		"leap_prepare":
			return clampi(int(time/PREPARE_DURATION*4.0), 0, 3)
		"leap_rise", "hover_rise":
			return 4+clampi(int(time/duration*4.0), 0, 3)
		"air_cast":
			if time < 0.62:
				return 6+mini(1, int(time/0.31))
			return 8+clampi(int((time-0.62)/0.18), 0, 2)
		"hover":
			return 6+int(time*0.8)%2
		"leap_dive", "hover_fall":
			return 10+clampi(int(time/duration*3.0), 0, 2)
		"backhop", "vault", "opening_retreat":
			var frames: Array[int] = [3,4,5,6,10,11,12]
			return frames[clampi(int(time/duration*7.0), 0, 6)]
		"recover", "rest":
			if landing > 0.0:
				return 13+clampi(int((0.24-landing)/0.24*3.0), 0, 2)
	return -1
