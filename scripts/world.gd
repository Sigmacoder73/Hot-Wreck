class_name World
extends Node3D
## Draws a level in cartoon 3D. It only looks at the physics (Sim) and never changes it.
const K := Toon.K
const FOV := 20.0     ## small = flatter, more side-on

var cam := Camera3D.new()
var L: Level
var map: Maps                      ## the world around the road, see maps.gd
var _sky := MeshInstance3D.new(); var _sky_colors := GradientTexture2D.new()
var pedals := {}
var _stage: Node3D                 ## everything that belongs to one level
var _car: Dictionary
var _moving: Array[Dictionary] = []
var _flag: Array[Node3D] = []
var _chunks := MultiMeshInstance3D.new(); var _puffs := MultiMeshInstance3D.new()   ## crash pieces and dust
var _boost_mats: Array[StandardMaterial3D] = []
var _stop_flags: Array[Dictionary] = []   ## one for each checkpoint
var slices := {}                   ## slice number -> the Maps node that holds that part of the world
var _task := -1; var _task_k := 0; var _making: Maps   ## the slice being made on the second thread
var worst_wait := 0                ## how often the car caught up with an unfinished slice (for the speed test)
var _intro := 0.0
var _lean := 0.0; var _lean_v := 0.0; var _last_vx := 0.0
var _bob := 0.0; var _bob_v := 0.0; var _last_vy := 0.0; var _last_t := 0.0

func _ready() -> void:
	cam.fov = FOV; cam.far = 260; add_child(cam)
	_sky_colors.width = 4; _sky_colors.height = 128; _sky_colors.fill_to = Vector2(0, 1); var sm := Toon.glow(Color.WHITE); sm.albedo_texture = _sky_colors
	var sq := QuadMesh.new(); sq.size = Vector2(260, 90); _sky.mesh = sq; _sky.material_override = sm; _sky.position.z = -235; _sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cam.add_child(_sky)
	_many(_chunks, Toon.new().block(Vector3(-0.5, -0.5, -0.5), Vector3(0.5, 0.5, 0.5), Color.WHITE, 0.2).finish()); _many(_puffs, Toon.new().ball(Vector3.ZERO, Vector3.ONE * 0.5, Color.WHITE, 10).finish())
	_make_pedal("brake", "BRAKE", 15, 11); _make_pedal("gas", "GAS", 11, 17)

func _many(m: MultiMeshInstance3D, mesh: Mesh) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.instance_count = 100; mm.visible_instance_count = 0
	mm.mesh = mesh; m.multimesh = mm; m.material_override = Toon.solid(0.08); m.custom_aabb = AABB(Vector3(-1e4, -1e4, -100), Vector3(2e4, 2e4, 200)); add_child(m)

func set_sky(sky: Array) -> void:
	var g := Gradient.new(); g.set_color(0, Color(sky[0])); g.set_offset(1, 0.6); g.set_color(1, Color(sky[1])); _sky_colors.gradient = g
func at(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x * K, -y * K, z)

# ---- building a level ----
func load_level(level: Level) -> void:
	_stop_task(); L = level; slices.clear(); _stop_flags.clear()
	if _stage: _stage.queue_free()
	_stage = Node3D.new(); add_child(_stage); _moving.clear(); _flag.clear(); _boost_mats.clear()
	set_sky(Maps.LOOK[L.theme].sky)
	map = Maps.new(); _stage.add_child(map); map.build(L)
	_car = Toon.car(L.car_id); _stage.add_child(_car.root); _add_rocket(L.car)
	_add_flag(); stream(L.stops[0].x, true)

# ---- the world is made in slices, a little ahead of the car, and old slices are thrown away ----
func _slice_of(x: float) -> int: return floori(x * K / Maps.SLICE)
func _start_slice(k: int, threaded: bool) -> void:
	_making = Maps.new(); _task_k = k; _making.setup(L, k * Maps.SLICE, (k + 1) * Maps.SLICE); var job := _making.slice.bind(_ground)
	if threaded: _task = WorkerThreadPool.add_task(job)
	else: job.call(); _finish_slice()
## The second thread is done: show the slice, and add the moving parts that stand in it.
func _finish_slice() -> void:
	_stage.add_child(_making); slices[_task_k] = _making; var a := _making.x0 / K; var b := _making.x1 / K; var mine := func(x: float) -> bool: return x >= a and x < b
	_making.set_meta("moving", []); var home := _making
	for m in L.movers: if mine.call(m.x): _making.jobs.append(_add_mover.bind(m, home))
	for h in L.hazards: if mine.call(h.x): _making.jobs.append(_add_hazard.bind(h, home))
	for q in L.boosts: if mine.call(q.x): _making.jobs.append(_add_boost.bind(q, home))
	for q in L.bouncers: if mine.call(q.x): _making.jobs.append(_add_bouncer.bind(q, home))
	for i in L.cans.size(): if mine.call(L.cans[i].x): _making.jobs.append(_add_can.bind(i, home))
	for f in L.forks:
		if mine.call(f.x0): _making.jobs.append(_add_hatch.bind(f, home))
		if mine.call(f.sign): _making.jobs.append(_add_fork_sign.bind(f, home))
		_making.jobs.append(_add_lamps.bind(f, a, b, home))
	for q in L.tricks: if mine.call(q.x): _making.jobs.append(_add_trick.bind(q, home))
	for i in range(1, L.stops.size()): if mine.call(L.stops[i].x): _making.jobs.append(_add_stop.bind(i, home))
	_making = null; _task = -1
func _stop_task() -> void:
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task); _task = -1; _making.free(); _making = null
func _exit_tree() -> void: _stop_task()
## Makes sure there is world around x. all = wait until everything near is ready (used when a level starts).
func stream(x: float, all := false, keep := INF) -> void:
	var k := _slice_of(x); var want: Array[int] = [k, k + 1, k - 1, k + 2]; var last := _slice_of(L.polys[-1][-1].x + 2200)
	if all:
		if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task); _finish_slice()
		for i in want.slice(0, 3): if i <= last and not slices.has(i): _start_slice(i, false)
		for i in slices: for job in slices[i].jobs: job.call()
		for i in slices: slices[i].jobs.clear()
	elif _task >= 0 and WorkerThreadPool.is_task_completed(_task): WorkerThreadPool.wait_for_task_completion(_task); _finish_slice()
	if _task < 0:
		for i in want: if i <= last and not slices.has(i): _start_slice(i, true); break
	if not all and not slices.has(k) or not slices.has(mini(k + 1, last)): worst_wait += 1
	# put a few finished shapes on screen each frame, so the game never stutters
	var t := Time.get_ticks_usec()
	for i in want:
		if not slices.has(i): continue
		while slices[i].jobs.size() and Time.get_ticks_usec() - t < 1500: slices[i].jobs.pop_front().call()
	for i in slices.keys():
		if i < mini(k - 2, _slice_of(minf(keep, x))) or i > k + 3:   # the last checkpoint stays ready
			var gone: Maps = slices[i]
			for d in gone.get_meta("moving"): _moving.erase(d)
			_stop_flags = _stop_flags.filter(func(f): return f.home != gone)
			_boost_mats = _boost_mats.filter(func(m): return m.get_meta("home") != i)
			slices.erase(i); gone.queue_free()

