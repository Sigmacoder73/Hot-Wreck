class_name Maps
extends Node3D
## The four worlds. Each level says which one it uses with "theme" in levels.gd:
## 0 earth, 1 snow, 2 lava falls, 3 cruise ship. Only the look changes, never the driving.
const K := Toon.K
const NAMES := ["Earth", "Snow", "Lava Falls", "Cruise Ship"]
const COLORS := [Color("3f9b46"), Color("3b8fc9"), Color("d9481f"), Color("1f5fa8")]
const FALL_WORDS := ["Gone!", "Brrr!", "Toasted!", "Overboard!"]
## sky top and bottom, sunlight, shade light, road top, road side, front edge, lip hanging over the edge
const LOOK := [
	{sky = ["3f9fe0", "d8f0e6"], sun = "fff0d0", sun_power = 1.15, shade = "b9cdf0", shade_power = 0.8, top = "7cc647", side = "a8683c", edge = "96dd55", lip = "6ab53c"},
	{sky = ["7fa9d8", "f3f4fb"], sun = "fff4e6", sun_power = 0.95, shade = "b4c8f4", shade_power = 0.9, top = "f2f7ff", side = "86a6cc", edge = "ffffff", lip = "f7fbff"},
	{sky = ["1d0f1c", "8a2a1c"], sun = "ffeadb", sun_power = 1.15, shade = "c9b4cc", shade_power = 0.9, top = "8a7c90", side = "463a48", edge = "857488", lip = "4b3f4e"},
	{sky = ["2f8fdc", "ccecf6"], sun = "fff3da", sun_power = 1.1, shade = "bdd3f2", shade_power = 0.85, top = "cf9a5e", side = "dfe5f2", edge = "ffffff", lip = "23407a"}]
const LIQUID := """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec4 c0 : source_color; uniform vec4 c1 : source_color; uniform vec4 c2 : source_color; uniform vec4 c3 : source_color;
uniform bool falling = false; uniform float speed = 0.0; uniform float cell = 0.8;
varying vec3 p;
float hash(vec2 v) { v = mod(v, 289.0); return fract(sin(dot(v, vec2(12.9898, 78.233))) * 4375.85); }
float blob(vec2 v) { vec2 i = floor(v); vec2 f = fract(v); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = falling ? vec2(p.x + sin(p.y * 0.5 + TIME * 3.0) * 0.12, (p.y + TIME * speed) * 0.16) / cell : vec2((p.x + TIME * speed) * 0.3, p.z + sin(p.x * 0.35 + TIME) * 0.35) / cell;
	float n = blob(q) * 0.72 + blob(q * 2.1 + 7.0) * 0.28;
	float w = fwidth(n) * 0.8 + 0.001;
	vec3 c = mix(c0.rgb, c1.rgb, smoothstep(0.36 - w, 0.36 + w, n)); c = mix(c, c2.rgb, smoothstep(0.56 - w, 0.56 + w, n));
	ALBEDO = mix(c, c3.rgb, smoothstep(0.74 - w, 0.74 + w, n));
}"""

var L: Level
var id := 0
var sea := 0.0                     ## height of the water or lava
var x0 := 0.0; var x1 := 0.0       ## where the world starts and ends, in 3D units
var _drift: Node3D; var _far: Node3D; var _bits: MultiMeshInstance3D; var _pools: Array[Vector3] = []   ## ship swimming pools: left, right, water height (left and right in physics pixels)
var _floats: Array[Node3D] = []
var _speed := 0.6; var _rise := PackedFloat32Array()
## Long levels start by day and drive into the evening and the night. Each step is a full set of colours like LOOK has.
const LATER := [
	[{sky = ["5a4a9c", "ffb27c"], sun = "ffb488", sun_power = 0.95, shade = "b48fc4", shade_power = 0.78}, {sky = ["10163c", "3f55a0"], sun = "d8dcff", sun_power = 0.74, shade = "7c8fe0", shade_power = 0.8}],
	[{sky = ["6a5aa8", "ffc2b0"], sun = "ffc0a0", sun_power = 0.9, shade = "b79bd4", shade_power = 0.8}, {sky = ["0e1a40", "3c7a98"], sun = "d6e2ff", sun_power = 0.74, shade = "7a98e0", shade_power = 0.82}],
	[{sky = ["2a0f3c", "a8325a"], sun = "ff9ab0", sun_power = 0.9, shade = "a070b8", shade_power = 0.8}, {sky = ["0c0a24", "5a2a78"], sun = "e2d4ff", sun_power = 0.85, shade = "7a66c0", shade_power = 0.85}],
	[{sky = ["4f58ac", "ffb58a"], sun = "ffb890", sun_power = 0.95, shade = "ac94cc", shade_power = 0.78}, {sky = ["0c1838", "2f5c9c"], sun = "d6e0ff", sun_power = 0.74, shade = "7890e0", shade_power = 0.8}],
]
## The light at this point of the level. far goes from 0 (start) to 1 (finish).
static func light(level: Level, far: float) -> Dictionary:
	var a: Dictionary = LOOK[level.theme]; var steps: Array = [a] + LATER[level.theme]; var n := level.stops.size()
	var k := 0.0 if n < 12 else clampf(far * 1.25 - 0.15, 0, 1) * (1.0 if n < 20 else 2.0)   # 3 minutes: until sunset. 5 minutes: until night
	var p: Dictionary = steps[int(minf(k, 1.999))]; var q: Dictionary = steps[mini(int(minf(k, 1.999)) + 1, 2)]; var f := smoothstep(0.0, 1.0, k - int(minf(k, 1.999)))
	return {sky = [Color(p.sky[0]).lerp(Color(q.sky[0]), f), Color(p.sky[1]).lerp(Color(q.sky[1]), f)], sun = Color(p.sun).lerp(Color(q.sun), f), sun_power = lerpf(p.sun_power, q.sun_power, f), shade = Color(p.shade).lerp(Color(q.shade), f), shade_power = lerpf(p.shade_power, q.shade_power, f)}

