class_name Maps
extends Node3D
## The four worlds. Each level says which one it uses with "theme" in levels.gd:
## 0 earth, 1 snow, 2 lava falls, 3 cruise ship. Only the look changes, never the driving.
const K := Vox.K
const NAMES := ["Earth", "Snow", "Lava Falls", "Cruise Ship"]
const COLORS := [Color("3f9b46"), Color("3b8fc9"), Color("d9481f"), Color("1f5fa8")]
const FALL_WORDS := ["Gone!", "Brrr!", "Toasted!", "Overboard!"]
## sky top and bottom, sunlight, shade light, road top, road side, front edge, lip hanging over the edge
const LOOK := [
	{sky = ["3f9fe0", "d8f0e6"], sun = "fff0d0", sun_power = 1.15, shade = "b9cdf0", shade_power = 0.8, top = "7cc647", side = "a8683c", edge = "96dd55", lip = "6ab53c"},
	{sky = ["7fa9d8", "f3f4fb"], sun = "fff4e6", sun_power = 0.95, shade = "b4c8f4", shade_power = 0.9, top = "f2f7ff", side = "86a6cc", edge = "ffffff", lip = "f7fbff"},
	{sky = ["1d0f1c", "8a2a1c"], sun = "ffeadb", sun_power = 1.15, shade = "c9b4cc", shade_power = 0.9, top = "8a7c90", side = "463a48", edge = "857488", lip = "4b3f4e"},
	{sky = ["2f8fdc", "ccecf6"], sun = "fff3da", sun_power = 1.1, shade = "bdd3f2", shade_power = 0.85, top = "cf9a5e", side = "eef1f6", edge = "ffffff", lip = "23407a"}]
const LIQUID := """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec4 c0 : source_color; uniform vec4 c1 : source_color; uniform vec4 c2 : source_color; uniform vec4 c3 : source_color;
uniform bool falling = false; uniform float speed = 0.0; uniform float cell = 0.8;
varying vec3 p;
float hash(vec2 v) { v = mod(v, 289.0); return fract(sin(dot(v, vec2(12.9898, 78.233))) * 4375.85); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n;
	if (falling) { // streaks of cubes pouring down
		float cx = floor(p.x / cell); float row = floor(p.y / cell + TIME * speed * (0.8 + 0.5 * hash(vec2(cx, 3.0))));
		n = hash(vec2(cx, floor(row / 4.0))) * 0.75 + hash(vec2(cx, row)) * 0.35;
	} else { // slow square waves
		vec2 c = floor(vec2(p.x + TIME * speed, p.z) / cell);
		n = 0.45 + 0.2 * sin(c.x * 0.31 + TIME * 1.1 + c.y * 0.4) + 0.17 * sin(c.y * 0.9 - TIME * 0.8 + c.x * 0.13) + (hash(c) - 0.5) * 0.35;
	}
	ALBEDO = (n < 0.34 ? c0 : n < 0.62 ? c1 : n < 0.86 ? c2 : c3).rgb;
}"""

var L: Level
var id := 0
var sea := 0.0                     ## height of the water or lava
var x0 := 0.0; var x1 := 0.0       ## where the world starts and ends, in 3D units
var _drift := Node3D.new(); var _far := Node3D.new(); var _bits := MultiMeshInstance3D.new(); var _speed := 0.6
static var _shader: Shader

func at(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x * K, -y * K, z)
func rnd(a: int, b := 0) -> float: return (absi(hash(a * 7919 + b * 104729 + id * 31)) % 10007) / 10007.0
func over(x: float) -> bool:
	for p in L.polys: if x >= p[0].x and x <= p[-1].x: return true
	return x < L.polys[0][0].x or x > L.polys[-1][-1].x
func road(x: float) -> float:  # road height in 3D units
	var best := L.polys[0][0].y
	for p in L.polys:
		if x < p[0].x: break
		best = p[-1].y
		for i in range(1, p.size()): if p[i].x >= x: best = lerpf(p[i - 1].y, p[i].y, clampf((x - p[i - 1].x) / maxf(p[i].x - p[i - 1].x, 0.001), 0, 1)); break
	return -best * K

