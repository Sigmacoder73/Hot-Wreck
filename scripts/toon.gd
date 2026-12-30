class_name Toon
extends RefCounted
## Builds everything in the game from smooth cartoon shapes with dark outlines. No 3D model files are used.
## Put several shapes in one Toon, then call finish() to get the mesh.

const K := 0.05  ## 1 physics pixel = 0.05 units in 3D
const NAVY := Color("23233d"); const STEEL := Color("cfd3e6"); const DARK := Color("4b4e70"); const RED := Color("ee3b30"); const INK := Color("22182b")
const WHITE := Color("f7f7fc"); const AMBER := Color("ffd23f"); const GREEN := Color("5fe0a0"); const GLASS := Color("7fd3f7"); const TYRE := Color("3d3742")
const CREAM := Color("fdebd0"); const HUB := Color("ffcf1f"); const BUMPER := Color("7d7a8a"); const WOOD := Color("e09a4f")
const CAR_COLORS := {"buggy": Color("ff6a1a"), "sedan": Color("3f8cff"), "classic": Color("27c2b0"), "bike": Color("ff3f6e"), "bus": Color("ffc928"), "monster": Color("8a63f5"), "super": Color("ee1c2e")}

var _v := PackedVector3Array(); var _n := PackedVector3Array(); var _c := PackedColorArray(); var _i := PackedInt32Array()
static var _mats := {}
static var _halo_tex: GradientTexture2D

# ---- paint ----
## Cartoon shading with a dark outline. line = how thick the outline is.
static func solid(line := 0.05) -> StandardMaterial3D:
	if not _mats.has(line):
		var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.35; m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		if line > 0: outlined(m, line)
		_mats[line] = m
	return _mats[line]
static func plain() -> StandardMaterial3D: return solid(0.0)
static func glow(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = color; return m
## Gives any paint a dark outline.
static func outlined(m: StandardMaterial3D, line: float) -> StandardMaterial3D:
	var o := glow(INK); o.cull_mode = BaseMaterial3D.CULL_FRONT; o.grow = true; o.grow_amount = line; m.next_pass = o; return m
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

# ---- shapes ----
func _add(p: Vector3, n: Vector3, c: Color) -> void: _v.append(p); _n.append(n); _c.append(c)
func _quad(a: int, b: int, c: int, d: int) -> void: _i.append(a); _i.append(c); _i.append(b); _i.append(a); _i.append(d); _i.append(c)
## One flat rectangle.
func face(center: Vector3, n: Vector3, hu: float, hv: float, color: Color) -> void:
	var u := Vector3(n.y, n.z, n.x).abs(); var v := n.cross(u); var b := _v.size()
	_add(center - u * hv - v * hu, n, color); _add(center + u * hv - v * hu, n, color); _add(center + u * hv + v * hu, n, color); _add(center - u * hv + v * hu, n, color); _quad(b, b + 1, b + 2, b + 3)
## A bendy sheet between two lines of points. Each pair of points has its own direction (normal).
func sheet(near: PackedVector3Array, far: PackedVector3Array, norms: PackedVector3Array, color: Color, color_near := Color(0, 0, 0, 0)) -> void:
	var b := _v.size(); var c2 := color_near if color_near.a > 0 else color
	for i in near.size(): _add(near[i], norms[i], c2); _add(far[i], norms[i], color)
	for i in near.size() - 1: var k := b + i * 2; _quad(k, k + 2, k + 3, k + 1)
## A flat strip facing the camera. xs = positions, top and low = heights.
func strip(xs: PackedFloat32Array, top: PackedFloat32Array, low: PackedFloat32Array, z: float, color: Color, color_low := Color(0, 0, 0, 0)) -> void:
	var a := PackedVector3Array(); var b := PackedVector3Array(); var n := PackedVector3Array()
	for i in xs.size(): a.append(Vector3(xs[i], low[i], z)); b.append(Vector3(xs[i], top[i], z)); n.append(Vector3.BACK)
	sheet(a, b, n, color, color_low)
func _fan(o: Vector3, pts: PackedVector2Array, color: Color) -> Toon:
	var b := _v.size(); var m := pts.size(); _add(o, Vector3.BACK, color)
	for p in pts: _add(o + Vector3(p.x, p.y, 0), Vector3.BACK, color)
	for i in m: _i.append(b); _i.append(b + 1 + (i + 1) % m); _i.append(b + 1 + i)
	return self
## Any flat outline facing the camera.
func flat(o: Vector3, pts: PackedVector2Array, color: Color) -> Toon:
	var tri := Geometry2D.triangulate_polygon(pts); var b := _v.size()
	for p in pts: _add(o + Vector3(p.x, p.y, 0), Vector3.BACK, color)
	for t in range(0, tri.size(), 3):
		var up := (pts[tri[t + 1]] - pts[tri[t]]).cross(pts[tri[t + 2]] - pts[tri[t]]) > 0
		_i.append(b + tri[t]); _i.append(b + tri[t + (2 if up else 1)]); _i.append(b + tri[t + (1 if up else 2)])
	return self
## A flat oval facing the camera.
func disc(o: Vector3, rx: float, ry: float, color: Color, sides := 12) -> Toon:
	var p := PackedVector2Array()
	for i in sides: var a := TAU * i / sides; p.append(Vector2(cos(a) * rx, sin(a) * ry))
	return _fan(o, p, color)
## A flat rectangle with round corners facing the camera.
func plate(o: Vector3, hw: float, hh: float, r: float, color: Color) -> Toon: return _fan(o, rrect(Vector2(-hw, -hh), Vector2(hw, hh), r), color)
## A cross pair of eyes, for things that want to flatten you.
func eyes(o: Vector3, s: float) -> Toon:
	for d in [-1, 1]:
		var e := o + Vector3(d * s * 0.62, 0, 0); disc(e, s * 0.62, s * 0.62, INK, 16); disc(e + Vector3(0, 0, 0.02), s * 0.5, s * 0.5, WHITE, 16); disc(e + Vector3(-d * s * 0.12, -s * 0.12, 0.04), s * 0.2, s * 0.2, INK)
		var b := PackedVector2Array([Vector2(-d * s * 0.6, s * 0.12), Vector2(d * s * 0.75, s * 0.62), Vector2(d * s * 0.75, s * 0.95), Vector2(-d * s * 0.6, s * 0.42)])
		if d < 0: b.reverse()
		_fan(e + Vector3(0, s * 0.4, 0.06), PackedVector2Array(Array(b).map(func(q): return q - Vector2(0, s * 0.4))), INK)
	return self
## A box with rounded edges, from corner a to corner b (a is the smaller corner).
func block(a: Vector3, b: Vector3, color: Color, bevel := 0.14) -> Toon:
	var h := (b - a) / 2; var o := (a + b) / 2; var r := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.7); var s := _v.size()
	for x in [-1, 1]:
		for y in [-1, 1]:
			for z in [-1, 1]:
				_add(o + Vector3(x * h.x, y * (h.y - r), z * (h.z - r)), Vector3(x, 0, 0), color); _add(o + Vector3(x * (h.x - r), y * h.y, z * (h.z - r)), Vector3(0, y, 0), color); _add(o + Vector3(x * (h.x - r), y * (h.y - r), z * h.z), Vector3(0, 0, z), color)
	for k in _block_tris(): _i.append(s + k)
	return self