static var _shader: Shader

func at(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x * K, -y * K, z)
func rnd(a: int, b := 0) -> float: return (absi(hash(a * 7919 + b * 104729 + id * 31)) % 10007) / 10007.0
func over(x: float) -> bool: var i := L.poly_at(x); return i == 0 and x < L.polys[0][0].x or i == L.polys.size() - 1 or x <= L.polys[i][-1].x
## True when the road runs from a to b without a single gap, so nothing gets planted in thin air.
func solid(a: float, b: float) -> bool: return over(a) and over(b) and L.poly_at(a) == L.poly_at(b)
func road(x: float) -> float: return -L.road_y(x) * K   # road height in 3D units

const SLICE := 60.0                ## the world is made in slices this wide, just ahead of the car
var jobs: Array[Callable] = []     ## finished shapes waiting to be put on screen
var _wait := false
func _later(job: Callable) -> void:
	if _wait: jobs.append(job)
	else: job.call()
func setup(level: Level, a: float, b: float) -> void: L = level; id = L.theme; x0 = a; x1 = b; sea = -(L.kill_y - 520) * K - 8.0

## One slice of the world. This runs on a second thread, so it only collects shapes in "jobs".
func slice(ground: Callable) -> void:
	_wait = true
	for i in int((x1 - x0) / 3) + 5:
		var s := 0.0
		for k in 5: s += road((x0 + (i - 1) * 3 + (k - 2) * 3) / K) / 5
		_rise.append(s)
	[_earth, _snow, _lava, _ship][id].call(); var v: Toon = ground.call(x0 / K, x1 / K); _later(func(): add_child(Toon.part(v.finish(), Toon.plain())))

## The things that stay with the camera: sky, sea and the little moving dots.
func build(level: Level) -> void:
	setup(level, -65, level.finish_x * K + 85); _drift = Node3D.new(); _far = Node3D.new(); _bits = MultiMeshInstance3D.new(); add_child(_drift); add_child(_far); _speed = [0.6, 0.4, 0.6, 3.0][id]
	match id:
		0: _clouds(Color.WHITE, -90, 7, 14)
		1: _clouds(Color("f3f7ff"), -95, 9, 15)
		2: _sea(["a81e0a", "e8450f", "ff8a22", "ffd955"], 92, -38, 0.6, 1.3); _deep(["7a1408", "a8230c", "d8420f", "ff8a22"], 0.5)
		3: _sea(["1f6fc0", "2f8fd8", "55b8ec", "f0fcff"], 96, -34, 9, 1.1); _deep(["124a8c", "1a5fa8", "2478c4", "4fb0e8"], 0.4); _clouds(Color.WHITE, -92, 7, 13); _islands(); _hull()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.instance_count = 70
	mm.mesh = Toon.new().ball(Vector3.ZERO, Vector3.ONE * 0.5, Color.WHITE, 8).finish(); _bits.multimesh = mm; _bits.custom_aabb = AABB(Vector3(-1e4, -1e4, -200), Vector3(2e4, 2e4, 400))
	_bits.material_override = Toon.plain(); _bits.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_bits)
	if id == 2: var m := Toon.glow(Color.WHITE); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; _bits.material_override = m
	for i in 70:
		var c := Color.WHITE
		match id:
			0: c = [Color("fff6b0"), Color("ffd0dc"), Color("e8ffd0")][i % 3]
			2: c = [Color("ff8a2a"), Color("ffd04a"), Color("ff4a1e")][i % 3]
			3: c = Color.WHITE if i % 3 else Color("bfe8f5")
		mm.set_instance_color(i, c)

func rise(x: float) -> float:  # the road height, smoothed out, for hills far away
	var f := clampf((x - x0) / 3 + 1, 0, _rise.size() - 1.01); return lerpf(_rise[int(f)], _rise[int(f) + 1], fposmod(f, 1))
func _show(v: Toon, parent: Node3D = self, shadow := false, line := 0.06) -> void: _later(func(): parent.add_child(Toon.part(v.finish(), Toon.solid(line), shadow)))
## Scenery is kept in pieces along the road, so only the pieces on screen are drawn.
func _piece(set: Dictionary, x: float) -> Toon:
	var k := floori(x / 22)
	if not set.has(k): set[k] = Toon.new()
	return set[k]
func _show_all(set: Dictionary, shadow := true) -> void:
	for k in set: _show(set[k], self, shadow)
