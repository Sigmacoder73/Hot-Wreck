class_name Buried
extends RefCounted
## Things that lie buried in the soil of levels with a cave: flat dark shapes, like shadows in the earth.
## They are only decoration. Add your own: write a function that draws around (0, 0), about 2 wide, and put its name in ALL.
const ALL := ["chest", "skeleton", "ufo", "dino", "shell", "fish", "sword", "crown", "pot", "bone", "alien"]
var v: Toon; var o: Vector3; var s := 1.0; var turn := 0.0
var dark: Color; var soil: Color   ## the shape, and the holes in it

static func draw(into: Toon, what: String, at: Vector3, size: float, shape: Color, hole: Color, angle := 0.0) -> void:
	var b := Buried.new(); b.v = into; b.o = at; b.s = size; b.dark = shape; b.soil = hole; b.turn = angle; b.call(what)

func _p(x: float, y: float) -> Vector2: return Vector2(x, y).rotated(turn) * s
func _poly(pts: Array, hole := false) -> void: v.flat(o + Vector3(0, 0, 0.02 if hole else 0.0), PackedVector2Array(pts.map(func(q): return _p(q[0], q[1]))), soil if hole else dark)
func _dot(x: float, y: float, r: float, hole := false, r2 := -1.0) -> void:
	var pts := []; for i in 16: pts.append([x + cos(TAU * i / 16) * r, y + sin(TAU * i / 16) * (r if r2 < 0 else r2)])
	_poly(pts, hole)
func _line(x0: float, y0: float, x1: float, y1: float, w: float, hole := false) -> void:
	var d := Vector2(x1 - x0, y1 - y0).normalized().orthogonal() * w / 2; _poly([[x0 + d.x, y0 + d.y], [x1 + d.x, y1 + d.y], [x1 - d.x, y1 - d.y], [x0 - d.x, y0 - d.y]], hole)
## A cartoon bone: a stick with two knobs at each end.
func _bone(x0: float, y0: float, x1: float, y1: float, w: float) -> void:
	_line(x0, y0, x1, y1, w); var d := Vector2(x1 - x0, y1 - y0).normalized().orthogonal() * w * 0.55
	for q in [[x0, y0], [x1, y1]]: for k in [-1, 1]: _dot(q[0] + d.x * k, q[1] + d.y * k, w * 0.68)

func chest() -> void:
	var lid := [[-0.95, 0.12]]; for i in 11: var a := PI - PI * i / 10; lid.append([cos(a) * 0.95, 0.2 + sin(a) * 0.55])
	lid.append([0.95, 0.12]); _poly(lid); _poly([[-0.88, 0.04], [0.88, 0.04], [0.82, -0.7], [-0.82, -0.7]])
	for x in [-0.55, 0.55]: _line(x, 0.66, x, 0.16, 0.07, true); _line(x, 0.0, x, -0.66, 0.07, true)
	_dot(0, -0.06, 0.2, true); _dot(0, -0.02, 0.08); _line(0, -0.05, 0, -0.17, 0.07)
	for q in [[-1.2, -0.6, 0.13], [-1.05, -0.38, 0.11], [1.12, -0.6, 0.14], [1.38, -0.62, 0.1], [1.2, -0.36, 0.1]]: _dot(q[0], q[1], q[2])
func skeleton() -> void:
	_dot(0, 0.98, 0.4); _poly([[-0.24, 0.72], [0.24, 0.72], [0.2, 0.46], [-0.2, 0.46]])
	for x in [-0.15, 0.15]: _dot(x, 0.96, 0.11, true)
	_poly([[0, 0.84], [0.05, 0.74], [-0.05, 0.74]], true); for x in [-0.09, 0.0, 0.09]: _line(x, 0.62, x, 0.48, 0.035, true)
	_line(0, 0.45, 0, -0.5, 0.11)
	for i in 4: var y := 0.24 - i * 0.17; var w := 0.42 - i * 0.05; for k in [-1, 1]: _poly([[0, y + 0.05], [w * k, y - 0.01], [w * k * 0.92, y - 0.12], [0, y - 0.04]])
	_poly([[-0.3, -0.42], [0.3, -0.42], [0.14, -0.68], [-0.14, -0.68]])
	_bone(-0.4, 0.3, -0.85, 0.62, 0.1); _bone(-0.9, 0.68, -0.78, 1.18, 0.09); _bone(0.4, 0.3, 0.82, -0.05, 0.1); _bone(0.86, -0.12, 0.72, -0.6, 0.09)   # waving with one arm
	for k in [-1, 1]: _bone(0.16 * k, -0.7, 0.36 * k, -1.15, 0.11); _bone(0.38 * k, -1.25, 0.32 * k, -1.7, 0.1); _dot(0.44 * k, -1.8, 0.18, false, 0.08)
func ufo() -> void:
	var dome := []; for i in 13: var a := PI * i / 12; dome.append([cos(a) * 0.58, 0.14 + sin(a) * 0.62])
	_poly(dome); _dot(0, 0, 1.3, false, 0.33); _dot(0, -0.26, 0.5, false, 0.16)
	_dot(0, 0.4, 0.21, true, 0.25); for x in [-0.09, 0.09]: _dot(x, 0.4, 0.055, false, 0.1)   # somebody is still in there
	for i in 5: _dot(-0.92 + i * 0.46, -0.03 - 0.05 * (2 - absi(i - 2)), 0.1, true)
	_line(0, 0.74, 0, 1.0, 0.05); _dot(0, 1.04, 0.09)
	for k in [-1, 1]: _line(0.5 * k, -0.24, 0.72 * k, -0.62, 0.07); _dot(0.74 * k, -0.64, 0.12, false, 0.06)