func build(level: Level) -> void:
	L = level; id = L.theme; x0 = -65; x1 = L.finish_x * K + 85; var low := INF
	for p in L.polys: for q in p: low = minf(low, -q.y * K)
	sea = low - 8.0; add_child(_drift); add_child(_far)
	[_earth, _snow, _lava, _ship][id].call()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.instance_count = 70
	mm.mesh = Vox.new().box(0, 0, 0, 1, 1, 1, Color.WHITE, 0).mesh(1, Vector3(-0.5, -0.5, -0.5)); _bits.multimesh = mm; _bits.custom_aabb = AABB(Vector3(-1e4, -1e4, -200), Vector3(2e4, 2e4, 400))
	_bits.material_override = Vox.solid(); _bits.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_bits)
	if id == 2: var m := Vox.glow(Color.WHITE); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; _bits.material_override = m
	for i in 70:
		var c := Color.WHITE
		match id:
			0: c = [Color("fff6b0"), Color("ffd0dc"), Color("e8ffd0")][i % 3]
			2: c = [Color("ff8a2a"), Color("ffd04a"), Color("ff4a1e")][i % 3]
			3: c = Color.WHITE if i % 3 else Color("bfe8f5")
		mm.set_instance_color(i, c)

func _show(v: Vox, parent: Node3D = self, shadow := false) -> void: parent.add_child(Vox.part(v.finish(), null, shadow))
func _liquid(colors: Array, size: Vector2, pos: Vector3, falling: bool, speed: float, cell: float) -> void:
	if not _shader: _shader = Shader.new(); _shader.code = LIQUID
	var m := ShaderMaterial.new(); m.shader = _shader; m.set_shader_parameter("falling", falling); m.set_shader_parameter("speed", speed); m.set_shader_parameter("cell", cell)
	for i in 4: m.set_shader_parameter("c%d" % i, Color(colors[i]))
	var q := QuadMesh.new(); q.size = size; var p := Vox.part(q, m, false); p.position = pos
	if not falling: p.rotation.x = -PI / 2
	add_child(p)

# ---- shared scenery ----
## A row of blocky hills. tops: how high each column is; cap: the colour on top.
func _hills(z: float, cell: float, follow: float, tops: Callable, cap: Color, body: Color, cap_rows := 1) -> void:
	var v := Vox.new(); var n := int((x1 - x0) / cell)
	for i in n:
		var x := x0 + i * cell; var y := snappedf(road((x + cell / 2) / K) * follow + tops.call(x, i), cell)
		v.block(Vector3(x, y - cell, z - cell * 2), Vector3(x + cell, y, z), Vox.speckle(cap, i * 13 + int(z), 0.06))
		for r in range(1, 9):
			var c := cap if r < cap_rows + int(rnd(i, 5) * 2) else body.darkened(r * 0.025)
			v.face(Vector3(x + cell / 2, y - (r + 0.5) * cell, z), Vector3.BACK, cell / 2, cell / 2, Vox.speckle(c, i * 31 + r * 17, 0.07))
		v.face(Vector3(x + cell / 2, y - 9 * cell - 30, z), Vector3.BACK, cell / 2, 30, body.darkened(0.25))
	_show(v)
## Land right behind the road, so trees have somewhere to stand. Pits stay open.
func _bank(color: Color, side: Color) -> void:
	var v := Vox.new(); var w := 40.0; var i := 0; var x := -900.0
	while x < L.finish_x + 1300:
		if over(x) and over(x + w):
			var y := minf(road(x), road(x + w)) - 0.35 - rnd(i, 1) * 0.35
			for k in 4: v.face(at(x + w / 2, 0) + Vector3(0, y, -5.2 - k * 2), Vector3.UP, 1.0, w * K / 2, Vox.speckle(color, i * 7 + k, 0.09))
			v.face(at(x + w / 2, 0) + Vector3(0, y - 15, -4.2), Vector3.BACK, w * K / 2, 15, side.darkened(0.3))
			for d in [-1, 1]:
				if not over(x + w / 2 + d * w): v.face(at(x + w / 2 + d * w / 2, 0) + Vector3(0, y - 15, -8.2), Vector3(d, 0, 0), 15, 4, side.darkened(0.2))
		x += w; i += 1
	_show(v)
