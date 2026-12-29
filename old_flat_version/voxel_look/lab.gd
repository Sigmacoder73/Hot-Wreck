class_name Lab
extends Node3D
## The home screen: a voxel crash-test lab you can play with. A wind fan swings the START sign.
signal start_pressed; signal levels_pressed; signal sound_toggled; signal clank(kind: String)

var cam := Camera3D.new()
var parts := {}                    ## name -> [node, box]: everything that can be tapped
var car: Dictionary
var spin := 0.0                    ## how fast the turntable is turning
var _table := Node3D.new(); var _hinge := Node3D.new(); var _fan := Node3D.new(); var _drawer := Node3D.new(); var _lever := Node3D.new()
var _bulbs: Array[StandardMaterial3D] = []; var _halos: Array[MeshInstance3D] = []; var _sound_lamp: StandardMaterial3D; var _wind: Array[MeshInstance3D] = []
var _red := OmniLight3D.new(); var _spot := SpotLight3D.new(); var _title_mat := Vox.glow(Color.WHITE)
var _t := 0.0; var _intro := 0.0; var _idle := 0.0; var _bob := 0.0; var _bob_v := 0.0; var _pokes := 0; var _loose := -1.0; var _open := 0.0; var _opening := false
var _swing := 0.0; var _swing_v := 0.0; var _muted := false
var _finger := -1; var _moved := 0.0; var _grab := ""

func _ready() -> void:
	cam.fov = 35; add_child(cam)
	_room(); _title(); _make_fan(); _make_sign(); _make_car(); _make_drawer(); _make_switch(); _make_wind()

func _put(mesh: Mesh, pos: Vector3, parent: Node3D = self, mat: Material = null, shadow := true) -> MeshInstance3D:
	var p := Vox.part(mesh, mat, shadow); p.position = pos; parent.add_child(p); return p

func _room() -> void:
	var v := Vox.new()
	for x in range(-17, 17):
		for z in range(-5, 14):
			var c := Color("8d92b4") if (x + z) % 2 else Color("a3a8c8")
			if z == 4: c = Vox.AMBER if posmod(x, 2) else Vox.NAVY
			v.face(Vector3(x + 0.5, 0, z + 0.5), Vector3.UP, 0.49, 0.49, Vox.speckle(c, x * 37 + z * 101, 0.07))
	v.face(Vector3(0, -0.03, 4.5), Vector3.UP, 9.5, 17, Color("50547a"))
	for x in range(-9, 9):
		for y in 8:
			var c := Vox.speckle(Color("353a66"), x * 71 + y * 13, 0.1); v.block(Vector3(x * 2 + 0.05, y * 2 + 0.05, -5.4), Vector3(x * 2 + 1.95, y * 2 + 1.95, -5), c)
			for q in [Vector2(0.2, 0.2), Vector2(1.7, 0.2), Vector2(0.2, 1.7), Vector2(1.7, 1.7)]: v.block(Vector3(x * 2 + q.x, y * 2 + q.y, -5), Vector3(x * 2 + q.x + 0.12, y * 2 + q.y + 0.12, -4.92), Color("6a70a0"))
	v.face(Vector3(0, 8, -5.3), Vector3.BACK, 18, 8, Vox.NAVY.darkened(0.3))
	for x in [-16.0, 15.0]: v.block(Vector3(x, 0, -5), Vector3(x + 1.2, 16, -3.8), Vox.DARK)
	for i in 34: v.block(Vector3(-17 + i, 0, -5), Vector3(-16 + i, 0.7, -4.8), Vox.AMBER if i % 2 else Vox.NAVY)
	_put(v.finish(), Vector3.ZERO, self, null, false)

