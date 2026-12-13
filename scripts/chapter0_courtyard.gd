extends Node2D

## The action stays in screen space. Scenery behind the road slips right
## as Xiaoyu walks right, while the leaves in front slip left.
@export_range(0.0, 1.0, 0.05) var parallax_strength: float = 1.0

@onready var clouds: Sprite2D = $Landscape/Sky/Clouds
@onready var ferry: Sprite2D = $Landscape/Lake/Ferry
@onready var lantern: Sprite2D = $Landscape/Manor/Lantern
@onready var cloud_origin: Vector2 = clouds.position
@onready var ferry_origin: Vector2 = ferry.position
@onready var lantern_rest: float = lantern.rotation
@onready var paper: ShaderMaterial = $Paper.material

var time: float = 0.0
var travel: float = 0.0
var rain: float = 0.0
var dialogue: float = 0.0


func advance(delta: float, player_x: float, catching: bool, talking: bool) -> void:
	# Unlike the dialogue timer, the weather never resets on a phase change.
	time += delta
	var target: float = clampf((player_x - 125.0) / 815.0, -0.13, 1.0) * parallax_strength
	travel = lerpf(travel, target, 1.0 - exp(-8.0 * delta))
	$Landscape/Sky.position.x = 38.0 * travel
	$Landscape/Mountains.position.x = 32.0 * travel
	$Landscape/Hills.position.x = 26.0 * travel
	$Landscape/Lake.position.x = 21.0 * travel
	$Landscape/Bank.position.x = 10.0 * travel
	$Foreground.position.x = -51.0 * travel
	clouds.position.x = cloud_origin.x + 13.0 * sin(time * 0.081)
	ferry.position = ferry_origin + Vector2(12.0 * sin(time * 0.14), 0.7 * sin(time * 1.7))
	lantern.rotation = lantern_rest + 0.026 * sin(time * 1.52) + 0.011 * sin(time * 2.76)
	rain = move_toward(rain, float(catching), delta * 1.15)
	dialogue = move_toward(dialogue, float(talking), delta * 5.0)
	paper.set_shader_parameter(&"rain", rain)
	paper.set_shader_parameter(&"dialogue", dialogue)
	queue_redraw()


func _draw() -> void:
	# Short glints follow the moon's reflection between the bridge and the bank.
	for i in 17:
		var wave: float = time * (1.6 + i % 3 * 0.36) + i * 2.41
		var glint := Vector2(378 + travel * 31.0 + 25 * sin(i * 8.5) + 4 * sin(wave), 259 + i * 3.7)
		var span: float = 3.0 + 10.0 * (0.5 + 0.5 * cos(wave))
		draw_line(glint, glint + Vector2(span, 0), Color(1.0, 0.93, 0.68, 0.26 + 0.25 * cos(wave)), 1.0, true)

	# Two speeds of fine slanting rain, below the playable drops.
	for i in 138:
		var near: bool = i % 4 == 0
		var speed: float = (265.0 if near else 127.0) + (i % 9) * 7.0
		var y: float = fposmod(i * 53.8 + time * speed, 466.0)
		var x: float = fposmod(i * 316.71 - y * 0.095, 960.0)
		var length: float = (11.0 if near else 4.0) + i % 5
		var fade: float = 1.0 - smoothstep(407.0, 461.0, y)
		var tint := Color(0.95, 0.89, 0.92, (0.34 if near else 0.21) * fade)
		var point := Vector2(x, y)
		draw_line(point, point + Vector2(0.095, -1.0) * length, tint, 1.0, true)

	# Short, flattened rings appear only on the wet paving.
	for i in 19:
		var cycle: float = time * (0.58 + (i % 4) * 0.17) + i * 0.743
		var age: float = fposmod(cycle, 1.0)
		if age > 0.57:
			continue
		var x: float = fposmod(53.7 * i + floorf(cycle) * 371.7, 960.0)
		var y: float = 425.0 + fposmod(17.7 * i + floorf(cycle) * 13.3, 26.0)
		draw_set_transform(Vector2(x, y), 0.0, Vector2(1.0, 0.22))
		draw_arc(Vector2.ZERO, 1.0 + age * 21.0, 0, TAU, 18, Color(1.0, 0.8, 0.65, 0.47 - age * 0.8))
	draw_set_transform(Vector2.ZERO)
