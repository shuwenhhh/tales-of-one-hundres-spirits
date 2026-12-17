extends RefCounted

# Only the luminous petal core collides. Light trails and shed fragments are decoration.
var items: Array[Dictionary] = []

func launch(origin: Vector2, target: Vector2, variant: int, pattern: String = "stream") -> void:
	var side: float = signf(target.x - origin.x)
	var span: float = absf(target.x - origin.x)
	var lift: float = 60.0 + variant * 24.0
	var finish: Vector2 = target + Vector2(0, (variant-1)*(36.0 if pattern == "fan" else 17.0))
	if pattern == "fan":
		lift = 45.0+variant*16.0
	items.append({"position": origin, "old": origin, "p0": origin,
		"p1": origin + Vector2(side * span * 0.17, -lift),
		"p2": finish + Vector2(-side * span * 0.32, -lift * 0.65), "p3": finish,
		"duration": maxf(1.05, span / 265.0), "age": 0.0, "variant": variant, "pattern": pattern,
		"reflected": false, "counter": false, "alive": true, "fade": 0.55,
		"velocity": Vector2.ZERO, "trail": PackedVector2Array([origin])})

func advance(delta: float) -> void:
	for shot: Dictionary in items:
		shot.old = shot.position
		if not shot.alive:
			shot.fade -= delta
			continue
		shot.age += delta
		var previous: Vector2 = shot.position
		var t: float = shot.age / shot.duration
		if shot.reflected or t > 1.0:
			shot.position += shot.velocity * delta
		else:
			var u: float = clampf(t, 0.0, 1.0)
			shot.position = pow(1.0-u, 3) * shot.p0 + 3.0 * pow(1.0-u, 2) * u * shot.p1 + 3.0 * (1.0-u) * u*u * shot.p2 + u*u*u * shot.p3
			shot.velocity = (shot.position - previous) / maxf(delta, 0.0001)
		var history: PackedVector2Array = shot.trail
		if history[-1].distance_to(shot.position) >= 1.5:
			history.append(shot.position)
		while history.size() > 44 or (history.size() > 2 and history[0].distance_to(shot.position) > 190.0):
			history.remove_at(0)
		shot.trail = history
		if shot.age > 6.0 or shot.position.x < -40 or shot.position.x > 1000 or shot.position.y > 460:
			shot.alive = false
	items = items.filter(func(shot: Dictionary) -> bool: return shot.fade > 0.0)

func reflect(shot: Dictionary, target: Vector2, can_counter: bool) -> void:
	shot.reflected = true
	shot.counter = can_counter
	shot.velocity = (target - shot.position).normalized() * 380.0
	shot.trail = PackedVector2Array([shot.position])

func bloom(canvas: CanvasItem, at: Vector2, scale_size: float, opacity: float, angle: float) -> void:
	for petal in 5:
		var direction: Vector2 = Vector2.from_angle(angle + petal * TAU / 5.0)
		var side: Vector2 = direction.orthogonal()
		var points: PackedVector2Array = PackedVector2Array([at, at + (direction * 4.0 + side * 2.1) * scale_size,
			at + direction * 7.0 * scale_size, at + (direction * 4.0 - side * 2.1) * scale_size])
		canvas.draw_colored_polygon(points, Color(0.85, 0.71, 0.94, opacity))
	canvas.draw_circle(at, 2.3 * scale_size, Color(1.0, 0.92, 0.77, opacity), true, -1, true)

func glowing_petal(canvas: CanvasItem, at: Vector2, size: float, opacity: float, angle: float, pulse: float) -> void:
	# One rounded, asymmetric petal with a tapered base, not a radial star/flower.
	var silhouette: PackedVector2Array = PackedVector2Array()
	for index in 13:
		var t: float = float(index) / 12.0
		silhouette.append(Vector2(-9, 0).bezier_interpolate(Vector2(-3, -8), Vector2(8, -7), Vector2(9, -1), t))
	for index in range(1, 13):
		var t: float = float(index) / 12.0
		silhouette.append(Vector2(9, -1).bezier_interpolate(Vector2(11, 6), Vector2(-1, 8), Vector2(-9, 0), t))
	var flutter: float = 0.85 + 0.15 * sin(pulse * 1.9)
	# Layered soft light follows the petal silhouette and gently breathes.
	var shine: float = 0.78 + 0.22 * pow(0.5 + 0.5 * sin(pulse * 3.0), 2.0)
	for layer in [2.0, 1.55, 1.22]:
		var halo: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in silhouette:
			halo.append(at + (point * Vector2(1.0, flutter) * size * layer).rotated(angle))
		canvas.draw_colored_polygon(halo, Color(0.83, 0.70, 1.0, opacity * shine * 0.055))
	var body: PackedVector2Array = PackedVector2Array()
	var wash: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in silhouette:
		body.append(at + (point * Vector2(1.0, flutter) * size).rotated(angle))
		wash.append(at + ((point * 0.70 + Vector2(0.3, -0.8)) * Vector2(1.0, flutter) * size).rotated(angle))
	canvas.draw_colored_polygon(body, Color(0.79, 0.61, 0.93, opacity))
	canvas.draw_colored_polygon(wash, Color(0.98, 0.86, 0.98, opacity * shine))
	var edge: PackedVector2Array = PackedVector2Array(body)
	edge.append(body[0])
	canvas.draw_polyline(edge, Color(0.94, 0.77, 1.0, opacity * 0.8), maxf(0.5, size * 0.6), true)
	var vein: PackedVector2Array = PackedVector2Array()
	for point in [Vector2(-6, 0), Vector2(-1, -1.3), Vector2(4, -2.0), Vector2(6, -1.7)]:
		vein.append(at + (point * size).rotated(angle))
	canvas.draw_polyline(vein, Color(1.0, 0.98, 0.91, opacity * shine), maxf(0.55, size * 1.1), true)