## Calls plant(x, y, number) at scattered spots on the bank, away from pits and hammers.
func _scatter(every: float, plant: Callable) -> void:
	var x := -700.0; var i := 0
	while x < L.finish_x + 1000:
		x += every * (0.55 + rnd(i, 2) * 0.9); i += 1; var clear := over(x - 90) and over(x + 90)
		for h in L.hazards: if absf(h.x - x) < 190: clear = false
		if clear: plant.call(x * K, minf(road(x - 30), road(x + 30)) - 0.6, i)
func _signs(board: Color, ink: Color) -> void:  # distance boards beside the road
	var v := Vox.new(); var x := 300.0
	while x < L.finish_x:
		if over(x - 40) and over(x + 100):
			var o := at(x, 0, -4.6) + Vector3(0, road(x) - 0.6, 0); var s := "%dM" % int(x / 20); var w := Vox.text_width(s) * 0.13
			v.block(o + Vector3(w / 2 - 0.12, 0, -0.2), o + Vector3(w / 2 + 0.12, 2.2, 0), ink); v.block(o + Vector3(-0.3, 2, -0.15), o + Vector3(w + 0.3, 3.5, 0.05), board)
			for p in Vox.pixels(s): var q := o + Vector3(p.x * 0.13, 3.2 - (p.y + 1) * 0.13, 0.05); v.face(q + Vector3(0.065, 0.065, 0.02), Vector3.BACK, 0.065, 0.065, ink)
		x += 300
	_show(v)
func _clouds(color: Color, z: float, low: float, high: float) -> void:
	var v := Vox.new(); var base := road(L.finish_x / 2) * 0.5
	for rep in range(-1, int((x1 - x0) / 120) + 2):
		for i in 6:
			var o := Vector3(x0 + rep * 120 + i * 20 + rnd(i, 3) * 9, base + lerpf(low, high, rnd(i, 4)), z - i); var w := 5 + rnd(i, 6) * 5
			v.block(o, o + Vector3(w, 1.6, 2), color.darkened(0.07)); v.block(o + Vector3(w * 0.15, 1.6, 0), o + Vector3(w * 0.75, 3.2, 2), color); v.block(o + Vector3(w * 0.35, 3.2, 0), o + Vector3(w * 0.6, 4.2, 2), color)
	_show(v, _drift)

# ---- 0: EARTH ----
func _earth() -> void:
	_clouds(Color.WHITE, -90, 6, 13)
	_hills(-62, 2.5, 0.55, func(x, i): return 1.5 + sin(x * 0.055) * 4 + sin(x * 0.13 + 2) * 2, Color("7fbf8e"), Color("6bab82"))
	_hills(-34, 1.6, 0.75, func(x, i): return -3.5 + sin(x * 0.09 + 1) * 2.6 + sin(x * 0.21) * 1.2, Color("5fae58"), Color("4d9650"))
	_bank(Color("6ab53c"), Color("a8683c")); _signs(Color("d9a566"), Color("4a2c1c")); var v := Vox.new()
	_scatter(150, func(x, y, i):
		var z := -5.6 - rnd(i, 7) * 4.5; var o := Vector3(x, y, z)
		if i % 4 == 0:  # bush with flowers
			v.block(o + Vector3(-1, 0, -0.8), o + Vector3(1, 1.1, 0.8), Color("4f9e3c")); v.block(o + Vector3(-0.5, 1.1, -0.5), o + Vector3(0.7, 1.7, 0.5), Color("5fb348"))
			for k in 3: v.block(o + Vector3(-0.8 + k * 0.7, 0.5 + (k % 2) * 0.4, 0.8), o + Vector3(-0.55 + k * 0.7, 0.75 + (k % 2) * 0.4, 0.95), [Color("ffd84a"), Color("ff7fa0"), Color.WHITE][k])
		else:  # round tree
			var h := 2.0 + rnd(i, 8) * 1.8; v.block(o + Vector3(-0.35, 0, -0.35), o + Vector3(0.35, h, 0.35), Color("8a5a34"))
			for q in [[-1.7, 0.0, 1.7, 1.8], [-2.1, 0.5, 2.1, 1.3], [-1.2, 1.8, 1.2, 2.7], [-0.6, 2.7, 0.6, 3.2]]: v.block(o + Vector3(q[0], h + q[1], q[0] * 0.8), o + Vector3(q[2], h + q[3], q[2] * 0.8), Vox.speckle(Color("4fa03a"), i * 5 + int(q[3] * 10), 0.16)))
	_show(v, self, true)

