class_name Level
extends RefCounted
## Turns one entry of levels.gd into ground, moving parts and dangers.
## y points DOWN on screen, but "up" in the pieces below is positive.

const GRAVITY := 400.0  ## lower = more air time. How HEAVY the car feels is set at the top of sim.gd

const KMH := 0.18  ## turns physics speed into km/h (20 physics pixels = 1 metre, like the road signs)

## VEHICLES: change these to change how driving feels.
## name and about are shown in the garage. map = finish all of this map (1 to 4) to get the car. 0 = you start with it, -1 = only in crates
## wb half wheelbase, r wheel size, rw half roof, h height, acc power, vmax TOP SPEED (the first number is km/h), tilt air spin
const CARS := {
	"buggy": {name = "Buggy", map = 0, about = "Bouncy and easy to drive.", wb = 34.0, r = 17.0, rw = 17.0, h = 36.0, acc = 780.0, vmax = 110 / KMH, tilt = 6.5},
	"sedan": {name = "Sedan", map = 1, about = "Steady, sensible, a bit quicker.", wb = 40.0, r = 15.0, rw = 20.0, h = 34.0, acc = 820.0, vmax = 125 / KMH, tilt = 6.0},
	"classic": {name = "Classic", map = -1, about = "Long, heavy and full of style.", wb = 43.0, r = 16.0, rw = 18.0, h = 34.0, acc = 760.0, vmax = 118 / KMH, tilt = 5.8},
	"bike": {name = "Motorbike", map = 2, about = "Fast, light and very flippy.", wb = 28.0, r = 16.0, rw = 9.0, h = 46.0, acc = 900.0, vmax = 145 / KMH, tilt = 8.5},
	"bus": {name = "Bus", map = -1, about = "Slow, long and hard to stop.", wb = 66.0, r = 18.0, rw = 60.0, h = 46.0, acc = 720.0, vmax = 90 / KMH, tilt = 4.5},
	"monster": {name = "Monster Truck", map = 3, about = "Huge wheels climb anything.", wb = 46.0, r = 31.0, rw = 22.0, h = 48.0, acc = 1050.0, vmax = 100 / KMH, tilt = 5.0},
	"super": {name = "Super Car", map = 4, about = "The fastest of them all.", wb = 42.0, r = 14.5, rw = 16.0, h = 25.0, acc = 1150.0, vmax = 170 / KMH, tilt = 6.0},
}
const UPGRADES := 3      ## how many speed upgrades a car can have ...
const FASTER := 4        ## ... and how many km/h each one adds. After changing these, test every level again (see README)
static func kmh(id: String, up := 0) -> int: return roundi(CARS[id].vmax * KMH) + up * FASTER
## The car with its upgrades: a higher top speed, and it pulls away a little quicker too.
static func tuned(id: String, up: int) -> Dictionary:
	var c: Dictionary = CARS[id].duplicate(); var k := float(kmh(id, up)) / kmh(id); c.vmax *= k; c.acc *= k; return c

class Seg:
	var x1: float; var y1: float; var x2: float; var y2: float
	var soft := false   ## the underside of a cave roof: bumping your head there does not wreck the car
	var mu := 1.0; var boost := false; var bounce := 0.0; var trick := false; var vx := 0.0; var vy := 0.0; var w := 0.0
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
var bouncers: Array[Vector3] = []
var cans: Array[Vector2] = []      ## petrol cans
var can_grid := {}
var tricks: Array[Vector3] = []    ## gold trick pads
var forks: Array[Dictionary] = []  ## places where the road splits: over the top, or through a cave (see fork)
var stops: Array[Vector2] = []     ## checkpoints. The first one is the start line
var mgrid := {}; var hgrid := {}   ## moving parts and dangers, sorted by place
var _deep := {}; var _starts := PackedFloat32Array()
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
var _bounce := 0.0
var _trick := false
var _ice_from := 0.0