static var _tris := PackedInt32Array()
static func _block_tris() -> PackedInt32Array:  # worked out once: 6 sides, 12 edges, 8 corners
	if _tris.size(): return _tris
	var pos: Array[Vector3] = []
	for x in [-1, 1]:
		for y in [-1, 1]:
			for z in [-1, 1]: pos.append(Vector3(x, y * 0.5, z * 0.5)); pos.append(Vector3(x * 0.5, y, z * 0.5)); pos.append(Vector3(x * 0.5, y * 0.5, z))
	var tri := func(a: int, b: int, c: int) -> void:
		if (pos[b] - pos[a]).cross(pos[c] - pos[a]).dot(pos[a] + pos[b] + pos[c]) > 0: _tris.append_array([a, c, b])
		else: _tris.append_array([a, b, c])
	var id := func(x: int, y: int, z: int, f: int) -> int: return (x * 4 + y * 2 + z) * 3 + f
	for s in 2:
		for q in [[id.call(s, 0, 0, 0), id.call(s, 1, 0, 0), id.call(s, 1, 1, 0), id.call(s, 0, 1, 0)], [id.call(0, s, 0, 1), id.call(1, s, 0, 1), id.call(1, s, 1, 1), id.call(0, s, 1, 1)], [id.call(0, 0, s, 2), id.call(1, 0, s, 2), id.call(1, 1, s, 2), id.call(0, 1, s, 2)]]: tri.call(q[0], q[1], q[2]); tri.call(q[0], q[2], q[3])
		for t in 2:
			for q in [[id.call(s, t, 0, 0), id.call(s, t, 1, 0), id.call(s, t, 1, 1), id.call(s, t, 0, 1)], [id.call(s, 0, t, 0), id.call(s, 1, t, 0), id.call(s, 1, t, 2), id.call(s, 0, t, 2)], [id.call(0, s, t, 1), id.call(1, s, t, 1), id.call(1, s, t, 2), id.call(0, s, t, 2)]]: tri.call(q[0], q[1], q[2]); tri.call(q[0], q[2], q[3])
			for z in 2: tri.call(id.call(s, t, z, 0), id.call(s, t, z, 1), id.call(s, t, z, 2))
	return _tris
## A shape spun around an upright line, like clay on a wheel. rows = (radius, height) from bottom to top. A second colour makes stripes.
func lathe(o: Vector3, rows: PackedVector2Array, color: Color, sides := 14, color2 := Color(0, 0, 0, 0)) -> Toon:
	var m := rows.size(); var norms: Array[Vector2] = []
	for r in m: var t := (rows[mini(r + 1, m - 1)] - rows[maxi(r - 1, 0)]).normalized(); norms.append(Vector2(t.y, -t.x))
	for s in sides:
		var b := _v.size(); var c := color2 if color2.a > 0 and (s / 2) % 2 else color
		for k in 2:
			var a := TAU * (s + k) / sides; var d := Vector3(cos(a), 0, sin(a))
			for r in m: _add(o + d * rows[r].x + Vector3(0, rows[r].y, 0), (d * norms[r].x + Vector3(0, norms[r].y, 0)).normalized(), c)
		for r in m - 1: _quad(b + m + r, b + r, b + r + 1, b + m + r + 1)
	return self
func ball(o: Vector3, r: Vector3, color: Color, sides := 14) -> Toon:
	var rows := sides / 2; var b := _v.size()
	for i in rows + 1:
		var a := PI * i / rows - PI / 2
		for s in sides + 1: var d := TAU * s / sides; var n := Vector3(cos(a) * cos(d), sin(a), cos(a) * sin(d)); _add(o + n * r, (n / r).normalized(), color)
	var w := sides + 1
	for i in rows: for s in sides: var k := b + i * w + s; _quad(k + 1, k, k + w, k + w + 1)
	return self