func _title() -> void:
	var back := Vox.new(); back.block(Vector3(-9.6, -1.75, -0.5), Vector3(9.6, 1.75, 0), Vox.STEEL.darkened(0.12)); back.block(Vector3(-9.4, -1.55, 0), Vector3(9.4, 1.55, 0.06), Vox.NAVY.darkened(0.25))
	for x in [-9.5, 9.3]:
		for y in [-1.65, 1.45]: back.block(Vector3(x, y, 0), Vector3(x + 0.2, y + 0.2, 0.2), Vox.DARK)
	_put(back.finish(), Vector3(0, 9.75, -4.5))
	var hot := Vox.text_part("HOT", 0.33, Color("ff5a3c"), 2, _title_mat); _title_mat.vertex_color_use_as_albedo = true; _title_mat.vertex_color_is_srgb = true; hot.position = Vector3(-5.95, 9.75, -4.4); add_child(hot)
	var wreck := Vox.text_part("WRECK", 0.33, Color("fff3df"), 2, _title_mat); wreck.position = Vector3(3.95, 9.75, -4.4); wreck.rotation.z = -0.02; add_child(wreck)
	var plate := Vox.new(); plate.block(Vector3(-5.6, -0.62, -0.2), Vector3(5.6, 0.62, 0), Vox.STEEL); _put(plate.finish(), Vector3(0, 12.35, -4.7))
	var sub := Vox.text_part("CRAZY CAR STUNTS", 0.112, Vox.NAVY); sub.position = Vector3(0, 12.35, -4.7); add_child(sub)

func _make_fan() -> void:
	var at := Vector3(-10.6, 3.9, -1.5); var ring := Vox.new(); var guard := Vox.new()
	for x in range(-11, 12):
		for y in range(-11, 12):
			var d := sqrt(x * x + y * y)
			if d < 11.4 and d > 9.3: ring.box(x, y, 0, 1, 1, 5, Vox.AMBER if int(floor((atan2(y, x) + PI) / TAU * 16)) % 2 else Vox.STEEL)
			elif d < 9.4 and (x == 0 or y == 0 or absf(d - 5) < 0.5): guard.box(x, y, 0, 1, 1, 1, Vox.DARK)
	ring.box(-3, -16, 0, 7, 5, 5, Vox.DARK); ring.box(-7, -17, -1, 15, 1, 7, Vox.DARK)
	var root := Node3D.new(); root.position = at; root.rotation.y = 0.5; add_child(root)
	_put(ring.mesh(0.25, Vector3(-0.5, -0.5, -2.5)), Vector3.ZERO, root); _put(guard.mesh(0.25, Vector3(-0.5, -0.5, 2.2)), Vector3.ZERO, root)
	var blade := Vox.new()
	for i in 4:
		for r in range(1, 9):
			for w in range(-2 if r > 3 else -1, 1):
				var p := Vector2(r, w).rotated(i * PI / 2); blade.box(roundi(p.x), roundi(p.y), -1 if w < -1 else 0, 1, 1, 1, Vox.RED)
	blade.box(-1, -1, -1, 3, 3, 3, Vox.WHITE); _put(blade.mesh(0.25, Vector3(-0.5, -0.5, 0)), Vector3.ZERO, _fan); root.add_child(_fan)

func _make_sign() -> void:
	var g := Vox.new(); g.block(Vector3(-0.5, 0, 0.6), Vector3(0.1, 7.6, 1.2), Vox.DARK); g.block(Vector3(-7.4, 7, 2.3), Vector3(0.1, 7.5, 2.9), Vox.DARK); g.block(Vector3(-0.5, 7, 1.2), Vector3(0.1, 7.5, 2.3), Vox.DARK); g.block(Vector3(-1.1, 0, 0), Vector3(0.7, 0.35, 1.8), Vox.STEEL)
	_put(g.finish(), Vector3.ZERO)
	_hinge.position = Vector3(-3.7, 7, 2.6); add_child(_hinge)
	var v := Vox.new()
	for d in [-1, 1]:  # two chains from one hook, so the whole sign swings like a pendulum
		for i in 11:
			var c := Vector3(d * (0.12 + i * 0.22), -0.08 - i * 0.12, 0); var r := 0.13 if i % 2 else 0.08; v.block(c - Vector3(r, r, 0.07), c + Vector3(r, r, 0.07), Vox.STEEL if i % 2 else Vox.DARK, true)
	v.block(Vector3(-0.25, -0.2, -0.35), Vector3(0.25, 0.3, 0.35), Vox.AMBER, true)
	v.block(Vector3(-3.1, -4.1, -0.2), Vector3(3.1, -1.3, 0.2), Vox.STEEL, true); v.block(Vector3(-2.62, -3.62, 0.2), Vector3(2.62, -1.78, 0.28), Vox.RED)
	_put(v.finish(), Vector3.ZERO, _hinge)
	var word := Vox.text_part("START", 0.158, Color.WHITE, 2, Vox.glow(Color("fffaf0"))); word.position = Vector3(0, -2.7, 0.28); _hinge.add_child(word)
	# red lights all the way round the edge
	var spots: Array[Vector2] = []
	for i in 9: spots.append(Vector2(-2.86 + i * 0.715, -1.54))
	for i in 3: spots.append(Vector2(2.86, -2.12 - i * 0.58))
	for i in 9: spots.append(Vector2(2.86 - i * 0.715, -3.86))
	for i in 3: spots.append(Vector2(-2.86, -3.28 + i * 0.58))
	var cube := Vox.new().block(Vector3(-0.12, -0.12, 0), Vector3(0.12, 0.12, 0.2), Color.WHITE).finish()
	for k in 2: _bulbs.append(Vox.glow(Vox.RED))
	for i in spots.size():
		_put(cube, Vector3(spots[i].x, spots[i].y, 0.2), _hinge, _bulbs[i % 2], false)
		var h := Vox.halo(Vox.RED, 1.25); h.position = Vector3(spots[i].x, spots[i].y, 0.5); _hinge.add_child(h); _halos.append(h)
	_red.position = Vector3(0, -2.7, 2.2); _red.light_color = Vox.RED; _red.omni_range = 9; _hinge.add_child(_red)
	parts.start = [_hinge, AABB(Vector3(-3.1, -4.1, -0.2), Vector3(6.2, 2.8, 0.5))]

