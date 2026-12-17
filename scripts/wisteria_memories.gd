extends RefCounted

# Small transparent illustrations, drawn between the existing conversation
# portraits. The chapter keeps the original scenery, input and dialogue UI.
const WRITING: Texture2D = preload("res://assets/chapter2/story/secret_poem_cutout.png")
const WELL: Texture2D = preload("res://assets/chapter2/story/well_reflection_cutout.png")
const CENTER: Vector2 = Vector2(480, 205)
const BOUNDS: Vector2 = Vector2(300, 260)
const FADE: float = 0.35
var current_key: String = ""
var current: Texture2D
var previous: Texture2D
var blend: float = 1.0
var on: bool = false

func show_memory(key: String) -> void:
	if key == current_key:
		return
	previous = current
	current_key = key
	current = WRITING if key == "writing" else (WELL if key == "well" else null)
	blend = 0.0

func advance(delta: float, allowed: bool) -> void:
	if allowed:
		blend = minf(1.0, blend + delta / FADE)
		if blend >= 1.0:
			previous = null
	on = allowed and (current != null or previous != null)

func draw(canvas: CanvasItem) -> void:
	if not on:
		return
	var t: float = smoothstep(0.0, 1.0, blend)
	if previous != null:
		draw_cutout(canvas, previous, 1.0-t)
	if current != null:
		draw_cutout(canvas, current, t)

func draw_cutout(canvas: CanvasItem, art: Texture2D, alpha: float) -> void:
	var art_size: Vector2 = art.get_size()
	art_size *= minf(BOUNDS.x / art_size.x, BOUNDS.y / art_size.y)
	canvas.draw_texture_rect(art, Rect2(CENTER-art_size/2.0, art_size), false, Color(1, 1, 1, alpha))
