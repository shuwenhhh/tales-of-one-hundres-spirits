extends RefCounted

# The close-up portraits of a conversation, as chapter one draws them: Xiaoyu at
# the bottom left, the spirit at the bottom right, in place of the small actors
# on the stage. Chapters two to four share this. Each sheet is a row of three
# 512 pixel cells: calm, shaken, afterwards.

const CELL := 512.0
const SIZE := 260.0
const FADE := 0.3
const GIRL_AT := Vector2(-30, 260)
const SPIRIT_AT := Vector2(720, 260)

var girl: Texture2D
var spirit: Texture2D
# A conversation is on screen, and how far the portraits have faded in.
var on := false
var shown := 0.0
var spirit_shown := 0.0
var girl_column := 0
var spirit_column := 0

func _init(chapter: int) -> void:
	girl = _pixel("res://assets/chapter1/story_dialogue/portraits.png")
	spirit = _pixel("res://assets/chapter%d/story_dialogue/portraits.png" % chapter)

static func _pixel(path: String) -> Texture2D:
	var texture := CanvasTexture.new()
	texture.diffuse_texture = load(path)
	texture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return texture

# Called every frame: whether a conversation is showing, whether the spirit is
# there to be seen, and which of the three drawings each of them wears.
func tick(delta: float, talking: bool, spirit_here: bool, girl_face: int, spirit_face: int) -> void:
	on = talking
	shown = move_toward(shown, 1.0 if talking else 0.0, delta / FADE)
	spirit_shown = move_toward(spirit_shown, 1.0 if talking and spirit_here else 0.0, delta / FADE)
	if talking:
		girl_column = girl_face
		spirit_column = spirit_face

func visible() -> bool:
	return shown > 0.0

# They rise a little as they fade in.
func draw(canvas: CanvasItem) -> void:
	if shown <= 0.0:
		return
	var eased := shown * shown * (3.0 - 2.0 * shown)
	var rise := Vector2(0, (1.0 - eased) * 16.0)
	canvas.draw_texture_rect_region(girl, Rect2(GIRL_AT + rise, Vector2(SIZE, SIZE)), Rect2(girl_column * CELL, 0, CELL, CELL), Color(1, 1, 1, eased))
	if spirit_shown > 0.0:
		var there := minf(eased, spirit_shown * spirit_shown * (3.0 - 2.0 * spirit_shown))
		canvas.draw_texture_rect_region(spirit, Rect2(SPIRIT_AT + Vector2(0, (1.0 - there) * 16.0), Vector2(SIZE, SIZE)), Rect2(spirit_column * CELL, 0, CELL, CELL), Color(1, 1, 1, there))
