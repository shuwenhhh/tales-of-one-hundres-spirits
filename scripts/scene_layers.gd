extends RefCounted

# What makes each chapter's stage feel alive. The stage itself is one painting;
# this script moves parts of it and adds
# things that drift through it:
#   - a shader that swings what hangs (lanterns, wind chimes, flower clusters),
#     flutters ribbons and banners, ripples water, bobs the foxfire wisps and
#     makes distant windows twinkle, each inside its own rectangle;
#   - glows over flames, the moon and the lotus, which flicker or breathe;
#   - drifting things drawn in code: petals, fireflies, bamboo leaves, sparks;
#   - a layer of mist that slides from side to side.
# Everything is drawn behind the actors and none of it touches the fight.

const FLOOR_BAND := 452.0
const AIR_ALPHA := 0.38
const DRIFT := 36.0
const LIMIT := 40

enum { SWING, FLUTTER, RIPPLE, BOB, TWINKLE }

# Moving parts of each painting: [left, top, right, bottom, pixels of travel, kind].
# A swinging rectangle pivots on its top edge; a fluttering one is pinned there.
const PARTS := {
	1: [
		[118, 148, 202, 282, 7, SWING], [335, 185, 395, 288, 8, SWING], [418, 112, 478, 202, 6, SWING],
		[585, 145, 650, 246, 8, SWING], [800, 140, 865, 244, 8, SWING], [0, 80, 40, 140, 3, SWING],
		[255, 417, 380, 433, 2, RIPPLE], [500, 419, 630, 437, 2, RIPPLE], [690, 423, 800, 437, 2, RIPPLE],
		[530, 262, 960, 362, 0, TWINKLE], [245, 232, 330, 262, 0, TWINKLE],
	],
	2: [
		[178, 118, 208, 268, 6, FLUTTER], [90, 135, 114, 222, 4, FLUTTER], [12, 140, 38, 228, 4, FLUTTER],
		[240, 108, 265, 218, 5, FLUTTER], [455, 118, 492, 202, 6, FLUTTER], [527, 92, 556, 200, 7, FLUTTER],
		[146, 128, 178, 288, 7, SWING], [262, 116, 296, 236, 7, SWING],
		[32, 18, 84, 132, 5, SWING], [188, 88, 228, 198, 5, SWING], [243, 18, 288, 112, 4, SWING],
		[352, 22, 398, 118, 4, SWING], [472, 68, 514, 172, 5, SWING], [300, 120, 340, 200, 5, SWING],
		[570, 95, 608, 152, 4, SWING], [860, 285, 960, 348, 3, SWING], [14, 240, 40, 300, 3, SWING], [98, 238, 126, 300, 3, SWING],
		[255, 372, 662, 420, 2, RIPPLE], [215, 240, 275, 268, 0, TWINKLE], [600, 288, 650, 308, 0, TWINKLE],
	],
	3: [
		[26, 92, 104, 238, 7, SWING], [312, 58, 392, 198, 8, SWING], [226, 168, 268, 242, 5, SWING],
		[266, 232, 300, 292, 5, SWING], [342, 212, 380, 270, 5, SWING], [806, 92, 872, 202, 8, SWING],
		[898, 18, 960, 162, 6, SWING], [740, 220, 774, 278, 5, SWING], [832, 202, 860, 252, 4, SWING],
		[153, 128, 192, 238, 5, FLUTTER], [316, 268, 337, 322, 4, FLUTTER], [863, 243, 887, 302, 4, FLUTTER], [913, 248, 942, 307, 4, FLUTTER],
		[358, 290, 400, 348, 6, BOB], [634, 256, 676, 316, 6, BOB], [704, 172, 746, 232, 6, BOB], [800, 274, 844, 330, 6, BOB],
		[128, 292, 232, 328, 0, TWINKLE],
	],
	4: [
		# Lanterns on the silk drapes and the reflections below the bridge.
		[437, 299, 461, 349, 2, SWING], [553, 307, 572, 344, 1.5, SWING],
		[782, 299, 805, 349, 2, SWING],
		[539, 428, 596, 448, 1, RIPPLE], [651, 428, 699, 448, 1, RIPPLE],
	],
}