func dino() -> void:   # a big skull with teeth, and a bit of neck
	_poly([[-1.05, 0.1], [-0.85, 0.52], [-0.35, 0.72], [0.1, 0.56], [0.85, 0.42], [1.25, 0.18], [1.28, -0.12], [0.2, -0.14], [-0.3, -0.3], [-0.75, -0.28]])
	_poly([[-0.7, -0.36], [-0.25, -0.44], [0.2, -0.38], [1.12, -0.4], [1.02, -0.62], [0.1, -0.68], [-0.6, -0.62]])
	_dot(-0.36, 0.34, 0.18, true); _dot(0.12, 0.2, 0.15, true, 0.1); _dot(1.02, 0.2, 0.07, true)
	for i in 6: var x := 0.24 + i * 0.17; _poly([[x, -0.12], [x + 0.12, -0.12], [x + 0.06, -0.3]])
	for i in 5: var x := 0.32 + i * 0.17; _poly([[x, -0.42], [x + 0.06, -0.27], [x + 0.12, -0.42]])
	for i in 4: _poly([[-1.12 - i * 0.26, 0.2 - i * 0.12], [-0.98 - i * 0.26, 0.24 - i * 0.12], [-1.0 - i * 0.26, -0.12 - i * 0.12], [-1.2 - i * 0.26, -0.1 - i * 0.12]])
func shell() -> void:   # a curled-up fossil shell
	_dot(0, 0, 0.9); var last := Vector2(0.86, 0)
	for i in range(1, 44): var a := i * 0.36; var r := 0.86 * pow(0.945, i); var q := Vector2(cos(a), sin(a)) * r; _line(last.x, last.y, q.x, q.y, 0.075, true); last = q
	for i in 12: var a := i * 0.36 + 3.4; _line(cos(a) * 0.62, sin(a) * 0.62, cos(a) * 0.86, sin(a) * 0.86, 0.04, true)
func fish() -> void:
	_poly([[1.2, 0.0], [0.85, 0.36], [0.5, 0.4], [0.42, 0.0], [0.5, -0.4], [0.85, -0.34]]); _dot(0.82, 0.1, 0.09, true); _line(1.12, -0.08, 0.86, -0.12, 0.05, true)
	_line(0.45, 0, -0.95, 0, 0.09)
	for i in 6: var x := 0.26 - i * 0.2; var h := 0.42 - i * 0.05; _line(x, 0, x - 0.12, h, 0.075); _line(x, 0, x - 0.12, -h, 0.075)
	_poly([[-0.85, 0.0], [-1.35, 0.42], [-1.2, 0.0], [-1.35, -0.42]])
func sword() -> void:
	_poly([[-0.4, 0.12], [1.15, 0.1], [1.45, 0.0], [1.15, -0.1], [-0.4, -0.12]]); _line(-0.3, 0, 1.1, 0, 0.035, true)
	_poly([[-0.5, 0.42], [-0.36, 0.42], [-0.36, -0.42], [-0.5, -0.42]]); _line(-0.5, 0, -1.0, 0, 0.14); _dot(-1.08, 0, 0.14)
func crown() -> void:
	_poly([[-0.85, -0.45], [0.85, -0.45], [0.98, 0.42], [0.46, 0.02], [0, 0.6], [-0.46, 0.02], [-0.98, 0.42]])
	for q in [[-0.98, 0.5], [0, 0.7], [0.98, 0.5]]: _dot(q[0], q[1], 0.12)
	for x in [-0.45, 0.0, 0.45]: _dot(x, -0.2, 0.1, true)
func pot() -> void:
	_poly([[-0.36, 0.8], [0.36, 0.8], [0.3, 0.62], [0.24, 0.45], [0.62, 0.12], [0.6, -0.3], [0.28, -0.8], [-0.28, -0.8], [-0.6, -0.3], [-0.62, 0.12], [-0.24, 0.45], [-0.3, 0.62]])
	for k in [-1, 1]: _line(0.28 * k, 0.58, 0.64 * k, 0.5, 0.08); _line(0.64 * k, 0.52, 0.58 * k, 0.12, 0.08)
	for i in 6: _line(-0.5 + i * 0.17, -0.02 + 0.1 * (i % 2), -0.33 + i * 0.17, 0.08 - 0.1 * (i % 2), 0.05, true)
func bone() -> void: _bone(-0.7, -0.15, 0.7, 0.15, 0.24)
func alien() -> void:   # it got lost on the way home
	_dot(0, 0.55, 0.56, false, 0.46); _poly([[-0.4, 0.3], [0.4, 0.3], [0.1, -0.04], [-0.1, -0.04]])
	for k in [-1, 1]: _poly([[0.08 * k, 0.4], [0.4 * k, 0.66], [0.42 * k, 0.46], [0.2 * k, 0.3]], true); _line(0.2 * k, 0.92, 0.36 * k, 1.2, 0.05); _dot(0.38 * k, 1.24, 0.09); _line(0.1 * k, -0.2, 0.5 * k, -0.46, 0.09); _line(0.1 * k, -0.75, 0.24 * k, -1.2, 0.11); _dot(0.32 * k, -1.22, 0.14, false, 0.07)
	_dot(0, -0.42, 0.24, false, 0.44)
