class_name Level
extends RefCounted
## Turns one entry of levels.gd into ground, moving parts and dangers.
## y points DOWN on screen, but "up" in the pieces below is positive.

const GRAVITY := 800.0  ## lower = more air time. How HEAVY the car feels is set at the top of sim.gd

## VEHICLES: change these to change how driving feels.
## wb half wheelbase, r wheel size, rw half roof, h height, acc power, vmax top speed, tilt air spin
const CARS := {
	"buggy": {wb = 34.0, r = 17.0, rw = 17.0, h = 36.0, acc = 780.0, vmax = 620.0, tilt = 6.5},
	"tiny": {wb = 22.0, r = 13.0, rw = 12.0, h = 30.0, acc = 780.0, vmax = 560.0, tilt = 8.0},
	"monster": {wb = 46.0, r = 31.0, rw = 22.0, h = 48.0, acc = 1050.0, vmax = 560.0, tilt = 5.0},
	"bus": {wb = 66.0, r = 18.0, rw = 60.0, h = 46.0, acc = 720.0, vmax = 600.0, tilt = 4.5},
}

class Seg:
	var x1: float; var y1: float; var x2: float; var y2: float
	var mu := 1.0; var boost := false; var vx := 0.0; var vy := 0.0; var w := 0.0
	var mover: Dictionary = {}
	func _init(a: float, b: float, c: float, d: float) -> void:
		x1 = a; y1 = b; x2 = c; y2 = d

var title: String
var tip: String
var car: Dictionary
var car_id: String
var theme: int
var gravity: float
var par: float
var segs: Array[Seg] = []
var polys: Array[PackedVector2Array] = []
var movers: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
var boosts: Array[Vector3] = []
var ice: Array[Vector2] = []
var grid := {}
var state_size := 0
var finish_x: float
var finish_y: float
var kill_y: float

var _x := -60.0
var _y := 0.0
var _line := PackedVector2Array()
var _mu := 1.0
var _boost := false
var _ice_from := 0.0

func _init(def: Dictionary) -> void:
	title = def.name; tip = def.tip; theme = def.theme; par = def.par
	car_id = def.get("car", "buggy"); car = CARS[car_id]; gravity = def.get("g", GRAVITY)
	_line.append(Vector2(_x, _y))
	_seg(_x, _y - 700, _x, _y)
	flat(260)
	def.make.call(self)
	finish_x = _x + 170; finish_y = _y
	flat(560)
	polys.append(_line)
	_seg(_x, _y, _x, _y - 700)
	kill_y = -INF
	for p in polys:
		for q in p: kill_y = maxf(kill_y, q.y)
	kill_y += 520
	# buckets, so each physics step only looks at ground near the car
	for s in segs:
		for c in range(floori((minf(s.x1, s.x2) - 40) / 150), floori((maxf(s.x1, s.x2) + 40) / 150) + 1):
			if not grid.has(c): grid[c] = [] as Array[Seg]
			grid[c].append(s)

func _seg(a: float, b: float, c: float, d: float) -> void:
	var s := Seg.new(a, b, c, d)
	s.mu = _mu; s.boost = _boost
	segs.append(s)

func _to(nx: float, ny: float) -> void:
	_seg(_x, _y, nx, ny)
	_x = nx; _y = ny
	_line.append(Vector2(_x, _y))

# ---- road pieces ----
func flat(length: float) -> Level:
	_to(_x + length, _y); return self
func line(dx: float, up: float) -> Level:
	_to(_x + dx, _y - up); return self
func curve(dx: float, up: float) -> Level:
	var x0 := _x; var y0 := _y; var n := maxi(6, roundi(dx / 22))
	for i in range(1, n + 1):
		var k := float(i) / n
		_to(x0 + dx * k, y0 - up * (1 - cos(PI * k)) / 2)
	return self
func ramp(dx: float, up: float) -> Level:
	var x0 := _x; var y0 := _y; var n := maxi(5, roundi(dx / 22))
	for i in range(1, n + 1):
		var k := float(i) / n
		_to(x0 + dx * k, y0 - up * (1 - cos(PI * k / 2)))
	return self
func step(h: float) -> Level:
	return line(h * 0.7, h)
func block(w: float, h: float) -> Level:
	return line(h * 0.7, h).flat(w).line(h * 0.7, -h)
func bumps(n: int, w: float, h: float) -> Level:
	for i in n: curve(w / 2, h); curve(w / 2, -h)
	return self
func gap(dx: float, up := 0.0) -> Level:
	_seg(_x, _y, _x, _y + 900)
	polys.append(_line)
	_x += dx; _y -= up
	_line = PackedVector2Array([Vector2(_x, _y)])
	_seg(_x, _y + 900, _x, _y)
	return self
func ice_start() -> Level:
	_ice_from = _x; _mu = 0.28; return self
func ice_end() -> Level:
	_mu = 1.0; ice.append(Vector2(_ice_from, _x)); return self
func boost(length := 110.0) -> Level:
	_boost = true; boosts.append(Vector3(_x, _y, length))
	_to(_x + length, _y); _boost = false; return self

# ---- moving parts and dangers ----
func platform(o: Dictionary) -> Level:
	movers.append({k = "platform", x = _x + o.x, y = _y - o.get("up", 0), w = float(o.w), h = 22.0, ax = float(o.get("ax", 0)), ay = float(o.get("ay", 0)), T = float(o.T), ph = 0.0}); return self
func seesaw(at: float, up: float, length: float) -> Level:
	movers.append({k = "seesaw", x = _x + at, y = _y - up, len = length, i = state_size}); state_size += 2; return self
func crumble(n: int, w: float) -> Level:
	for i in n:
		movers.append({k = "crumble", x = _x + i * w, y = _y, w = w - 3, i = state_size}); state_size += 1
	return self
func hammer(at: float, up: float, length: float, amp: float, period: float, ph := 0.0) -> Level:
	hazards.append({k = "hammer", x = _x + at, y = _y - up, len = length, amp = amp, T = period, ph = ph, r = 26.0}); return self
func crusher(at: float, lift: float, w: float, period: float, ph := 0.0) -> Level:
	hazards.append({k = "crusher", x = _x + at, y = _y, lift = lift, w = w, T = period, ph = ph}); return self
