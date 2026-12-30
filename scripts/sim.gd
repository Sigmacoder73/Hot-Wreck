class_name Sim
extends RefCounted
## The car physics: 4 points (2 wheels, 2 roof corners) joined by stiff rods, 240 small steps a second.
## No drawing in here, so tests can run it on its own.

const DT := 1.0 / 240.0
## WEIGHT: change these to make the car feel heavier or lighter without touching gravity.
const ENGINE_BUILD := 4.0    ## how quickly the engine reaches full power (smaller = heavier)
const BRAKES := 900.0        ## stopping power (smaller = longer, heavier stops)
const ROLL_ON := 80.0        ## slow-down with no pedal (smaller = carries more momentum)
const MAX_SPIN := 4.6        ## fastest turn in the air
## TRICKS: on a gold trick pad the car spins fast, and when you let go it finishes the flip and lands on its wheels.
const TRICK_SPIN := 7.4      ## fastest turn after a trick pad
const TRICK_FAST := 17.0     ## and after the first full turn, if you dare to keep holding: enough for a quadruple
const TOO_FAST := 9.0        ## touch the ground while you still spin faster than this, and the flip does not count
const TRICK_TILT := 15.0     ## how quickly it starts to turn. The same for every car, so all of them can flip
const TRICK_SPEED := 440.0   ## a trick pad throws the car up, not far
const CATCH := 28.0          ## how strongly the car straightens itself when you let go
const MASS: Array[float] = [1.0, 1.0, 0.25, 0.25]   ## wheels, then roof: most weight is down low
const TOTAL := 2.5
const CRUMBLE_WAIT := 0.34
## NITRO: the rocket on the back fills up while the car flies. SPACE (or the NITRO button) fires all of it.
const CHARGE_TIME := 3.0   ## seconds in the air that fill the rocket
const CHARGE_MIN := 0.34   ## how full it has to be to fire
const THRUST := 1500.0     ## how hard the rocket pushes
const BURN := 1.4          ## seconds a full rocket burns
const ROD_A: Array[int] = [0, 2, 0, 1, 0, 1]
const ROD_B: Array[int] = [1, 3, 2, 3, 3, 2]

var L: Level
var t := 0.0
var px := PackedFloat64Array(); var py := PackedFloat64Array()
var vx := PackedFloat64Array(); var vy := PackedFloat64Array()
var s := PackedFloat64Array()  ## seesaw angles and plank timers
var dead := ""
var win := false
var bounced := false
var ground := 0.0
var power := 0.0           ## engine power now, 0 to 1 (below 0 = reverse)
var spin := 0.0
var flips := 0
var flip_dir := 0.0
var wild := false          ## landed in this step while still spinning too fast
var trick := false         ## in the air after a trick pad
var charge := 0.0          ## how full the rocket is, 0 to 1
var nitro := 0.0           ## seconds the rocket still burns
var hot := false           ## still faster than the car's top speed because of the rocket
var wheel: Array[float] = [0.0, 0.0]
var x := 110.0; var y := 0.0; var a := 0.0
var mvx := 0.0; var mvy := 0.0; var w := 0.0
var _rod: Array[float]
var _size: Array[float]

## stop: which checkpoint to start from.
func _init(level: Level, stop := 0) -> void:
	L = level; x = L.stops[stop].x
	var c := L.car
	y = L.stops[stop].y - c.r - 1
	px = [x - c.wb, x + c.wb, x - c.rw, x + c.rw]
	py = [y, y, y - c.h, y - c.h]
	vx.resize(4); vy.resize(4); s.resize(L.state_size)
	var near := sqrt(pow(c.wb - c.rw, 2) + c.h * c.h)
	var far := sqrt(pow(c.wb + c.rw, 2) + c.h * c.h)
	_rod = [2 * c.wb, 2 * c.rw, near, near, far, far]
	_size = [c.r, c.r, 9.0, 9.0]

# ---- where moving things are right now ----
func mover_pose(m: Dictionary) -> Dictionary:
	match m.k:
		"platform":
			var q: float = TAU * t / m.T + m.ph
			var v: float = cos(q) * TAU / m.T
			return {x = m.x - m.w / 2 + m.ax * sin(q), y = m.y - m.ay * sin(q), vx = m.ax * v, vy = -m.ay * v}
		"seesaw":
			return {a = s[m.i], w = s[m.i + 1]}
	var f: float = maxf(0, t - s[m.i] - CRUMBLE_WAIT) if s[m.i] else 0.0
	return {y = m.y + 700 * f * f, vy = 1400 * f, touched = s[m.i] > 0}