func _make_car() -> void:
	_table.position = Vector3(4.2, 0, 1.2); add_child(_table); var v := Vox.new()
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := sqrt(x * x + z * z)
			if d < 9.4: v.box(x, 0, z, 1, 2, 1, (Vox.AMBER if int(floor((atan2(z, x) + PI) / TAU * 20)) % 2 else Vox.NAVY) if d > 7.8 else Vox.STEEL if d > 2 else Vox.RED)
	_put(v.mesh(0.4, Vector3(-0.5, 0, -0.5)), Vector3.ZERO, _table)
	car = Vox.car("buggy"); car.root.scale = Vector3.ONE * 1.15; car.root.position.y = 0.8 + 0.85 * 1.15; _table.add_child(car.root); _table.rotation.y = -0.55
	parts.car = [_table, AABB(Vector3(-3.4, 0.6, -1.7), Vector3(6.8, 4.6, 3.4))]
	_spot.position = Vector3(4.4, 12, 6); _spot.rotation_degrees = Vector3(-68, 0, 0); _spot.spot_range = 20; _spot.spot_angle = 28; _spot.light_energy = 3.5; _spot.light_color = Color("fff1d6"); add_child(_spot)

func _make_drawer() -> void:
	var at := Vector3(11, 0, -0.6); var v := Vox.new(); v.block(Vector3(-1.9, 0, -2), Vector3(1.9, 5.2, 0), Vox.DARK); v.block(Vector3(-1.7, 1.75, 0), Vector3(1.7, 3.35, 0.02), Vox.NAVY.darkened(0.5))
	for y in [0.2, 3.5]: v.block(Vector3(-1.7, y, 0), Vector3(1.7, y + 1.4, 0.15), Vox.STEEL); v.block(Vector3(-0.6, y + 0.55, 0.15), Vector3(0.6, y + 0.8, 0.4), Vox.NAVY)
	_put(v.finish(), at); _drawer.position = at; add_child(_drawer)
	var d := Vox.new(); d.block(Vector3(-1.7, 1.75, 0), Vector3(1.7, 3.35, 0.25), Vox.AMBER); d.block(Vector3(-1.6, 1.8, -1.9), Vector3(1.6, 2.5, 0), Vox.STEEL.darkened(0.2)); d.block(Vector3(-0.8, 1.9, 0.25), Vector3(0.8, 2.15, 0.55), Vox.NAVY)
	for i in 5: d.block(Vector3(-1.4, 2.5, -1.7 + i * 0.35), Vector3(1.4, 3.1, -1.6 + i * 0.35), [Vox.RED, Vox.WHITE, Vox.GREEN, Vox.WHITE, Vox.CREAM][i])
	_put(d.finish(), Vector3.ZERO, _drawer); var t := Vox.text_part("LEVELS", 0.088, Vox.NAVY); t.position = Vector3(0, 2.8, 0.25); _drawer.add_child(t)
	parts.levels = [_drawer, AABB(Vector3(-1.9, 1.5, 0), Vector3(3.8, 2.2, 0.4))]

