class_name World
extends Node3D
## Draws a level in voxel 3D. It only looks at the physics (Sim) and never changes it.
const K := Vox.K
const FOV := 20.0     ## small = flatter, more side-on
## wall, wall panels, floor top, floor side, edge stripe
const THEMES := [["2a2b4a", "3b3d68", "c9cde0", "8287ad", "e8382f"], ["41252f", "5a3440", "e0cfc8", "a3827a", "f4d35e"], ["1d424c", "296170", "c6dedf", "76a0a6", "5fe0c0"],
	["1b2646", "2b3d6b", "eef5fb", "a5bddb", "6fd0f5"], ["2a1f3d", "43315f", "bdb6d1", "776f92", "ff5a7a"]]

var cam := Camera3D.new()
var L: Level
var pedals := {}
var _stage: Node3D                 ## everything that belongs to one level
var _car: Dictionary
var _moving: Array[Dictionary] = []
var _flag: Array[Node3D] = []
var _cubes := MultiMeshInstance3D.new()
var _boost_mats: Array[StandardMaterial3D] = []
var _intro := 0.0
var _bob := 0.0; var _bob_v := 0.0; var _last_vy := 0.0; var _last_t := 0.0

func _ready() -> void:
	cam.fov = FOV; cam.far = 220; add_child(cam)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.instance_count = 160; mm.visible_instance_count = 0
	mm.mesh = Vox.new().box(0, 0, 0, 1, 1, 1, Color.WHITE, 0).mesh(1, Vector3(-0.5, -0.5, -0.5)); _cubes.multimesh = mm; _cubes.material_override = Vox.solid(); _cubes.custom_aabb = AABB(Vector3(-1e4, -1e4, -100), Vector3(2e4, 2e4, 200)); add_child(_cubes)
	_make_pedal("brake", "BRAKE", 15, 11); _make_pedal("gas", "GAS", 11, 17)

func at(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x * K, -y * K, z)

# ---- building a level ----
func load_level(level: Level) -> void:
	L = level
	if _stage: _stage.queue_free()
	_stage = Node3D.new(); add_child(_stage); _moving.clear(); _flag.clear(); _boost_mats.clear()
	var t: Array = THEMES[L.theme]
	_stage.add_child(Vox.part(_ground(t))); _stage.add_child(Vox.part(_wall(t), null, false)); _wall_lights(Color(t[4]))
	_car = Vox.car(L.car_id); _stage.add_child(_car.root)
	for m in L.movers: _add_mover(m)
	for h in L.hazards: _add_hazard(h)
	for b in L.boosts: _add_boost(b)
	_add_flag()

const COL := 12.0                 ## one floor cube is 12 physics pixels wide
const Z_FRONT := 3; const Z_BACK := -7
func _height(top: PackedVector2Array, x: float, from: int) -> Vector2:  # x = height, y = where to look next
	while from < top.size() - 2 and top[from + 1].x < x: from += 1
	var a := top[from]; var b := top[from + 1]
	return Vector2(lerpf(a.y, b.y, clampf((x - a.x) / maxf(b.x - a.x, 0.001), 0, 1)), from)

func _ground(t: Array) -> ArrayMesh:
	var v := Vox.new(); var top_c := Color(t[2]); var side_c := Color(t[3]); var edge := Color(t[4]); var half := COL * K / 2; var deep := (Z_FRONT - Z_BACK) * half
	var mid_z := (Z_FRONT + Z_BACK) * half
	for i in L.polys.size():
		var top := L.polys[i].duplicate()
		if i == 0: top.insert(0, top[0] - Vector2(900, 0))
		if i == L.polys.size() - 1: top.append(top[-1] + Vector2(1100, 0))
		var n := maxi(1, roundi((top[-1].x - top[0].x) / COL)); var w := (top[-1].x - top[0].x) / n; var hw := w * K / 2; var look := 0
		var ys: Array[float] = []
		for c in n: var r := _height(top, top[0].x + (c + 0.5) * w, look); look = int(r.y); ys.append(r.x)
		for c in n:
			var x := top[0].x + (c + 0.5) * w; var y := ys[c]; var icy := false
			for r in L.ice: if x > r.x and x < r.y: icy = true
			for z in range(Z_BACK, Z_FRONT):
				var color := top_c
				if z == Z_FRONT - 1: color = edge if (c / 3) % 2 == 0 else Vox.WHITE
				elif z == Z_BACK: color = edge
				elif z == -1 and (c / 4) % 3 == 0: color = top_c.darkened(0.2)
				if icy: color = Color("7fdcff") if z < Z_FRONT - 1 else Color("d8f6ff")
				v.face(at(x, y, (z + 0.5) * half * 2), Vector3.UP, half, hw, Vox.speckle(color, c * 91 + z * 17 + i * 7, 0.07))
			for r in 9:
				v.face(at(x, y + (r + 0.5) * COL, Z_FRONT * half * 2), Vector3.BACK, hw, half, Vox.speckle(side_c.darkened(0.045 * r), c * 57 + r * 131, 0.09 * (1 - r / 9.0)))
			v.face(at(x, y + 9 * COL + 500, Z_FRONT * half * 2), Vector3.BACK, hw, 500 * K, side_c.darkened(0.42))
			for d in [-1, 1]:  # the small step to the next column, or the full cliff at a gap
				var other: float = ys[c + d] if c + d >= 0 and c + d < n else y + 900
				if other > y + 0.05: v.face(at(x + d * w / 2, (y + other) / 2, mid_z), Vector3(d, 0, 0), (other - y) * K / 2, deep, side_c.darkened(0.12))
	return v.finish()

