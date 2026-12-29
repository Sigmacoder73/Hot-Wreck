class_name Lab
extends Node3D
## The main screen: a cartoon crash-test lab you can play with. A wind fan swings the PLAY sign.
signal start_pressed; signal sound_toggled; signal clank(kind: String); signal crate_tapped; signal crate_burst

var cam := Camera3D.new()
var parts := {}                    ## name -> [node, box]: everything that can be tapped
var car: Dictionary
var garage := false                ## true while choosing a car: the camera moves close to the turntable
var _sign: Array[Node] = []       ## the big HOT WRECK title
var car_id := ""; var _gantry: MeshInstance3D
var spin := 0.0                    ## how fast the turntable is turning
var _table := Node3D.new(); var _hinge := Node3D.new(); var _fan := Node3D.new(); var _lever := Node3D.new()
var _bulbs: Array[StandardMaterial3D] = []; var _halos: Array[MeshInstance3D] = []; var _sound_lamp: StandardMaterial3D; var _wind: Array[MeshInstance3D] = []
var _red := OmniLight3D.new(); var _spot := SpotLight3D.new(); var _title_mat := Toon.outlined(Toon.glow(Color.WHITE), 0.09)
var _t := 0.0; var _intro := 0.0; var _idle := 0.0; var _bob := 0.0; var _bob_v := 0.0; var _pokes := 0; var _loose := -1.0;
var _swing := 0.0; var _swing_v := 0.0; var _muted := false
var _finger := -1; var _moved := 0.0; var _grab := ""

func _ready() -> void:
	cam.fov = 35; add_child(cam)
	_room(); var before := get_child_count(); _title(); _sign = get_children().slice(before); _make_fan(); _make_sign(); _make_car(); _make_switch(); _make_wind()

func _put(mesh: Mesh, pos: Vector3, parent: Node3D = self, mat: Material = null, shadow := true) -> MeshInstance3D:
	var p := Toon.part(mesh, mat, shadow); p.position = pos; parent.add_child(p); return p

func _room() -> void:
	var v := Toon.new()
	for x in range(-9, 9):
		for z in range(-3, 7):
			if z != 2: v.face(Vector3(x * 2 + 1, 0, z * 2 + 1), Vector3.UP, 1, 1, Color("a9aed0") if (x + z) % 2 else Color("bcc1e0"))
	v.face(Vector3(0, 0, 5), Vector3.UP, 1, 18, Toon.NAVY)  # yellow and navy safety line
	for i in 18: v.sheet(PackedVector3Array([Vector3(-18 + i * 2, 0.01, 5.8), Vector3(-17 + i * 2, 0.01, 5.8)]), PackedVector3Array([Vector3(-17.2 + i * 2, 0.01, 4.2), Vector3(-16.2 + i * 2, 0.01, 4.2)]), PackedVector3Array([Vector3.UP, Vector3.UP]), Toon.AMBER)
	v.face(Vector3(0, 9, -5.3), Vector3.BACK, 9, 19, Color("3a3f78")); _put(v.finish(), Vector3.ZERO, self, Toon.plain(), false)
	var wall := Toon.new()
	for x in range(-5, 5):
		for y in 4:
			var o := Vector3(x * 4 + 2, y * 4 + 2.6, -5); wall.extrude(Toon.rrect(Vector2(o.x - 1.85, o.y - 1.85), Vector2(o.x + 1.85, o.y + 1.85), 0.6), -5.4, -5, 0.15, Color("4d539a") if (x + y) % 2 else Color("555ba6"))
			for q in [Vector2(-1.4, -1.4), Vector2(1.4, -1.4), Vector2(-1.4, 1.4), Vector2(1.4, 1.4)]: wall.disc(o + Vector3(q.x, q.y, 0.03), 0.13, 0.13, Color("8087cf"))
	for x in [-15.6, 15.6]: wall.lathe(Vector3(x, 0, -4.2), PackedVector2Array([Vector2(1, 0), Vector2(0.75, 0.5), Vector2(0.7, 17)]), Color("7d84c8"), 14)
	wall.block(Vector3(-18, 0, -5), Vector3(18, 0.6, -4.6), Toon.AMBER); _put(wall.finish(), Vector3.ZERO, self, null, false)

