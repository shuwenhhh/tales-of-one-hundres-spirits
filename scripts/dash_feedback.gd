extends Node

var ghosts: Array[Dictionary] = []
var active_last: bool = false
var interval: float = 0.0
var sound: AudioStreamPlayer = AudioStreamPlayer.new()

func _ready() -> void:
	add_child(sound)
	sound.stream = load("res://assets/audio/dash_effect/dash.wav")
	sound.volume_db = -12.0
	if AudioServer.get_bus_index("SFX") >= 0:
		sound.bus = "SFX"

func advance(delta: float, active: bool, foot: Vector2, facing: int, texture: Texture2D) -> void:
	for ghost: Dictionary in ghosts:
		ghost.life -= delta
	ghosts = ghosts.filter(func(g: Dictionary) -> bool: return g.life > 0.0)
	if active and not active_last:
		sound.play()
		interval = 0.0
	if active:
		interval -= delta
		if interval <= 0.0:
			ghosts.append({"foot": foot.round(), "facing": facing, "texture": texture, "life": 0.28})
			interval = 0.025
	else:
		interval = 0.0
	active_last = active

func paint(canvas: Node2D) -> void:
	for ghost: Dictionary in ghosts:
		var texture: Texture2D = ghost.texture
		var size: Vector2 = texture.get_size()
		canvas.draw_set_transform(ghost.foot, 0.0, Vector2(ghost.facing, 1))
		canvas.draw_texture_rect(texture, Rect2(Vector2(-floorf(size.x / 2.0), -size.y), size), false, Color(0.55, 0.85, 1.0, 0.48 * float(ghost.life) / 0.28))
	canvas.draw_set_transform(Vector2.ZERO)
