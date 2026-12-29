class_name Vox
extends RefCounted
## Builds everything in the game out of little cubes. No 3D model files are used.

const K := 0.05  ## 1 physics pixel = 0.05 units in 3D
const NAVY := Color("23233d"); const STEEL := Color("c9cde0"); const DARK := Color("4b4e70"); const RED := Color("e8382f")
const WHITE := Color("f3f4fa"); const AMBER := Color("f4d35e"); const GREEN := Color("5fe0a0"); const GLASS := Color("9fd8ea"); const TYRE := Color("1b1b2c"); const SKIN := Color("e8b98a")
const CAR_COLORS := {"buggy": Color("ff6a1a"), "tiny": Color("2fb8a6"), "monster": Color("7b5cf0"), "bus": Color("f4c430")}
const CREAM := Color("fdebd0"); const HUB := Color("ffcf1f"); const BUMPER := Color("6d6a78"); const WOOD := Color("d98f45")
const FONT := {"A": "0E11111F111111", "B": "1E11111E11111E", "C": "0E11101010110E", "D": "1E11111111111E", "E": "1F10101E10101F", "F": "1F10101E101010", "G": "0E11101711110E",
	"H": "1111111F111111", "I": "0E04040404040E", "J": "0702020202120C", "K": "11121418141211", "L": "1010101010101F", "M": "111B1515111111", "N": "11191915131311", "O": "0E11111111110E",
	"P": "1E11111E101010", "Q": "0E11111115120D", "R": "1E11111E141211", "S": "0F10100E01011E", "T": "1F040404040404", "U": "1111111111110E", "V": "11111111110A04", "W": "11111115151B11",
	"X": "11110A040A1111", "Y": "11110A04040404", "Z": "1F01020408101F", "0": "0E11131519110E", "1": "040C040404040E", "2": "0E11010204081F", "3": "1F02040201110E", "4": "02060A121F0202",
	"5": "1F101E0101110E", "6": "0608101E11110E", "7": "1F010204080808", "8": "0E11110E11110E", "9": "0E11110F01020C", "!": "04040404040004", ".": "00000000000C0C", ":": "000C0C000C0C00"}

var cells := {}
var _v := PackedVector3Array(); var _n := PackedVector3Array(); var _c := PackedColorArray(); var _i := PackedInt32Array()

static var _solid: StandardMaterial3D
static var _halo_tex: GradientTexture2D

static func solid() -> StandardMaterial3D:
	if not _solid:
		_solid = StandardMaterial3D.new(); _solid.vertex_color_use_as_albedo = true; _solid.vertex_color_is_srgb = true; _solid.roughness = 0.8
	return _solid
static func glow(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = color; return m
static func halo(color: Color, size: float) -> MeshInstance3D:
	if not _halo_tex:
		_halo_tex = GradientTexture2D.new(); _halo_tex.fill = GradientTexture2D.FILL_RADIAL; _halo_tex.fill_from = Vector2(0.5, 0.5); _halo_tex.fill_to = Vector2(1, 0.5); _halo_tex.width = 64; _halo_tex.height = 64
		var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0.75)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.35, Color(1, 1, 1, 0.22)); _halo_tex.gradient = g
	var m := glow(color); m.albedo_texture = _halo_tex; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var q := QuadMesh.new(); q.size = Vector2(size, size)
	return part(q, m, false)
static func part(mesh: Mesh, mat: Material = null, shadow := true) -> MeshInstance3D:
	var p := MeshInstance3D.new(); p.mesh = mesh; p.material_override = mat if mat else solid()
	if not shadow: p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
static func speckle(c: Color, seed_value: int, amount := 0.05) -> Color:
	var r := (hash(seed_value) % 1000) / 999.0 * 2 - 1
	return c.lightened(r * amount) if r > 0 else c.darkened(-r * amount)