func _title() -> void:
	var back := Toon.new().extrude(Toon.rrect(Vector2(-9.8, -1.95), Vector2(9.8, 1.95), 1.3), -0.5, 0, 0.18, Toon.AMBER); back.extrude(Toon.rrect(Vector2(-9.4, -1.55), Vector2(9.4, 1.55), 1.0), -0.1, 0.06, 0.05, Color("33305e")); _put(back.finish(), Vector3(0, 9.75, -4.5))
	_title_mat.vertex_color_use_as_albedo = true; _title_mat.vertex_color_is_srgb = true; var x := -8.5
	for i in 9:  # every letter leans its own way
		if i == 3: x += 0.33 * 4; continue
		var c := Toon.text_part("HOT WRECK"[i], 0.36, Color("ff6a3c") if i < 3 else Color("fff3df"), 0.5, _title_mat); c.position = Vector3(x + 0.8, 9.75 + (0.12 if i % 2 else -0.12), -4.4); c.rotation.z = 0.09 if i % 2 else -0.07; add_child(c); x += 0.33 * 6.1
	_put(Toon.new().extrude(Toon.rrect(Vector2(-5.9, -0.68), Vector2(5.9, 0.68), 0.66), -0.2, 0, 0.08, Toon.WHITE).finish(), Vector3(0, 12.4, -4.7))
	var sub := Toon.text_part("CRAZY CAR STUNTS", 0.112, Color("33305e"), 0.1, Toon.plain()); sub.position = Vector3(0, 12.4, -4.7); add_child(sub)

func _make_fan() -> void:
	var root := Node3D.new(); root.position = Vector3(-10.6, 3.9, -1.5); root.rotation.y = 0.5; add_child(root)
	var ring := _put(Toon.new().lathe(Vector3.ZERO, PackedVector2Array([Vector2(2.35, -0.6), Vector2(2.7, -0.68), Vector2(2.9, -0.4), Vector2(2.9, 0.4), Vector2(2.7, 0.68), Vector2(2.35, 0.6), Vector2(2.35, -0.6)]), Toon.AMBER, 32, Toon.WHITE).finish(), Vector3.ZERO, root); ring.rotation.x = PI / 2
	var g := Toon.new()
	for k in 3: var a := k * PI / 3; var d := Vector2.from_angle(a) * 2.4; var n := d.orthogonal().normalized() * 0.05; g.extrude(PackedVector2Array([-d - n, d - n, d + n, -d + n]), 0.55, 0.63, 0.02, Toon.DARK)
	for q in [1.25, 2.0]: for s in 24: var a := TAU * s / 24; var b := TAU * (s + 1) / 24; g.extrude(PackedVector2Array([Vector2.from_angle(a) * q, Vector2.from_angle(a) * (q + 0.09), Vector2.from_angle(b) * (q + 0.09), Vector2.from_angle(b) * q]), 0.56, 0.62, 0.01, Toon.DARK)
	_put(g.finish(), Vector3.ZERO, root, Toon.plain())
	_put(Toon.new().block(Vector3(-0.35, -3.7, -0.3), Vector3(0.35, -2.7, 0.3), Toon.DARK).lathe(Vector3(0, -3.9, 0), PackedVector2Array([Vector2(1.7, 0), Vector2(1.5, 0.3), Vector2(0, 0.45)]), Toon.DARK, 20).finish(), Vector3.ZERO, root)
	var blade := Toon.new()
	for i in 4:
		var p := PackedVector2Array()
		for q in Toon.soft(PackedVector2Array([Vector2(0.2, -0.25), Vector2(1.5, -0.75), Vector2(2.3, -0.3), Vector2(2.1, 0.45), Vector2(0.2, 0.25)]), 2): p.append(q.rotated(i * PI / 2))
		blade.extrude(p, -0.08, 0.08, 0.05, Toon.RED)
	blade.ball(Vector3.ZERO, Vector3(0.42, 0.42, 0.35), Toon.WHITE); _put(blade.finish(), Vector3.ZERO, _fan); root.add_child(_fan)