func _init(def: Dictionary, with_car := "buggy", up := 0) -> void:
	title = def.name; tip = def.tip; theme = def.theme; par = par_of(def, with_car)
	car_id = with_car; car = tuned(car_id, up); gravity = def.get("g", GRAVITY)
	_line.append(Vector2(_x, _y))
	_seg(_x, _y - 700, _x, _y)
	flat(170); stops.append(Vector2(_x, _y))
	for room: Callable in rooms_of(def):  # stretches of road with a checkpoint between them
		flat(90); room.call(self); flat(170); stops.append(Vector2(_x, _y))
	stops.pop_back(); finish_x = _x; finish_y = _y
	flat(390)
	polys.append(_line)
	_seg(_x, _y, _x, _y - 700)
	kill_y = -INF
	for p in polys:
		for q in p: kill_y = maxf(kill_y, q.y)
	for f in forks:
		for q in f.line: kill_y = maxf(kill_y, q.y)
	kill_y += 520
	for p in polys: _starts.append(p[0].x)
	var lines: Array[PackedVector2Array] = polys.duplicate(); for f in forks: lines.append(f.line)
	for p in lines:
		for i in p.size():
			var q := p[i]; var q0 := p[maxi(i - 1, 0)]
			for c in range(floori(q0.x / 150) - 3, floori(q.x / 150) + 4): _deep[c] = maxf(_deep.get(c, -INF), q.y)
	for m in movers: _place(mgrid, m, m.x)
	for h in hazards: _place(hgrid, h, h.x)
	# buckets, so each physics step only looks at ground near the car
	for s in segs:
		for c in range(floori((minf(s.x1, s.x2) - 40) / 150), floori((maxf(s.x1, s.x2) + 40) / 150) + 1):
			if not grid.has(c): grid[c] = [] as Array[Seg]
			grid[c].append(s)
	_put_cans(def.get("cans_from", 0), def.get("more_cans", []))

## PETROL: a can in every stretch, on the longest flat run-up, where cars drive instead of fly, and one high above every trick pad, for cars that hit it with some speed.
const FAR := 7500.0
func _put_cans(from: int, more: Array) -> void:
	for k in range(from, stops.size()):
		var a := stops[k].x + 120; var b := (stops[k + 1].x if k < stops.size() - 1 else finish_x) - 120; var best := INF; var at := 0.0; var x := a
		while x < b:
			if _calm(x):
				var run := 0.0; var p := polys[poly_at(x)]   # how much flat road comes before it
				while run < 600 and x - run - 40 > p[0].x and absf(road_y(x - run - 40) - road_y(x)) < 1: run += 40
				if -run < best: best = -run; at = x
			x += 40
		if best == INF: at = stops[k].x + 45   # no good spot: right after the flag
		cans.append(Vector2(at, road_y(at) - 34))
	for k in range(1, cans.size()):   # a long way without one? Then there is an extra can at the flag
		var x := stops[k + from].x + 45
		if cans[k].x - cans[k - 1].x > FAR and cans[k].x - x > 600: cans.append(Vector2(x, road_y(x) - 34))
	for k: int in more: var x := stops[k - 1].x + 45; cans.append(Vector2(x, road_y(x) - 34))   # and where the level asks for one
	for p in tricks:
		var up := TRICK_UP * sqrt(gravity / GRAVITY); cans.append(Vector2(p.x + 40 + Sim.TRICK_SPEED * up / gravity, p.y - up * up / 2 / gravity - 20))
	for f in forks: f.can = cans.size(); cans.append(Vector2(f.can_x, y_on(f.line, f.can_x) - 34))   # and one in every cave
	for i in cans.size():
		for c in range(floori((cans[i].x - 150) / 300), floori((cans[i].x + 150) / 300) + 1):
			if not can_grid.has(c): can_grid[c] = []
			can_grid[c].append(i)
## Flat, solid road here, with nothing dangerous or bouncy close by?
func _calm(x: float) -> bool:
	var p := polys[poly_at(x)]
	if x < p[0].x + 110 or x > p[-1].x - 110: return false
	for d in [-100, -50, 50, 100]: if absf(road_y(x + d) - road_y(x)) > 1: return false
	for m in mgrid.get(floori(x / 600), []): if absf(m.x - x) < 330: return false
	for h in hgrid.get(floori(x / 600), []): if absf(h.x - x) < 260: return false
	return not (bouncers + tricks).any(func(q): return x > q.x - 120 and x < q.x + q.z + 120)

## TRICK PADS: gold pads that throw any car high enough for an easy flip.
## A single one comes along every few stretches, and every level ends with two.
static func trick_spot(b: Level) -> void: b.flat(200).trick().flat(1350)
static func trick_finish(b: Level) -> void: b.flat(200).trick().flat(1350).trick().flat(1350)
static func spots(def: Dictionary) -> int: return clampi(def.rooms.size() / 4, 1, 5) if def.get("tricks", true) else 0
static func rooms_of(def: Dictionary) -> Array:
	if not def.get("tricks", true): return def.rooms
	var out := []; var many := spots(def); var size: int = def.rooms.size()
	for i in size:
		out.append(def.rooms[i])
		if def.get("forks", {}).has(i + 1): out.append(fork_spot.bind(def.forks[i + 1]))
		for k in many: if i == size * (k + 1) / (many + 1) - (1 if size > 3 else 0): out.append(trick_spot)
	return out + [trick_finish]