# Lights: [x, y, radius, colour, kind]. A flame flickers, a moon and a lotus breathe, a wisp pulses.
const LIGHTS := {
	1: [[160, 205, 64, Color("ffb36a"), "flame"], [365, 222, 56, Color("ffb36a"), "flame"], [447, 148, 50, Color("ffb36a"), "flame"],
		[616, 185, 56, Color("ffb36a"), "flame"], [832, 182, 56, Color("ffb36a"), "flame"], [700, 60, 84, Color("e8ecff"), "moon"]],
	2: [[380, 138, 130, Color("fff1d0"), "moon"], [370, 388, 38, Color("ffd9ec"), "lotus"], [578, 396, 40, Color("ffd9ec"), "lotus"],
		[596, 348, 30, Color("ffd9ec"), "lotus"], [325, 360, 26, Color("ffd9ec"), "lotus"],
		[228, 346, 40, Color("ffc76a"), "flame"], [690, 360, 40, Color("ffc76a"), "flame"], [100, 466, 44, Color("ffc76a"), "flame"],
		[818, 452, 44, Color("ffc76a"), "flame"], [775, 386, 36, Color("ffc76a"), "flame"]],
	3: [[762, 70, 104, Color("e6efff"), "moon"], [378, 326, 30, Color("6fb6ff"), "wisp"], [655, 292, 30, Color("6fb6ff"), "wisp"],
		[725, 206, 30, Color("6fb6ff"), "wisp"], [822, 308, 30, Color("6fb6ff"), "wisp"],
		[299, 378, 38, Color("ffd07a"), "flame"], [393, 402, 28, Color("ffd07a"), "flame"], [641, 402, 28, Color("ffd07a"), "flame"],
		[728, 378, 38, Color("ffd07a"), "flame"], [915, 367, 40, Color("ffd07a"), "flame"],
		[65, 158, 62, Color("ff6a3a"), "flame"], [350, 120, 62, Color("ff6a3a"), "flame"], [838, 142, 56, Color("ff6a3a"), "flame"]],
	4: [[728, 54, 34, Color("ffddb4"), "moon"], [449, 317, 17, Color("ffd098"), "flame"],
		[563, 319, 13, Color("ffd098"), "flame"], [618, 322, 10, Color("ffd098"), "flame"],
		[686, 322, 10, Color("ffd098"), "flame"], [794, 317, 17, Color("ffd098"), "flame"]],
}

static var layers: Dictionary = {}
static var glow: GradientTexture2D

static func layer(kind: String, chapter: int) -> Texture2D:
	var key := "%s_%d" % [kind, chapter]
	if not layers.has(key):
		layers[key] = load("res://assets/effects/scenes/%s.png" % key)
	return layers[key]

static func clock() -> float:
	return Time.get_ticks_msec() * 0.001

# A steady pseudo-random number in 0..1 for the nth thing of a kind.
static func chance(index: int, salt: float) -> float:
	return fposmod(sin(index * 12.9898 + salt * 78.233) * 43758.5453, 1.0)