func _make_switch() -> void:
	var root := Node3D.new(); root.position = Vector3(-10.4, 0, 5); root.rotation.y = 0.3; add_child(root)
	var v := Vox.new(); v.block(Vector3(-1.2, 0, -0.9), Vector3(1.2, 1.5, 0.4), Vox.DARK); v.block(Vector3(-1.3, 1.5, -1), Vector3(1.3, 1.7, 0.5), Vox.STEEL); v.block(Vector3(-1.05, 0.25, 0.4), Vector3(1.05, 1.1, 0.5), Vox.STEEL); v.block(Vector3(-0.35, 1.7, -0.6), Vector3(0.1, 1.85, 0.2), Vox.NAVY)
	_put(v.finish(), Vector3.ZERO, root); var t := Vox.text_part("SOUND", 0.064, Vox.NAVY); t.position = Vector3(0, 0.68, 0.5); root.add_child(t)
	_lever.position = Vector3(-0.13, 1.8, -0.2); root.add_child(_lever); _put(Vox.new().block(Vector3(-0.09, 0, -0.09), Vector3(0.09, 0.9, 0.09), Vox.STEEL).block(Vector3(-0.2, 0.8, -0.2), Vector3(0.2, 1.2, 0.2), Vox.RED).finish(), Vector3.ZERO, _lever)
	_sound_lamp = Vox.glow(Vox.GREEN); _put(Vox.new().block(Vector3(0.5, 1.7, -0.45), Vector3(0.95, 2.15, 0), Color.WHITE).finish(), Vector3.ZERO, root, _sound_lamp, false)
	parts.sound = [root, AABB(Vector3(-1.3, 0, -1), Vector3(2.6, 3, 1.5))]

func _make_wind() -> void:
	for i in 14:
		var m := Vox.glow(Color(1, 1, 1, 0.3)); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var w := _put(Vox.new().block(Vector3(-0.7, -0.04, 0), Vector3(0.7, 0.04, 0.05), Color.WHITE).finish(), Vector3.ZERO, self, m, false); _wind.append(w)

# ---- entrance ----
func enter(first: bool) -> void:
	_intro = 1.0 if first else 0.35; _opening = false; _open = 0; _idle = 0; _finger = -1; _intro_now(); _swing_v += 1.5; cam.current = true
func _intro_now() -> void: if is_inside_tree(): _process(0)
func set_muted(m: bool) -> void:
	_muted = m

# ---- touching things ----
## The part of the screen an item covers, so big fingers can hit it easily.
func screen_rect(id: String) -> Rect2:
	var n: Node3D = parts[id][0]; var b: AABB = parts[id][1]; var r := Rect2(cam.unproject_position(n.global_transform * b.position), Vector2.ZERO)
	for i in range(1, 8): r = r.expand(cam.unproject_position(n.global_transform * b.get_endpoint(i)))
	return r.grow(14)
func item_at(p: Vector2) -> String:
	for id in ["start", "levels", "sound", "car"]: if screen_rect(id).has_point(p): return id
	return ""
