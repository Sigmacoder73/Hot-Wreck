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

func at(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x * K, -y * K, z)

# ---- building a level ----
func load_level(level: Level) -> void:
	L = level
	if _stage: _stage.queue_free()
	_stage = Node3D.new(); add_child(_stage); _moving.clear(); _flag.clear(); _boost_mats.clear()
	var look: Dictionary = Maps.LOOK[L.theme]; var g := Gradient.new();   # smooth sky
	g.set_color(0, Color(look.sky[0])); g.set_offset(1, 0.6); g.set_color(1, Color(look.sky[1]))
	_sky_colors.gradient = g
	map = Maps.new(); _stage.add_child(map); map.build(L); _stage.add_child(Toon.part(_ground(look), Toon.plain()))
	_car = Toon.car(L.car_id); _stage.add_child(_car.root)
	for m in L.movers: _add_mover(m)
	for h in L.hazards: _add_hazard(h)
	for b in L.boosts: _add_boost(b)
	_add_flag()

const Z_FRONT := 1.8; const Z_BACK := -4.2   ## how wide the road is
func _height(top: PackedVector2Array, x: float) -> float:
	for i in range(1, top.size()): if top[i].x >= x: return lerpf(top[i - 1].y, top[i].y, clampf((x - top[i - 1].x) / maxf(top[i].x - top[i - 1].x, 0.001), 0, 1))
	return top[-1].y

## The road: a smooth top, grass or snow dripping over the front edge, and soft layers of soil below.
func _ground(look: Dictionary) -> ArrayMesh:
	var v := Toon.new(); var top_c := Color(look.top); var side := Color(look.side); var edge := Color(look.edge); var lip := Color(look.lip); var ship := L.theme == 3
	var paint := [lip, Toon.INK, side, side.darkened(0.16), side.darkened(0.34)] if not ship else [lip, Toon.INK, side, side.darkened(0.16), side]
	var layers := func(x: float) -> Array:
		if ship: return [0.0, 13.0, 16.0, 48.0, 52.0, 1100.0]
		var drip := 11 + absf(sin(x * PI / 40)) * (8 + absi(hash(floori(x / 40))) % 9); return [0.0, drip, drip + 3.2, 78 + sin(x * 0.021) * 10 + sin(x * 0.067) * 5, 165 + sin(x * 0.017 + 2) * 13, 1100.0]
	for i in L.polys.size():
		var raw := L.polys[i].duplicate(); var first := i == 0; var last := i == L.polys.size() - 1
		if first: raw.insert(0, raw[0] - Vector2(100 if ship else 1300, 0))
		if last: raw.append(raw[-1] + Vector2(1 if ship else 1100, 0))
		var pts := PackedVector2Array([raw[0]])
		for k in range(1, raw.size()):
			var len := raw[k - 1].distance_to(raw[k]); var steps := ceili(len / 7)
			if len > 0.01: for s in steps: pts.append(raw[k - 1].lerp(raw[k], (s + 1.0) / steps))
		var up: Array[Vector3] = []
		for k in pts.size() - 1: var d := (pts[k + 1] - pts[k]).normalized(); up.append(Vector3(d.y, d.x, 0))
		for k in up.size():
			var a := pts[k]; var b := pts[k + 1]; var mid := (a.x + b.x) / 2; var na := up[k]; var nb := up[k]
			if k > 0 and up[k - 1].dot(na) > 0.85: na = (na + up[k - 1]).normalized()
			if k < up.size() - 1 and up[k + 1].dot(nb) > 0.85: nb = (nb + up[k + 1]).normalized()
			var icy := false
			for r in L.ice: if mid > r.x and mid < r.y: icy = true
			var main := top_c.darkened(0.06 if posmod(floori(mid / 70), 2) else 0.0); var norms := PackedVector3Array([na, nb])
			if icy: main = Color("7fdcff") if posmod(floori(mid / 26), 4) else Color("e2f9ff")
			v.sheet(PackedVector3Array([at(a.x, a.y, Z_FRONT), at(b.x, b.y, Z_FRONT)]), PackedVector3Array([at(a.x, a.y, 1.3), at(b.x, b.y, 1.3)]), norms, Color("d8f6ff") if icy else edge)
			var bands := 6 if ship and not icy else 1
			for z in bands:  # the ship has long deck planks
				var z0 := lerpf(1.3, Z_BACK, float(z) / bands); var z1 := lerpf(1.3, Z_BACK, (z + 1.0) / bands)
				v.sheet(PackedVector3Array([at(a.x, a.y, z0), at(b.x, b.y, z0)]), PackedVector3Array([at(a.x, a.y, z1), at(b.x, b.y, z1)]), norms, top_c.darkened((z % 2) * 0.1 + (0.05 if posmod(floori(mid / 90) + z, 3) == 0 else 0.0)) if bands > 1 else main)
			var la: Array = layers.call(a.x); var lb: Array = layers.call(b.x); var xs := PackedFloat32Array([a.x * K, b.x * K])
			if xs[1] - xs[0] > 0.001:
				for r in 5: v.strip(xs, PackedFloat32Array([-(a.y + la[r]) * K, -(b.y + lb[r]) * K]), PackedFloat32Array([-(a.y + la[r + 1]) * K, -(b.y + lb[r + 1]) * K]), Z_FRONT, paint[r])
		for d in [-1, 1]:  # the cliff at each end
			if (d < 0 and first) or (d > 0 and last): continue
			var e := pts[0] if d < 0 else pts[-1]; var mz := (Z_FRONT + Z_BACK) / 2; var deep := (Z_FRONT - Z_BACK) / 2
			v.face(at(e.x, e.y + 8, mz), Vector3(d, 0, 0), 8 * K, deep, lip.darkened(0.1)); v.face(at(e.x, e.y + 566, mz), Vector3(d, 0, 0), 550 * K, deep, side.darkened(0.22)); v.face(at(e.x - d * 1.5, e.y + 550, Z_FRONT + 0.01), Vector3.BACK, 1.5 * K, 550 * K, Toon.INK)
		# round stones in the soil, or glowing blobs in the lava rock
		if not ship:
			var x := pts[0].x + 40; var n := 0
			while x < pts[-1].x - 30:
				n += 1; var h := absi(hash(n * 71 + i * 13)); var s := 5.0 + h % 6; var o := at(x, maxf(_height(raw, x - 12), _height(raw, x + 12)) + 46 + h % 90, Z_FRONT + 0.02); var hot := L.theme == 2 and h % 3
				v.disc(o, (s + 2.4) * K, (s * 0.7 + 2.4) * K, Toon.INK if not hot else Color("a82a10"), 14); v.disc(o + Vector3(0, 0, 0.02), s * K, s * 0.7 * K, Color("ff8a24") if hot else side.lightened(0.22), 14); v.disc(o + Vector3(-s * 0.3 * K, s * 0.22 * K, 0.04), s * 0.35 * K, s * 0.2 * K, Color("ffd75a") if hot else side.lightened(0.42), 8)
				x += 38 + h % 70
	return v.finish()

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