const Z_FRONT := 1.8; const Z_BACK := -4.2   ## how wide the road is

## The road: a smooth top, grass or snow dripping over the front edge, and soft layers of soil below.
## Only the part between x0 and x1 is made.
func _ground(x0: float, x1: float) -> Toon:
	var look: Dictionary = Maps.LOOK[L.theme]; var v := Toon.new(); var top_c := Color(look.top); var side := Color(look.side); var edge := Color(look.edge); var lip := Color(look.lip); var ship := L.theme == 3
	var paint := [lip, Toon.INK, side, side.darkened(0.16), side.darkened(0.34)] if not ship else [lip, Toon.INK, side, side.darkened(0.16), side]
	var layers := func(x: float) -> Array:
		if ship: return [0.0, 13.0, 16.0, 48.0, 52.0, 1100.0]
		var drip := 11 + absf(sin(x * PI / 40)) * (8 + absi(hash(floori(x / 40))) % 9); return [0.0, drip, drip + 3.2, 78 + sin(x * 0.021) * 10 + sin(x * 0.067) * 5, 165 + sin(x * 0.017 + 2) * 13, 1100.0]
	for i in range(L.poly_at(x0), L.polys.size()):
		if i > 0 and L.polys[i][0].x >= x1: break
		var raw := L.polys[i].duplicate(); var first := i == 0; var last := i == L.polys.size() - 1
		if first: raw.insert(0, raw[0] - Vector2(100 if ship else 2600, 0))
		if last: raw.append(raw[-1] + Vector2(1 if ship else 4000, 0))
		var deck := L.linked(i) and L.linked(i + 1) and L.forks.any(func(f): return f.deck == i)   # the ground above a cave has an underside
		var from := raw[0]; var to := raw[-1]; var pts := PackedVector2Array([raw[0]]); var begin := maxi(1, raw.bsearch(Vector2(x0 - 30, -INF)) - 1)
		if begin > 1: pts[0] = raw[begin - 1]
		for k in range(begin, raw.size()):
			if raw[k - 1].x > x1 + 30: break
			var len := raw[k - 1].distance_to(raw[k]); var steps := ceili(len / 7)
			if len > 0.01: for s in steps: pts.append(raw[k - 1].lerp(raw[k], (s + 1.0) / steps))
		var up: Array[Vector3] = []
		for k in pts.size() - 1: var d := (pts[k + 1] - pts[k]).normalized(); up.append(Vector3(d.y, d.x, 0))
		for k in up.size():
			var a := pts[k]; var b := pts[k + 1]; var mid := (a.x + b.x) / 2; var na := up[k]; var nb := up[k]
			if k > 0 and up[k - 1].dot(na) > 0.85: na = (na + up[k - 1]).normalized()
			if k < up.size() - 1 and up[k + 1].dot(nb) > 0.85: nb = (nb + up[k + 1]).normalized()
			if mid < x0 or mid >= x1: continue   # belongs to another slice
			var icy := false
			for r in L.ice: if mid > r.x and mid < r.y: icy = true
			var main := top_c.darkened(0.06 if posmod(floori(mid / 70), 2) else 0.0); var norms := PackedVector3Array([na, nb])
			if icy: main = Color("7fdcff") if posmod(floori(mid / 26), 4) else Color("e2f9ff")
			v.sheet(PackedVector3Array([at(a.x, a.y, Z_FRONT), at(b.x, b.y, Z_FRONT)]), PackedVector3Array([at(a.x, a.y, 1.3), at(b.x, b.y, 1.3)]), norms, Color("d8f6ff") if icy else edge)
			var bands := 6 if ship and not icy else 1
			for z in bands:  # the ship has long deck planks
				var z0 := lerpf(1.3, Z_BACK, float(z) / bands); var z1 := lerpf(1.3, Z_BACK, (z + 1.0) / bands)
				v.sheet(PackedVector3Array([at(a.x, a.y, z0), at(b.x, b.y, z0)]), PackedVector3Array([at(a.x, a.y, z1), at(b.x, b.y, z1)]), norms, top_c.darkened((z % 2) * 0.1 + (0.05 if posmod(floori(mid / 90) + z, 3) == 0 else 0.0)) if bands > 1 else main)
			var la: Array = layers.call(a.x); var lb: Array = layers.call(b.x)
			if deck:
				var ta := minf(1, (a.x - from.x) / 80) * Level.ROOF; var tb := minf(1, (b.x - from.x) / 80) * Level.ROOF; la = [0.0, la[1], la[2], 42.0, Level.ROOF - 4, Level.ROOF].map(func(q): return minf(q, ta)); lb = [0.0, lb[1], lb[2], 42.0, Level.ROOF - 4, Level.ROOF].map(func(q): return minf(q, tb))
				v.sheet(PackedVector3Array([at(a.x, a.y + ta, Z_BACK), at(b.x, b.y + tb, Z_BACK)]), PackedVector3Array([at(a.x, a.y + ta, Z_FRONT), at(b.x, b.y + tb, Z_FRONT)]), PackedVector3Array([Vector3.DOWN, Vector3.DOWN]), side.darkened(0.5))
			var xs := PackedFloat32Array([a.x * K, b.x * K])
			if xs[1] - xs[0] > 0.001:
				for r in 5: v.strip(xs, PackedFloat32Array([-(a.y + la[r]) * K, -(b.y + lb[r]) * K]), PackedFloat32Array([-(a.y + la[r + 1]) * K, -(b.y + lb[r + 1]) * K]), Z_FRONT, paint[r] if r < 4 or not deck else Toon.INK)
		for d in [-1, 1]:  # the cliff at each end
			if (d < 0 and first) or (d > 0 and last): continue
			var e := from if d < 0 else to
			if e.x < x0 or e.x >= x1: continue
			if deck:
				if d > 0: v.face(at(e.x, e.y + Level.ROOF / 2, (Z_FRONT + Z_BACK) / 2), Vector3.RIGHT, Level.ROOF / 2 * K, (Z_FRONT - Z_BACK) / 2, side.darkened(0.22))
				continue
			if L.linked(i if d < 0 else i + 1): continue   # here the road goes down into a cave
			var mz := (Z_FRONT + Z_BACK) / 2; var deep := (Z_FRONT - Z_BACK) / 2
			v.face(at(e.x, e.y + 8, mz), Vector3(d, 0, 0), 8 * K, deep, lip.darkened(0.1)); v.face(at(e.x, e.y + 566, mz), Vector3(d, 0, 0), 550 * K, deep, side.darkened(0.22)); v.face(at(e.x - d * 1.5, e.y + 550, Z_FRONT + 0.01), Vector3.BACK, 1.5 * K, 550 * K, Toon.INK)
		# round stones in the soil, or glowing blobs in the lava rock
		if not ship and not deck:
			var x := from.x + 40; var n := 0
			while x < minf(to.x - 30, x1):
				n += 1; var h := absi(hash(n * 71 + i * 13))
				if x < x0: x += 38 + h % 70; continue
				var s := 5.0 + h % 6; var o := at(x, maxf(L.road_y(x - 12), L.road_y(x + 12)) + 46 + h % 90, Z_FRONT + 0.02); var hot := L.theme == 2 and h % 3
				v.disc(o, (s + 2.4) * K, (s * 0.7 + 2.4) * K, Toon.INK if not hot else Color("a82a10"), 14); v.disc(o + Vector3(0, 0, 0.02), s * K, s * 0.7 * K, Color("ff8a24") if hot else side.lightened(0.22), 14); v.disc(o + Vector3(-s * 0.3 * K, s * 0.22 * K, 0.04), s * 0.35 * K, s * 0.2 * K, Color("ffd75a") if hot else side.lightened(0.42), 8)
				x += 38 + h % 70
	for f in L.forks: if f.x1 > x0 and f.x0 < x1: _cave(v, f, x0, x1, layers, side, top_c)
	if L.forks and not ship: _bury(v, x0, x1, side)
	return v