static func hazard_pose(h: Dictionary, time: float) -> Dictionary:
	if h.k == "hammer":
		var q: float = h.amp * sin(TAU * time / h.T + h.ph)
		return {a = q, x = h.x + sin(q) * h.len, y = h.y + cos(q) * h.len}
	var k := fposmod(time / h.T + h.ph, 1.0)
	if h.k == "geyser":
		var f := 0.0 if k < 0.68 else minf(1, (k - 0.68) / 0.06) if k < 0.93 else 1 - (k - 0.93) / 0.07
		return {up = h.tall * f, warn = k > 0.5 and k < 0.68}
	# lift, hold, slam, hold
	var u := k / 0.35 if k < 0.35 else 1.0 if k < 0.72 else 1 - (k - 0.72) / 0.08 if k < 0.8 else 0.0
	return {up = h.lift * u * u * (3 - 2 * u), warn = k > 0.6 and k < 0.8}

func _mover_segs(m: Dictionary, out: Array[Level.Seg]) -> void:
	var q := mover_pose(m)
	if m.k == "platform":
		for e in [[q.x, q.y, q.x + m.w, q.y], [q.x, q.y, q.x, q.y + m.h], [q.x + m.w, q.y, q.x + m.w, q.y + m.h], [q.x, q.y + m.h, q.x + m.w, q.y + m.h]]:
			var b := Level.Seg.new(e[0], e[1], e[2], e[3])
			b.vx = q.vx; b.vy = q.vy
			out.append(b)
	elif m.k == "crumble":
		var b := Level.Seg.new(m.x, q.y, m.x + m.w, q.y)
		b.vy = q.vy; b.mover = m
		out.append(b)
	else:
		var cs: float = cos(q.a) * m.len / 2; var sn: float = sin(q.a) * m.len / 2
		var b := Level.Seg.new(m.x - cs, m.y - sn, m.x + cs, m.y + sn)
		b.w = q.w; b.mover = m
		out.append(b)

static func _rect_hit(ax: float, ay: float, r: float, rx: float, ry: float, rw: float, rh: float) -> bool:
	var dx := ax - clampf(ax, rx, rx + rw); var dy := ay - clampf(ay, ry, ry + rh)
	return dx * dx + dy * dy < r * r

## One physics step. gas: 1 forward, -1 brake or reverse, 0 coast.
## How many flips it is if the car lands now. The last turn may be a little short.
func turns() -> int: return int((absf(spin) - 5) / TAU) + 1 if absf(spin) > 5 else 0
## Fires the rocket, if there is enough in it.
func fire() -> bool:
	if charge < CHARGE_MIN or nitro > 0 or dead != "" or win: return false
	nitro = charge * BURN; charge = 0.0; hot = true
	return true