static var _paints := {}
func _liquid(colors: Array, size: Vector2, pos: Vector3, falling: bool, speed: float, cell: float) -> void: _later(_pour.bind(colors, size, pos, falling, speed, cell))
func _pour(colors: Array, size: Vector2, pos: Vector3, falling: bool, speed: float, cell: float) -> MeshInstance3D:
	if not _shader: _shader = Shader.new(); _shader.code = LIQUID
	var key := [colors, falling, speed, cell]
	if not _paints.has(key):
		var m := ShaderMaterial.new(); m.shader = _shader; m.set_shader_parameter("falling", falling); m.set_shader_parameter("speed", speed); m.set_shader_parameter("cell", cell); _paints[key] = m
		for i in 4: m.set_shader_parameter("c%d" % i, Color(colors[i]))
	var q := QuadMesh.new(); q.size = size; var p := Toon.part(q, _paints[key], false); p.position = pos
	if not falling: p.rotation.x = -PI / 2
	add_child(p); return p

var _follow: Array[Node3D] = []    ## seas slide along with the camera; their waves stay in place
func _sea(colors: Array, deep: float, z: float, speed: float, cell: float) -> void: _follow.append(_pour(colors, Vector2(360, deep), Vector3(0, sea, z), false, speed, cell))
## The side of a sea or lava lake, so you never see empty space under the surface.
func _deep(colors: Array, speed: float) -> void: _follow.append(_pour(colors, Vector2(360, 60), Vector3(0, sea - 30, 7.98), true, speed, 2.2))
## How low you can fall before you hit water or lava, in physics pixels.
func surface(x: float) -> float:
	if id == 2: return -sea / K
	return L.water(x)

# ---- shared scenery ----
## A row of soft hills. tops: how high they are; cap: the colour on top; rim: how deep that colour reaches.
func _hills(z: float, follow: float, tops: Callable, cap: Color, body: Color, rim := 1.2, jag := 0.35) -> void:
	var v := Toon.new(); var xs := PackedFloat32Array(); var y := PackedFloat32Array(); var line := y.duplicate(); var c := y.duplicate(); var low := y.duplicate(); var deep := y.duplicate(); var x := x0
	while x < x1 + 0.01:
		var h: float = rise(x) * follow + tops.call(x); xs.append(x); y.append(h); line.append(h + 0.22); c.append(h - rim * (1 - jag + jag * 2 * absf(fposmod(x * 0.21, 1) * 2 - 1))); low.append(h - 17); deep.append(h - 70); x += 0.6
	v.strip(xs, line, y, z - 0.02, body.darkened(0.45)); v.strip(xs, y, c, z, cap); v.strip(xs, c, low, z, body, body.darkened(0.22)); v.strip(xs, low, deep, z, body.darkened(0.22), body.darkened(0.4)); _show(v, self, false, 0.0)
## Land right behind the road, so trees have somewhere to stand. Pits stay open.
func _bank(color: Color, side: Color) -> void:
	var v := Toon.new()
	var first := L.poly_at(x0 / K)
	while first > 0 and L.linked(first): first -= 1
	for i in range(first, L.polys.size()):
		if i > first and L.linked(i): continue   # the land runs on behind a cave
		var j := i
		while j < L.polys.size() - 1 and L.linked(j + 1): j += 1
		var start := L.polys[i][0].x - (2600.0 if i == 0 else 0.0); var stop := L.polys[j][-1].x + (4000.0 if j == L.polys.size() - 1 else 0.0); var a := maxf(start, x0 / K - 0.5); var b := minf(stop, x1 / K + 0.5)
		if start >= x1 / K: break
		if b - a < 2: continue
		var n := maxi(1, int((b - a) / 25)); var front := PackedVector3Array(); var mid := front.duplicate(); var back := front.duplicate(); var up := front.duplicate()
		for k in n + 1:
			var x := lerpf(a + 0.5, b - 0.5, float(k) / n); var y := -L.land_y(x) * K - 0.4; up.append(Vector3.UP); front.append(Vector3(x * K, y, -4.15)); mid.append(Vector3(x * K, y, -7.5 + sin(x * 0.012) * 0.8)); back.append(Vector3(x * K, y, -12))
		v.sheet(front, mid, up, color); v.sheet(mid, back, up, color.darkened(0.09))
		for d in [-1, 1]:
			if (d < 0 and a > start) or (d > 0 and b < stop): continue
			var e: Vector3 = front[0] if d < 0 else front[-1]; v.face(Vector3(e.x, e.y - 30, -8.1), Vector3(d, 0, 0), 30, 3.9, side.darkened(0.3))
	_show(v, self, false, 0.0)
## Calls plant(v, x, y, number) at scattered spots on the bank, away from pits and hammers.
func _scatter(every: float, plant: Callable) -> void:
	var set := {}
	var x := -700.0; var i := 0
	while x * K < x1 and x < L.finish_x + 2500:
		x += every * (0.55 + rnd(i, 2) * 0.9); i += 1
		if x * K < x0 or x * K >= x1: continue
		var clear := solid(x - 90, x + 90)
		for h: Dictionary in L.hgrid.get(floori(x / 600), []): if absf(h.x - x) < 190: clear = false
		if clear: plant.call(_piece(set, x * K), x * K, minf(road(x - 30), road(x + 30)) - 0.6, i)
	_show_all(set)