## A cave: its floor, the soil below, and a dark wall behind it full of things that got buried long ago.
func _cave(v: Toon, f: Dictionary, x0: float, x1: float, layers: Callable, side: Color, top_c: Color) -> void:
	var line: PackedVector2Array = f.line; var look: Dictionary = Maps.LOOK[L.theme]; var y0: float = line[0].y; var x := maxf(f.x0, floorf(x0 / 8) * 8); var wall: Color = [side.darkened(0.4), side.darkened(0.44), side.lightened(0.04), Color("3f5f86")][L.theme]
	var path := side.lightened(0.16) if L.theme < 3 else Color("8fa3bd"); var old: Array = []
	while true:
		x = minf(x, f.x1); var y := Level.y_on(line, x); var up := Vector2(16, Level.y_on(line, x + 8) - Level.y_on(line, x - 8)).normalized(); var n := Vector3(up.y, up.x, 0)
		var deep := clampf((y - y0) / 200, 0, 1); var land: float = L.land_y(x)
		if old and old[0] < x1 and (old[0] + x) / 2 >= x0 and (old[0] + x) / 2 < x1:
			var road_c := top_c.lerp(path.darkened(0.06 if posmod(floori(x / 70), 2) else 0.0), deep)
			var a := at(old[0], old[1]); var b := at(x, y); var norms := PackedVector3Array([old[2], n]); var z := func(p: Vector3, d: float) -> Vector3: return Vector3(p.x, p.y, d)
			v.sheet(PackedVector3Array([z.call(a, Z_FRONT), z.call(b, Z_FRONT)]), PackedVector3Array([z.call(a, 1.3), z.call(b, 1.3)]), norms, Color(look.edge).lerp(path.lightened(0.2), deep)); v.sheet(PackedVector3Array([z.call(a, 1.3), z.call(b, 1.3)]), PackedVector3Array([z.call(a, Z_BACK), z.call(b, Z_BACK)]), norms, road_c)
			var xs := PackedFloat32Array([a.x, b.x]); var la: Array = layers.call(old[0]); var lb: Array = layers.call(x); var paint := [Color(look.lip).lerp(path.darkened(0.12), deep), Toon.INK, side, side.darkened(0.16), side.darkened(0.34) if L.theme < 3 else side]
			for r in 5: v.strip(xs, PackedFloat32Array([a.y - la[r] * K, b.y - lb[r] * K]), PackedFloat32Array([a.y - la[r + 1] * K, b.y - lb[r + 1] * K]), Z_FRONT, paint[r])
			var ta: float = -(old[3] + 6) * K; var tb: float = -(land + 6) * K; var band := func(p: Vector3, t: float, k: float) -> float: return lerpf(p.y, t, k + sin(p.x * 0.45 + k * 9) * 0.03)
			v.strip(xs, PackedFloat32Array([ta, tb]), PackedFloat32Array([band.call(a, ta, 0.62), band.call(b, tb, 0.62)]), Z_BACK + 0.02, wall.darkened(0.12)); v.strip(xs, PackedFloat32Array([band.call(a, ta, 0.62), band.call(b, tb, 0.62)]), PackedFloat32Array([band.call(a, ta, 0.2), band.call(b, tb, 0.2)]), Z_BACK + 0.02, wall); v.strip(xs, PackedFloat32Array([band.call(a, ta, 0.2), band.call(b, tb, 0.2)]), PackedFloat32Array([a.y - 0.2, b.y - 0.2]), Z_BACK + 0.02, wall.lightened(0.07))
		if x >= f.x1 or x > x1 + 8: break
		old = [x, y, n, land]; x = floorf(x / 8 + 1) * 8
	# buried in the wall, big enough to see while you drive past
	var at_x: float = f.x0 + 560; var i := 0
	while at_x < f.x1 - 560:
		if at_x >= x0 and at_x < x1:
			var floor_y := Level.y_on(line, at_x); var roof := L.road_y(at_x) + Level.ROOF; var h := absi(hash(i * 31 + int(f.x0))); var what: String = _pick(int(f.x0), i)
			Buried.draw(v, what, at(at_x, lerpf(floor_y, roof, 0.56), Z_BACK + 0.06), 2.5 if what in ["skeleton", "alien"] else 2.9, wall.darkened(0.62), wall, ((h % 100) / 100.0 - 0.5) * 0.7)
		at_x += 330; i += 1
	if L.theme == 3:   # below deck: steel beams with bolts
		for k in int((f.x1 - f.x0) / 330):
			var bx: float = f.x0 + 725 + k * 330
			if bx < x0 or bx >= x1 or bx > f.x1 - 560: continue
			var foot := -Level.y_on(line, bx) * K; var head := -(L.road_y(bx) + Level.ROOF) * K; v.block(Vector3(bx * K - 0.4, foot, Z_BACK + 0.05), Vector3(bx * K + 0.4, head, Z_BACK + 0.4), wall.lightened(0.2), 0.06)
			for h in int((head - foot) / 1.6): v.disc(Vector3(bx * K, foot + 0.8 + h * 1.6, Z_BACK + 0.45), 0.13, 0.13, wall.darkened(0.45), 8)
	# drips of rock under the roof
	for k in int((f.x1 - f.x0) / 90) if L.theme < 3 else 0:   # not on the ship
		var sx: float = f.roof[0].x + 120 + k * 90 + absi(hash(k * 17)) % 50
		if sx < x0 or sx >= x1 or sx > f.roof[-1].x - 40: continue
		var len := 0.7 + absi(hash(k * 29)) % 10 * 0.12; var top := at(sx, L.road_y(sx) + Level.ROOF - 3, -1.0 - absi(hash(k * 13)) % 25 * 0.1)
		v.lathe(top - Vector3(0, len, 0), PackedVector2Array([Vector2(0, 0), Vector2(0.16, len * 0.4), Vector2(0.42, len)]), side.darkened(0.36), 8)