# The painted stage for a chapter, as a full-screen sprite whose parts move.
# `shade` darkens the top edge a little, where chapter two's labels sit.
static func backdrop(chapter: int, shade := 0.0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/chapter4/rain_market.png") if chapter == 4 else layer("stage", chapter)
	sprite.centered = false
	sprite.scale = Vector2(960.0 / sprite.texture.get_width(), 540.0 / sprite.texture.get_height())
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.z_index = -1
	sprite.material = motion_material(chapter, shade)
	return sprite

static func motion_material(chapter: int, shade: float) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform int total = 0;
uniform vec4 areas[40];
uniform vec4 moves[40];
uniform float gust = 0.0;
uniform float shade = 0.0;
void fragment() {
	vec2 at = UV * vec2(960.0, 540.0);
	vec2 shift = vec2(0.0);
	float sparkle = 0.0;
	for (int i = 0; i < total; i++) {
		vec4 area = areas[i];
		if (at.x < area.x || at.x > area.z || at.y < area.y || at.y > area.w) { continue; }
		vec4 move = moves[i];
		float across = (at.x - area.x) / (area.z - area.x);
		float down = (at.y - area.y) / (area.w - area.y);
		float side = smoothstep(0.0, 0.16, min(across, 1.0 - across));
		float wind = 1.0 + 1.4 * abs(gust);
		if (move.w < 0.5) {
			shift.x += move.x * pow(down, 1.2) * sin(TIME * move.y + move.z) * side * wind;
		} else if (move.w < 1.5) {
			shift.x += move.x * down * sin(TIME * move.y - at.y * 0.11 + move.z) * side * wind;
		} else if (move.w < 2.5) {
			shift.x += move.x * sin(TIME * move.y + at.y * 0.9 + move.z) * side * smoothstep(0.0, 0.2, min(down, 1.0 - down));
		} else if (move.w < 3.5) {
			shift.y += move.x * sin(TIME * move.y + move.z) * side * smoothstep(0.0, 0.2, min(down, 1.0 - down));
		} else {
			sparkle = 1.0;
		}
	}
	vec4 colour = texture(TEXTURE, (at - floor(shift + 0.5)) / vec2(960.0, 540.0));
	if (sparkle > 0.5 && colour.r > 0.5 && colour.r > colour.b * 1.2) {
		vec2 cell = floor(at / 3.0);
		float pick = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		colour.rgb *= 0.92 + 0.26 * sin(TIME * (1.2 + 3.5 * pick) + pick * 40.0);
	}
	colour.rgb *= 1.0 - shade * (1.0 - smoothstep(0.07, 0.18, UV.y));
	COLOR = colour;
}"""
	var areas := PackedVector4Array()
	var moves := PackedVector4Array()
	var parts: Array = PARTS[chapter]
	for index in parts.size():
		var part: Array = parts[index]
		var kind: int = part[5]
		# Hanging things get a little room at the sides, so they swing inside their rectangle.
		var room: float = (part[2] - part[0]) * 0.18 if kind in [SWING, FLUTTER, BOB] else 0.0
		areas.append(Vector4(part[0] - room, part[1], part[2] + room, part[3]))
		var speed := 1.3 + 0.9 * chance(index, 1.0)
		if kind == FLUTTER:
			speed = 2.6 + 1.2 * chance(index, 2.0)
		elif kind == RIPPLE:
			speed = 2.2
		elif kind == BOB:
			speed = 1.6 + 0.8 * chance(index, 3.0)
		moves.append(Vector4(part[4], speed, chance(index, 4.0) * TAU, kind))
	var total := areas.size()
	areas.resize(LIMIT)
	moves.resize(LIMIT)
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("total", total)
	material.set_shader_parameter("areas", areas)
	material.set_shader_parameter("moves", moves)
	material.set_shader_parameter("shade", shade)
	return material

static func glow_texture() -> Texture2D:
	if glow == null:
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		ramp.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0)])
		glow = GradientTexture2D.new()
		glow.gradient = ramp
		glow.fill = GradientTexture2D.FILL_RADIAL
		glow.fill_from = Vector2(0.5, 0.5)
		glow.fill_to = Vector2(1.0, 0.5)
		glow.width = 64
		glow.height = 64
	return glow

static func spot(canvas: CanvasItem, centre: Vector2, size: Vector2, colour: Color) -> void:
	canvas.draw_texture_rect(glow_texture(), Rect2(centre - size, size * 2.0), false, colour)

# How bright a flame is right now, 0..1: a restless shimmer and, now and then, a gutter.
static func flame(now: float, seed_value: float) -> float:
	var shimmer := 0.72 + 0.13 * sin(now * 6.1 + seed_value) + 0.09 * sin(now * 11.7 + seed_value * 2.3) + 0.06 * sin(now * 23.3 + seed_value * 5.1)
	var gutter := pow(maxf(0.0, sin(now * 0.83 + seed_value * 1.7)), 24.0)
	return clampf(shimmer - 0.4 * gutter, 0.0, 1.0)

static func draw_lights(canvas: CanvasItem, chapter: int) -> void:
	var now := clock()
	var lights: Array = LIGHTS[chapter]
	for index in lights.size():
		var light: Array = lights[index]
		var radius: float = light[2]
		var kind: String = light[4]
		var level := flame(now, index * 2.9 + chapter)
		var strength := 0.42 * level
		var size := radius * (0.85 + 0.25 * level)
		if kind == "moon":
			var swell := 0.5 + 0.5 * sin(now * 0.5)
			strength = 0.14 + 0.16 * swell
			size = radius * (1.0 + 0.12 * swell)
		elif kind == "lotus":
			var bloom := 0.5 + 0.5 * sin(now * 0.9 + index * 1.7)
			strength = 0.1 + 0.4 * bloom
			size = radius * (0.8 + 0.3 * bloom)
		elif kind == "wisp":
			var pulse := 0.5 + 0.5 * sin(now * 2.1 + index * 2.3)
			strength = 0.2 + 0.4 * pulse
			size = radius * (0.8 + 0.5 * pulse)
		spot(canvas, Vector2(light[0], light[1]), Vector2(size, size), Color(light[3], strength))

# A small leaf or petal: a tilted sliver that turns as it falls.
static func sliver(canvas: CanvasItem, at: Vector2, length: float, turn: float, colour: Color) -> void:
	var along := Vector2.from_angle(turn) * length
	var across := Vector2.from_angle(turn + PI * 0.5) * maxf(1.0, length * 0.3 * absf(cos(turn * 1.7)))
	canvas.draw_colored_polygon(PackedVector2Array([at - along, at - across, at + along, at + across]), colour)

static func falling(canvas: CanvasItem, now: float, count: int, length: float, fall: float, wind: float, colours: Array) -> void:
	for index in count:
		var speed := fall * (0.7 + 0.6 * chance(index, 5.0))
		var y := fposmod(chance(index, 6.0) * 470.0 + now * speed, 470.0) - 10.0
		var x := fposmod(chance(index, 7.0) * 1000.0 + now * wind * (0.6 + 0.8 * chance(index, 8.0)) + sin(now * 1.1 + index * 2.4) * 26.0, 1000.0) - 20.0
		sliver(canvas, Vector2(x, y), length * (0.7 + 0.6 * chance(index, 9.0)), now * (1.2 + chance(index, 10.0)) + index, colours[index % colours.size()])

static func fireflies(canvas: CanvasItem, now: float) -> void:
	for index in 16:
		var home := Vector2(40.0 + chance(index, 11.0) * 880.0, 170.0 + chance(index, 12.0) * 250.0)
		var at := home + Vector2(sin(now * (0.31 + 0.2 * chance(index, 13.0)) + index) * 70.0 + sin(now * 1.3 + index * 3.1) * 9.0,
			sin(now * (0.43 + 0.2 * chance(index, 14.0)) + index * 1.9) * 38.0)
		var blink := maxf(0.0, sin(now * (1.1 + 0.9 * chance(index, 15.0)) + index * 2.2))
		spot(canvas, at, Vector2(9, 9), Color(0.85, 1.0, 0.45, 0.6 * blink))
		canvas.draw_rect(Rect2(at.round() - Vector2(1, 1), Vector2(2, 2)), Color(1.0, 1.0, 0.7, 0.35 + 0.65 * blink))

# Sparks shed by the foxfire wisps, rising and fading.
static func sparks(canvas: CanvasItem, now: float, chapter: int) -> void:
	var lights: Array = LIGHTS[chapter]
	for index in 16:
		var wisp: Array = lights[1 + index % 4]
		var life := fposmod(now * (0.28 + 0.14 * chance(index, 16.0)) + chance(index, 17.0), 1.0)
		var at := Vector2(wisp[0], wisp[1]) + Vector2(sin(life * 7.0 + index) * 12.0 + (chance(index, 18.0) - 0.5) * 16.0, -life * 86.0)
		var fade := (1.0 - life) * minf(1.0, life * 6.0)
		spot(canvas, at, Vector2(6, 6), Color(0.5, 0.78, 1.0, 0.55 * fade))
		canvas.draw_rect(Rect2(at.round() - Vector2(1, 1), Vector2(2, 2)), Color(0.82, 0.94, 1.0, fade))

# After the background, before the actors.
static func draw_air(canvas: CanvasItem, chapter: int) -> void:
	var now := clock()
	draw_lights(canvas, chapter)
	if chapter == 4:
		# The market painting already has mist between its distant ridges.
		return
	if chapter == 1:
		falling(canvas, now, 16, 4.5, 34.0, -30.0, [Color("f3c4d6"), Color("e6a9c4"), Color("f8dbe4")])
	elif chapter == 2:
		fireflies(canvas, now)
	elif chapter == 3:
		sparks(canvas, now, chapter)
		falling(canvas, now, 12, 6.0, 22.0, 16.0, [Color("5f8f7a"), Color("3f6f66"), Color("86ad8c")])
	var air := layer("air", chapter)
	var drift := sin(now * 0.21) * DRIFT
	# Drawn a little wider than the screen so the drift never shows an edge, and
	# only above the floor band, which is a painted border rather than ground.
	canvas.draw_texture_rect_region(air, Rect2(-DRIFT + drift, 0.0, 960.0 + DRIFT * 2.0, FLOOR_BAND), Rect2(0.0, 0.0, 960.0, FLOOR_BAND), Color(1, 1, 1, AIR_ALPHA))