func _make_sign() -> void:
	var g := Toon.new(); g.block(Vector3(-0.5, 0, 0.6), Vector3(0.1, 7.6, 1.2), Toon.DARK); g.block(Vector3(-7.4, 7, 2.3), Vector3(0.1, 7.5, 2.9), Toon.DARK); g.block(Vector3(-0.5, 7, 1.2), Vector3(0.1, 7.5, 2.3), Toon.DARK); g.block(Vector3(-1.1, 0, 0), Vector3(0.7, 0.35, 1.8), Toon.STEEL)
	_gantry = _put(g.finish(), Vector3.ZERO)
	_hinge.position = Vector3(-3.7, 7, 2.6); add_child(_hinge)
	var v := Toon.new()
	for d in [-1, 1]:  # two chains from one hook, so the whole sign swings like a pendulum
		for i in 11:
			var c := Vector3(d * (0.12 + i * 0.22), -0.08 - i * 0.12, 0); var r := 0.13 if i % 2 else 0.08; v.ball(c, Vector3(r, r, 0.09), Toon.STEEL if i % 2 else Toon.DARK, 8)
	v.block(Vector3(-0.25, -0.2, -0.35), Vector3(0.25, 0.3, 0.35), Toon.AMBER)
	v.extrude(Toon.rrect(Vector2(-3.2, -4.2), Vector2(3.2, -1.2), 0.7), -0.2, 0.2, 0.12, Toon.AMBER); v.extrude(Toon.rrect(Vector2(-2.62, -3.62), Vector2(2.62, -1.78), 0.42), 0.1, 0.28, 0.06, Toon.RED)
	_put(v.finish(), Vector3.ZERO, _hinge)
	var word := Toon.text_part("PLAY", 0.19, Color.WHITE, 0.2, Toon.outlined(Toon.glow(Color("fffaf0")), 0.06)); word.position = Vector3(0, -2.7, 0.28); _hinge.add_child(word)
	# red lights all the way round the edge
	var spots: Array[Vector2] = []
	for i in 9: spots.append(Vector2(-2.86 + i * 0.715, -1.54))
	for i in 3: spots.append(Vector2(2.86, -2.12 - i * 0.58))
	for i in 9: spots.append(Vector2(2.86 - i * 0.715, -3.86))
	for i in 3: spots.append(Vector2(-2.86, -3.28 + i * 0.58))
	var cube := Toon.new().ball(Vector3(0, 0, 0.05), Vector3(0.15, 0.15, 0.14), Color.WHITE, 10).finish()
	for k in 2: _bulbs.append(Toon.glow(Toon.RED))
	for i in spots.size():
		_put(cube, Vector3(spots[i].x, spots[i].y, 0.2), _hinge, _bulbs[i % 2], false)
		var h := Toon.halo(Toon.RED, 1.25); h.position = Vector3(spots[i].x, spots[i].y, 0.5); _hinge.add_child(h); _halos.append(h)
	_red.position = Vector3(0, -2.7, 2.2); _red.light_color = Toon.RED; _red.omni_range = 9; _hinge.add_child(_red)
	parts.start = [_hinge, AABB(Vector3(-3.1, -4.1, -0.2), Vector3(6.2, 2.8, 0.5))]