# ---- cubes on a grid ----
func box(x: int, y: int, z: int, w: int, h: int, d: int, color: Color, speck := 0.035) -> Vox:
	for i in w:
		for j in h:
			for k in d: cells[Vector3i(x + i, y + j, z + k)] = speckle(color, (x + i) * 73 + (y + j) * 179 + (z + k) * 283, speck)
	return self
func cut(x: int, y: int, z: int, w: int, h: int, d: int) -> Vox:
	for i in w:
		for j in h:
			for k in d: cells.erase(Vector3i(x + i, y + j, z + k))
	return self
func text(s: String, x: int, y: int, z: int, color: Color, depth := 1) -> Vox:
	for p in pixels(s): box(x + p.x, y + 6 - p.y, z, 1, 1, depth, color, 0.02)
	return self
static func pixels(s: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in s.length():
		var g: String = FONT.get(s[i].to_upper(), "").replace(" ", "")
		for row in g.length() / 2:
			var bits := g.substr(row * 2, 2).hex_to_int()
			for col in 5: if bits & (16 >> col): out.append(Vector2i(i * 6 + col, row))
	return out
static func text_width(s: String) -> int: return s.length() * 6 - 1

const DIRS: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
## Turns the grid into one mesh, skipping every face hidden between two cubes.
func mesh(size: float, offset := Vector3.ZERO) -> ArrayMesh:
	for p: Vector3i in cells:
		for d in DIRS:
			if cells.has(p + d): continue
			var n := Vector3(d); face((Vector3(p) + Vector3(0.5, 0.5, 0.5) + n * 0.5 + offset) * size, n, size * 0.5, size * 0.5, cells[p])
	return finish()

# ---- free-size blocks ----
func face(center: Vector3, n: Vector3, hu: float, hv: float, color: Color) -> void:
	var u := Vector3(n.y, n.z, n.x).abs(); var v := n.cross(u)
	var b := _v.size()
	_v.append(center - u * hv - v * hu); _v.append(center + u * hv - v * hu); _v.append(center + u * hv + v * hu); _v.append(center - u * hv + v * hu)
	for i in 4: _n.append(n); _c.append(color)
	_i.append(b); _i.append(b + 2); _i.append(b + 1); _i.append(b); _i.append(b + 3); _i.append(b + 2)
## A single block from corner a to corner b (a is the smaller corner).
func block(a: Vector3, b: Vector3, color: Color, back := false) -> Vox:
	var c := (a + b) / 2; var h := (b - a) / 2
	face(c + Vector3(h.x, 0, 0), Vector3.RIGHT, h.y, h.z, color); face(c - Vector3(h.x, 0, 0), Vector3.LEFT, h.y, h.z, color)
	face(c + Vector3(0, h.y, 0), Vector3.UP, h.z, h.x, color); face(c - Vector3(0, h.y, 0), Vector3.DOWN, h.z, h.x, color)
	face(c + Vector3(0, 0, h.z), Vector3.BACK, h.x, h.y, color)
	if back: face(c - Vector3(0, 0, h.z), Vector3.FORWARD, h.x, h.y, color)
	return self
func finish() -> ArrayMesh:
	var m := ArrayMesh.new()
	if _v.is_empty(): return m
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _v; a[Mesh.ARRAY_NORMAL] = _n; a[Mesh.ARRAY_COLOR] = _c; a[Mesh.ARRAY_INDEX] = _i
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
static func text_part(s: String, size: float, color: Color, depth := 1, mat: Material = null) -> MeshInstance3D:
	return part(Vox.new().text(s, 0, 0, 0, color, depth).mesh(size, Vector3(-text_width(s) / 2.0, -3.5, 0)), mat)

# ---- vehicles ----
const CELL := 3.0   ## one car cube is 3 physics pixels wide
static var _made := {}   ## finished car parts, so they are only built once

## Bubble car on big springs. Its origin is the middle point between the two wheels.
static func car_body(id: String) -> ArrayMesh:
	if _made.has(id): return _made[id]
	var c: Dictionary = Level.CARS[id]; var col: Color = CAR_COLORS[id]; var v := Vox.new(); var dark := Color("2a1c22")
	var wb := roundi(c.wb / CELL); var r: float = c.r / CELL; var hw := half_width(id); var sill := roundi(r * 0.75); var arch := roundi(r) + (3 if id == "tiny" else 4); var reach := roundi(r) + 1
	if id == "bus":
		var top := arch + 11
		v.box(-wb - reach - 1, sill, -hw, (wb + reach) * 2 + 3, top - sill, hw * 2, col); v.box(-wb - reach, top, -hw + 1, (wb + reach) * 2 + 1, 1, hw * 2 - 2, CREAM)
		v.box(-wb - reach - 1, arch + 1, -hw, (wb + reach) * 2 + 3, 2, hw * 2, CREAM)
		for i in 6:
			for z in [-hw, hw - 1]: v.box(-wb - 2 + i * 8, top - 6, z, 6, 4, 1, GLASS)
		v.box(wb + reach + 1, top - 6, -hw + 1, 1, 5, hw * 2 - 2, GLASS)
	else:
		var hood := arch + 4; var top := maxi(hood + 6, roundi((c.h + 20) / CELL)); var tail := -wb - reach - 1; var nose := wb + reach + 1
		for x in range(tail, nose + 1):  # rounded tail, long bonnet, tall round cabin set slightly back
			var edge := mini(x - tail, nose - x); var up := hood - (2 if edge == 0 else 1 if edge == 1 else 0)
			for z in range(-hw, hw):
				var out := absf(z + 0.5) > hw - 1
				v.box(x, sill, z, 1, (up - (1 if out else 0)) - sill, 1, col)
		var c0 := roundi(-wb * 0.95); var c1 := roundi(wb * 0.42); var tall := top - hood
		for y in tall:
			var k := float(y) / maxf(tall - 1, 1); var inn := roundi(k * k * tall * 0.55); var side := hw - 1 - (1 if k > 0.6 else 0)
			var a := c0 + inn; var b := c1 - roundi(inn * 0.8) + 1
			v.box(a, hood + y, -side, b - a, 1, side * 2, col)
			if y < tall - 1:  # windows: small one behind, big one in front, and a windscreen
				var post := a + maxi(2, roundi((b - a) * 0.3))
				for z in [-side, side - 1]:
					for x in range(a + 1, b - 1): if x != post: v.box(x, hood + y, z, 1, 1, 1, Color("d9f4ff") if (x + y) % 7 == 0 else Color("62c4f2"), 0)
				v.box(b - 1, hood + y, -side + 1, 1, 1, side * 2 - 2, Color("62c4f2"), 0)
		for z in [-hw, hw - 1]: v.box(-wb + reach + 1, hood - 4, z, (wb - reach) * 2 - 1, 2, 1, CREAM)
		for i in 3: v.box(c0 + 2 - i, top + i, 0, 1, 2 if i == 2 else 1, 1, dark)  # bobble aerial
		v.box(c0 - 1, top + 4, -1, 3, 3, 3, HUB)
	# wheel arches: open at the sides, dark inside, with a lip in the body colour
	for ax in [-wb, wb]:
		for x in range(-reach, reach + 1):
			for y in range(0, arch + 2):
				if pow(absf(x) / (reach + 0.4), 2.6) + pow(y / (arch + 0.4), 2.6) > 1: continue
				for z in range(-hw, hw):
					var p := Vector3i(ax + x, y, z)
					if not v.cells.has(p): continue
					if absf(z + 0.5) > 2.0: v.cells.erase(p)
					else: v.cells[p] = dark
	var front := wb + reach + 2; var lamp_y := arch - 1 if id != "bus" else arch - 2
	for z in [-hw + 1, hw - 4]:  # big round eyes for headlights
		v.box(front - 1, lamp_y, z - 1, 1, 5, 5, STEEL); v.box(front, lamp_y, z, 1, 5, 3, STEEL); v.box(front, lamp_y + 1, z - 1, 1, 3, 5, STEEL); v.box(front + 1, lamp_y + 1, z, 1, 3, 3, Color("fff6c8"), 0)
	for z in [-hw, hw - 2]: v.box(-wb - reach - 2, arch, z, 1, 3, 2, Color("f2352b"), 0)
	v.box(front, sill, -hw, 2, 3, hw * 2, BUMPER); v.box(-wb - reach - 3, sill, -hw, 2, 3, hw * 2, BUMPER)
	for z in [-2, 0, 2]: v.box(front + 2, sill + 1, z, 1, 1, 1, dark)
	_made[id] = v.mesh(CELL * K); return _made[id]
static func half_width(id: String) -> int: return 6 if id == "tiny" else 9 if id == "monster" else 8

## Knobbly tyre with a yellow hub.
static func wheel(r: float) -> ArrayMesh:
	if _made.has(r): return _made[r]
	var n := 6 if r < 25 else 8; var v := Vox.new(); var deep := 5
	for x in range(-n, n + 1):
		for y in range(-n, n + 1):
			var d := sqrt(x * x + y * y)
			if d > n + 0.4: continue
			v.box(x, y, 0, 1, 1, deep, Color("38333c"))
			if d > n - 0.7 and int(floor((atan2(y, x) + PI) / TAU * 16)) % 2 == 0: v.cut(x, y, 0, 1, 1, 1); v.cut(x, y, deep - 1, 1, 1, 1)
			if d < n * 0.52:
				var c := Color("d99a00") if (d > n * 0.22 and d < n * 0.38) else HUB
				if x == 0 and y == 2: c = NAVY   # one bolt, so you can see it turning
				v.box(x, y, 0, 1, 1, 1, c); v.box(x, y, deep - 1, 1, 1, 1, c)
	_made[r] = v.mesh(r * K / (n + 0.5), Vector3(-0.5, -0.5, -deep / 2.0)); return _made[r]

## One coil spring, exactly 1 unit tall, so it can be squashed and stretched.
static func spring() -> ArrayMesh:
	if _made.has("spring"): return _made.spring
	var v := Vox.new(); v.block(Vector3(-0.09, 0, -0.09), Vector3(0.09, 1, 0.09), DARK)
	for i in 5: v.block(Vector3(-0.24, i * 0.2 + 0.03, -0.24), Vector3(0.24, i * 0.2 + 0.13, 0.24), Color("eceef6"))
	_made.spring = v.finish(); return _made.spring

## A whole vehicle: {root, body, wheels, springs}. Wheels and springs 0,1 are at the back, 2,3 at the front.
static func car(id: String) -> Dictionary:
	var c: Dictionary = Level.CARS[id]; var root := Node3D.new(); var body := part(car_body(id)); root.add_child(body)
	var wheels: Array[MeshInstance3D] = []; var springs: Array[MeshInstance3D] = []; var side: float = half_width(id) * CELL * K
	for x in [-c.wb, c.wb]:
		for d in [-1, 1]:
			var w := part(wheel(c.r)); w.position = Vector3(x * K, 0, d * (side + 0.05)); root.add_child(w); wheels.append(w)
			var s := part(spring()); s.position = Vector3(x * K, 0, d * (side - 0.42)); root.add_child(s); springs.append(s)
	var made := {root = root, body = body, wheels = wheels, springs = springs, tall = (roundi(c.r / CELL) + 4) * CELL * K}; set_bob(made, 0); return made
## Moves the body up or down on its springs.
static func set_bob(c: Dictionary, bob: float) -> void:
	c.body.position.y = bob
	for s in c.springs: s.scale.y = maxf(0.2, c.tall + bob)