func draw(canvas: CanvasItem) -> void:
	for shot: Dictionary in items:
		var opacity: float = clampf(shot.fade / 0.55, 0.0, 1.0)
		var trail: PackedVector2Array = shot.trail
		if trail.size() < 2:
			continue
		var pearl: Color = Color("fff3df") if shot.reflected else Color("ebd3ef")
		for strand in 5:
			var points: PackedVector2Array = PackedVector2Array()
			var colors: PackedColorArray = PackedColorArray()
			for index in trail.size():
				var t: float = float(index) / (trail.size() - 1)
				var tangent: Vector2 = trail[mini(index + 1, trail.size() - 1)] - trail[maxi(index - 1, 0)]
				var spread: float = (strand - 2) * 2.2 * (1.0 - t)
				spread += sin(t * 6.0 + strand + shot.variant) * 2.2 * (1.0 - t)
				points.append(trail[index] + tangent.normalized().orthogonal() * spread)
				var tint: Color = pearl if strand % 2 == 0 else Color("d69fca")
				tint.a = pow(t, 0.8) * (0.75 if strand == 2 else 0.36) * opacity
				colors.append(tint)
			if strand == 2:
				canvas.draw_polyline(points, Color(pearl, 0.045 * opacity), 8.0, true)
			canvas.draw_polyline_colors(points, colors, 1.3 if strand == 2 else 0.65, true)
		for index in range(2, trail.size() - 2, 6):
			var t: float = float(index) / trail.size()
			var at: Vector2 = trail[index] + Vector2(sin(index * 2.1 + shot.variant) * 6, cos(index * 1.6) * 5)
			canvas.draw_circle(at, 0.7 + t * 0.45, Color(pearl, t * 0.55 * opacity), true, -1, true)
			if index % 3 == 2:
				glowing_petal(canvas, at + Vector2(2, 3), 0.23, 0.50 * t * opacity, index * 0.4 + shot.age, shot.age + index)
		if shot.alive:
			var head: Vector2 = shot.position
			var velocity: Vector2 = shot.velocity
			var angle: float = velocity.angle() + sin(shot.age * 2.0 + shot.variant) * 0.32
			glowing_petal(canvas, head, 1.12, opacity, angle, shot.age + shot.variant * 1.7)

func draw_branch(canvas: CanvasItem, hand: Vector2, facing: float, clock: float, charge: float) -> Vector2:
	var points: PackedVector2Array = PackedVector2Array([hand, hand + Vector2(facing * 18, -5), hand + Vector2(facing * 34, -17), hand + Vector2(facing * 55, -22)])
	canvas.draw_polyline(points, Color("393047"), 3.0, true)
	canvas.draw_polyline(points, Color("a48b96"), 1.0, true)
	for index in 3:
		var root: Vector2 = points[index + 1]
		for flower in 4 - index:
			var at: Vector2 = root + Vector2(sin(clock * 1.3 + flower) * 1.5, 4 + flower * 5)
			bloom(canvas, at, 0.40 - flower * 0.055, 0.9, flower * 0.9)
		canvas.draw_line(root, root + Vector2(-facing * 6, -4), Color("8f9b91"), 2.0, true)
	var tip: Vector2 = points[-1]
	if charge > 0:
		for index in 3:
			var at: Vector2 = tip + Vector2(-facing * (8 + index * 7), -12 - index * 10) + Vector2(sin(clock * 3 + index) * 3, cos(clock * 2 + index) * 3)
			glowing_petal(canvas, at, 0.40 + charge * 0.35, charge, clock * 0.5 + index, clock + index)
	return tip