func touch(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and _finger < 0: _finger = e.index; _moved = 0; _grab = item_at(e.position); _idle = 0
		elif not e.pressed and e.index == _finger:
			_finger = -1
			if _moved < 24 and _grab: use(_grab)
	elif e is InputEventScreenDrag and e.index == _finger:
		_moved += e.relative.length()
		if _grab == "car": spin = e.relative.x * 0.5; _table.rotation.y += e.relative.x * 0.009
		elif _grab == "start": _swing_v += e.relative.x * 0.012
func use(id: String) -> void:
	match id:
		"start": _swing_v += 5; clank.emit("clank"); start_pressed.emit()
		"levels": _opening = true; clank.emit("clank"); levels_pressed.emit()
		"sound": sound_toggled.emit(); clank.emit("click")
		"car": poke()
func poke() -> void:
	_bob_v -= 4.2; _pokes += 1; clank.emit("boing")
	if _pokes % 5 == 0 and _loose < 0: _loose = 0  # poke it too much and a wheel flies off, then drops back on

func _process(delta: float) -> void:
	if not visible: return
	delta = minf(delta, 0.05); _t += delta; _idle += delta; _intro = maxf(0, _intro - delta * 0.5)
	_fan.rotation.z -= delta * 9
	# wind: a steady push plus gusts, with the sign swinging on its chains
	var gust := 0.09 + sin(_t * 0.9) * 0.07 + maxf(0, sin(_t * 0.37 + 1)) * 0.12 + sin(_t * 2.7) * 0.04
	_swing_v += ((gust - _swing) * 11 - _swing_v * 0.7) * delta; _swing = clampf(_swing + _swing_v * delta, -0.7, 0.7)
	_hinge.rotation = Vector3(sin(_t * 1.7) * 0.05, sin(_t * 1.25) * 0.16 + _swing * 0.3, _swing)
	# blinking red lights take turns, and all flash together if you wait
	var beat := int(_t * 3.2); var all := _idle > 4 and int(_t) % 4 == 3; var on := [beat % 2 == 0 or all, beat % 2 == 1 or all]
	if all and beat % 2: on = [false, false]
	for k in 2: _bulbs[k].albedo_color = Color("ff3b2e") if on[k] else Color("5a1420")
	for i in _halos.size(): _halos[i].visible = on[i % 2]
	_red.light_energy = 2.6 if on[0] or on[1] else 0.4
	for i in _wind.size():
		var k := fposmod(_t * (0.35 + (i % 4) * 0.07) + i * 0.137, 1.0); _wind[i].position = Vector3(-9 + k * 15, 2.2 + (i * 1.37 - floorf(i * 1.37 / 4.5) * 4.5) + sin(k * 9 + i) * 0.15, 3.2 - (i % 3)); _wind[i].material_override.albedo_color.a = sin(k * PI) * 0.35
	# turntable, springs and the loose wheel
	if _finger < 0 or _grab != "car": spin = lerpf(spin, 0.22, 1 - exp(-delta * 1.4)); _table.rotation.y += spin * delta
	_bob_v += (-_bob * 190 - _bob_v * 5.5) * delta; _bob = clampf(_bob + _bob_v * delta, -0.4, 0.4); Vox.set_bob(car, _bob); car.body.rotation.x = _bob * 0.25; car.body.rotation.z = -_bob * 0.18
	var w: Node3D = car.wheels[3]; w.position.y = 0; w.rotation.z = 0
	if _loose >= 0:
		_loose += delta; var h := absf(6.5 * _loose - 6.2 * _loose * _loose) if _loose < 1.05 else 0.0
		w.position.y = h; w.rotation.z = _loose * 12
		if _loose >= 1.05: _loose = -1; _bob_v -= 3.5; clank.emit("clank")
	_open = move_toward(_open, 1.0 if _opening else 0.0, delta * 5); _drawer.position.z = -0.6 + _open * 1.7 + (sin(_t * 9) * 0.06 if _idle > 6 and int(_t) % 6 == 0 else 0.0)
	_lever.rotation.z = lerpf(_lever.rotation.z, 0.6 if _muted else -0.6, 1 - exp(-delta * 14)); _sound_lamp.albedo_color = Color("4a5a55") if _muted else Vox.GREEN
	# entrance: the lights flicker on while the camera pulls back from the car
	var p := 1 - _intro; var lit := 1.0
	if _intro > 0: lit = 0.0 if p < 0.08 else 1.0 if p < 0.12 else 0.1 if p < 0.2 else 1.0 if p < 0.23 else 0.25 if p < 0.3 else 1.0
	_spot.light_energy = 3.5 * lit; _title_mat.albedo_color = Color.WHITE * (0.25 + 0.75 * (1.0 if p > 0.62 or (p > 0.5 and int(p * 60) % 2) else 0.0)); _title_mat.albedo_color.a = 1
	var e := _intro * _intro * (3 - 2 * _intro); var view := get_viewport().get_visible_rect().size; var far := 23.0 * maxf(1.0, 2.08 / (view.x / view.y))
	cam.position = Vector3(sin(_t * 0.3) * 0.35, 5.6, far).lerp(Vector3(9.5, 2.6, 7.5), e); cam.look_at(Vector3(0, 5.15, 0).lerp(Vector3(4.6, 2.4, 1), e))