## Never the same thing twice in a row, and the chest, the skeleton and the UFO first.
func _pick(from: int, i: int) -> String:
	var all: Array = Buried.ALL.slice(0, 5) if i % 2 == 0 else Buried.ALL.slice(5); return all[posmod(i / 2 + absi(hash(from)), all.size())]
## More of it in the soil in front, below the road.
func _bury(v: Toon, x0: float, x1: float, side: Color) -> void:
	var i := 0; var x := 520.0; var paint := side.darkened(0.16)
	while x < minf(x1, L.finish_x):
		i += 1; var h := absi(hash(i * 53)); var f := L.fork_at(x); var y := -INF
		if x >= x0 and L.poly_at(x - 90) == L.poly_at(x + 90) and x + 90 < L.polys[L.poly_at(x)][-1].x or x >= x0 and f:
			for d in [-80, -40, 0, 40, 80]: y = maxf(y, Level.y_on(f.line, x + d) if f else L.road_y(x + d))
			Buried.draw(v, _pick(7, i), at(x, y + 80 + h % 14, Z_FRONT + 0.05), 1.5, side.darkened(0.6), paint, ((h % 90) / 90.0 - 0.5) * 0.9)
		x += 420 + h % 260
## Lanterns on the cave wall, so you can see where you drive.
func _add_lamps(f: Dictionary, a: float, b: float, home: Maps) -> void:
	var c: Color = [Color("ffc65a"), Color("8fe6ff"), Color("ff8a3a"), Color("ffe9a0")][L.theme]; var x: float = f.x0 + 395
	while x < f.x1 - 420:
		if x >= a and x < b:
			var p := at(x, L.road_y(x) + Level.ROOF + 34, -3.4); home.add_child(Toon.part(Toon.new().block(p + Vector3(-0.07, 0.4, -0.07), p + Vector3(0.07, 1.8, 0.07), Toon.DARK, 0.03).block(p + Vector3(-0.42, 0.42, -0.42), p + Vector3(0.42, 0.62, 0.42), Toon.DARK, 0.05).block(p + Vector3(-0.42, -0.62, -0.42), p + Vector3(0.42, -0.45, 0.42), Toon.DARK, 0.05).finish()))
			home.add_child(Toon.part(Toon.new().ball(p, Vector3(0.34, 0.46, 0.34), Color.WHITE, 10).finish(), Toon.glow(c), false)); var g := Toon.halo(c, 11); g.position = p; home.add_child(g)
		x += 330
## The striped trapdoor over the way into a cave. It slides back into the hill when it opens.
func _add_hatch(f: Dictionary, home: Maps) -> void:
	var v := Toon.new(); var n := 10; var w := Level.HOLE / n; var y := L.road_y(f.x0)
	for i in n: v.block(at(f.x0 + i * w, y + 13, Z_BACK + 0.1), at(f.x0 + (i + 1) * w, y, Z_FRONT), Toon.NAVY if i % 2 else Toon.AMBER, 0.08)
	var node := Toon.part(v.finish()); home.add_child(node); _moves({hatch = f, node = node}, home)
## The sign before a fork: fast goes over, slow goes under.
func _add_fork_sign(f: Dictionary, home: Maps) -> void:
	var v := Toon.new(); var o := at(f.sign, L.road_y(f.sign), -4.2)
	for x in [-2.6, 2.6]: v.block(o + Vector3(x - 0.16, 0, -0.35), o + Vector3(x + 0.16, 4.8, -0.05), Toon.DARK)
	for q in [["FAST", 7.6, Toon.GREEN, 0.5], ["SLOW", 5.0, Toon.AMBER, -PI / 2]]:
		var c := o + Vector3(0, q[1], 0); v.extrude(Toon.rrect(Vector2(c.x - 4.3, c.y - 1.15), Vector2(c.x + 4.3, c.y + 1.15), 0.6), -4.4, -4.05, 0.1, q[2]); v.text(q[0], Vector3(c.x - 3.6, c.y, -4.02), 0.2, Toon.NAVY, 0.12, 0.85, true)
		var arrow := PackedVector2Array([Vector2(0.95, 0), Vector2(0.1, 0.8), Vector2(0.1, 0.3), Vector2(-0.9, 0.3), Vector2(-0.9, -0.3), Vector2(0.1, -0.3), Vector2(0.1, -0.8)]); for k in arrow.size(): arrow[k] = arrow[k].rotated(q[3]) * 0.95
		v.flat(Vector3(c.x + 2.9, c.y, -4.0), arrow, Toon.NAVY)
	home.add_child(Toon.part(v.finish()))

func _boards(w: float, h: float, z0: float, z1: float, color: Color, cell: float) -> Toon:  # a row of rounded planks, top-left corner at the origin
	var v := Toon.new(); var n := maxi(1, roundi(w / cell))
	for i in n: v.block(Vector3(i * w / n * K, -h * K, z0), Vector3((i + 1) * w / n * K, 0, z1), color.darkened(0.08 * (i % 2)), 0.12)
	return v

func _plank(length: float) -> ArrayMesh:  # wooden seesaw with a steel bolt at each end
	var v := _boards(length, 15, -1.5, 1.5, Toon.WOOD, length)
	for i in 5: v.block(Vector3(length * K * (0.08 + i * 0.18), -9 * K, 1.49), Vector3(length * K * (0.18 + i * 0.18), -7.4 * K, 1.51), Toon.WOOD.darkened(0.25), 0.02)
	for x in [14.0, length - 14]: v.disc(Vector3(x * K, -7.5 * K, 1.53), 0.24, 0.24, Toon.INK); v.disc(Vector3(x * K, -7.5 * K, 1.55), 0.17, 0.17, Toon.STEEL)
	return v.finish()