func _make_car() -> void:
	_table.position = Vector3(6.4, 0, 1.2); add_child(_table); var v := Toon.new()
	v.lathe(Vector3.ZERO, PackedVector2Array([Vector2(3.95, 0), Vector2(3.9, 0.55), Vector2(3.7, 0.74), Vector2(3.1, 0.78)]), Toon.AMBER, 40, Toon.NAVY); v.lathe(Vector3.ZERO, PackedVector2Array([Vector2(3.12, 0.78), Vector2(3.0, 0.8), Vector2(0, 0.8)]), Toon.STEEL, 40); v.lathe(Vector3.ZERO, PackedVector2Array([Vector2(1.0, 0.8), Vector2(0.9, 0.82), Vector2(0, 0.82)]), Toon.RED, 24)
	_put(v.finish(), Vector3.ZERO, _table)
	show_car("buggy", true); _table.rotation.y = -0.55
	parts.car = [_table, AABB(Vector3(-3.4, 0.6, -1.7), Vector3(6.8, 4.6, 3.4))]
	_spot.position = Vector3(6.6, 12, 6); _spot.rotation_degrees = Vector3(-68, 0, 0); _spot.spot_range = 20; _spot.spot_angle = 28; _spot.light_energy = 3.5; _spot.light_color = Color("fff1d6"); add_child(_spot)

## Puts a car on the turntable. Cars you have not earned are only a dark shape.
func show_car(id: String, owned: bool, skin := "?") -> void:
	if not car.is_empty(): car.root.queue_free()
	if _crate: _crate.queue_free(); _crate = null
	var c: Dictionary = Level.CARS[id]; var size := 1.15 * minf(1, 62.0 / (c.wb + c.r)); car = Toon.car(id, skin); car_id = id; _loose = -1; _bob_v = -2.5
	car.root.scale = Vector3.ONE * size; car.root.position.y = 0.8 + c.r * Toon.K * size; _table.add_child(car.root)
	if not owned:
		var dark := Toon.outlined(Toon.glow(Color("241f4a")), 0.09); dark.next_pass.albedo_color = Color("9aa2ff")
		for m in [car.body] + car.wheels + car.springs: m.material_override = dark

## The car on the turntable gets its new colour straight away.
func repaint() -> void: var skin: String = Toon.skins.get(car_id, ""); car.body.mesh = Toon.car_body(car_id, skin); car.body.material_override = Toon.coat(skin)

# ---- a prize crate ----
var _crate: Node3D; var _crate_time := -1.0; var _planks: Array[Dictionary] = []
func show_crate() -> void:
	if _crate: _crate.queue_free()
	_crate = Node3D.new(); _crate.position.y = 0.8; _table.add_child(_crate); car.root.visible = false; _crate_time = -1; _bob_v = -2.5
	var v := Toon.new(); var a := 1.75; var side := Color("e09a4f"); v.block(Vector3(-a + 0.12, 0.1, -a + 0.12), Vector3(a - 0.12, 3.2, a - 0.12), side.darkened(0.25), 0.1)
	for x in [-1, 1]:
		for z in [-1, 1]: v.block(Vector3(x * a - 0.25, 0, z * a - 0.25), Vector3(x * a + 0.25, 3.35, z * a + 0.25), Color("ffbf66"), 0.1)
	for i in 4:
		for s in [-1, 1]: v.block(Vector3(-a, 0.2 + i * 0.78, s * a - 0.12), Vector3(a, 0.88 + i * 0.78, s * a + 0.12), side, 0.08); v.block(Vector3(s * a - 0.12, 0.2 + i * 0.78, -a), Vector3(s * a + 0.12, 0.88 + i * 0.78, a), side, 0.08)
	v.block(Vector3(-a - 0.25, 3.3, -a - 0.25), Vector3(a + 0.25, 3.7, a + 0.25), Color("ffbf66"), 0.12)
	for s in [-1, 1]: v.extrude(Toon.rrect(Vector2(-0.8, 0.95), Vector2(0.8, 2.55), 0.3), minf(s * 1.7, s * 2.0), maxf(s * 1.7, s * 2.0), 0.08, Toon.RED); v.block(Vector3(minf(s * 1.7, s * 2.0), 0.95, -0.8), Vector3(maxf(s * 1.7, s * 2.0), 2.55, 0.8), Toon.RED, 0.1)
	_put(v.finish(), Vector3.ZERO, _crate)
	for s in [0.0, PI / 2, PI, -PI / 2]: var t := Toon.text_part("?", 0.17, Toon.WHITE, 0.08, Toon.plain()); t.rotation.y = s; t.position = Vector3(sin(s), 0, cos(s)) * 2.0 + Vector3(0, 1.75, 0); _crate.add_child(t)