func _add_mover(m: Dictionary) -> void:
	var node := Node3D.new(); _stage.add_child(node); var part: MeshInstance3D
	if m.k == "platform":
		part = Toon.part(_arrow_block(m.w, m.h)); node.add_child(part)
		var under := Toon.part(Toon.new().block(Vector3(m.w * K * 0.3, -m.h * K - 0.5, -0.7), Vector3(m.w * K * 0.7, -m.h * K, 0.7), Toon.DARK).finish()); node.add_child(under)
	elif m.k == "crumble": part = Toon.part(_boards(m.w, 15, -1.5, 1.5, Color("e2a766"), 26).finish()); node.add_child(part)
	else:
		part = Toon.part(_plank(m.len)); part.position.x = -m.len * K / 2; node.add_child(part); node.position = at(m.x, m.y)
		var post := Toon.new(); post.block(Vector3(-0.6, -45, -0.8), Vector3(0.6, -0.8, 0.8), Toon.DARK); post.block(Vector3(-0.5, -0.9, -1.8), Vector3(0.5, 0, 1.8), Toon.RED)
		var pp := Toon.part(post.finish()); pp.position = node.position; _stage.add_child(pp)
	_moving.append({m = m, node = node, part = part})

func _add_hazard(h: Dictionary) -> void:
	var node := Node3D.new(); _stage.add_child(node); node.position = at(h.x, h.y); var lamp: StandardMaterial3D
	if h.k == "hammer":
		node.add_child(Toon.part(Toon.new().block(Vector3(-0.22, -h.len * K, -0.22), Vector3(0.22, 0, 0.22), Toon.STEEL).finish()))
		var r: float = h.r * K; var v := Toon.new().ball(Vector3.ZERO, Vector3.ONE * r, Toon.RED, 22); v.lathe(Vector3(0, r * 0.72, 0), PackedVector2Array([Vector2(r * 0.6, 0), Vector2(r * 0.72, r * 0.05), Vector2(r * 0.55, r * 0.35), Vector2(0.2, r * 0.4)]), Toon.DARK, 16)
		for i in 7: var a := PI * (1.02 + i * 0.16); var spike := Vector3(cos(a), sin(a), 0) * r; v.ball(spike, Vector3.ONE * r * 0.17, Toon.STEEL, 8)  # knobs round the bottom
		v.eyes(Vector3(0, r * 0.12, r * 1.02), r * 0.55)
		var ball := Toon.part(v.finish()); ball.position.y = -h.len * K; node.add_child(ball)
		var top := Toon.new(); top.block(Vector3(-1, -0.5, -4), Vector3(1, 0.7, 1), Toon.DARK); top.block(Vector3(-0.6, 0.7, -11), Vector3(0.6, 1.4, 1), Toon.STEEL.darkened(0.2))
		var tp := Toon.part(top.finish()); tp.position = node.position; _stage.add_child(tp)
	else:
		var w: float = h.w * K / 2; var v := Toon.new(); v.block(Vector3(-0.7, 2.6, -0.7), Vector3(0.7, 45, 0.7), Toon.STEEL.darkened(0.15)); v.block(Vector3(-w, 0.8, -1.7), Vector3(w, 3, 1.7), Toon.DARK)
		v.eyes(Vector3(0, 2.6, 1.86), 0.62); var stripes := roundi(h.w / 15)
		for i in stripes: v.block(Vector3(-w + i * 2 * w / stripes, 0.95, 1.68), Vector3(-w + (i + 1) * 2 * w / stripes, 1.5, 1.8), Toon.AMBER if i % 2 else Toon.NAVY)
		for i in stripes: for z in 4: v.block(Vector3(-w + (i + 0.15) * 2 * w / stripes, 0, -1.6 + z * 0.85), Vector3(-w + (i + 0.85) * 2 * w / stripes, 0.8, -1.0 + z * 0.85), Toon.STEEL, 0.2)
		node.add_child(Toon.part(v.finish())); lamp = Toon.glow(Toon.RED)
		node.add_child(Toon.part(Toon.new().block(Vector3(-w, 3, -1.7), Vector3(w, 3.35, 1.75), Toon.RED).finish(), lamp, false))
	_moving.append({h = h, node = node, lamp = lamp})