## A flat outline given thickness and rounded edges, like a toy cut from soft foam.
func extrude(pts: PackedVector2Array, z0: float, z1: float, bevel: float, color: Color) -> Toon:
	var n := pts.size(); var area := 0.0
	for i in n: area += pts[i].cross(pts[(i + 1) % n])
	if area < 0: pts = pts.duplicate(); pts.reverse()
	var out: Array[Vector2] = []; var push: Array[float] = []
	for i in n:
		var e := (pts[i] - pts[i - 1]).normalized(); var f := (pts[(i + 1) % n] - pts[i]).normalized(); var t := (e + f).normalized() if (e + f).length() > 0.01 else f
		out.append(Vector2(t.y, -t.x)); push.append(1 / maxf(0.5, t.dot(f)))
	var b := _v.size(); var rings: Array = []  # inset, z, how much it faces outwards, how much it faces front
	for k in 3: var a := PI / 2 - k * PI / 4; rings.append([bevel * (1 - cos(a)), z0 + bevel - bevel * sin(a), cos(a), -sin(a)])
	for k in 3: var a := k * PI / 4; rings.append([bevel * (1 - cos(a)), z1 - bevel + bevel * sin(a), cos(a), sin(a)])
	for r in rings:
		for i in n: var p: Vector2 = pts[i] - out[i] * push[i] * r[0]; _add(Vector3(p.x, p.y, r[1]), Vector3(out[i].x * r[2], out[i].y * r[2], r[3]), color)
	for r in 5: for i in n: var j := (i + 1) % n; _quad(b + r * n + i, b + r * n + j, b + (r + 1) * n + j, b + (r + 1) * n + i)
	# front and back: a clean, slightly smaller copy of the outline
	for flat in Geometry2D.offset_polygon(pts, -bevel * 0.97, Geometry2D.JOIN_MITER):
		var tri := Geometry2D.triangulate_polygon(flat)
		for k in 2:
			var z := z1 if k else z0; var s := _v.size()
			for p in flat: _add(Vector3(p.x, p.y, z), Vector3(0, 0, 1 if k else -1), color)
			for t in range(0, tri.size(), 3):
				var up := (flat[tri[t + 1]] - flat[tri[t]]).cross(flat[tri[t + 2]] - flat[tri[t]]) > 0
				_i.append(s + tri[t]); _i.append(s + tri[t + (2 if up == (k == 1) else 1)]); _i.append(s + tri[t + (1 if up == (k == 1) else 2)])
	return self
func finish() -> ArrayMesh:
	var m := ArrayMesh.new()
	if _v.is_empty(): return m
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _v; a[Mesh.ARRAY_NORMAL] = _n; a[Mesh.ARRAY_COLOR] = _c; a[Mesh.ARRAY_INDEX] = _i
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

# ---- outlines to extrude ----
static func circle(r: float, sides := 24, o := Vector2.ZERO) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in sides: p.append(o + Vector2.from_angle(TAU * i / sides) * r)
	return p