func _road_y(x: float) -> float:
	var best := L.polys[0][0].y
	for p in L.polys:
		if x >= p[0].x: best = _height(p, minf(x, p[-1].x), 0).x
	return best

func _wall(t: Array) -> ArrayMesh:
	var v := Vox.new(); var base := Color(t[0]); var panel := Color(t[1]); var size := 150.0; var z := -11.0; var ymin := INF; var ymax := -INF
	for p in L.polys: for q in p: ymin = minf(ymin, q.y); ymax = maxf(ymax, q.y)
	var x0 := -900.0; var x1: float = L.finish_x + 1300; var c0 := floori((ymin - 700) / size); var c1 := ceili((ymax + 500) / size)
	v.face(at((x0 + x1) / 2, (c0 + c1) * size / 2, z - 0.5), Vector3.BACK, (x1 - x0) * K / 2, (c1 - c0) * size * K / 2, base.darkened(0.25))
	var i := 0; var x := x0
	while x < x1:
		for r in range(c0, c1):
			var h := absi(hash(i * 977 + r * 31)) % 17; var a := at(x + 5, (r + 1) * size - 5, z - 0.4); var b := at(x + size - 5, r * size + 5, z)
			v.block(a, b, Vox.speckle(panel, i * 31 + r * 7, 0.08))
			for q in [Vector2(14, 14), Vector2(130, 14), Vector2(14, 130), Vector2(130, 130)]: v.block(at(x + q.x - 3, r * size + q.y + 3, z), at(x + q.x + 3, r * size + q.y - 3, z + 0.1), panel.lightened(0.25))
			if h < 3:
				for s in 5: v.block(at(x + 35, r * size + 45 + s * 15, z), at(x + 115, r * size + 38 + s * 15, z + 0.12), base.darkened(0.35))
			elif h == 4:
				for s in 6: v.block(at(x + 25 + s * 18, r * size + 82, z), at(x + 34 + s * 18, r * size + 66, z + 0.1), Vox.AMBER.darkened(0.25) if s % 2 else base.darkened(0.4))
		if i % 4 == 1: v.block(at(x - 14, ymax + 500, z), at(x + 14, ymin - 700, z + 1.6), base.lightened(0.08))
		i += 1; x += size
	# a measuring ruler and distance numbers that follow the road
	x = 0
	while x < L.finish_x:
		var y := _road_y(x) - 128; var big := int(x) % 300 == 0
		v.block(at(x - 2, y, z), at(x + 2, y - (26 if big else 12), z + 0.2), Vox.STEEL.darkened(0.15))
		if big and x > 0:
			for p in Vox.pixels("%dM" % int(x / 20)):
				var o := at(x + 10 + p.x * 4, y - 26 + p.y * 4, z); v.block(o - Vector3(0, 4 * K, 0), o + Vector3(4 * K, 0, 0.2), Vox.STEEL.darkened(0.1))
		x += 60
	return v.finish()

func _wall_lights(color: Color) -> void:
	var v := Vox.new(); var x := -300.0
	while x < L.finish_x + 900:
		var y := _road_y(clampf(x, 0, L.finish_x)) - 330; v.block(at(x, y + 8, -10.6), at(x + 170, y - 8, -10.2), color.lightened(0.45)); x += 600
	_stage.add_child(Vox.part(v.finish(), Vox.glow(color.lightened(0.45)), false))