func _add_boost(b: Vector3) -> void:
	var n := maxi(2, int(b.z / 30))
	_stage.add_child(Toon.part(Toon.new().block(at(b.x, b.y, -2.4), at(b.x + b.z, b.y - 3, 1.5), Toon.NAVY).finish()))
	for i in n:
		var v := Toon.new(); var x := b.x + (i + 0.2) * b.z / n
		for k in 5: v.block(at(x + (8 - absi(k - 2) * 4), b.y - 3, -2.1 + k * 0.7), at(x + 9 + (8 - absi(k - 2) * 4), b.y - 5, -1.4 + k * 0.7), Toon.GREEN)
		var m := Toon.glow(Toon.GREEN); _boost_mats.append(m); _stage.add_child(Toon.part(v.finish(), m, false))

func _add_flag() -> void:
	_stage.add_child(Toon.part(Toon.new().block(at(L.finish_x - 4, L.finish_y, -2.2), at(L.finish_x + 4, L.finish_y - 150, -1.8), Toon.STEEL).block(at(L.finish_x - 14, L.finish_y, -2.6), at(L.finish_x + 14, L.finish_y - 10, -1.4), Toon.DARK).ball(at(L.finish_x, L.finish_y - 156, -2), Vector3.ONE * 0.4, Toon.AMBER).finish()))
	for i in 8:
		var v := Toon.new()
		for j in 5: v.block(Vector3(0, -(j + 1) * 0.6, -0.15), Vector3(0.6, -j * 0.6, 0.15), Toon.NAVY if (i + j) % 2 else Toon.WHITE, 0.01)
		var p := Toon.part(v.finish(), Toon.plain()); p.position = at(L.finish_x + 4, L.finish_y - 148, -2) + Vector3(i * 0.6, 0, 0); _stage.add_child(p); _flag.append(p)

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

func sync(S: Sim, look: Vector2, zoom: float, shake: float, bits: Array[Dictionary], dust: Array[Dictionary], clock: float) -> void:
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
		if d.has("m"):
			var m: Dictionary = d.m; var q := S.mover_pose(m)
			if m.k == "platform": d.node.position = at(q.x, q.y)
			elif m.k == "crumble": d.node.position = at(m.x, q.y + (sin(clock * 60 + m.x) * 1.2 if q.touched else 0.0)); d.node.visible = q.y < L.kill_y + 500
			else: d.node.rotation.z = -q.a
		else:
			var z := Sim.hazard_pose(d.h, S.t)
			if d.h.k == "hammer": d.node.rotation.z = z.a
			else: d.node.position = at(d.h.x, d.h.y - z.up); d.lamp.albedo_color = Toon.RED if z.warn else Color("5a2030")
	for i in _boost_mats.size(): _boost_mats[i].albedo_color = Toon.GREEN if int(clock * 8 - i) % 4 == 0 else Color("2a7a5c")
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
	cam.position = target + Vector3(0, sin(pitch), cos(pitch)) * dist; cam.look_at(target)
	if L.theme == 3: cam.rotation.z = sin(clock * 0.55) * 0.006