# ---- 1: SNOW ----
func _snow() -> void:
	_speed = 0.4; _clouds(Color("eef3fb"), -95, 8, 14)
	_hills(-70, 2.0, 0.5, func(x, i): return -4 + absf(fposmod(x * 0.062, 2) - 1) * 15 + absf(fposmod(x * 0.145 + 0.6, 2) - 1) * 4, Color.WHITE, Color("7f97bf"), 2)
	_hills(-36, 1.6, 0.75, func(x, i): return -4 + sin(x * 0.08) * 2.4 + sin(x * 0.19 + 1) * 1.3, Color("f4f8ff"), Color("a9c1e2"))
	_bank(Color("e9f1fc"), Color("86a6cc")); _signs(Color("9c6b45"), Color("fff8ee")); var v := Vox.new()
	_scatter(135, func(x, y, i):
		var o := Vector3(x, y, -5.6 - rnd(i, 7) * 4.5)
		if i % 7 == 3:  # snowman
			v.block(o + Vector3(-0.9, 0, -0.8), o + Vector3(0.9, 1.5, 0.8), Color.WHITE); v.block(o + Vector3(-0.6, 1.5, -0.6), o + Vector3(0.6, 2.6, 0.6), Color.WHITE); v.block(o + Vector3(-0.65, 2.6, -0.65), o + Vector3(0.65, 2.8, 0.65), Vox.NAVY); v.block(o + Vector3(-0.4, 2.8, -0.4), o + Vector3(0.4, 3.4, 0.4), Vox.NAVY)
			v.block(o + Vector3(-0.1, 1.95, 0.6), o + Vector3(0.15, 2.15, 1.1), Color("ff8a3a")); v.block(o + Vector3(-0.65, 1.4, -0.65), o + Vector3(0.65, 1.65, 0.66), Vox.RED)
			for k in [-0.35, 0.2]: v.block(o + Vector3(k, 2.2, 0.6), o + Vector3(k + 0.15, 2.35, 0.65), Vox.NAVY)
		else:  # pine with snow on every branch
			var s := 0.8 + rnd(i, 8) * 0.55; v.block(o + Vector3(-0.3, 0, -0.3), o + Vector3(0.3, 1, 0.3), Color("6b4a3a"))
			for k in 4: var r := (2.0 - k * 0.48) * s; var b := (0.8 + k * 1.15) * s; v.block(o + Vector3(-r, b, -r * 0.8), o + Vector3(r, b + 0.8 * s, r * 0.8), Vox.speckle(Color("2f7a6a"), i * 3 + k, 0.12)); v.block(o + Vector3(-r * 0.9, b + 0.8 * s, -r * 0.72), o + Vector3(r * 0.9, b + 1.15 * s, r * 0.72), Color("fbfdff")))
	_show(v, self, true)