func _slab(w: float, h: float, z0: float, z1: float, color: Color, cell := 10.0) -> Vox:  # top-left corner at the origin
	var v := Vox.new(); var nx := maxi(1, roundi(w / cell)); var nz := maxi(1, roundi((z1 - z0) / (cell * K)))
	for i in nx:
		for k in nz: v.block(Vector3(i * w / nx * K, -h * K, lerpf(z0, z1, float(k) / nz)), Vector3((i + 1) * w / nx * K, 0, lerpf(z0, z1, (k + 1.0) / nz)), Vox.speckle(color, i * 37 + k * 101, 0.07))
	return v

func _plank(length: float) -> ArrayMesh:  # wooden seesaw with a steel bolt at each end
	var v := _slab(length, 15, -1.5, 1.5, Vox.WOOD, 10)
	for x in [14.0, length - 14]: v.block(Vector3((x - 4) * K, -11 * K, 1.5), Vector3((x + 4) * K, -4 * K, 1.62), Vox.STEEL)
	return v.finish()

func _add_mover(m: Dictionary) -> void:
	var node := Node3D.new(); _stage.add_child(node); var part: MeshInstance3D
	if m.k == "platform":
		part = Vox.part(_slab(m.w, m.h, -1.6, 1.6, Vox.AMBER, 20).finish()); node.add_child(part)
		var under := Vox.part(Vox.new().block(Vector3(m.w * K * 0.3, -m.h * K - 0.5, -0.7), Vector3(m.w * K * 0.7, -m.h * K, 0.7), Vox.DARK).finish()); node.add_child(under)
	elif m.k == "crumble": part = Vox.part(_slab(m.w, 15, -1.5, 1.5, Color("d9a066"), 14).finish()); node.add_child(part)
	else:
		part = Vox.part(_plank(m.len)); part.position.x = -m.len * K / 2; node.add_child(part); node.position = at(m.x, m.y)
		var post := Vox.new(); post.block(Vector3(-0.6, -45, -0.8), Vector3(0.6, -0.8, 0.8), Vox.DARK); post.block(Vector3(-0.5, -0.9, -1.8), Vector3(0.5, 0, 1.8), Vox.RED)
		var pp := Vox.part(post.finish()); pp.position = node.position; _stage.add_child(pp)
	_moving.append({m = m, node = node, part = part})

func _add_hazard(h: Dictionary) -> void:
	var node := Node3D.new(); _stage.add_child(node); node.position = at(h.x, h.y); var lamp: StandardMaterial3D
	if h.k == "hammer":
		node.add_child(Vox.part(Vox.new().block(Vector3(-0.22, -h.len * K, -0.22), Vector3(0.22, 0, 0.22), Vox.STEEL, true).finish()))
		var v := Vox.new(); var n := 4
		for x in range(-n, n + 1):
			for y in range(-n, n + 1):
				for z in range(-n, n + 1): if x * x + y * y + z * z <= 18: v.box(x, y, z, 1, 1, 1, Vox.RED if absi(y) > 1 else Vox.WHITE if (x + z + 8) % 4 < 2 else Vox.NAVY)
		var ball := Vox.part(v.mesh(h.r * K / 4.5, Vector3(-0.5, -0.5, -0.5))); ball.position.y = -h.len * K; node.add_child(ball)
		var top := Vox.new(); top.block(Vector3(-1, -0.5, -4), Vector3(1, 0.7, 1), Vox.DARK); top.block(Vector3(-0.6, 0.7, -11), Vector3(0.6, 1.4, 1), Vox.STEEL.darkened(0.2))
		var tp := Vox.part(top.finish()); tp.position = node.position; _stage.add_child(tp)
	else:
		var w: float = h.w * K / 2; var v := Vox.new(); v.block(Vector3(-0.7, 2.6, -0.7), Vector3(0.7, 45, 0.7), Vox.STEEL.darkened(0.15)); v.block(Vector3(-w, 0.8, -1.7), Vector3(w, 3, 1.7), Vox.DARK)
		var stripes := roundi(h.w / 15)
		for i in stripes: v.block(Vector3(-w + i * 2 * w / stripes, 1.5, 1.7), Vector3(-w + (i + 1) * 2 * w / stripes, 2.2, 1.8), Vox.AMBER if i % 2 else Vox.NAVY)
		for i in stripes: for z in 4: v.block(Vector3(-w + (i + 0.15) * 2 * w / stripes, 0, -1.6 + z * 0.85), Vector3(-w + (i + 0.85) * 2 * w / stripes, 0.8, -1.0 + z * 0.85), Vox.STEEL)
		node.add_child(Vox.part(v.finish())); lamp = Vox.glow(Vox.RED)
		node.add_child(Vox.part(Vox.new().block(Vector3(-w, 3, -1.7), Vector3(w, 3.35, 1.75), Vox.RED).finish(), lamp, false))
	_moving.append({h = h, node = node, lamp = lamp})