const SPOT_TIME := 5.0; const TRICK_TIME := 8.5   ## seconds a good driver needs for one pad, and for the last two
## A good time for a level. Slow cars get more.
static func par_of(def: Dictionary, with_car: String) -> float: return (def.par + FORK_TIME * def.get("forks", {}).size() + (TRICK_TIME + SPOT_TIME * spots(def) if def.get("tricks", true) else 0.0)) * maxf(1, 110.0 / kmh(with_car))
func _place(into: Dictionary, what: Dictionary, x: float) -> void:
	for c in range(floori((x - 600) / 600), floori((x + 600) / 600) + 1):
		if not into.has(c): into[c] = [] as Array[Dictionary]
		into[c].append(what)
## Which stretch of solid road starts at or before this spot?
func poly_at(at: float) -> int: return maxi(0, _starts.bsearch(at, false) - 1)
## Road height at any spot. Over a gap it is the height of the edge before the gap.
func road_y(at: float) -> float: return y_on(polys[poly_at(at)], at)
static func y_on(p: PackedVector2Array, at: float) -> float:
	var lo := 0; var hi := p.size() - 1
	if at <= p[0].x: return p[0].y
	if at >= p[hi].x: return p[hi].y
	while hi - lo > 1:
		var mid := (lo + hi) / 2
		if p[mid].x <= at: lo = mid
		else: hi = mid
	return lerpf(p[lo].y, p[hi].y, clampf((at - p[lo].x) / maxf(p[hi].x - p[lo].x, 0.001), 0, 1))
## Does this piece of road follow the one before it through a fork, with a cave under the hole instead of a drop?
func linked(i: int) -> bool: return forks.any(func(f): return i == f.deck or i == f.deck + 1)
## Height of the land beside the road. It runs on across the holes of a fork.
func land_y(at: float) -> float:
	var i := poly_at(at)
	if i < polys.size() - 1 and at > polys[i][-1].x and linked(i + 1): var a := polys[i][-1]; var b := polys[i + 1][0]; return lerpf(a.y, b.y, (at - a.x) / (b.x - a.x))
	return road_y(at)
## The fork whose cave is under this spot, or an empty one.
func fork_at(at: float) -> Dictionary:
	for f in forks: if at > f.x0 and at < f.x1: return f
	return {}
func low(at: float) -> float: return _deep.get(floori(at / 150), kill_y - 520)
## The lowest the car can be here before it counts as a fall, or lands in water or lava.
func sink(at: float) -> float:
	var d: float = _deep.get(floori(at / 150), kill_y - 520) + 520
	return minf(d, kill_y - 348) if theme == 2 else minf(d, water(at) + 12) if theme == 3 else d

## Height of the pool water under this spot (cruise ship only). Every gap in the deck is a pool, but not a trapdoor.
func water(at: float) -> float:
	if theme == 3:
		var i := poly_at(at)
		if i < polys.size() - 1 and at > polys[i][-1].x and not linked(i + 1): return maxf(polys[i][-1].y, polys[i + 1][0].y) + 38
	return INF

func _seg(a: float, b: float, c: float, d: float) -> void:
	var s := Seg.new(a, b, c, d)
	s.mu = _mu; s.boost = _boost; s.bounce = _bounce; s.trick = _trick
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
## Low steps have a short slope, so a car that arrives slowly can still climb them. Tall ones (over 40) are walls to jump onto.
func step(h: float) -> Level:
	return line(h * (1.6 if h < 40 else 0.7), h)
func block(w: float, h: float) -> Level:
	return line(h * 1.6, h).flat(w).line(h * 1.6, -h)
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

## A springy pad that throws the car up. power 400 is about three car heights.
func bounce(length := 120.0, power := 420.0) -> Level:
	_bounce = power; bouncers.append(Vector3(_x, _y, length))
	_to(_x + length, _y); _bounce = 0.0; return self

## A landing after a big jump, on a long trampoline: the car bounces straight into the air again. HOP is how hard (290 is about one and a half seconds of flying).
const HOP := 290.0
func land(length: float) -> Level:
	return flat(80).bounce(clampf(length - 260, 240, 480), HOP * sqrt(gravity / GRAVITY)).flat(length - 80 - clampf(length - 260, 240, 480))
const TRICK_UP := 570.0   ## how hard a trick pad throws