# ---- 2: LAVA FALLS ----
func _lava() -> void:
	var hot := ["c8240e", "f0521a", "ff8f2a", "ffd75a"]
	_liquid(["8f1608", "d8380f", "ff7a1e", "ffd04a"], Vector2(x1 - x0 + 80, 92), Vector3((x0 + x1) / 2, sea, -38), false, 0.5, 0.9)
	_hills(-76, 2.5, 0.5, func(x, i): return -2 + pow(absf(fposmod(x * 0.021, 2) - 1), 1.6) * 20 + sin(x * 0.3), Color("5a2430"), Color("43202c"))
	# tall cliffs, with lava pouring off the edges
	var mesa := func(i: int) -> float: return -1.0 + rnd(i, 11) * 11
	_hills(-32, 1.5, 0.7, func(x, i): return mesa.call(floori(x / 13)) + (rnd(i, 12) - 0.5) * 1.6, Color("6a4a5a"), Color("4a3442"))
	for i in range(floori(x0 / 13), ceili(x1 / 13)):
		if posmod(i, 3) == 1: continue
		var x := i * 13 + 6.5; var top: float = road(x / K) * 0.7 + mesa.call(i) + 0.4; var w := 4.0 + rnd(i, 13) * 4.5
		_liquid(hot, Vector2(w, top - sea + 8), Vector3(x, (top + sea - 8) / 2, -31.3), true, 11, 0.5)
		var g := Vox.halo(Color("ff5a1e"), w * 3.4); g.position = Vector3(x, sea + 3, -30.8); add_child(g)
	_bank(Color("4b3f4e"), Color("3a2f3c")); _signs(Color("2b2230"), Color("ffb04a")); var v := Vox.new(); var glow := Vox.new()
	_scatter(150, func(x, y, i):
		var o := Vector3(x, y, -5.6 - rnd(i, 7) * 4)
		if i % 3:  # stacked rock column
			var h := 1.4 + rnd(i, 8) * 3.6
			for k in 3: var r := 1.1 - k * 0.3; v.block(o + Vector3(-r, h * k / 3, -r), o + Vector3(r, h * (k + 1) / 3, r), Vox.speckle(Color("574858"), i * 7 + k, 0.16))
			glow.block(o + Vector3(-0.5, h * 0.12, 1.1), o + Vector3(-0.2, h * 0.3, 1.14), Color.WHITE); glow.block(o + Vector3(0.1, h * 0.4, 0.8), o + Vector3(0.35, h * 0.62, 0.84), Color.WHITE)
		else:  # bubbling pool
			v.block(o + Vector3(-1.6, 0, -1.2), o + Vector3(1.6, 0.6, 1.2), Color("3a2f3c")); glow.block(o + Vector3(-1.3, 0.6, -0.9), o + Vector3(1.3, 0.72, 0.9), Color.WHITE))
	_show(v, self, true); add_child(Vox.part(glow.finish(), Vox.glow(Color("ff7a24")), false))

