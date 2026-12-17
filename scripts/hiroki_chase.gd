extends RefCounted

const TILE := 21.0
const BOARD_ORIGIN := Vector2(238, 178)
const RUNNER_SPEED := 105.0
const BURST_SPEED := 143.0
const BURST_TIME := 1.25
const RELEASE_TIME := 2.4
const SHORTCUT_TIME := 23.0
const SHORTCUT_SPEED := 225.0
const START := Vector2i(9, 7)
const HUNTER_START := Vector2i(21, 1)
const DIRECTIONS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]
const BURST_LIGHTS: Array[Vector2i] = [Vector2i(1, 1), Vector2i(19, 1), Vector2i(3, 7), Vector2i(19, 9)]
const LAYOUT: Array[String] = [
	"#######################",
	"#.....#.........#.....#",
	"#.###.#.###.###.#.###.#",
	"#.#...#...#.#...#...#.#",
	"#.#.#####.#.#.#####.#.#",
	"#..........#..........#",
	"#.###.#.#.#####.#.###.#",
	"#...#.#.........#.#...#",
	"###.#.###.#.#.###.#.###",
	"#.........#.#.........#",
	"#######################",
]

var elapsed: float
var runner: Vector2
var pursuer: Vector2
var runner_cell: Vector2i
var pursuer_cell: Vector2i
var runner_to: Vector2i
var pursuer_to: Vector2i
var direction: Vector2i
var turn: Vector2i
var pursuer_direction: Vector2i
var burst_left: float
var collected: int
var caught: bool
var lights: Dictionary[Vector2i, bool] = {}

func reset() -> void:
	elapsed = 0.0
	runner_cell = START
	pursuer_cell = HUNTER_START
	runner_to = START
	pursuer_to = HUNTER_START
	runner = _center(START)
	pursuer = _center(HUNTER_START)
	direction = Vector2i.ZERO
	turn = Vector2i.ZERO
	pursuer_direction = Vector2i.DOWN
	burst_left = 0.0
	collected = 0
	caught = false
	lights.clear()
	for y in LAYOUT.size():
		for x in LAYOUT[y].length():
			var cell := Vector2i(x, y)
			if cell != START and cell != HUNTER_START and is_corridor(cell):
				lights[cell] = cell in BURST_LIGHTS

func queue_turn(next: Vector2i) -> void:
	turn = next

func shortcuts_open() -> bool:
	return elapsed >= SHORTCUT_TIME

func advance(delta: float) -> void:
	if caught:
		return
	elapsed += delta
	burst_left = maxf(0.0, burst_left - delta)
	_move_runner(delta * (BURST_SPEED if burst_left > 0.0 else RUNNER_SPEED))
	if elapsed < RELEASE_TIME:
		return
	_move_pursuer(delta)
	caught = runner.distance_squared_to(pursuer) <= 11.0 * 11.0

func _move_runner(distance: float) -> void:
	# A reversal works immediately, while perpendicular turns wait for a junction.
	if runner_to != runner_cell and turn == -direction:
		var previous_cell := runner_cell
		runner_cell = runner_to
		runner_to = previous_cell
		direction = turn
		turn = Vector2i.ZERO
	while distance > 0.0:
		if runner_cell == runner_to:
			if turn != Vector2i.ZERO and is_corridor(runner_cell + turn):
				direction = turn
				turn = Vector2i.ZERO
			runner_to = runner_cell + direction
			if runner_to == runner_cell:
				return
			if not is_corridor(runner_to):
				runner_to = runner_cell
				return
		var next := _center(runner_to)
		var gap := runner.distance_to(next)
		runner = runner.move_toward(next, distance)
		if distance < gap:
			return
		distance -= gap
		runner_cell = runner_to
		if lights.has(runner_cell):
			if lights[runner_cell]:
				burst_left = BURST_TIME
			lights.erase(runner_cell)
			collected += 1

func _move_pursuer(delta: float) -> void:
	if shortcuts_open():
		# The last section is bounded even against a perfect route. Once the wall
		# shortcuts open, Hiroki can run directly at Xiaoyu faster than her boost.
		var offset := runner - pursuer
		pursuer = pursuer.move_toward(runner, SHORTCUT_SPEED * delta)
		if absf(offset.x) > absf(offset.y):
			pursuer_direction = Vector2i.RIGHT if offset.x > 0.0 else Vector2i.LEFT
		elif not is_zero_approx(offset.y):
			pursuer_direction = Vector2i.DOWN if offset.y > 0.0 else Vector2i.UP
		return

	var distance := (87.0 + (elapsed - RELEASE_TIME) * 1.35) * delta
	while distance > 0.0:
		if pursuer_cell == pursuer_to:
			var goal := runner_to
			if pursuer.distance_to(runner) > TILE * 3.5 and elapsed >= 6.0 and direction != Vector2i.ZERO:
				# Cut toward where Xiaoyu is headed, as long as the corridor continues.
				for _i in 2:
					if not is_corridor(goal + direction):
						break
					goal += direction
			pursuer_to = _next_step(pursuer_cell, goal)
			if pursuer_to == pursuer_cell:
				# They may be in the middle of the same edge.
				pursuer_to = _next_step(pursuer_cell, runner_cell)
				if pursuer_to == pursuer_cell:
					return
			pursuer_direction = pursuer_to - pursuer_cell
		var next := _center(pursuer_to)
		var gap := pursuer.distance_to(next)
		pursuer = pursuer.move_toward(next, distance)
		if distance < gap:
			return
		distance -= gap
		pursuer_cell = pursuer_to