## A gold trick pad. It throws every car equally high, also where gravity is lower.
func trick() -> Level:
	_trick = true; _bounce = TRICK_UP * sqrt(gravity / GRAVITY); tricks.append(Vector3(_x, _y, 150))
	_to(_x + 150, _y); _bounce = 0.0; _trick = false; return self

## FORKS: a trapdoor in the road. Drive over it fast and it stays shut. Slow down in front of it and it opens (speed up again and it shuts), and you roll into the cave.
## Both roads meet again at the end.
const FORK_TIME := 9.0                          ## seconds a good driver needs for one
const HATCH_SPEED := 60 / KMH                   ## slower than this opens the trapdoor (the first number is km/h)
const HOLE := 380.0; const HOLE_OUT := 250.0    ## how wide the trapdoor and the way out are
const DOWN := 340.0                             ## how deep the cave is
const ROOF := 70.0                              ## how thick the ground above the cave is
## kind picks one of the three below. over: the road on top, it has to climb 100. under: the floor of the cave, it has to end as high as it started.
static func fork_spot(b: Level, kind: int) -> void:
	b.flat(1040)
	match kind:
		0: b.fork(func(): b.flat(700).curve(300, 40).flat(350).curve(300, 60).flat(350), func(): b.flat(180).bumps(3, 220, 26))
		1: b.fork(func(): b.flat(700).bumps(3, 220, 28).flat(200).curve(340, 100).flat(350), func(): b.flat(160).curve(280, -56).flat(140).curve(280, 56).flat(60).bumps(1, 200, 24))
		2: b.fork(func(): b.flat(700).curve(280, 60).flat(150).curve(300, -60).flat(220).curve(340, 100).flat(350), func(): b.flat(160).bumps(2, 240, 34).flat(80).boost(110).flat(160).curve(240, -40).curve(240, 40))
	b.flat(900)
func fork(over: Callable, under: Callable) -> Level:
	var edge := Vector2(_x, _y); polys.append(_line); var f := {x0 = _x, deck = polys.size(), sign = _x - 900, i = state_size, lid = Seg.new(_x, _y, _x + HOLE, _y)}; state_size += 1
	# the road on top
	_x += HOLE; _line = PackedVector2Array([Vector2(_x, _y)]); over.call(); polys.append(_line); var top := _line; var out := _x + HOLE_OUT
	# its underside, thin at the front so cars slide in below it
	var roof := PackedVector2Array([top[0]])
	for p in top: if p.x > top[0].x + 80: roof.append(p + Vector2(0, ROOF))
	roof.append(top[-1]); var from := segs.size()
	for i in roof.size() - 1: _seg(roof[i].x, roof[i].y, roof[i + 1].x, roof[i + 1].y)
	for i in range(from, segs.size()): segs[i].soft = true
	# the cave: down a slope, along the floor, and out over a ramp
	_x = edge.x; _y = edge.y; _line = PackedVector2Array([edge]); curve(560, -DOWN); under.call(); var left := out - 760 - _x; f.can_x = _x + left * 0.5
	flat(left); ramp(760, _y - edge.y); f.line = _line; f.roof = roof; f.x1 = _x; forks.append(f)
	_line = PackedVector2Array([Vector2(_x, _y)]); return self

# ---- moving parts and dangers ----
func platform(o: Dictionary) -> Level:
	movers.append({k = "platform", x = _x + o.x, y = _y - o.get("up", 0), w = float(o.w), h = 22.0, ax = float(o.get("ax", 0)), ay = float(o.get("ay", 0)), T = float(o.T), ph = 0.0}); return self
func seesaw(at: float, up: float, length: float) -> Level:
	movers.append({k = "seesaw", x = _x + at, y = _y - up, len = length, i = state_size}); state_size += 2; return self
func crumble(n: int, w: float) -> Level:
	for i in n:
		movers.append({k = "crumble", x = _x + i * w, y = _y, w = w - 3, i = state_size, j = i, n = n}); state_size += 1
	return self
func hammer(at: float, up: float, length: float, amp: float, period: float, ph := 0.0) -> Level:
	hazards.append({k = "hammer", x = _x + at, y = _y - up, len = length, amp = amp, T = period, ph = ph, r = 26.0}); return self
func crusher(at: float, lift: float, w: float, period: float, ph := 0.0) -> Level:
	hazards.append({k = "crusher", x = _x + at, y = _y, lift = lift, w = w, T = period, ph = ph}); return self

## A jet of fire from the ground: quiet, then bubbling (a warning), then up.
func geyser(at: float, w: float, period: float, ph := 0.0) -> Level:
	hazards.append({k = "geyser", x = _x + at, y = _y, w = w, T = period, ph = ph, tall = 190.0}); return self