func _signs(board: Color, ink: Color) -> void:  # distance boards beside the road
	var v := Toon.new(); var x := maxf(600, ceilf(x0 / K / 600) * 600)
	while x < minf(L.finish_x, x1 / K):
		if solid(x - 40, x + 100):
			var o := at(x, 0, -4.6) + Vector3(0, road(x) - 0.6, 0); var s := "%dM" % int(x / 20); var w := Toon.text_width(s) * 0.13; var c := Vector2(o.x + w / 2, o.y + 2.85)
			v.block(o + Vector3(w / 2 - 0.13, 0, -0.25), o + Vector3(w / 2 + 0.13, 2.2, 0), board.darkened(0.35)); v.extrude(Toon.rrect(c - Vector2(w / 2 + 0.4, 0.8), c + Vector2(w / 2 + 0.4, 0.8), 0.45), -4.8, -4.5, 0.08, board)
			v.text(s, Vector3(o.x, c.y, -4.48), 0.13, ink, 0.1, 0.75, true)
		x += 600
	if v._v.size(): _show(v)
func _clouds(color: Color, z: float, low: float, high: float) -> void:
	var v := Toon.new(); var base := road(L.finish_x / 2) * 0.5
	for rep in range(-1, 3):
		if v._v.size(): _show(v, _drift, false, 0.16); v = Toon.new()
		for i in 6:
			var o := Vector3(rep * 120 - 120 + i * 20 + rnd(i, 3) * 9, base + lerpf(low, high, rnd(i, 4)), z - i); var s := 1.1 + rnd(i, 6) * 0.9
			for q in [[0.0, 0.0, 1.5], [1.9, 0.75, 2.0], [4.0, 0.3, 1.65], [5.6, -0.1, 1.1]]: v.ball(o + Vector3(q[0], q[1], 0) * s, Vector3(q[2] * 1.12, q[2], q[2] * 0.7) * s, color, 12)
	_show(v, _drift, false, 0.16)
func _flower(v: Toon, o: Vector3, c: Color) -> void:
	v.block(o + Vector3(-0.05, 0, -0.05), o + Vector3(0.05, 0.7, 0.05), Color("3f8f35"))
	for k in 5: var a := TAU * k / 5; v.ball(o + Vector3(cos(a) * 0.2, 0.8 + sin(a) * 0.2, 0), Vector3(0.15, 0.15, 0.1), c, 6)
	v.ball(o + Vector3(0, 0.8, 0.08), Vector3.ONE * 0.13, Color("ffc928"), 6)

# ---- 0: EARTH ----
func _earth() -> void:
	_hills(-62, 0.55, func(x): return 1.5 + sin(x * 0.055) * 4 + sin(x * 0.13 + 2) * 2, Color("9bd8a0"), Color("7cc48e"))
	_hills(-34, 0.75, func(x): return -3.5 + sin(x * 0.09 + 1) * 2.6 + sin(x * 0.21) * 1.2, Color("7ccb5e"), Color("5fb04e"))
	_bank(Color("76c544"), Color("a8683c")); _signs(Color("f0b566"), Color("5a321c"))
	_scatter(150, func(v, x, y, i):
		var o := Vector3(x, y, -5.8 - rnd(i, 7) * 4.2)
		if i % 4 == 0:  # bush with flowers in front
			for q in [[-0.9, 0.5, 0.8], [0.1, 0.85, 1.05], [1.1, 0.45, 0.75]]: v.ball(o + Vector3(q[0], q[1], 0), Vector3.ONE * q[2], Color("55b043"), 12)
			for k in 3: _flower(v, o + Vector3(-1.0 + k * 0.95, 0, 1.2), [Color("ff7fa0"), Color.WHITE, Color("b48cff")][k])
		else:  # puffy tree
			var h := 2.0 + rnd(i, 8) * 1.8; var g := Color("5cbb45").lerp(Color("8fce3f"), rnd(i, 9)); v.lathe(o, PackedVector2Array([Vector2(0.55, 0), Vector2(0.32, 0.6), Vector2(0.28, h + 0.6)]), Color("9a6238"), 10)
			for q in [[-1.05, 0.7, -0.1, 1.25], [1.05, 0.75, -0.1, 1.2], [0.0, 1.6, 0.0, 1.5], [0.1, 0.55, 0.6, 1.0]]: v.ball(o + Vector3(q[0], h + q[1], q[2]), Vector3.ONE * q[3], g, 14)
			v.ball(o + Vector3(-0.45, h + 2.25, 1.02), Vector3(0.4, 0.24, 0.3), g.lightened(0.35), 8))