func has_crate() -> bool: return _crate != null
func open_crate() -> void: if _crate and _crate_time < 0: _crate_time = 0; clank.emit("boing")
func _move_crate(delta: float) -> void:
	for p in _planks: p.v.y -= 22 * delta; p.n.position += p.v * delta; p.n.rotation += p.w * delta; p.life -= delta
	for p in _planks.filter(func(q): return q.life <= 0): p.n.queue_free()
	_planks = _planks.filter(func(q): return q.life > 0)
	if not _crate: return
	_crate.position.y = 0.8 + maxf(0, _bob); _crate.rotation.z = sin(_t * 2.1) * 0.012
	if _crate_time < 0: return
	_crate_time += delta; var k := _crate_time / 1.1; _crate.rotation.z = sin(_t * 46) * 0.1 * k; _crate.position.y += absf(sin(_t * 23)) * 0.35 * k; _crate.scale = Vector3.ONE * (1 + 0.16 * k)
	if k < 1: return
	for i in 18:
		var n := _put(Toon.new().block(Vector3(-0.9, -0.1, -0.3), Vector3(0.9, 0.1, 0.3), Color("ffbf66") if i % 3 else Toon.RED, 0.06).finish(), _table.position + Vector3(randf_range(-1.5, 1.5), 1.4 + randf() * 2.5, randf_range(-1.2, 1.5)))
		_planks.append({n = n, v = Vector3(randf_range(-8, 8), 6 + randf() * 9, randf_range(0, 7)), w = Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8)), life = 1.5})
	_crate.queue_free(); _crate = null; crate_burst.emit()

func _make_switch() -> void:
	var root := Node3D.new(); root.position = Vector3(-10.4, 0, 5); root.rotation.y = 0.3; add_child(root)
	var v := Toon.new(); v.block(Vector3(-1.2, 0, -0.9), Vector3(1.2, 1.5, 0.4), Toon.DARK); v.block(Vector3(-1.3, 1.5, -1), Vector3(1.3, 1.7, 0.5), Toon.STEEL); v.block(Vector3(-1.05, 0.25, 0.4), Vector3(1.05, 1.1, 0.5), Toon.STEEL); v.block(Vector3(-0.35, 1.7, -0.6), Vector3(0.1, 1.85, 0.2), Toon.NAVY)
	_put(v.finish(), Vector3.ZERO, root); var t := Toon.text_part("SOUND", 0.064, Toon.NAVY, 0.06, Toon.plain()); t.position = Vector3(0, 0.68, 0.5); root.add_child(t)
	_lever.position = Vector3(-0.13, 1.8, -0.2); root.add_child(_lever); _put(Toon.new().block(Vector3(-0.09, 0, -0.09), Vector3(0.09, 0.9, 0.09), Toon.STEEL).ball(Vector3(0, 1.05, 0), Vector3.ONE * 0.3, Toon.RED).finish(), Vector3.ZERO, _lever)
	_sound_lamp = Toon.outlined(Toon.glow(Toon.GREEN), 0.05); _put(Toon.new().ball(Vector3(0.72, 1.8, -0.2), Vector3.ONE * 0.27, Color.WHITE).finish(), Vector3.ZERO, root, _sound_lamp, false)
	parts.sound = [root, AABB(Vector3(-1.3, 0, -1), Vector3(2.6, 3, 1.5))]