func _arrow_block(w: float, h: float) -> ArrayMesh:  # the moving yellow platforms
	var v := Toon.new().block(Vector3(0, -h * K, -1.6), Vector3(w * K, 0, 1.6), Toon.AMBER, 0.22); var n := maxi(1, int(w / 34))
	for i in n: v.disc(Vector3((i + 0.5) * w / n * K, -h * K / 2, 1.62), h * K * 0.26, h * K * 0.26, Color("d98c00"), 14)
	return v.finish()

func _add_mover(m: Dictionary, home: Maps) -> void:
	var node := Node3D.new(); home.add_child(node); var part: MeshInstance3D
	if m.k == "platform":
		part = Toon.part(_arrow_block(m.w, m.h)); node.add_child(part)
		_hold_platform(m, node, home)
	elif m.k == "crumble": part = Toon.part(_boards(m.w, 15, -1.5, 1.5, Color("e2a766"), 26).finish()); node.add_child(part); _hold_plank(m, home)
	else:
		part = Toon.part(_plank(m.len)); part.position.x = -m.len * K / 2; node.add_child(part); node.position = at(m.x, m.y)
		var post := Toon.new(); post.block(Vector3(-0.6, -45, -0.8), Vector3(0.6, -0.8, 0.8), Toon.DARK); post.block(Vector3(-0.5, -0.9, -1.8), Vector3(0.5, 0, 1.8), Toon.RED)
		var pp := Toon.part(post.finish()); pp.position = node.position; home.add_child(pp)
	_moves({m = m, node = node, part = part}, home)
## Nothing hangs in thin air: a ferry rolls on a rail from cliff to cliff, a lift stands on a steel piston.
func _hold_platform(m: Dictionary, node: Node3D, home: Maps) -> void:
	var v := Toon.new(); var under: float = -m.h * K; var w: float = m.w * K
	if m.ax > 0:
		for q in [0.18, 0.82]: v.block(Vector3(w * q - 0.45, under - 0.3, -1.2), Vector3(w * q + 0.45, under, 1.3), Toon.DARK); v.disc(Vector3(w * q, under - 0.28, 1.36), 0.34, 0.34, Toon.INK, 16); v.disc(Vector3(w * q, under - 0.28, 1.38), 0.22, 0.22, Toon.STEEL, 14)
		var i := L.poly_at(m.x); var a := L.polys[i][-1].x; var b := L.polys[i + 1][0].x; var rail := Toon.new(); var y: float = m.y + m.h + 11
		for z in [-1.1, 0.8]: rail.block(at(a - 4, y + 8, z), at(b + 4, y, z + 0.4), Toon.STEEL.darkened(0.1), 0.08)
		for x in [a, b - 12]: rail.block(at(x, y + 22, -1.5), at(x + 12, y - 5, 1.6), Toon.DARK, 0.1)   # brackets on the cliffs
		home.add_child(Toon.part(rail.finish()))
	else:
		v.block(Vector3(w * 0.3, under - 0.5, -0.9), Vector3(w * 0.7, under, 0.9), Toon.DARK); v.block(Vector3(w * 0.5 - 0.45, under - 45, -0.45), Vector3(w * 0.5 + 0.45, under - 0.4, 0.45), Toon.STEEL)
		var tube := Toon.new().block(at(m.x, m.y + m.ay + m.h + 16) + Vector3(-0.8, -45, -0.8), at(m.x, m.y + m.ay + m.h + 16) + Vector3(0.8, 0, 0.8), Toon.DARK); home.add_child(Toon.part(tube.finish()))
	node.add_child(Toon.part(v.finish()))
## The planks lie on two cables, with a rope to hold on to behind them. The cables stay when the planks fall.
func _hold_plank(m: Dictionary, home: Maps) -> void:
	var v := Toon.new(); var x0: float = m.x; var x1: float = m.x + m.w + 3; var rope := Color("8a5a34")
	for z in [-1.3, 1.1]: v.block(at(x0, m.y + 19, z), at(x1, m.y + 15.5, z + 0.2), Toon.DARK, 0.03)
	var sag := func(q: float) -> float: return 34 - 14 * sin(PI * q / m.n)
	for s in 3:
		var a := lerpf(x0, x1, s / 3.0); var b := lerpf(x0, x1, (s + 1) / 3.0); var ya: float = m.y - sag.call(m.j + s / 3.0); var yb: float = m.y - sag.call(m.j + (s + 1) / 3.0)
		v.strip(PackedFloat32Array([a * K, b * K]), PackedFloat32Array([-ya * K, -yb * K]), PackedFloat32Array([-(ya + 3.4) * K, -(yb + 3.4) * K]), -1.75, rope)
	v.block(at(x0 - 0.8, m.y + 17, -1.85), at(x0 + 0.8, m.y - sag.call(m.j), -1.75), rope, 0.02)
	for q in [[m.j == 0, x0 - 5], [m.j == m.n - 1, x1 + 5]]: if q[0]: v.block(at(q[1] - 4, m.y + 8, -2.1), at(q[1] + 4, m.y - 42, -1.7), Toon.WOOD.darkened(0.2), 0.08)
	home.add_child(Toon.part(v.finish()))
func _moves(d: Dictionary, home: Maps) -> void: _moving.append(d); home.get_meta("moving").append(d)