func step(gas: int) -> void:
	var c := L.car; var g := L.gravity
	var vmax: float = c.vmax
	t += DT
	power = move_toward(power, gas, DT * ENGINE_BUILD * (3.0 if signf(power) != gas else 1.0))
	var cx := 0.0; var cy := 0.0; var ux := 0.0; var uy := 0.0
	for i in 4:
		cx += px[i] * MASS[i]; cy += py[i] * MASS[i]; ux += vx[i] * MASS[i]; uy += vy[i] * MASS[i]
	cx /= TOTAL; cy /= TOTAL; ux /= TOTAL; uy /= TOTAL
	# leaning: gas lifts the nose, brake drops it
	var air := ground <= 0; var turning := absf(w); wild = false
	var al: float = -gas * c.tilt * (1.0 if air else 0.15) * DT
	if air and gas == 0 and (trick or absf(spin) > PI):  # let go in a flip: carry on to wheels down, or turn back if that is much closer
		var grip := maxf(1, absf(w) / TRICK_SPIN)   # a faster spin is caught harder
		var way := signf(w) if absf(w) > 0.5 else signf(spin); var left := fposmod(-a * way, TAU)
		if left > PI * 1.5: left -= TAU
		al = clampf(36 * left * way - 12 * w, -CATCH * grip, CATCH * grip) * DT
	elif air and trick: al = -gas * TRICK_TILT * (1.8 if absf(spin) > TAU else 1.0) * DT
	if air:   # rolling down into a cave the car keeps itself steady, nose a little down, whatever the pedals do
		for f in L.forks: if s[f.i] and x > f.x0 - 60 and x < f.x0 + 640 and y > f.lid.y1 - 40: al = clampf(30 * (0.35 - a) - 9 * w, -CATCH, CATCH) * DT
	if air and nitro > 0 and not trick: al = clampf(30 * -a - 9 * w, -CATCH, CATCH) * DT   # the rocket holds the car level, whatever the pedals do
	var top := TRICK_FAST if trick and absf(spin) > TAU else TRICK_SPIN if trick or absf(spin) > PI else MAX_SPIN
	var can_spin := absf(w) < top or signf(al) != signf(w)
	var damp := 1.2 * DT if air and gas == 0 else 0.0
	var ox := px.duplicate(); var oy := py.duplicate()
	for i in 4:
		if can_spin:
			var rx := px[i] - cx; var ry := py[i] - cy
			vx[i] -= ry * al; vy[i] += rx * al
		if damp > 0:
			vx[i] -= (vx[i] - ux) * damp; vy[i] -= (vy[i] - uy) * damp
		vy[i] += g * DT
		if nitro > 0: vx[i] += cos(a) * THRUST * DT; vy[i] += (sin(a) * THRUST - g * 0.5) * DT
		px[i] += vx[i] * DT; py[i] += vy[i] * DT
	# ground and moving parts close to the car
	var near: Array[Level.Seg] = []
	near.append_array(L.grid.get(floori(cx / 150), []))
	if c.wb > 40:
		for e in [cx - c.wb - 20, cx + c.wb + 20]:
			for q: Level.Seg in L.grid.get(floori(e / 150), []):
				if not near.has(q): near.append(q)
	var movers: Array[Dictionary] = []; movers.append_array(L.mgrid.get(floori(cx / 600), []))
	for m in movers:
		if absf((m.x + m.w / 2 if m.k == "crumble" else m.x) - cx) < 420: _mover_segs(m, near)
	for f in L.forks:   # trapdoors: slow down in front of one and it opens. Once you are on it, it stays as it is
		if cx < f.x0 - 320 or cx > f.x0 + Level.HOLE + 200: continue
		if cx < f.x0 - 90 and ground > 0:
			if not s[f.i] and ux < Level.HATCH_SPEED: s[f.i] = t
			elif s[f.i] and ux > Level.HATCH_SPEED + 30: s[f.i] = 0.0   # fast again: it shuts
		if not s[f.i]: near.append(f.lid)
	# for each point, keep only the pieces it could touch in this step
	var close: Array = []
	for i in 4:
		var list: Array[Level.Seg] = []; var r := _size[i] + 40
		for q in near:
			if px[i] > minf(q.x1, q.x2) - r and px[i] < maxf(q.x1, q.x2) + r and py[i] > minf(q.y1, q.y2) - r and py[i] < maxf(q.y1, q.y2) + r: list.append(q)
		close.append(list)
	var hit: Array[Level.Seg] = [null, null, null, null]
	var hnx: Array[float] = [0, 0, 0, 0]; var hny: Array[float] = [0, 0, 0, 0]
	var hqx: Array[float] = [0, 0, 0, 0]; var hqy: Array[float] = [0, 0, 0, 0]
	for it in 5:
		for j in 6:
			var ia := ROD_A[j]; var ib := ROD_B[j]
			var dx := px[ib] - px[ia]; var dy := py[ib] - py[ia]
			var l := sqrt(dx * dx + dy * dy)
			if l == 0: l = 1
			var wa := 1 / MASS[ia]; var wb := 1 / MASS[ib]
			var k := (l - _rod[j]) / l / (wa + wb)
			px[ia] += dx * k * wa; py[ia] += dy * k * wa; px[ib] -= dx * k * wb; py[ib] -= dy * k * wb
		for i in 4:
			var r := _size[i]
			for q: Level.Seg in close[i]:
				var ex := q.x2 - q.x1; var ey := q.y2 - q.y1
				var ll := ex * ex + ey * ey
				var u := clampf(((px[i] - q.x1) * ex + (py[i] - q.y1) * ey) / (ll if ll else 1.0), 0, 1)
				var qx := q.x1 + ex * u; var qy := q.y1 + ey * u
				var nx := px[i] - qx; var ny := py[i] - qy
				var d := sqrt(nx * nx + ny * ny)
				if d < r and d > 1e-6:
					var k := (r - d) / d
					px[i] += nx * k; py[i] += ny * k
					if hit[i] == null or ny / d < hny[i]:
						hit[i] = q; hnx[i] = nx / d; hny[i] = ny / d; hqx[i] = qx; hqy[i] = qy
	ground = maxf(0, ground - DT); var kick := 0.0; var gold := false
	for i in 4:
		vx[i] = (px[i] - ox[i]) / DT; vy[i] = (py[i] - oy[i]) / DT
		var v := sqrt(vx[i] * vx[i] + vy[i] * vy[i])
		if v > 1500: vx[i] *= 1500 / v; vy[i] *= 1500 / v
		var q := hit[i]
		if q == null:
			if i < 2: wheel[i] += ((gas * vmax if gas else mvx) / c.r) * DT
			continue
		if i > 1:
			if not q.soft: dead = "roof"
			continue
		kick = maxf(kick, q.bounce); gold = gold or q.trick
		var tx := -hny[i]; var ty := hnx[i]; var sx := q.vx; var sy := q.vy; var m := q.mover
		if q.w:
			sx -= (hqy[i] - m.y) * q.w; sy += (hqx[i] - m.x) * q.w
		if not m.is_empty():
			if m.k == "seesaw": s[m.i + 1] += (hqx[i] - m.x) * 0.07 * DT * (g / Level.GRAVITY)
			elif not s[m.i]: s[m.i] = t
		var vt := (vx[i] - sx) * tx + (vy[i] - sy) * ty; var v0 := vt
		if gas > 0 and vt < vmax: vt += c.acc * maxf(power, 0) * q.mu * DT * (1 - 0.35 * maxf(0, vt) / vmax)
		elif gas < 0:
			if vt > 0: vt = maxf(0, vt - BRAKES * q.mu * DT)
			elif vt > -260: vt -= 700 * maxf(-power, 0) * q.mu * DT
		else: vt -= signf(vt) * minf(absf(vt), ROLL_ON * q.mu * DT)
		if q.boost and vt > 0 and vt < 980: vt += 4200 * DT
		if hot and nitro <= 0:   # after the rocket the car slows back down to its own top speed
			if vt > vmax: vt -= 500 * DT
			else: hot = false
		vx[i] += (vt - v0) * tx; vy[i] += (vt - v0) * ty
		wheel[i] += (gas * vmax if q.mu < 1 and gas else vt) / c.r * DT
		ground = 0.07
	bounced = kick > 0
	if kick > 0:  # a bouncy pad throws the whole car up, so it does not start to spin
		var up := 0.0
		for i in 4: up += vy[i] * MASS[i] / TOTAL
		for i in 4: vy[i] -= up + kick
		if gold:  # a trick pad: straight up, level, and not too far
			var along := 0.0
			for i in 4: along += vx[i] * MASS[i] / TOTAL
			for i in 4: vx[i] = clampf(along, -TRICK_SPEED, TRICK_SPEED); vy[i] = -kick
			ground = 0; spin = 0; trick = true
	for m in movers:
		if m.k != "seesaw": continue
		var i: int = m.i
		s[i + 1] -= (s[i] * 2.2 + s[i + 1] * 1.1) * DT; s[i] += s[i + 1] * DT
		if absf(s[i]) > 0.34:
			s[i] = 0.34 * signf(s[i]); s[i + 1] *= -0.15
	for h: Dictionary in L.hgrid.get(floori(cx / 600), []):
		if absf(h.x - cx) > 420: continue
		var z := hazard_pose(h, t)
		for i in 4:
			var touching: bool
			if h.k == "geyser": touching = z.up > 14 and _rect_hit(px[i], py[i], _size[i] - 2, h.x - h.w / 2, h.y - z.up, h.w, z.up)
			elif h.k == "hammer": touching = sqrt(pow(px[i] - z.x, 2) + pow(py[i] - z.y, 2)) < h.r + _size[i]
			else: touching = _rect_hit(px[i], py[i], _size[i] - 2, h.x - h.w / 2, h.y - z.up - 420, h.w, 418)
			if touching: dead = h.k
	var na := atan2(py[1] - py[0], px[1] - px[0]); var da := na - a
	if da > PI: da -= TAU
	if da < -PI: da += TAU
	a = na; w = da / DT
	mvx = 0; mvy = 0
	for i in 4: mvx += vx[i] * MASS[i]; mvy += vy[i] * MASS[i]
	mvx /= TOTAL; mvy /= TOTAL; x = cx; y = cy
	if ground > 0:
		if absf(spin) > 5 and turning > TOO_FAST: wild = true
		elif dead == "" and turns() > 0: flips += turns(); flip_dir = signf(spin)
		spin = 0; trick = false
	else: spin += da
	if nitro > 0: nitro = maxf(0, nitro - DT)
	elif ground <= 0 and dead == "": charge = minf(1, charge + DT / CHARGE_TIME)
	if cy > L.sink(cx): dead = "fall"
	if dead == "" and cx > L.finish_x: win = true