# ---- 1: SNOW ----
func _snow() -> void:
	var peak := func(k: float) -> float: var f := absf(fposmod(k, 2) - 1); return f - maxf(0, f - 0.86) * 0.7 + maxf(0, 0.12 - f) * 0.6
	_hills(-70, 0.5, func(x): return -4 + peak.call(x * 0.062) * 15 + peak.call(x * 0.145 + 0.6) * 4, Color.WHITE, Color("8fa9d6"), 4.2, 0.4)
	_hills(-36, 0.75, func(x): return -4 + sin(x * 0.08) * 2.4 + sin(x * 0.19 + 1) * 1.3, Color("f7faff"), Color("bdd2ee"), 2.2)
	_bank(Color("edf4ff"), Color("86a6cc")); _signs(Color("b47a4c"), Color("fff8ee"))
	_scatter(135, func(v, x, y, i):
		var o := Vector3(x, y, -5.8 - rnd(i, 7) * 4.2)
		if i % 7 == 3:  # snowman
			v.ball(o + Vector3(0, 0.85, 0), Vector3.ONE * 1.05, Color.WHITE, 16); v.ball(o + Vector3(0, 2.3, 0), Vector3.ONE * 0.75, Color.WHITE, 16); v.lathe(o + Vector3(0, 1.62, 0), PackedVector2Array([Vector2(0.5, 0), Vector2(0.72, 0.12), Vector2(0.5, 0.3)]), Toon.RED, 14); v.block(o + Vector3(0.3, 0.95, 0.72), o + Vector3(0.6, 1.75, 0.95), Toon.RED)
			v.lathe(o + Vector3(0, 2.85, 0), PackedVector2Array([Vector2(0, 0), Vector2(0.85, 0), Vector2(0.85, 0.12), Vector2(0.5, 0.14), Vector2(0.55, 0.85), Vector2(0, 0.9)]), Toon.NAVY, 14); v.ball(o + Vector3(0.12, 2.25, 0.95), Vector3(0.12, 0.12, 0.45), Color("ff8a3a"), 8)
			for k in [-0.26, 0.28]: v.ball(o + Vector3(k, 2.48, 0.68), Vector3.ONE * 0.09, Toon.INK, 6)
		else:  # pine tree with snow on every branch
			var s := 0.8 + rnd(i, 8) * 0.55; var g := Color("2f8f7a").lerp(Color("3aa56a"), rnd(i, 9)); v.lathe(o, PackedVector2Array([Vector2(0.35, 0), Vector2(0.3, 1.2)]), Color("7a5240"), 8)
			for k in 3: var w := (1.95 - k * 0.5) * s; var b := (0.8 + k * 1.25) * s; v.lathe(o + Vector3(0, b, 0), PackedVector2Array([Vector2(0, 0.1), Vector2(w * 0.85, -0.05), Vector2(w, 0.12), Vector2(w * 0.72, 0.65 * s)]), g, 14); v.lathe(o + Vector3(0, b, 0), PackedVector2Array([Vector2(w * 0.8, 0.5 * s), Vector2(w * 0.76, 0.72 * s), Vector2(w * 0.3, 1.5 * s), Vector2(0, 1.85 * s)]), Color.WHITE, 14))

# ---- 2: LAVA FALLS ----
func _lava() -> void:
	var hot := ["d8330f", "f7641e", "ff9a30", "ffe06a"]
	_hills(-76, 0.5, func(x): return -2 + pow(absf(fposmod(x * 0.021, 2) - 1), 1.6) * 20 + sin(x * 0.3) * 0.5, Color("7a3040"), Color("5a2636"))
	# tall cliffs, with lava pouring off the edges
	var mesa := func(i: int) -> float: return -1.0 + rnd(i, 11) * 11
	_hills(-32, 0.7, func(x): var i := floori(x / 13); return lerpf(mesa.call(i), mesa.call(i + 1), smoothstep(0.82, 1.0, fposmod(x / 13, 1))) + sin(x * 0.9) * 0.15, Color("8a6078"), Color("614458"))
	var glow := Toon.new(); var v := Toon.new()
	for i in range(floori(x0 / 13) - 1, ceili(x1 / 13) + 1):
		var x := i * 13 + 5.3
		if posmod(i, 3) == 1 or x < x0 or x >= x1: continue
		var top: float = rise(x) * 0.7 + mesa.call(i) + 0.1; var w := 4.0 + rnd(i, 13) * 3.5
		_liquid(hot, Vector2(w, top - sea + 8), Vector3(x, (top + sea - 8) / 2, -31.3), true, 11, 0.85); v.ball(Vector3(x, top, -31.2), Vector3(w / 2 + 0.25, 0.55, 0.5), Color("ff9a30"), 12)
		for d in [-1, 1]: v.block(Vector3(x + d * w / 2 - 0.22, sea - 8, -31.4), Vector3(x + d * w / 2 + 0.22, top, -31), Color("4a3044"))
		for k in 5: glow.ball(Vector3(x - w / 2 + w * k / 4, sea + 0.1, -30.6), Vector3(0.9, 0.7 + (k % 2) * 0.4, 0.8), Color("ffe08a"), 8)
		_later(func(): var g := Toon.halo(Color("ff5a1e"), w * 3.4); g.position = Vector3(x, sea + 3, -30.4); add_child(g))
	_bank(Color("6a5568"), Color("3a2f3c")); _signs(Color("3a2a40"), Color("ffb84f"))
	_scatter(150, func(v, x, y, i):
		var o := Vector3(x, y, -5.8 - rnd(i, 7) * 3.8)
		if i % 3:  # little volcano or a pile of round rocks
			if i % 2:
				var h := 1.8 + rnd(i, 8) * 1.8; v.lathe(o, PackedVector2Array([Vector2(1.7, 0), Vector2(1.15, h * 0.45), Vector2(0.6, h), Vector2(0.4, h)]), Color("7a5f78"), 14); glow.ball(o + Vector3(0, h, 0), Vector3(0.5, 0.25, 0.5), Color.WHITE, 10)
				for q in [[-0.25, 0.75, 0.16], [0.2, 0.6, 0.2]]: glow.ball(o + Vector3(q[0], h * q[1], lerpf(1.55, 0.6, q[1])), Vector3(q[2], h * 0.22, 0.14), Color.WHITE, 8)
			else: for q in [[-0.8, 0.45, 0.8], [0.7, 0.4, 0.7], [0.0, 1.15, 0.7]]: v.ball(o + Vector3(q[0], q[1], 0), Vector3(q[2] * 1.15, q[2], q[2]), Color("74597a"), 10)
		else:  # bubbling pool
			v.lathe(o, PackedVector2Array([Vector2(1.9, 0), Vector2(1.8, 0.45), Vector2(1.45, 0.6)]), Color("5a4660"), 16); glow.ball(o + Vector3(0, 0.45, 0), Vector3(1.5, 0.25, 1.5), Color.WHITE, 14); glow.ball(o + Vector3(0.4, 0.7, 0.4), Vector3.ONE * 0.3, Color.WHITE, 8))
	_show(v, self, true); _later(func():
		if not _paints.has("glow"): _paints.glow = Toon.outlined(Toon.glow(Color("ff8a2c")), 0.05)
		add_child(Toon.part(glow.finish(), _paints.glow, false)))