func _next_step(start: Vector2i, goal: Vector2i) -> Vector2i:
	if start == goal:
		return start
	var frontier: Array[Vector2i] = [goal]
	var visited: Dictionary[Vector2i, bool] = {goal: true}
	var index := 0
	while index < frontier.size():
		var cell := frontier[index]
		index += 1
		for delta in DIRECTIONS:
			var neighbor := cell + delta
			if not is_corridor(neighbor) or visited.has(neighbor):
				continue
			if neighbor == start:
				return cell
			visited[neighbor] = true
			frontier.append(neighbor)
	return start

func is_corridor(cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < LAYOUT.size() and cell.x >= 0 and cell.x < LAYOUT[cell.y].length() and LAYOUT[cell.y][cell.x] == "."

func _center(cell: Vector2i) -> Vector2:
	return BOARD_ORIGIN + (Vector2(cell) + Vector2(0.5, 0.5)) * TILE

func draw(canvas: CanvasItem) -> void:
	var size := Vector2(LAYOUT[0].length(), LAYOUT.size()) * TILE
	var wall_base := Color("413041") if shortcuts_open() else Color("1c3c50")
	var wall_lip := Color("885a59") if shortcuts_open() else Color("39647b")
	var wall_edge := Color("2f2235") if shortcuts_open() else Color("12283a")
	canvas.draw_rect(Rect2(BOARD_ORIGIN, size), Color("122838"))
	for y in LAYOUT.size():
		for x in LAYOUT[y].length():
			if is_corridor(Vector2i(x, y)):
				continue
			var at := BOARD_ORIGIN + Vector2(x, y) * TILE
			canvas.draw_rect(Rect2(at, Vector2(TILE, TILE)), wall_base)
			if is_corridor(Vector2i(x, y - 1)):
				canvas.draw_rect(Rect2(at, Vector2(TILE, 2)), wall_lip)
			if is_corridor(Vector2i(x, y + 1)):
				canvas.draw_rect(Rect2(at + Vector2(0, TILE - 2), Vector2(TILE, 2)), wall_edge)
			if is_corridor(Vector2i(x - 1, y)):
				canvas.draw_rect(Rect2(at, Vector2(2, TILE)), wall_lip)
			if is_corridor(Vector2i(x + 1, y)):
				canvas.draw_rect(Rect2(at + Vector2(TILE - 2, 0), Vector2(2, TILE)), wall_edge)
	canvas.draw_rect(Rect2(BOARD_ORIGIN, size), wall_lip, false, 1)
	for cell in lights:
		var at := _center(cell).round()
		if lights[cell]:
			canvas.draw_rect(Rect2(at - Vector2(4, 4), Vector2(9, 9)), Color("bff3cc"), false, 1)
			canvas.draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), Color("f2e4a8"))
		else:
			canvas.draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), Color("e5c592"))
	if not caught:
		_draw_runner(canvas)
	_draw_pursuer(canvas)

func _draw_runner(canvas: CanvasItem) -> void:
	var look := Vector2(direction).angle()
	canvas.draw_set_transform(runner.round(), look)
	if burst_left > 0.0:
		canvas.draw_circle(Vector2.ZERO, 9.0, Color(0.55, 0.88, 0.73, 0.3), false, 1.0)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-8, 0), Vector2(-4, -5), Vector2(4, -5), Vector2(7, 0),
		Vector2(4, 6), Vector2(-4, 6),
	]), Color("80d5c2"))
	canvas.draw_rect(Rect2(0, -2, 4, 5), Color("e1f4dd"))
	canvas.draw_rect(Rect2(2, -1, 2, 2), Color("223b52"))
	canvas.draw_set_transform(Vector2.ZERO)

func _draw_pursuer(canvas: CanvasItem) -> void:
	var mouth := roundf(2.0 + (sin(elapsed * 23.0) + 1.0) * 2.2)
	if shortcuts_open():
		var tail := Vector2(pursuer_direction) * 8.0
		for i in range(1, 4):
			canvas.draw_circle(pursuer - tail * i, 6.0, Color(0.93, 0.39, 0.35, 0.17 / i))
	canvas.draw_set_transform(pursuer.round(), Vector2(pursuer_direction).angle())
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-9, 7), Vector2(-9, -6), Vector2(-5, -9),
		Vector2(8, -7), Vector2(10, -mouth), Vector2(-1, 0),
		Vector2(10, mouth), Vector2(8, 7), Vector2(-5, 9),
	]), Color("e68471") if elapsed >= RELEASE_TIME else Color("795262"))
	canvas.draw_rect(Rect2(0, -6, 4, 3), Color("f4d798"))
	canvas.draw_set_transform(Vector2.ZERO)