func _add_hazard(h: Dictionary, home: Maps) -> void:
	var node := Node3D.new(); home.add_child(node); node.position = at(h.x, h.y); var lamp: StandardMaterial3D
	if h.k == "geyser": _add_geyser(h, node, home); return
	if h.k == "hammer":
		node.add_child(Toon.part(Toon.new().block(Vector3(-0.22, -h.len * K, -0.22), Vector3(0.22, 0, 0.22), Toon.STEEL).finish()))
		var r: float = h.r * K; var v := Toon.new().ball(Vector3.ZERO, Vector3.ONE * r, Toon.RED, 22); v.lathe(Vector3(0, r * 0.72, 0), PackedVector2Array([Vector2(r * 0.6, 0), Vector2(r * 0.72, r * 0.05), Vector2(r * 0.55, r * 0.35), Vector2(0.2, r * 0.4)]), Toon.DARK, 16)
		for i in 7: var a := PI * (1.02 + i * 0.16); var spike := Vector3(cos(a), sin(a), 0) * r; v.ball(spike, Vector3.ONE * r * 0.17, Toon.STEEL, 8)  # knobs round the bottom
		v.eyes(Vector3(0, r * 0.12, r * 1.02), r * 0.55)
		var ball := Toon.part(v.finish()); ball.position.y = -h.len * K; node.add_child(ball)
		var top := Toon.new(); top.block(Vector3(-1, -0.5, -4), Vector3(1, 0.7, 1), Toon.DARK); top.block(Vector3(-0.5, 0.7, -5.4), Vector3(0.5, 1.4, 1), Toon.STEEL.darkened(0.2))
		var foot: float = -(L.road_y(h.x) - h.y) * K; top.block(Vector3(-0.42, foot - 0.6, -5.5), Vector3(0.42, 1.4, -4.7), Toon.STEEL.darkened(0.25)); top.block(Vector3(-1.1, foot - 0.6, -6), Vector3(1.1, foot + 0.35, -4.4), Toon.DARK)   # the mast it hangs from
		var tp := Toon.part(top.finish()); tp.position = node.position; home.add_child(tp)
	else:
		var w: float = h.w * K / 2; var v := Toon.new(); v.block(Vector3(-0.7, 2.6, -0.7), Vector3(0.7, 45, 0.7), Toon.STEEL.darkened(0.15)); v.block(Vector3(-w, 0.8, -1.7), Vector3(w, 3, 1.7), Toon.DARK)
		v.eyes(Vector3(0, 2.6, 1.86), 0.62); var stripes := roundi(h.w / 15)
		for i in stripes: v.block(Vector3(-w + i * 2 * w / stripes, 0.95, 1.68), Vector3(-w + (i + 1) * 2 * w / stripes, 1.5, 1.8), Toon.AMBER if i % 2 else Toon.NAVY)
		for i in stripes: for z in 4: v.block(Vector3(-w + (i + 0.15) * 2 * w / stripes, 0, -1.6 + z * 0.85), Vector3(-w + (i + 0.85) * 2 * w / stripes, 0.8, -1.0 + z * 0.85), Toon.STEEL, 0.2)
		node.add_child(Toon.part(v.finish())); lamp = Toon.glow(Toon.RED)
		node.add_child(Toon.part(Toon.new().block(Vector3(-w, 3, -1.7), Vector3(w, 3.35, 1.75), Toon.RED).finish(), lamp, false))
	_moves({h = h, node = node, lamp = lamp}, home)

## A hole in the ground that bubbles, then shoots up a column of lava.
func _add_geyser(h: Dictionary, node: Node3D, home: Maps) -> void:
	var w: float = h.w * K / 2; var rim := Toon.new()
	for i in 9: var a := TAU * i / 9; rim.ball(Vector3(cos(a) * (w + 0.25), 0.02, sin(a) * 1.25), Vector3(0.42, 0.24, 0.42), Color("4a3a50") if i % 2 else Color("5d4a63"), 8)
	node.add_child(Toon.part(rim.finish())); var lamp := Toon.glow(Color("ff7a1e")); node.add_child(Toon.part(Toon.new().ball(Vector3.ZERO, Vector3(w + 0.1, 0.12, 1.15), Color.WHITE, 14).finish(), lamp, false))
	var jet := Node3D.new(); node.add_child(jet); var tall: float = h.tall * K
	jet.add_child(Toon.part(Toon.new().lathe(Vector3.ZERO, PackedVector2Array([Vector2(w * 0.85, 0), Vector2(w * 0.7, tall * 0.4), Vector2(w * 0.85, tall * 0.85), Vector2(w * 0.5, tall), Vector2(0, tall * 1.02)]), Color.WHITE, 14).finish(), Toon.outlined(Toon.glow(Color("ff7a1e")), 0.07), false))
	jet.add_child(Toon.part(Toon.new().lathe(Vector3(0, 0, 0.7), PackedVector2Array([Vector2(w * 0.4, 0), Vector2(w * 0.28, tall * 0.5), Vector2(w * 0.4, tall * 0.8), Vector2(0, tall * 0.92)]), Color.WHITE, 10).finish(), Toon.glow(Color("ffd85a")), false))
	var bubbles := Node3D.new(); node.add_child(bubbles)
	for i in 4: var b := Toon.part(Toon.new().ball(Vector3.ZERO, Vector3.ONE * (0.22 + 0.07 * (i % 3)), Color.WHITE, 8).finish(), Toon.outlined(Toon.glow(Color("ffb23a")), 0.04), false); b.position = Vector3(w * (i - 1.5) * 0.5, 0, 0.4 * (i % 2)); bubbles.add_child(b)
	_moves({h = h, node = node, lamp = lamp, jet = jet, bubbles = bubbles}, home)

## A striped pad on springs.
func _add_bouncer(b: Vector3, home: Maps) -> void:
	var v := Toon.new(); var n := maxi(3, int(b.z / 24))
	for i in n: v.block(at(b.x + i * b.z / n, b.y, -2.5), at(b.x + (i + 1) * b.z / n, b.y - 5, 1.6), Color("ff6fa8") if i % 2 else Color.WHITE, 0.1)
	for i in 3: for k in 3: v.block(at(b.x + b.z * (0.2 + i * 0.3) - 7, b.y + 16 - k * 5, 1.75), at(b.x + b.z * (0.2 + i * 0.3) + 7, b.y + 13 - k * 5, 2.0), Toon.STEEL, 0.05)
	home.add_child(Toon.part(v.finish()))

## A petrol can: red, with a handle, a spout and a drop on the front.
var taken := {}   ## cans that are gone in this run, shared with fuel.gd
static var _can_mesh: ArrayMesh
func _add_can(i: int, home: Maps) -> void:
	if _can_mesh == null:
		var v := Toon.new(); v.extrude(PackedVector2Array([Vector2(-0.95, -1.15), Vector2(0.95, -1.15), Vector2(0.95, 0.75), Vector2(0.4, 1.2), Vector2(-0.95, 1.2)]), -0.42, 0.42, 0.14, Toon.RED)
		v.extrude(Toon.rrect(Vector2(-0.75, 1.5), Vector2(0.25, 1.76), 0.1), -0.16, 0.16, 0.05, Toon.DARK); for x in [-0.66, 0.14]: v.block(Vector3(x - 0.1, 1.1, -0.14), Vector3(x + 0.1, 1.6, 0.14), Toon.DARK, 0.04)
		v.extrude(PackedVector2Array([Vector2(0.55, 0.9), Vector2(0.85, 0.75), Vector2(1.35, 1.5), Vector2(1.1, 1.66)]), -0.16, 0.16, 0.05, Toon.AMBER)
		var drop := PackedVector2Array([Vector2(0, 0.72)]); for k in 13: var q := lerpf(0.62, TAU / 2 + PI - 0.62, k / 12.0) + PI / 2; drop.append(Vector2(cos(q) * 0.44, -0.24 + sin(q) * 0.44))
		v.extrude(drop, 0.4, 0.5, 0.03, Color.WHITE); _can_mesh = v.finish()
	var node := Toon.part(_can_mesh); node.scale = Vector3.ONE * 0.95; home.add_child(node); _moves({can = i, node = node}, home)