# ---- 3: CRUISE SHIP ----
## Every gap in the deck is a swimming pool with a glass side.
func _make_pools() -> void:
	var v := Toon.new(); var toys := 0
	for i in range(L.poly_at(x0 / K), L.polys.size() - 1):
		var a := L.polys[i][-1]; var b := L.polys[i + 1][0]
		if a.x * K >= x1: break
		if a.x * K < x0 or L.linked(i + 1): continue   # a trapdoor is not a pool
		var h := -L.water((a.x + b.x) / 2) * K; var l := a.x * K; var r := b.x * K; var w := r - l; var low := minf(sea + 4.75, h - 1.5); _pools.append(Vector3(a.x, b.x, h))
		_liquid(["2fa8e0", "4fc3f2", "86dcfa", "f4fdff"], Vector2(w, 7.0), Vector3((l + r) / 2, h, -1.5), false, 0.5, 0.7)
		var xs := PackedFloat32Array(); var top := PackedFloat32Array(); var foam := top.duplicate(); var mid := top.duplicate(); var bottom := top.duplicate(); var n := maxi(4, int(w / 0.25))
		for k in n + 1: var x := lerpf(l, r, float(k) / n); xs.append(x); top.append(h + 0.06 + sin(x * 3.1) * 0.05); foam.append(h - 0.2 - absf(sin(x * 1.7)) * 0.16); mid.append(h - 1.5 + sin(x * 1.1) * 0.12); bottom.append(low)
		v.strip(xs, top, foam, 2.0, Color.WHITE); v.strip(xs, foam, mid, 2.0, Color("58c8f5"), Color("3aaee8")); v.strip(xs, mid, bottom, 2.0, Color("2f9cdc"), Color("1f74bd"))
		for k in int(w * 0.9): var o := Vector3(l + 0.4 + rnd(k, i + 50) * (w - 0.8), lerpf(low + 0.3, h - 0.6, rnd(k, i + 60)), 2.03); var s := 0.06 + rnd(k, i + 70) * 0.1; v.disc(o, s, s, Color("a8e6fc")); v.disc(o + Vector3(-s * 0.3, s * 0.3, 0.01), s * 0.35, s * 0.35, Color.WHITE, 6)
		v.block(Vector3(l - 0.12, low - 0.25, 1.9), Vector3(r + 0.12, low, 2.1), Color("ffb648"))
		for x in [l - 0.06, r + 0.06]: v.block(Vector3(x - 0.1, low, 1.9), Vector3(x + 0.1, h + 1.8, 2.1), Color("ffb648"))
		for k in clampi(int(w / 6), 1, 3): _float(Vector3(l + w * (k + 0.5) / clampi(int(w / 6), 1, 3), h, -3.2), toys); toys += 1
	if v._v.size(): _show(v, self, false, 0.0)
func _float(o: Vector3, kind: int) -> void:  # a rubber duck or a swim ring
	var v := Toon.new()
	if kind % 2 == 0: v.ball(Vector3(0, 0.25, 0), Vector3(0.75, 0.45, 0.5), Color("ffd83a")); v.ball(Vector3(0.45, 0.9, 0), Vector3.ONE * 0.42, Color("ffd83a")); v.ball(Vector3(0.88, 0.85, 0), Vector3(0.25, 0.1, 0.2), Color("ff8a2a"), 8); v.ball(Vector3(0.62, 1.02, 0.34), Vector3.ONE * 0.08, Toon.INK, 6); v.ball(Vector3(-0.7, 0.5, 0), Vector3(0.25, 0.2, 0.2), Color("ffd83a"), 8)
	else: v.lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.5, 0.1), Vector2(0.6, -0.12), Vector2(0.9, -0.15), Vector2(1.1, 0.1), Vector2(0.95, 0.36), Vector2(0.65, 0.36), Vector2(0.5, 0.1)]), Color("ff5a5a"), 16, Color.WHITE)
	_later(func(): var p := Toon.part(v.finish()); p.position = o; add_child(p); _floats.append(p); p.set_meta("y", o.y))