static func rrect(a: Vector2, b: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array(); r = minf(r, minf(b.x - a.x, b.y - a.y) / 2)
	for q in [[Vector2(b.x - r, a.y + r), -PI / 2], [b - Vector2(r, r), 0.0], [Vector2(a.x + r, b.y - r), PI / 2], [a + Vector2(r, r), PI]]:
		for i in 4: p.append(q[0] + Vector2.from_angle(q[1] + i * PI / 6) * r)
	return p
## Rounds off the corners of a line or, if closed, of a whole outline.
static func soft(p: PackedVector2Array, times := 2, closed := false) -> PackedVector2Array:
	for t in times:
		var q := PackedVector2Array(); var n := p.size()
		if not closed: q.append(p[0])
		for i in (n if closed else n - 1):
			var a := p[i]; var b := p[(i + 1) % n]
			if closed or i > 0: q.append(a.lerp(b, 0.25))
			if closed or i < n - 2: q.append(a.lerp(b, 0.75))
		if not closed: q.append(p[-1])
		p = q
	return p
static func arc(o: Vector2, r: float, from: float, to: float, steps := 12) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in steps + 1: p.append(o + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * r)
	return p

# ---- bubble lettering, drawn as fat round pen strokes on a 4 by 6 grid. ~ means curved ----
const PEN := {"+": ["2,1.2 2,4.8", "0.2,3 3.8,3"], "A": ["0,6 1.7,0 2.3,0 4,6", "0.9,4 3.1,4"], "B": ["0,0 0,6", "~0,0 3.6,0 3.6,2.8 0,2.8", "~0,2.8 4.1,2.8 4.1,6 0,6"], "C": ["~4,1.2 3.4,0 0,0 0,6 3.4,6 4,4.8"], "D": ["0,0 0,6", "~0,0 4.2,0 4.2,6 0,6"],
	"E": ["3.6,0 0,0 0,6 3.6,6", "0,3 3,3"], "F": ["3.7,0 0,0 0,6", "0,3 3,3"], "G": ["~4,1.2 3.4,0 0,0 0,6 4,6 4,3.3", "4,3.3 2.4,3.3"], "H": ["0,0 0,6", "4,0 4,6", "0,3 4,3"], "I": ["2,0 2,6"], "J": ["~3.4,0 3.4,6 0,6 0,4.3"], "K": ["0,0 0,6", "3.8,0 0.4,3.2 4,6"],
	"L": ["0,0 0,6 3.6,6"], "M": ["0,6 0,0 2,3.4 4,0 4,6"], "N": ["0,6 0,0 4,6 4,0"], "O": ["~2,0 0,0 0,6 2,6", "~2,0 4,0 4,6 2,6"], "P": ["0,0 0,6", "~0,0 4.1,0 4.1,3.4 0,3.4"], "Q": ["~2,0 0,0 0,6 2,6", "~2,0 4,0 4,6 2,6", "2.8,4.6 4.1,6.2"],
	"R": ["0,0 0,6", "~0,0 4.1,0 4.1,3.3 0,3.3", "2,3.3 4,6"], "S": ["~3.9,1 3.4,0 0,0 0,2.9 4,3.1 4,6 0.6,6 0.1,5"], "T": ["0,0 4,0", "2,0 2,6"], "U": ["~0,0 0,6 4,6 4,0"], "V": ["0,0 2,6 4,0"], "W": ["0,0 0.9,6 2,2.2 3.1,6 4,0"], "X": ["0,0 4,6", "4,0 0,6"], "Y": ["0,0 2,3 4,0", "2,3 2,6"], "Z": ["0,0 4,0 0,6 4,6"],
	"0": ["~2,0 0,0 0,6 2,6", "~2,0 4,0 4,6 2,6"], "1": ["1,1 2.3,0 2.3,6"], "2": ["~0.1,1.4 0.4,0 4,0 4,2.6 0,6", "0,6 4,6"], "3": ["~0.2,0.8 0.8,0 3.9,0 3.9,2.8 1.4,2.8", "~1.4,2.8 4.1,2.8 4.1,6 0.6,6 0,5.1"], "4": ["3,6 3,0 0,4.2 4.2,4.2"], "5": ["3.7,0 0.4,0 0.2,2.6", "~0.2,2.6 4.1,2 4.1,6 0.6,6 0,5.1"],
	"6": ["~3.4,0 0,1 0,6 4,6 4,2.8 0.3,2.8"], "7": ["0,0 4,0 1.4,6"], "8": ["~2,0 0.2,0 0.2,2.8 2,2.8", "~2,0 3.8,0 3.8,2.8 2,2.8", "~2,2.8 -0.1,2.8 -0.1,6 2,6", "~2,2.8 4.1,2.8 4.1,6 2,6"], "9": ["~0.6,6 4,5 4,0 0,0 0,3.2 3.7,3.2"], "!": ["2,0 2,3.8", "2,6 2,6.05"], "?": ["~0.2,1.4 0.4,0 4,0 4,2.6 2,2.6 2,4", "2,6 2,6.05"], ".": ["2,6 2,6.05"], ":": ["2,2 2,2.05", "2,5 2,5.05"]}
static var _pens := {}
static var _pen_lock := Mutex.new()   ## scenery is made on a second thread, which draws letters too
static func text_width(s: String) -> int: return s.length() * 6 - 1
## The pen strokes for some words. Each letter is 5 wide, 7 tall and y points down.
static func strokes(s: String) -> Array[PackedVector2Array]:
	_pen_lock.lock(); var out: Array[PackedVector2Array] = []; var known := _pens.has(s)
	if known: out = _pens[s]
	_pen_lock.unlock()
	if known: return out
	for i in s.length():
		for line: String in PEN.get(s[i].to_upper(), []):
			var p := PackedVector2Array()
			for xy in line.trim_prefix("~").split(" "): var q := xy.split(","); p.append(Vector2(float(q[0]) + 0.5 + i * 6, float(q[1]) + 0.5))
			out.append(soft(p, 3) if line[0] == "~" else p)
	_pen_lock.lock(); _pens[s] = out; _pen_lock.unlock(); return out
## Thick lettering at o (its left end, middle height). flat = just the front, for small signs.
func text(s: String, o: Vector3, size: float, color: Color, depth := 0.2, pen := 0.8, flat := false) -> Toon:
	for line in strokes(s):
		var big := PackedVector2Array()
		for p in line: big.append(p * 10)
		for shape in Geometry2D.offset_polyline(big, pen * 10, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			var pts := PackedVector2Array()
			for p in shape: pts.append(Vector2(o.x + p.x * size / 10, o.y + (3.5 - p.y / 10) * size))
			if flat:
				var b := _v.size(); var tri := Geometry2D.triangulate_polygon(pts)
				for p in pts: _add(Vector3(p.x, p.y, o.z), Vector3.BACK, color)
				for t in range(0, tri.size(), 3): var up := (pts[tri[t + 1]] - pts[tri[t]]).cross(pts[tri[t + 2]] - pts[tri[t]]) > 0; _i.append(b + tri[t]); _i.append(b + tri[t + (2 if up else 1)]); _i.append(b + tri[t + (1 if up else 2)])
			else: extrude(pts, o.z, o.z + depth, minf(depth * 0.45, size * 0.3), color)
	return self
static func text_part(s: String, size: float, color: Color, depth := 0.2, mat: Material = null) -> MeshInstance3D:
	return part(Toon.new().text(s, Vector3(-text_width(s) * size / 2, 0, 0), size, color, depth).finish(), mat if mat else solid(snappedf(clampf(size * 0.35, 0.02, 0.06), 0.01)))

# ---- vehicles ----
static var _made := {}   ## finished car parts, so they are only built once
static func half_width(id: String) -> float: return {"monster": 1.4, "sedan": 1.12, "super": 1.25, "bike": 0.0}.get(id, 1.2)
static func low(id: String) -> bool: return id in ["sedan", "classic", "super"]          ## sits close to the road
static func lift(id: String) -> float: return 0.1 if low(id) else 0.45                   ## how high the wheel arches sit
static func arch_top(id: String) -> float: return Level.CARS[id].r * (1 + lift(id)) + 3
func stroke(p: PackedVector2Array, wide: float, z0: float, z1: float, color: Color) -> void:  # a thick rounded line, in physics pixels
	for s in Geometry2D.offset_polyline(p, wide / 2, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND): extrude(_px(s), z0, z1, minf((z1 - z0) * 0.4, wide * K * 0.3), color)
static func _px(p: PackedVector2Array) -> PackedVector2Array:
	var q := PackedVector2Array()
	for v in p: q.append(v * K)
	return q

## The colours the player picked. A car that is not in here still has the colour it came with.
static var paints := {}
## Skins the player put on: car -> skin. A skin covers the paint, and the paint is still there when it comes off.
static var skins := {}
static var _skin_mats := {}
## The moving pattern of a skin. It only shows on the paintwork, which has its colour's alpha set to 0.
const SKIN_CODE := """shader_type spatial;
render_mode diffuse_toon, specular_disabled;
uniform int kind = 0;
varying vec3 p; varying float coat; varying float up;
vec2 rnd(vec2 q) { q = vec2(dot(q, vec2(127.1, 311.7)), dot(q, vec2(269.5, 183.3))); return fract(sin(q) * 4375.85); }
float noise(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(rnd(i).x, rnd(i + vec2(1.0, 0.0)).x, f.x), mix(rnd(i + vec2(0.0, 1.0)).x, rnd(i + vec2(1.0)).x, f.x), f.y); }
// broken plates: x = how close to a crack, y = a number for this plate
vec2 plates(vec2 q) {
	vec2 i = floor(q); float a = 9.0; float b = 9.0; float id = 0.0;
	for (int x = -1; x < 2; x++) for (int y = -1; y < 2; y++) {
		vec2 c = i + vec2(float(x), float(y)); vec2 r = rnd(c); float d = distance(q, c + 0.15 + r * 0.7);
		if (d < a) { b = a; a = d; id = r.x; } else if (d < b) b = d;
	}
	return vec2(b - a, id);
}
vec3 stars(vec2 q, float t) { vec2 i = floor(q); vec2 r = rnd(i); vec2 d = abs(fract(q) - 0.2 - r * 0.6); float s = r.x > 0.62 ? smoothstep(0.17, 0.05, d.x + d.y + min(d.x, d.y) * 5.0) : 0.0; return mix(vec3(1.0), vec3(0.7, 0.9, 1.0), r.y) * s * (0.6 + 0.4 * sin(t * 2.5 + r.y * 40.0)); }
void vertex() { p = VERTEX; coat = COLOR.a; up = NORMAL.y; }
void fragment() {
	vec3 c = COLOR.rgb; vec3 g = vec3(0.0); vec2 q = p.xy + p.z * vec2(0.55, 0.8);
	if (coat < 0.5) {
		if (kind == 0) {
			vec2 k = plates(q * 1.5); float hot = 0.55 + 0.45 * sin(TIME * 1.8 + q.x * 1.3 + noise(q * 2.0) * 5.0); float w = mix(0.26, 0.1, clamp((p.y - 0.4) / 2.6, 0.0, 1.0));
			c = mix(vec3(0.15, 0.11, 0.15), vec3(0.24, 0.17, 0.2), step(0.5, k.y)); float m = 1.0 - smoothstep(w * 0.7, w, k.x);
			vec3 fire = mix(vec3(0.93, 0.25, 0.08), vec3(1.0, 0.8, 0.25), (1.0 - smoothstep(0.0, w * 0.8, k.x)) * hot); c = mix(c, fire, m); g = c * m * 0.75;
		} else if (kind == 1) {
			vec2 k = plates(q * 1.15 + vec2(3.0)); c = mix(vec3(0.22, 0.58, 0.9), vec3(0.66, 0.88, 0.98), floor(k.y * 4.0) / 3.0); c = mix(vec3(1.0), c, smoothstep(0.03, 0.07, k.x));
			c = mix(c, vec3(0.97, 0.99, 1.0), smoothstep(0.75, 0.85, up + noise(q * 4.0) * 0.3)); g = c * 0.05 + stars(q * 2.2, TIME) * 0.7;
		} else {
			vec2 d = vec2(TIME * 0.12, TIME * 0.05); float n = noise(q * 1.1 + d) * 0.65 + noise(q * 2.6 - d) * 0.35; float m = noise(q * 0.8 + vec2(7.0) - d);
			c = mix(vec3(0.09, 0.06, 0.26), vec3(0.45, 0.16, 0.75), smoothstep(0.3, 0.6, n)); c = mix(c, vec3(0.95, 0.35, 0.8), smoothstep(0.58, 0.8, n)); c = mix(c, vec3(0.16, 0.42, 0.95), smoothstep(0.5, 0.8, m) * 0.7);
			vec3 s = stars(q * 2.6, TIME) + stars(q * 1.4 + 5.0, TIME * 0.7); c += s; g = c * 0.3 + s * 0.6;
		}
	}
	if (!OUTPUT_IS_SRGB) { c = pow(max(c, vec3(0.0)), vec3(2.2)); g = pow(max(g, vec3(0.0)), vec3(2.2)); }
	ALBEDO = min(c, vec3(1.0)); EMISSION = g; ROUGHNESS = 0.35;
}"""
## The material for a car's body: normal paint, or a skin.
static func coat(skin: String) -> Material:
	if not Prizes.SKINS.has(skin): return solid()
	if not _skin_mats.has(skin):
		var s := Shader.new(); s.code = SKIN_CODE; var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("kind", Prizes.SKINS[skin].kind); m.next_pass = solid().next_pass; _skin_mats[skin] = m
	return _skin_mats[skin]
## The colours of the pieces that fly off this car.
static func bits_of(id: String) -> Array: return Prizes.SKINS[skins[id]].bits if skins.has(id) else [paint_of(id), paint_of(id)]
static func paint_of(id: String) -> Color: return paints.get(id, CAR_COLORS[id])
static var _coats := {}  ## car -> its finished shape, and which of its points are paintwork
## The car's body in its own colour. Only the paintwork changes: glass, lights and bumpers stay as they are.
static func car_body(id: String, skin := "") -> ArrayMesh:
	if skin == "" and not paints.has(id): return _factory_body(id)
	if not _coats.has(id):
		var a := _factory_body(id).surface_get_arrays(0); var main := PackedInt32Array(); var light := PackedInt32Array(); var was: PackedColorArray = a[Mesh.ARRAY_COLOR]; var first: Color = CAR_COLORS[id]; var first_light := first.lightened(0.08)
		for i in was.size():
			if _same(was[i], first): main.append(i)
			elif _same(was[i], first_light): light.append(i)
		_coats[id] = {arrays = a, main = main, light = light}
	var coat: Dictionary = _coats[id]; var c: PackedColorArray = coat.arrays[Mesh.ARRAY_COLOR]; var paint := Color(1, 1, 1, 0) if skin else paint_of(id); var lighter := paint if skin else paint.lightened(0.08)
	for i in coat.main: c[i] = paint
	for i in coat.light: c[i] = lighter
	coat.arrays[Mesh.ARRAY_COLOR] = c; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, coat.arrays); return m
static func _same(a: Color, b: Color) -> bool: return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.012

## Bubble car on big springs. Drawn in physics pixels, y up; its origin is the middle point between the two wheels.
static func _factory_body(id: String) -> ArrayMesh:
	if _made.has(id): return _made[id]
	if id == "bike": _made[id] = _bike(); return _made[id]
	var c: Dictionary = Level.CARS[id]; var col: Color = CAR_COLORS[id]; var v := Toon.new(); var wb: float = c.wb; var r: float = c.r; var hw := half_width(id); var bus := id == "bus"
	var ra := r + 3; var mid := Vector2(wb, r * lift(id)); var sill := -r * 0.3 if low(id) else r * 0.72; var dx := sqrt(ra * ra - pow(sill - mid.y, 2)); var a0 := asin((sill - mid.y) / ra); var top := mid.y + ra; var belt := top + 12; var end := wb + dx + 5; var roof := top + 36 if bus else belt + 23
	var x0 := -wb * 0.98; var x1 := wb * 0.66; var outline: PackedVector2Array   # cabin back and front
	match id:
		"monster": belt = top + 13; roof = belt + 22; x0 = -wb * 0.3; x1 = wb * 0.72; outline = [Vector2(-end, sill), Vector2(-end - 4, top), Vector2(-end - 2, belt + 2), Vector2(-wb * 0.3, belt + 2), Vector2(wb * 0.6, belt), Vector2(end - 4, belt - 1), Vector2(end + 6, top + 4), Vector2(end + 3, sill)]
		"sedan": end += 5; belt = top + 9; roof = belt + 19; x0 = -wb * 0.98; x1 = wb * 0.78; outline = [Vector2(-end, sill), Vector2(-end - 4, top - 4), Vector2(-end, top + 11), Vector2(-wb * 0.8, top + 11), Vector2(wb * 0.6, top + 10), Vector2(end - 8, top + 7), Vector2(end + 4, top + 1), Vector2(end + 3, sill)]
		"classic": end += 9; belt = top + 9; roof = belt + 19; x0 = -wb * 0.72; x1 = wb * 0.5; outline = [Vector2(-end, sill), Vector2(-end - 5, top - 4), Vector2(-end - 17, top + 23), Vector2(-wb * 1.0, top + 9), Vector2(wb * 0.5, top + 9), Vector2(end - 4, top + 10), Vector2(end + 7, top + 5), Vector2(end + 3, sill)]
		"super": end += 4; belt = top + 5; roof = belt + 14; x0 = -wb * 1.05; x1 = wb * 0.72; outline = [Vector2(-end, sill), Vector2(-end - 3, top - 2), Vector2(-end - 1, top + 9), Vector2(-wb * 0.5, top + 9), Vector2(wb * 0.4, top + 6), Vector2(wb + 6, top + 3), Vector2(end + 14, sill + 7), Vector2(end + 10, sill)]
	# body side: over the top from back to front, then along the bottom with a round arch over each wheel
	var side := soft(PackedVector2Array([Vector2(-end, sill), Vector2(-end - 1, roof - 4), Vector2(-end + 6, roof), Vector2(end - 8, roof), Vector2(end, roof - 8), Vector2(end + 2, top), Vector2(end, sill)]) if bus else
		PackedVector2Array([Vector2(-end, sill), Vector2(-end - 5, top - 2), Vector2(-end + 2, belt - 1), Vector2(-wb * 0.7, belt + 3), Vector2(wb * 0.5, belt), Vector2(wb + 4, belt + 3), Vector2(end + 3, belt - 4), Vector2(end + 6, top - 6), Vector2(end, sill)]), 3)
	if outline.size(): side = soft(outline, 3)
	side.append_array(arc(mid, ra, a0, PI - a0)); side.append_array(arc(Vector2(-mid.x, mid.y), ra, a0, PI - a0))
	v.extrude(_px(side), -hw, hw, 0.22, col)
	v.block(Vector3(-end + 6, sill + 1, 0) * K - Vector3(0, 0, hw - 0.5), Vector3(end - 6, top + 3, 0) * K + Vector3(0, 0, hw - 0.5), Color("33232c"))
	for x in [-1, 1]:  # puffed-out wheel arches
		var o := Vector2(x * mid.x, mid.y); var lip := arc(o, ra + 4.5, a0 * 0.8, PI - a0 * 0.8, 14); var inner := arc(o, ra - 0.5, a0, PI - a0, 14); inner.reverse(); lip.append_array(inner)
		for z in [-hw - 0.1, hw - 0.22]: v.extrude(_px(lip), z, z + 0.32, 0.1, col.lightened(0.08))
	if bus:
		for z in [-hw - 0.03, hw - 0.03]:
			for i in 5: v.extrude(_px(rrect(Vector2(-wb - 14 + i * 28, roof - 22), Vector2(-wb + 9 + i * 28, roof - 6), 4)), z, z + 0.06, 0.02, GLASS)
			v.extrude(_px(rrect(Vector2(-end + 6, top + 5), Vector2(end - 6, top + 10), 2)), z, z + 0.06, 0.02, NAVY)
		v.block(Vector3((end - 1) * K, (roof - 22) * K, -hw + 0.25), Vector3((end + 3.5) * K, (roof - 7) * K, hw - 0.25), GLASS)
	else:
		var cw := hw - 0.16; var b := belt - 2; var at := func(u: float, h: float) -> Vector2: return Vector2(lerpf(x0, x1, u), b + h * (roof - b))
		v.extrude(_px(soft(PackedVector2Array([at.call(-0.08, 0), at.call(0.05, 0.62), at.call(0.24, 1.06), at.call(0.68, 1.06), at.call(0.88, 0.6), at.call(1.06, 0)]), 3)), -cw, cw, 0.2, col)
		for z in [-cw - 0.03, cw - 0.03]:
			v.extrude(_px(soft(PackedVector2Array([at.call(0.05, 0.2), at.call(0.15, 0.62), at.call(0.29, 0.86), at.call(0.31, 0.2)]), 1, true)), z, z + 0.06, 0.02, GLASS)
			v.extrude(_px(soft(PackedVector2Array([at.call(0.37, 0.2), at.call(0.37, 0.88), at.call(0.68, 0.88), at.call(0.82, 0.55), at.call(0.93, 0.2)]), 1, true)), z, z + 0.06, 0.02, GLASS)
			var front: float = z + 0.065 if z > 0 else z - 0.005; v.extrude(_px(PackedVector2Array([at.call(0.46, 0.28), at.call(0.56, 0.8), at.call(0.65, 0.8), at.call(0.55, 0.28)])), front, front + 0.01, 0.004, Color("d9f5ff"))
		for q in [[0.98, 0.16, 0.8, 0.86], [-0.03, 0.2, 0.15, 0.86]]:  # windscreen and back window
			var p: Vector2 = at.call(q[0], q[1]); var s: Vector2 = at.call(q[2], q[3]); var n := (s - p).orthogonal().normalized() * 1.5; v.extrude(_px(PackedVector2Array([p + n, s + n, s - n, p - n])), -cw + 0.28, cw - 0.28, 0.03, GLASS)
		for z in [-hw - 0.03, hw - 0.03]: v.extrude(_px(PackedVector2Array([Vector2(-wb + dx + 4, sill + 5), Vector2(-wb + dx + 4, sill + 9), Vector2(wb - dx - 4, sill + 9), Vector2(wb - dx - 4, sill + 5)] if low(id) else [Vector2(-wb + dx + 6, top - 5), Vector2(-wb + dx + 9, top + 2), Vector2(wb - dx - 4, top + 5), Vector2(wb - dx - 7, top - 2)])), z, z + 0.06, 0.02, CREAM)
		if not low(id):  # wobbly aerial
			var root: Vector2 = at.call(0.16, 0.8); var wire := soft(PackedVector2Array([root, root + Vector2(-3, 11), root + Vector2(-13, 15)]), 2)
			for shape in Geometry2D.offset_polyline(wire, 1.1, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND): v.extrude(_px(shape), -0.05, 0.05, 0.02, INK)
			v.ball(Vector3(root.x - 14, root.y + 17, 0) * K, Vector3.ONE * 0.27, HUB)
		elif id == "classic":  # cream roof and a long chrome stripe
			v.extrude(_px(soft(PackedVector2Array([at.call(0.1, 0.9), at.call(0.24, 1.16), at.call(0.68, 1.16), at.call(0.84, 0.88)]), 2)), -cw - 0.05, cw + 0.05, 0.12, CREAM)
			for z in [-hw - 0.05, hw - 0.03]: stroke_on(v, [Vector2(-end - 5, top + 5), Vector2(end + 2, top + 3)], 2.6, z, STEEL)
		elif id == "super":  # big rear wing and side intakes
			for z in [-0.8, 0.66]: v.extrude(_px(PackedVector2Array([Vector2(-end + 6, top + 5), Vector2(-end + 12, top + 5), Vector2(-end + 6, top + 22), Vector2(-end, top + 22)])), z, z + 0.14, 0.03, INK)
			v.extrude(_px(rrect(Vector2(-end - 8, top + 20), Vector2(-end + 13, top + 25), 2)), -hw - 0.05, hw + 0.05, 0.06, col)
			for z in [-hw - 0.03, hw - 0.03]: v.extrude(_px(PackedVector2Array([Vector2(-wb + dx + 5, top - 7), Vector2(-wb + dx + 22, top - 2), Vector2(-wb + dx + 5, top + 3)])), z, z + 0.06, 0.02, INK)
	var eye := (top + (3.0 if not low(id) else -6.0 if id == "super" else 1.0)) * K; var nose := (end + (2 if bus else 4)) * K; var big := 0.42 if not low(id) else 0.24 if id == "super" else 0.31
	for z in [-hw * 0.56, hw * 0.56]:
		v.ball(Vector3(nose, eye, z), Vector3(0.24, big, big), STEEL); v.ball(Vector3(nose + 0.12, eye, z), Vector3(0.2, big * 0.78, big * 0.78), Color("fff6cf"))
		v.ball(Vector3((-end - 3) * K, eye - 0.05, z * 1.3), Vector3(0.14, 0.27, 0.17), RED)
	if id == "super": v.block(Vector3((end - 4) * K, (sill - 2) * K, -hw - 0.05), Vector3((end + 13) * K, (sill + 2) * K, hw + 0.05), INK); _made[id] = v.finish(); return _made[id]
	for s in [-1, 1]: v.block(Vector3(minf(s * (end - 2), s * (end + 9)) * K, (sill - 3) * K, -hw - 0.05), Vector3(maxf(s * (end - 2), s * (end + 9)) * K, (sill + 8) * K, hw + 0.05), BUMPER, 0.2)
	for z in [-0.3, 0.0, 0.3]: v.block(Vector3((end + 8.4) * K, (sill - 0.5) * K, z - 0.06), Vector3((end + 9.6) * K, (sill + 5.5) * K, z + 0.06), INK)
	_made[id] = v.finish(); return _made[id]

static func stroke_on(v: Toon, p: Array, wide: float, z: float, color: Color) -> void: v.stroke(PackedVector2Array(p), wide, z, z + 0.08, color)

## Motorbike with a rider. Same space as the cars: pixels, y up, the origin is halfway between the wheels.
static func _bike() -> ArrayMesh:
	var v := Toon.new(); var c: Dictionary = Level.CARS.bike; var wb: float = c.wb; var r: float = c.r; var col: Color = CAR_COLORS.bike; var suit := Color("3b4a8c")
	for z in [-0.42, 0.3]:  # front fork and rear arm, one on each side of the wheel
		v.stroke(PackedVector2Array([Vector2(wb, 0), Vector2(wb - 11, 31)]), 3.4, z, z + 0.12, STEEL); v.stroke(PackedVector2Array([Vector2(-wb, 0), Vector2(0, 5)]), 4, z, z + 0.12, DARK)
	v.extrude(_px(soft(PackedVector2Array([Vector2(-11, -2), Vector2(9, -2), Vector2(14, 15), Vector2(-9, 16)]), 1, true)), -0.32, 0.32, 0.08, DARK)
	for i in 3: v.block(Vector3(-0.35, (3 + i * 4) * K, -0.4), Vector3(0.5, (5 + i * 4) * K, 0.4), STEEL)
	v.stroke(PackedVector2Array([Vector2(4, 0), Vector2(-14, -1), Vector2(-wb - 8, 7)]), 5, 0.36, 0.6, Color("e6e9f4"))
	v.extrude(_px(soft(PackedVector2Array([Vector2(-6, 17), Vector2(16, 15), Vector2(20, 26), Vector2(10, 32), Vector2(-4, 26)]), 2, true)), -0.36, 0.36, 0.16, col)
	v.extrude(_px(soft(PackedVector2Array([Vector2(-6, 18), Vector2(-4, 25), Vector2(-24, 27), Vector2(-37, 33), Vector2(-33, 26)]), 2, true)), -0.26, 0.26, 0.1, col)
	v.stroke(PackedVector2Array([Vector2(-22, 28), Vector2(-5, 26)]), 4, -0.28, 0.28, INK)
	for s in [[wb, 0.35, 1.9], [-wb, 1.0, 2.3]]:
		var a := arc(Vector2(s[0], 0), r + 4.5, s[1], s[2]); var b := arc(Vector2(s[0], 0), r + 1.5, s[1], s[2]); b.reverse(); a.append_array(b); v.extrude(_px(a), -0.26, 0.26, 0.05, col)
	v.ball(Vector3((wb - 6) * K, 25 * K, 0), Vector3(0.24, 0.27, 0.27), STEEL); v.ball(Vector3((wb - 4) * K, 25 * K, 0), Vector3(0.22, 0.2, 0.2), Color("fff6cf")); v.ball(Vector3(-37 * K, 31 * K, 0), Vector3.ONE * 0.12, RED, 8)
	v.stroke(PackedVector2Array([Vector2(15, 32), Vector2(11, 36)]), 3, -0.75, 0.75, INK)
	# the rider
	for z in [-0.62, 0.34]:
		v.stroke(PackedVector2Array([Vector2(-10, 29), Vector2(6, 22), Vector2(-3, 6)]), 7.5, z, z + 0.28, suit); v.stroke(PackedVector2Array([Vector2(-4, 4.5), Vector2(4, 4)]), 5.5, z - 0.02, z + 0.3, INK)
	v.stroke(PackedVector2Array([Vector2(-10, 31), Vector2(-3, 45)]), 13, -0.36, 0.36, suit)
	for z in [-0.66, 0.4]: v.stroke(PackedVector2Array([Vector2(-1, 45), Vector2(5, 35), Vector2(13, 36)]), 5.5, z, z + 0.26, suit); v.ball(Vector3(13 * K, 36 * K, z + 0.13), Vector3.ONE * 0.19, WHITE, 10)
	v.ball(Vector3(3 * K, 57 * K, 0), Vector3(0.52, 0.52, 0.5), col, 18); v.ball(Vector3(7 * K, 57 * K, 0), Vector3(0.38, 0.24, 0.44), GLASS, 14); v.ball(Vector3(8 * K, 51 * K, 0), Vector3(0.32, 0.18, 0.36), col, 12)
	return v.finish()

## A tyre with a hub. Every vehicle has its own style.
static func wheel(id: String) -> ArrayMesh:
	var key := "wheel " + id
	if _made.has(key): return _made[key]
	var v := Toon.new(); var road := low(id); var w: float = 0.2 if id == "bike" else 0.3 if road else 0.42; var big: float = Level.CARS[id].r * K; var p := PackedVector2Array(); var knobs := 12
	var hub: Color = {"sedan": Color("dfe4f2"), "classic": Color("e8ecf6"), "super": Color("ffd23f"), "bike": Color("dfe4f2")}.get(id, HUB)
	if road or id == "bike": p = circle(big, 28)
	else: for i in knobs: for k in [[0.0, 0.92], [0.18, 1.02], [0.78, 1.02]]: p.append(Vector2.from_angle(TAU * (i + k[0]) / knobs) * big * k[1])
	v.extrude(p, -w, w, minf(0.14, w * 0.5), TYRE)
	for s in [-1, 1]:
		var at := func(r2: float, depth: float, c: Color) -> void: v.extrude(circle(big * r2, 20), minf(s * (w - 0.1), s * (w + depth)), maxf(s * (w - 0.1), s * (w + depth)), 0.03, c)
		if id == "classic": at.call(0.78, 0.0, WHITE)  # white-wall tyres
		at.call(0.7 if road or id == "bike" else 0.62, 0.02, Color("2b2630"))
		if id in ["super", "bike"]:  # open spokes
			for i in 5: var a := i * TAU / 5; var d := Vector2.from_angle(a) * big; var n := d.orthogonal() * 0.09; v.extrude(PackedVector2Array([-n, d * 0.66 - n, d * 0.66 + n, n]), minf(s * w, s * (w + 0.06)), maxf(s * w, s * (w + 0.06)), 0.02, hub)
			at.call(0.2, 0.09, hub); continue
		at.call(0.5, 0.05, hub); at.call(0.27, 0.08, hub.darkened(0.25)); at.call(0.19, 0.13, hub)
		for i in 5: v.disc(Vector3(cos(i * TAU / 5) * big * 0.38, sin(i * TAU / 5) * big * 0.38, w + 0.065), big * 0.055, big * 0.055, hub.darkened(0.45), 8)
	_made[key] = v.finish(); return _made[key]

## One coil spring, exactly 1 unit tall, so it can be squashed and stretched.
static func spring() -> ArrayMesh:
	if _made.has("spring"): return _made.spring
	var p := PackedVector2Array()
	for i in 5: p.append_array([Vector2(0.13, i * 0.2), Vector2(0.25, i * 0.2 + 0.05), Vector2(0.27, i * 0.2 + 0.1), Vector2(0.25, i * 0.2 + 0.15)])
	p.append(Vector2(0.13, 1)); _made.spring = Toon.new().lathe(Vector3.ZERO, p, Color("e6e9f4"), 12).finish(); return _made.spring

## A whole vehicle: {root, body, wheels, springs, tall, soft}. Wheels and springs 0,1 are at the back, 2,3 at the front.
static func car(id: String, skin := "?") -> Dictionary:
	if skin == "?": skin = skins.get(id, "")
	var c: Dictionary = Level.CARS[id]; var root := Node3D.new(); var body := part(car_body(id, skin), coat(skin)); root.add_child(body)
	var wheels: Array[MeshInstance3D] = []; var springs: Array[MeshInstance3D] = []; var side := half_width(id)
	for x in [-c.wb, c.wb]:
		for d in [-1, 1]:
			var w := part(wheel(id)); w.position = Vector3(x * K, 0, 0.0 if id == "bike" else d * (side + 0.08)); w.visible = id != "bike" or d > 0; root.add_child(w); wheels.append(w)
			var s := part(spring(), solid(0.03)); s.position = Vector3(x * K, 0, d * (side - 0.3)); s.visible = not low(id) and id != "bike"; root.add_child(s); springs.append(s)
	var made := {root = root, body = body, wheels = wheels, springs = springs, tall = arch_top(id) * K, soft = 0.3 if low(id) or id == "bike" else 1.0}; set_bob(made, 0); return made
## Moves the body up or down on its springs.
static func set_bob(c: Dictionary, bob: float) -> void:
	bob *= c.soft; c.body.position.y = bob
	for s in c.springs: s.scale.y = maxf(0.2, c.tall + bob)