# ---- 3: CRUISE SHIP ----
func _ship() -> void:
	_speed = 3.0; var a := L.polys[0][0].x * K - 5; var b := L.polys[-1][-1].x * K; var top := sea + 5.8; var v := Vox.new()
	_liquid(["12579c", "1b78bd", "3aa3d8", "e6fbff"], Vector2(x1 - x0 + 120, 96), Vector3((x0 + x1) / 2, sea, -34), false, 9, 0.8)
	_clouds(Color.WHITE, -92, 6, 12)
	# islands slide past, because the ship is moving
	var isle := Vox.new()
	for rep in range(-1, int((x1 - x0) / 120) + 2):
		for i in 3:
			var o := Vector3(x0 + rep * 120 + i * 40 + rnd(i, 21) * 14, sea, -76)
			for k in 4: isle.block(o + Vector3(k * 2.2, 0, -k), o + Vector3(18 - k * 2.6 - rnd(i, 22) * 4, 1.4 + k * 2.2, 0), Color("ead9a0") if k == 0 else Vox.speckle(Color("5fae6a"), i + k * 3, 0.12))
	_show(isle, _far)
	# the hull: one long white side, portholes, a blue band and a red waterline, with a stepped bow and stern
	for r in 8:
		var y := sea - 1.2 + r * 0.875; var c := Color("c8322a") if r < 2 else Color("23407a") if r == 7 else Color("f4f6fb"); var from := a + (7 - r) * 0.5; var to := b + 2 + r * 1.5; var x := from
		while x < to - 0.01:
			var e := minf(x + 1.5, to); v.face(Vector3((x + e) / 2, y + 0.4375, 1.86), Vector3.BACK, (e - x) / 2, 0.4375, Vox.speckle(c, int(x * 3) + r * 57, 0.035)); x = e
		v.block(Vector3(b, y, -4.2 + r * 0.05), Vector3(to, y + 0.875, 1.85), c)
	var px := a + 4
	while px < b + 6:
		for y in [sea + 1.7, sea + 3.4]: v.block(Vector3(px, y, 1.86), Vector3(px + 0.75, y + 0.75, 1.95), Color("9aa7bf")); v.face(Vector3(px + 0.375, y + 0.375, 1.97), Vector3.BACK, 0.25, 0.25, Color("2b6fa8"))
		px += 2.6
	v.block(Vector3(b, top, -4.2), Vector3(b + 11, top + 0.15, 1.8), Color("cf9a5e")); v.block(Vector3(b + 11.2, top, -1.4), Vector3(b + 11.5, top + 3.4, -1.1), Color("e8ecf4")); v.block(Vector3(b + 9.4, top + 2.2, -1.3), Vector3(b + 11.2, top + 3.4, -1.2), Vox.RED)
	for r in 7: v.block(Vector3(a, sea - 1.2 + r, -4.2), Vector3(a + 0.3, sea - 0.2 + r, 1.85), Color("f4f6fb"))
	# cabins behind the deck, with rows of windows, lifeboats and funnels
	var x := a + 2; var i := 0
	while x < b - 6:
		var w := 13 + rnd(i, 31) * 9; w = minf(w, b - x - 2); var hi := -INF; var s := x
		while s <= x + w: hi = maxf(hi, road(s / K)); s += 1.0
		var decks := 2 + int(rnd(i, 32) * 3)
		v.block(Vector3(x, sea, -11), Vector3(x + w, hi + 0.2, -4.6), Color("dfe4ee"))
		for d in decks:
			var y := hi + 0.2 + d * 2.3; var ins := d * 0.9
			v.block(Vector3(x + ins, y, -11), Vector3(x + w - ins, y + 2.0, -5.0 - d * 0.5), Vox.speckle(Color("f1f4fa"), i * 5 + d, 0.03)); v.block(Vector3(x + ins - 0.35, y + 2.0, -11), Vector3(x + w - ins + 0.35, y + 2.3, -4.7 - d * 0.5), Color("23407a") if d % 2 else Color("cfd6e4"))
			var q := x + ins + 0.8
			while q < x + w - ins - 1.2: v.face(Vector3(q + 0.5, y + 1.1, -4.98 - d * 0.5), Vector3.BACK, 0.5, 0.42, Color("ffe49a") if rnd(int(q * 3), d) > 0.72 else Color("4f9fd0")); q += 1.7
		var roof := hi + 0.2 + decks * 2.3
		if i % 2 == 0:  # funnel
			var m := x + w / 2; v.block(Vector3(m - 1.8, roof, -9.5), Vector3(m + 1.8, roof + 3.4, -6.4), Color("c8322a")); v.block(Vector3(m - 1.8, roof + 2.1, -9.55), Vector3(m + 1.8, roof + 2.8, -6.35), Color.WHITE); v.block(Vector3(m - 1.9, roof + 3.4, -9.6), Vector3(m + 1.9, roof + 4.1, -6.3), Vox.NAVY)
		else:  # lifeboats
			for k in 2: var m := x + w * (0.3 + k * 0.4); v.block(Vector3(m - 1.4, roof + 0.5, -7.5), Vector3(m + 1.4, roof + 1.3, -6), Color("ff8a2a")); v.block(Vector3(m - 1.1, roof + 0.1, -7.3), Vector3(m + 1.1, roof + 0.5, -6.1), Color.WHITE); v.block(Vector3(m - 0.8, roof + 1.3, -7.3), Vector3(m + 0.8, roof + 1.8, -6.2), Color("f1f4fa"))
		x += w + 3 + rnd(i, 33) * 3; i += 1
	# railing along the deck
	var r0 := L.polys[0][0].x
	while r0 < L.polys[-1][-1].x:
		if over(r0) and over(r0 + 40):
			var p := at(r0, 0, -4.1) + Vector3(0, road(r0), 0); var h := road(r0 + 40) - road(r0); v.block(p + Vector3(0, 0, -0.08), p + Vector3(0.14, 1.15, 0.06), Color("e8ecf4"))
			for k in 4: for y in [0.6, 1.1]: v.block(p + Vector3(k * 0.5, y + h * (k + 0.5) / 4, -0.05), p + Vector3(k * 0.5 + 0.5, y + 0.1 + h * (k + 0.5) / 4, 0.03), Color("e8ecf4"))
		r0 += 40
	_show(v, self, true); _signs(Color("23407a"), Color.WHITE)

# ---- every frame: drifting sky and the little moving cubes near the camera ----
func animate(t: float, look: Vector3) -> void:
	_drift.position.x = -fposmod(t * _speed, 120.0); _far.position.x = -fposmod(t * 4.0, 120.0); var mm := _bits.multimesh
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