func _add_boost(b: Vector3) -> void:
	var n := maxi(2, int(b.z / 30))
	_stage.add_child(Vox.part(Vox.new().block(at(b.x, b.y, -2.4), at(b.x + b.z, b.y - 3, 1.5), Vox.NAVY).finish()))
	for i in n:
		var v := Vox.new(); var x := b.x + (i + 0.2) * b.z / n
		for k in 5: v.block(at(x + (8 - absi(k - 2) * 4), b.y - 3, -2.1 + k * 0.7), at(x + 9 + (8 - absi(k - 2) * 4), b.y - 5, -1.4 + k * 0.7), Vox.GREEN)
		var m := Vox.glow(Vox.GREEN); _boost_mats.append(m); _stage.add_child(Vox.part(v.finish(), m, false))

func _add_flag() -> void:
	_stage.add_child(Vox.part(Vox.new().block(at(L.finish_x - 4, L.finish_y, -2.2), at(L.finish_x + 4, L.finish_y - 150, -1.8), Vox.STEEL).block(at(L.finish_x - 14, L.finish_y, -2.6), at(L.finish_x + 14, L.finish_y - 10, -1.4), Vox.DARK).finish()))
	for i in 8:
		var v := Vox.new()
		for j in 5: v.block(Vector3(0, -(j + 1) * 0.6, -0.15), Vector3(0.6, -j * 0.6, 0.15), Vox.NAVY if (i + j) % 2 else Vox.WHITE, true)
		var p := Vox.part(v.finish()); p.position = at(L.finish_x + 4, L.finish_y - 148, -2) + Vector3(i * 0.6, 0, 0); _stage.add_child(p); _flag.append(p)

# ---- pedals: real voxel pedals fixed in front of the camera, hinged at the floor ----
func _make_pedal(id: String, word: String, w: int, h: int) -> void:
	var hold := Node3D.new(); cam.add_child(hold); var plate := Node3D.new(); hold.add_child(plate)
	var v := Vox.new(); v.box(0, 0, 0, w, h, 1, Vox.STEEL); v.box(0, 0, 0, w, 1, 1, Vox.DARK); v.box(0, h - 1, 0, w, 1, 1, Vox.WHITE)
	for y in range(2, h - 5, 2): v.box(2, y, 1, w - 4, 1, 1, Vox.NAVY)
	for q in [Vector2i(0, 1), Vector2i(w - 1, 1), Vector2i(0, h - 2), Vector2i(w - 1, h - 2)]: v.box(q.x, q.y, 1, 1, 1, 1, Vox.DARK)
	plate.add_child(Vox.part(v.mesh(1, Vector3(-w / 2.0, 0, 0)), null, false))
	var t := Vox.text_part(word, 0.42, Vox.NAVY); t.position = Vector3(0, h - 2.9, 1.0); t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; plate.add_child(t)
	var b := Vox.new(); b.box(-1, -1, -1, w + 2, 1, 3, Vox.DARK); hold.add_child(Vox.part(b.mesh(1, Vector3(-w / 2.0, 0, 0)), null, false))
	var lamp := Vox.glow(Vox.DARK); var s := Vox.new(); s.box(0, 0, 0, w, 1, 1, Color.WHITE, 0); var sp := Vox.part(s.mesh(1, Vector3(-w / 2.0, -1, 2.05)), lamp, false); hold.add_child(sp)
	pedals[id] = {hold = hold, plate = plate, w = w, h = h, lamp = lamp, k = 0.0}