## A gold trick pad with a sign, so you can see a flip coming.
func _add_trick(b: Vector3, home: Maps) -> void:
	var v := Toon.new(); var n := 5
	for i in n: v.block(at(b.x + i * b.z / n, b.y, -2.6), at(b.x + (i + 1) * b.z / n, b.y - 6, 1.7), Toon.NAVY if i % 2 else Toon.AMBER, 0.1)
	for i in 4: for k in 3: v.block(at(b.x + b.z * (0.14 + i * 0.24) - 7, b.y + 17 - k * 6, 1.8), at(b.x + b.z * (0.14 + i * 0.24) + 7, b.y + 13 - k * 6, 2.05), Toon.STEEL, 0.05)
	var o := at(b.x + b.z / 2, b.y, -4.2); var w := Toon.text_width("FLIP") * 0.2; var c := Vector2(o.x, o.y + 4.6)
	for side in [-1, 1]: v.block(o + Vector3(side * w * 0.42 - 0.16, 0, -0.3), o + Vector3(side * w * 0.42 + 0.16, 3.8, 0), Toon.DARK)
	v.extrude(Toon.rrect(c - Vector2(w / 2 + 0.6, 1.15), c + Vector2(w / 2 + 0.6, 1.15), 0.6), -4.4, -4.05, 0.1, Toon.AMBER); v.text("FLIP", Vector3(c.x - w / 2, c.y, -4.02), 0.2, Toon.NAVY, 0.12, 0.85, true)
	home.add_child(Toon.part(v.finish()))

## A checkpoint: a grey flag on a post that turns green once you pass it.
func _add_stop(i: int, home: Maps) -> void:
	var s := L.stops[i]; var pole := Toon.part(Toon.new().block(at(s.x - 3, s.y, -2.2), at(s.x + 3, s.y - 92, -1.9), Toon.STEEL).block(at(s.x - 13, s.y, -2.6), at(s.x + 13, s.y - 8, -1.5), Toon.DARK).ball(at(s.x, s.y - 95, -2.05), Vector3.ONE * 0.28, Toon.AMBER, 10).finish()); home.add_child(pole)
	var paint := Toon.outlined(Toon.glow(Color("c3c9e4")), 0.06); var cloth := Toon.part(Toon.new().extrude(PackedVector2Array([Vector2(0, 0), Vector2(0, -1.7), Vector2(2.7, -0.85)]), -0.1, 0.1, 0.03, Color.WHITE).finish(), paint, false); cloth.position = at(s.x + 3, s.y - 88, -2.05); home.add_child(cloth)
	_stop_flags.append({i = i, home = home, paint = paint, cloth = cloth})

func _add_boost(b: Vector3, home: Maps) -> void:
	var n := maxi(2, int(b.z / 30))
	home.add_child(Toon.part(Toon.new().block(at(b.x, b.y, -2.4), at(b.x + b.z, b.y - 3, 1.5), Toon.NAVY).finish()))
	for i in n:
		var v := Toon.new(); var x := b.x + (i + 0.2) * b.z / n
		for k in 5: v.block(at(x + (8 - absi(k - 2) * 4), b.y - 3, -2.1 + k * 0.7), at(x + 9 + (8 - absi(k - 2) * 4), b.y - 5, -1.4 + k * 0.7), Toon.GREEN)
		var m := Toon.glow(Toon.GREEN); m.set_meta("home", _slice_of(b.x)); _boost_mats.append(m); home.add_child(Toon.part(v.finish(), m, false))

func _add_flag() -> void:
	_stage.add_child(Toon.part(Toon.new().block(at(L.finish_x - 4, L.finish_y, -2.2), at(L.finish_x + 4, L.finish_y - 150, -1.8), Toon.STEEL).block(at(L.finish_x - 14, L.finish_y, -2.6), at(L.finish_x + 14, L.finish_y - 10, -1.4), Toon.DARK).ball(at(L.finish_x, L.finish_y - 156, -2), Vector3.ONE * 0.4, Toon.AMBER).finish()))
	for i in 8:
		var v := Toon.new()
		for j in 5: v.block(Vector3(0, -(j + 1) * 0.6, -0.15), Vector3(0.6, -j * 0.6, 0.15), Toon.NAVY if (i + j) % 2 else Toon.WHITE, 0.01)
		var p := Toon.part(v.finish(), Toon.plain()); p.position = at(L.finish_x + 4, L.finish_y - 148, -2) + Vector3(i * 0.6, 0, 0); _stage.add_child(p); _flag.append(p)

## The rocket strapped to the back of the car.
func _add_rocket(c: Dictionary) -> void:
	var x: float = -(c.wb + 6) * K; var y: float = c.h * 0.62 * K
	var v := Toon.new().ball(Vector3(x, y, 0), Vector3(0.85, 0.34, 0.34), Toon.STEEL)
	v.ball(Vector3(x + 0.62, y, 0), Vector3(0.36, 0.27, 0.27), Toon.RED)
	v.block(Vector3(x - 1.0, y - 0.22, -0.24), Vector3(x - 0.62, y + 0.22, 0.24), Toon.DARK, 0.1)
	for d in [-1.0, 1.0]: v.block(Vector3(x - 0.7, y + d * 0.24 - 0.16, -0.08), Vector3(x - 0.24, y + d * 0.24 + 0.16, 0.08), Toon.RED, 0.07)
	_car.body.add_child(Toon.part(v.finish()))

# ---- pedals: real 3D pedals fixed in front of the camera, hinged at the floor ----
func _make_pedal(id: String, word: String, w: int, h: int) -> void:
	var hold := Node3D.new(); cam.add_child(hold); var plate := Node3D.new(); hold.add_child(plate)
	var half := w / 2.0; var v := Toon.new().extrude(Toon.rrect(Vector2(-half, 0), Vector2(half, h), 2.4), 0, 1.1, 0.4, Toon.RED if id == "brake" else Color("4ccf7a"))
	for y in range(2, h - 5, 2): v.extrude(Toon.rrect(Vector2(-half + 2, y - 0.1), Vector2(half - 2, y + 1.1), 0.6), 1.0, 1.5, 0.2, Toon.NAVY)
	plate.add_child(Toon.part(v.finish(), Toon.solid(0.35), false))
	var t := Toon.text_part(word, 0.42, Color.WHITE, 0.4, Toon.solid(0.3)); t.position = Vector3(0, h - 2.9, 1.1); t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; plate.add_child(t)
	hold.add_child(Toon.part(Toon.new().block(Vector3(-half - 1, -1, -1), Vector3(half + 1, 0.1, 2), Toon.DARK, 0.5).finish(), Toon.solid(0.35), false))
	var lamp := Toon.glow(Toon.DARK); hold.add_child(Toon.part(Toon.new().block(Vector3(-half, -0.75, 2.0), Vector3(half, -0.15, 2.2), Color.WHITE).finish(), lamp, false))
	pedals[id] = {hold = hold, plate = plate, w = w, h = h, lamp = lamp, k = 0.0}