# palm islands slide past, because the ship is moving
func _islands() -> void:
	var isle := Toon.new()
	for rep in range(-1, 3):
		for i in 3:
			var o := Vector3(rep * 120 - 120 + i * 40 + rnd(i, 21) * 14, sea, -76); var s := 1 + rnd(i, 22) * 0.5
			isle.ball(o, Vector3(10 * s, 1.6, 3), Color("f6e2a0"), 16); isle.ball(o + Vector3(1, 0.6, -1), Vector3(7 * s, 5.5 * s, 3), Color("74c46a"), 16); isle.ball(o + Vector3(-4 * s, 0.4, -0.5), Vector3(4 * s, 3.2 * s, 2.5), Color("8ad072"), 14)
	_show(isle, _far, false, 0.16)
# the hull: long and white with a pointed bow, a red waterline and a blue band
func _hull() -> void:
	var a := L.polys[0][0].x * K - 5; var b := L.polys[-1][-1].x * K; var top := sea + 5.8; var v := Toon.new()
	var slope := func(y0: float, y1: float) -> PackedVector2Array: return PackedVector2Array([Vector2(a + 3.5 - (y0 + 1.2) * 0.5, sea + y0), Vector2(b + 2 + (y0 + 1.2) * 1.6, sea + y0), Vector2(b + 2 + (y1 + 1.2) * 1.6, sea + y1), Vector2(a + 3.5 - (y1 + 1.2) * 0.5, sea + y1)])
	v.extrude(slope.call(-1.2, 5.8), -4.2, 1.88, 0.2, Color("e6ebf6")); v.extrude(slope.call(-1.2, 0.5), 1.8, 1.95, 0.05, Color("e23a30")); v.extrude(slope.call(4.95, 5.6), 1.8, 1.95, 0.05, Color("2f55a4"))
	v.block(Vector3(b - 0.5, top - 0.1, -4.1), Vector3(b + 11, top + 0.15, 1.7), Color("e0ab6a")); v.block(Vector3(b + 10.2, top, -1.4), Vector3(b + 10.5, top + 3.6, -1.1), Color("e8ecf4")); v.extrude(PackedVector2Array([Vector2(b + 10.2, top + 2.2), Vector2(b + 10.2, top + 3.5), Vector2(b + 8, top + 2.85)]), -1.3, -1.2, 0.03, Toon.RED)
	_show(v, self, true)
func _ship() -> void:
	var a := L.polys[0][0].x * K - 5; var b := L.polys[-1][-1].x * K; var v := Toon.new(); _make_pools()
	for i in range(maxi(0, ceili((x0 - a - 4) / 2.6)), ceili((minf(x1, b + 6) - a - 4) / 2.6)):  # portholes
		var px := a + 4 + i * 2.6
		var y := -2.7; var hold := L.fork_at(px / K); var roof := -maxf(Level.y_on(hold.line, (px - 1) / K), Level.y_on(hold.line, (px + 1) / K)) * K - 3.6 if hold else minf(road((px - 1) / K), minf(road(px / K), road((px + 1) / K))) - 3.6; var deep := -INF if over(px / K) or hold else INF
		while y > maxf(sea + 1.5, deep):
			y -= 1.7
			if y > roof or absf(y - sea - 5.3) < 0.9: continue
			v.disc(Vector3(px, y, 1.9), 0.5, 0.5, Toon.INK, 16); v.disc(Vector3(px, y, 1.92), 0.41, 0.41, Color("c3cbe0"), 16); v.disc(Vector3(px, y, 1.94), 0.29, 0.29, Color("4fb0e8"), 14); v.disc(Vector3(px - 0.09, y + 0.1, 1.96), 0.09, 0.07, Color.WHITE, 8)
	# cabins behind the deck, with rows of windows, lifeboats and funnels
	var x := a + 2; var i := 0; var glass := Toon.new(); var set := {}; var hull := v
	while x < minf(b - 6, x1):
		var w := 13 + rnd(i, 31) * 9; w = minf(w, b - x - 2)
		if x < x0: x += w + 3 + rnd(i, 33) * 3; i += 1; continue   # belongs to an earlier slice
		var hi := -INF; var s := x
		while s <= x + w: hi = maxf(hi, road(s / K)); s += 1.0
		v = _piece(set, x); var decks := 2 + int(rnd(i, 32) * 3)
		v.block(Vector3(x, sea, -11), Vector3(x + w, hi + 0.2, -4.6), Color("e6eaf4"), 0.4)
		for d in decks:
			var y := hi + 0.2 + d * 2.3; var ins := d * 0.9; var z := -5.0 - d * 0.5
			v.block(Vector3(x + ins, y, -11), Vector3(x + w - ins, y + 2.0, z), Color("fafbff"), 0.4); v.block(Vector3(x + ins - 0.35, y + 1.95, -11), Vector3(x + w - ins + 0.35, y + 2.3, z + 0.3), Color("2f55a4") if d % 2 else Color("ffb648"), 0.16)
			var q := x + ins + 1.3
			while q < x + w - ins - 0.9: glass.plate(Vector3(q, y + 1.05, z + 0.02), 0.6, 0.55, 0.3, Toon.INK); glass.plate(Vector3(q, y + 1.05, z + 0.04), 0.5, 0.45, 0.24, Color("ffe89a") if rnd(int(q * 3), d) > 0.72 else Color("6cc4f2")); q += 1.8
		var roof := hi + 0.2 + decks * 2.3; var m := x + w / 2
		if i % 2 == 0:  # funnel with a puff of steam
			for q in [[0.0, 2.1, 2.0, 1.9, "e23a30"], [2.1, 2.9, 1.92, 1.88, "ffffff"], [2.9, 3.6, 1.88, 1.85, "e23a30"], [3.6, 4.3, 2.0, 2.0, "23233d"]]: v.lathe(Vector3(m, roof, -8), PackedVector2Array([Vector2(q[2], q[0]), Vector2(q[3], q[1]), Vector2(0, q[1])]), Color(q[4]), 18)
			for q in [[-0.4, 5.3, 0.8], [-1.7, 6.3, 1.1], [-3.4, 7.1, 1.3]]: v.ball(Vector3(m + q[0], roof + q[1], -8), Vector3.ONE * q[2], Color.WHITE, 12)
		else:  # lifeboats
			for k in 2: var c := Vector3(x + w * (0.3 + k * 0.4), roof + 0.8, -6.8); v.ball(c, Vector3(1.6, 0.75, 0.8), Color("ff8a2a"), 14); v.ball(c + Vector3(0, 0.45, 0), Vector3(1.05, 0.6, 0.65), Color.WHITE, 12)
		x += w + 3 + rnd(i, 33) * 3; i += 1
	# railing along the deck
	var r0 := maxf(L.polys[0][0].x, ceilf(x0 / K / 40) * 40); var rail := Toon.new()
	while r0 < minf(L.polys[-1][-1].x, x1 / K):
		if solid(r0, r0 + 40):
			var y0 := road(r0); var y1 := road(r0 + 40); rail.block(at(r0 - 1.5, 0, -4.15) + Vector3(0, y0, 0), at(r0 + 1.5, 0, -4) + Vector3(0, y0 + 1.2, 0), Color.WHITE)
			for y in [0.55, 1.1]: for q in [[0.05, -0.2, Toon.INK, 0.0], [0.0, -0.15, Color.WHITE, 0.01]]: rail.strip(PackedFloat32Array([r0 * K, (r0 + 40) * K]), PackedFloat32Array([y0 + y + q[0], y1 + y + q[0]]), PackedFloat32Array([y0 + y + q[1], y1 + y + q[1]]), -4.05 + q[3], q[2])
		r0 += 40
	for q in [[hull, true, 0.06], [glass, false, 0.0], [rail, false, 0.03]]: if q[0]._v.size(): _show(q[0], self, q[1], q[2])
	_show_all(set); _signs(Color("2f55a4"), Color.WHITE)

