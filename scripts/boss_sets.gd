extends RefCounted

# A spirit's skill sets. Each set is a short run of attacks with a name. When
# one has played out, the next is drawn at random, never the same set twice
# running, so a fight is a string of recognisable combinations in an order
# that cannot be learned by heart. The name of the set being played shows for
# a moment under the spirit's bar.

const LANG := preload("res://scripts/lang.gd")
const SHOW_TIME := 2.4

# Each entry: [name, [attack, attack, ...]].
var sets: Array = []
var current := -1
var step := 0
var shown := 0.0
var rng := RandomNumberGenerator.new()

func _init(entries: Array) -> void:
	sets = entries
	rng.randomize()

func reset() -> void:
	current = -1
	step = 0
	shown = 0.0

func title() -> String:
	return str(sets[current][0]) if current >= 0 else ""

# The next attack, drawing a new set when the last one is finished.
func next() -> String:
	if current < 0 or step >= (sets[current][1] as Array).size():
		var drawn := rng.randi_range(0, sets.size() - 1)
		if drawn == current and sets.size() > 1:
			drawn = (drawn + 1 + rng.randi_range(0, sets.size() - 2)) % sets.size()
		current = drawn
		step = 0
		shown = SHOW_TIME
	step += 1
	return str(sets[current][1][step - 1])

func tick(delta: float) -> void:
	shown = maxf(0.0, shown - delta)

# The set's name, centred under the bar whose middle is at `centre`.
func draw(canvas: CanvasItem, font: Font, centre: Vector2) -> void:
	if shown <= 0.0 or current < 0:
		return
	var fade := clampf(minf(shown, SHOW_TIME - shown) / 0.35, 0.0, 1.0)
	var text := "「" + LANG.t(title()) + "」"
	canvas.draw_string(font, centre + Vector2(-159, 1), text, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 14, Color(0, 0, 0, 0.7 * fade))
	canvas.draw_string(font, centre + Vector2(-160, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 14, Color(1.0, 0.9, 0.72, fade))