func _make_wind() -> void:
	for i in 14:
		var m := Toon.glow(Color(1, 1, 1, 0.3)); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var w := _put(Toon.new().block(Vector3(-0.7, -0.04, 0), Vector3(0.7, 0.04, 0.05), Color.WHITE).finish(), Vector3.ZERO, self, m, false); _wind.append(w)

# ---- entrance ----
func enter(first: bool) -> void:
	_intro = 1.0 if first else 0.35; _idle = 0; _finger = -1; _intro_now(); _swing_v += 1.5; cam.current = true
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
	for id in (["car"] if garage else ["start", "sound", "car"]): if screen_rect(id).has_point(p): return id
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
		"sound": sound_toggled.emit(); clank.emit("click")
		"car":
			if _crate: crate_tapped.emit()
			else: poke()
func poke() -> void:
	_bob_v -= 4.2; _pokes += 1; clank.emit("boing")
	if _pokes % 5 == 0 and _loose < 0 and not garage: _loose = 0  # poke it too much and a wheel flies off, then drops back on

func _process(delta: float) -> void:
	if not visible: return
	delta = minf(delta, 0.05); _t += delta; _idle += delta; _intro = maxf(0, _intro - delta * 0.5)
	_fan.rotation.z -= delta * 9; _hinge.visible = not garage; _gantry.visible = not garage
	for s in _sign: s.visible = not garage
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
	_bob_v += (-_bob * 190 - _bob_v * 5.5) * delta; _bob = clampf(_bob + _bob_v * delta, -0.4, 0.4); Toon.set_bob(car, _bob); car.body.rotation.x = _bob * 0.25; car.body.rotation.z = -_bob * 0.18
	var w: Node3D = car.wheels[3]; w.position.y = 0; w.rotation.z = 0
	if _loose >= 0:
		_loose += delta; var h := absf(6.5 * _loose - 6.2 * _loose * _loose) if _loose < 1.05 else 0.0
		w.position.y = h; w.rotation.z = _loose * 12
		if _loose >= 1.05: _loose = -1; _bob_v -= 3.5; clank.emit("clank")
	_move_crate(delta)
	_lever.rotation.z = lerpf(_lever.rotation.z, 0.6 if _muted else -0.6, 1 - exp(-delta * 14)); _sound_lamp.albedo_color = Color("4a5a55") if _muted else Toon.GREEN
	# entrance: the lights flicker on while the camera pulls back from the car
	var p := 1 - _intro; var lit := 1.0
	if _intro > 0: lit = 0.0 if p < 0.08 else 1.0 if p < 0.12 else 0.1 if p < 0.2 else 1.0 if p < 0.23 else 0.25 if p < 0.3 else 1.0
	_spot.light_energy = 3.5 * lit; _title_mat.albedo_color = Color.WHITE * (0.25 + 0.75 * (1.0 if p > 0.62 or (p > 0.5 and int(p * 60) % 2) else 0.0)); _title_mat.albedo_color.a = 1
	var e := _intro * _intro * (3 - 2 * _intro); var view := get_viewport().get_visible_rect().size; var far := 23.0 * maxf(1.0, 2.08 / (view.x / view.y))
	if garage:  # squarer screens need the camera further back
		var back := maxf(1.0, 1.95 / (view.x / view.y)); cam.position = Vector3(8.8 + sin(_t * 0.4) * 0.2, 2.2 + 1.7 * back, 1 + 16.5 * back); cam.look_at(Vector3(9.5, 2.2, 1)); return
	cam.position = Vector3(sin(_t * 0.3) * 0.35, 5.6, far).lerp(Vector3(11.7, 2.6, 7.5), e); cam.look_at(Vector3(0, 5.15, 0).lerp(Vector3(6.8, 2.4, 1), e))