# ---- every frame: drifting sky and the little moving dots near the camera ----
func animate(t: float, look: Vector3) -> void:
	# clouds and islands repeat every 120 steps, so three sets that hop along with the camera look endless
	for q in [[_drift, _speed], [_far, 4.0]]: var off := fposmod(t * q[1], 120.0); q[0].position.x = floorf((look.x + off) / 120) * 120 - off
	for s in _follow: s.position.x = look.x
	var mm := _bits.multimesh
	var end := L.polys[-1][-1].x * K
	for i in 70:
		var a := fposmod(i * 0.618034, 1.0); var b := fposmod(i * 0.754877, 1.0); var p: Vector3; var s := 0.16
		match id:
			0: p = Vector3(_wrap(a * 80 - t * (1.2 + b), look.x, 80), look.y - 6 + b * 20 + sin(t * 0.8 + i) * 0.8, -5 + a * 9); s = 0.12 if i < 34 else 0.0
			1: p = Vector3(_wrap(a * 80 - t * (1.6 + b) + sin(t + i) * 0.5, look.x, 80), look.y + 17 - fposmod(b * 34 + t * (3.2 + a * 2), 34), -12 + b * 16); s = 0.14 + a * 0.14
			2: p = Vector3(_wrap(a * 80 + sin(t * 1.3 + i) * 1.2, look.x, 80), look.y - 14 + fposmod(b * 32 + t * (2.4 + a * 3), 32), -14 + a * 17); s = 0.1 + b * 0.13
			3:  # foam running along the hull, and a wake behind the ship
				p = Vector3(_wrap(a * 80 - t * 11, look.x, 80), sea + 0.05 + absf(sin(t * 5 + i * 2)) * 0.45, 2.1 + b * 1.6); s = 0.35 + b * 0.5
				if p.x > end + 6: s = 0.0
				elif p.x > end - 6: p.y += b * 1.4; s *= 1.3
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(t + i, t * 0.7 + i, 0) if id != 3 else Vector3.ZERO).scaled(Vector3.ONE * s), p))
func _wrap(x: float, middle: float, width: float) -> float: return middle + fposmod(x - middle + width / 2, width) - width / 2
func bob(t: float) -> void:
	for i in _floats.size(): _floats[i].position.y = _floats[i].get_meta("y") + sin(t * 1.7 + i * 2) * 0.12; _floats[i].rotation = Vector3(0, sin(t * 0.4 + i) * 0.6, sin(t * 1.3 + i) * 0.1)