func pedals_to(gas: bool, brake: bool, delta: float, margins: Vector2) -> void:
	var view := get_viewport().get_visible_rect().size; var depth := 12.0; var unit := 2 * depth * tan(deg_to_rad(FOV / 2)) / view.y
	for id in pedals:
		var p: Dictionary = pedals[id]; p.k = move_toward(p.k, 1.0 if (gas if id == "gas" else brake) else 0.0, delta * 11); var cell := 12.0 * unit
		var sx: float = margins.x + 14 + p.w * 6 if id == "brake" else view.x - margins.y - 14 - p.w * 6
		p.hold.position = Vector3((sx - view.x / 2) * unit, -(view.y / 2 - 34) * unit, -depth); p.hold.scale = Vector3.ONE * cell; p.hold.rotation.y = atan2(-p.hold.position.x, depth)
		p.plate.rotation.x = -lerpf(0.12, 1.02, p.k)
		p.lamp.albedo_color = Vox.DARK.lerp(Vox.GREEN if id == "gas" else Vox.RED, p.k)

# ---- every frame ----
func play_intro() -> void: _intro = 1.0

func sync(S: Sim, look: Vector2, zoom: float, shake: float, bits: Array[Dictionary], dust: Array[Dictionary], clock: float) -> void:
	_car.root.visible = S.dead == ""
	_car.root.position = at((S.px[0] + S.px[1]) / 2, (S.py[0] + S.py[1]) / 2); _car.root.rotation.z = -S.a
	# the springs squash when the car lands and stretch when it drops
	var dt := minf(get_process_delta_time(), 0.03); var hit := 0.0 if S.t < _last_t else (S.mvy - _last_vy) * K; _last_vy = S.mvy; _last_t = S.t
	_bob_v += clampf(hit, -9, 9) * 0.35 - _bob * 260 * dt - _bob_v * 9 * dt; _bob = clampf(_bob + _bob_v * dt, -0.32, 0.3); Vox.set_bob(_car, _bob)
	for i in 4: _car.wheels[i].rotation.z = -S.wheel[i / 2] + S.a
	for d in _moving:
		if d.has("m"):
			var m: Dictionary = d.m; var q := S.mover_pose(m)
			if m.k == "platform": d.node.position = at(q.x, q.y)
			elif m.k == "crumble": d.node.position = at(m.x, q.y + (sin(clock * 60 + m.x) * 1.2 if q.touched else 0.0)); d.node.visible = q.y < L.kill_y + 500
			else: d.node.rotation.z = -q.a
		else:
			var z := Sim.hazard_pose(d.h, S.t)
			if d.h.k == "hammer": d.node.rotation.z = z.a
			else: d.node.position = at(d.h.x, d.h.y - z.up); d.lamp.albedo_color = Vox.RED if z.warn else Color("5a2030")
	for i in _boost_mats.size(): _boost_mats[i].albedo_color = Vox.GREEN if int(clock * 8 - i) % 4 == 0 else Color("2a7a5c")
	for i in _flag.size(): _flag[i].position.z = -2 + sin(clock * 5 - i * 0.8) * 0.09 * i
	var mm := _cubes.multimesh; var n := 0
	for b in bits:
		if n >= 160: break
		mm.set_instance_transform(n, Transform3D(Basis.from_euler(Vector3(b.a * 0.7, b.a * 0.4, -b.a)).scaled(Vector3.ONE * b.r * 2 * K), at(b.p.x, b.p.y, b.z))); mm.set_instance_color(n, b.c); n += 1
	for d in dust:
		if n >= 160: break
		mm.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.12 + d.life * 0.9)), at(d.p.x, d.p.y, d.z))); mm.set_instance_color(n, Vox.WHITE.darkened(0.12)); n += 1
	mm.visible_instance_count = n
	var view := get_viewport().get_visible_rect().size; var tall := view.y / zoom * K; var dist := tall / 2 / tan(deg_to_rad(FOV / 2)); _intro = maxf(0, _intro - get_process_delta_time() * 0.85)
	var e := _intro * _intro * (3 - 2 * _intro); var pitch := deg_to_rad(lerpf(9, 5, e)); dist *= lerpf(1, 0.45, e)  # always straight from the side
	var target := at(look.x, look.y) + Vector3(0, tall * 0.045, 0) + Vector3(-8.0 * e, -2.5 * e, 0) + Vector3(randf() - 0.5, randf() - 0.5, 0) * shake * K
	cam.position = target + Vector3(0, sin(pitch), cos(pitch)) * dist; cam.look_at(target)