func pedals_to(gas: bool, brake: bool, delta: float, margins: Vector2) -> void:
	var view := get_viewport().get_visible_rect().size; var depth := 12.0; var unit := 2 * depth * tan(deg_to_rad(FOV / 2)) / view.y
	for id in pedals:
		var p: Dictionary = pedals[id]; p.k = move_toward(p.k, 1.0 if (gas if id == "gas" else brake) else 0.0, delta * 11); var cell := 12.0 * unit
		var sx: float = margins.x + 14 + p.w * 6 if id == "brake" else view.x - margins.y - 14 - p.w * 6
		p.hold.position = Vector3((sx - view.x / 2) * unit, -(view.y / 2 - 34) * unit, -depth); p.hold.scale = Vector3.ONE * cell; p.hold.rotation.y = atan2(-p.hold.position.x, depth)
		p.plate.rotation.x = -lerpf(0.12, 1.02, p.k)
		p.lamp.albedo_color = Toon.DARK.lerp(Toon.GREEN if id == "gas" else Toon.RED, p.k)

# ---- every frame ----
func play_intro() -> void: _intro = 1.0

func sync(S: Sim, look: Vector2, zoom: float, shake: float, bits: Array[Dictionary], dust: Array[Dictionary], clock: float, stop := 0) -> void:
	stream(look.x, false, L.stops[stop].x)
	_car.root.visible = S.dead == ""
	_car.root.position = at((S.px[0] + S.px[1]) / 2, (S.py[0] + S.py[1]) / 2); _car.root.rotation.z = -S.a
	# the springs squash when the car lands and stretch when it drops
	var dt := minf(get_process_delta_time(), 0.03); var hit := 0.0 if S.t < _last_t else (S.mvy - _last_vy) * K; _last_vy = S.mvy
	_bob_v += clampf(hit, -16, 10) * 0.32 - _bob * 130 * dt - _bob_v * 9 * dt; _bob = clampf(_bob + _bob_v * dt, -0.44, 0.2); Toon.set_bob(_car, _bob)
	# the body leans back when it pulls away and dips its nose when it brakes
	var push := 0.0 if S.t <= _last_t or S.ground <= 0 else clampf((S.mvx - _last_vx) / (S.t - _last_t), -900, 900); _last_vx = S.mvx; _last_t = S.t
	_lean_v += ((push * 0.0001 - _lean) * 90 - _lean_v * 8) * dt; _lean += _lean_v * dt; _car.body.rotation.z = _lean
	for i in 4: _car.wheels[i].rotation.z = -S.wheel[i / 2] + S.a
	for d in _moving:
		if d.has("can"):
			var c := L.cans[d.can]; d.node.visible = not taken.has(d.can); d.node.position = at(c.x, c.y - 4 - sin(clock * 3 + d.can) * 4); d.node.rotation.y = sin(clock * 1.8 + d.can) * 0.45
		elif d.has("hatch"): var open: float = S.s[d.hatch.i]; var k := smoothstep(0, 1, (S.t - open) / 0.3) if open else 0.0; d.node.position = Vector3(0, -0.8 * k, -6.2 * k); d.node.visible = k < 1
		elif d.has("m"):
			var m: Dictionary = d.m; var q := S.mover_pose(m)
			if m.k == "platform": d.node.position = at(q.x, q.y)
			elif m.k == "crumble": d.node.position = at(m.x, q.y + (sin(clock * 60 + m.x) * 1.2 if q.touched else 0.0)); d.node.visible = q.y < L.kill_y + 500
			else: d.node.rotation.z = -q.a
		else:
			var z := Sim.hazard_pose(d.h, S.t)
			if d.h.k == "geyser":
				d.jet.visible = z.up > 1; d.jet.scale = Vector3(1 + sin(clock * 34) * 0.05, maxf(0.01, z.up / d.h.tall * (1 + sin(clock * 27) * 0.03)), 1); d.bubbles.visible = z.warn; d.lamp.albedo_color = Color("ffd85a") if z.warn or z.up > 1 else Color("c2410f")
				for i in 4: d.bubbles.get_child(i).position.y = absf(sin(clock * 9 + i * 1.7)) * 0.9
				continue
			if d.h.k == "hammer": d.node.rotation.z = z.a
			else: d.node.position = at(d.h.x, d.h.y - z.up); d.lamp.albedo_color = Toon.RED if z.warn else Color("5a2030")
	for i in _boost_mats.size(): _boost_mats[i].albedo_color = Toon.GREEN if int(clock * 8 - i) % 4 == 0 else Color("2a7a5c")
	for f in _stop_flags: f.paint.albedo_color = Color("3fd07a") if f.i <= stop else Color("c3c9e4"); f.cloth.rotation.y = sin(clock * 4 + f.i) * 0.22
	for i in _flag.size(): _flag[i].position.z = -2 + sin(clock * 5 - i * 0.8) * 0.09 * i
	var mm := _chunks.multimesh; mm.visible_instance_count = mini(bits.size(), 100)
	for n in mm.visible_instance_count: var b := bits[n]; mm.set_instance_transform(n, Transform3D(Basis.from_euler(Vector3(b.a * 0.7, b.a * 0.4, -b.a)).scaled(Vector3.ONE * b.r * 2 * K), at(b.p.x, b.p.y, b.z))); mm.set_instance_color(n, b.c)
	mm = _puffs.multimesh; mm.visible_instance_count = mini(dust.size(), 100)
	for n in mm.visible_instance_count: var d := dust[n]; mm.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.15 + d.life * (0.6 if d.has("g") else 1.2))), at(d.p.x, d.p.y, d.z))); mm.set_instance_color(n, d.get("c", Toon.WHITE.darkened(0.06)))
	var view := get_viewport().get_visible_rect().size; var tall := view.y / zoom * K; var dist := tall / 2 / tan(deg_to_rad(FOV / 2)); _intro = maxf(0, _intro - get_process_delta_time() * 0.85)
	var e := _intro * _intro * (3 - 2 * _intro); var pitch := deg_to_rad(lerpf(9, 5, e)); dist *= lerpf(1, 0.45, e)  # always straight from the side
	var target := at(look.x, look.y) + Vector3(0, tall * 0.045, 0) + Vector3(-8.0 * e, -2.5 * e, 0) + Vector3(randf() - 0.5, randf() - 0.5, 0) * shake * K
	if L.theme == 3: target.y += sin(clock * 0.8) * 0.16  # the ship rides the waves
	map.animate(clock, target)
	for k in slices: slices[k].bob(clock)
	cam.position = target + Vector3(0, sin(pitch), cos(pitch)) * dist; cam.look_at(target)
	if L.theme == 3: cam.rotation.z = sin(clock * 0.55) * 0.006
