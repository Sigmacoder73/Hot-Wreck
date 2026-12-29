extends Node2D
## The game itself: input, camera, winning and crashing, saving, and drawing the world.
const INK := Color("2b1b36"); const PAPER := Color("fff6e3"); const BERRY := Color("e8436f"); const WOOD := Color("c98a55"); const GLASS := Color("d8f3f0")
## sky top, sky bottom, far hills, near hills, ground, grass
const THEMES := [
	["8fd3d6", "e9f6dd", "a9d9b8", "7fc4a2", "4a2f57", "c6e04a"], ["f6c9a8", "fdf0d2", "e5a98f", "c98484", "46264b", "7fcf8e"],
	["9cc3ef", "f3eefc", "a8b2e2", "8590cc", "2f2a57", "f2c84b"], ["241a45", "5d4a8f", "46397a", "362c63", "cfc7ea", "ffffff"], ["e98fa8", "ffe2cf", "c5688f", "93487a", "2b1b36", "5fd0c3"]]
const CAR_COLORS := {"buggy": BERRY, "tiny": Color("3fb7a8"), "monster": Color("7b4fd0"), "bus": Color("f2c22e")}

var defs := Levels.all()
var ui := UI.new()
var sound := Sound.new()
var screen := "home"
var n := 0
var L: Level
var S: Sim
var cam := Vector2.ZERO
var zoom := 1.0
var shake := 0.0
var dead_time := 0.0
var clock := 0.0
var leftover := 0.0
var bits: Array[Dictionary] = []
var dust: Array[Dictionary] = []
var keys := {gas = false, brake = false}
var touches := {}                         ## finger number -> "gas" or "brake"
var save := {open = 1, best = {}, stars = {}, mute = false}
var save_path := "user://save.json"
var _sky := Node2D.new(); var _world := Node2D.new(); var _back := Node2D.new(); var _ground := Node2D.new(); var _front := Node2D.new()

func _ready() -> void:
	for c in [_sky, _world]: add_child(c)
	for c in [_back, _ground, _front]: _world.add_child(c)
	_sky.draw.connect(_draw_sky); _back.draw.connect(_draw_back); _ground.draw.connect(_draw_ground); _front.draw.connect(_draw_front)
	add_child(sound); add_child(ui); load_save()
	ui.play_pressed.connect(func(): start(_first_unbeaten())); ui.level_picked.connect(start)
	ui.resume_pressed.connect(show_screen.bind("play")); ui.restart_pressed.connect(restart); ui.pause_pressed.connect(pause)
	ui.next_pressed.connect(func(): show_screen("levels") if n == defs.size() - 1 else start(n + 1)); ui.goto.connect(show_screen)
	ui.sound_toggled.connect(func(): save.mute = not save.mute; _apply_mute(); store())
	ui.unlock_pressed.connect(func(): save.open = defs.size(); store(); show_screen("levels"))
	_apply_mute(); show_screen("home")

# ---- saving ----
func load_save() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(save_path)) if FileAccess.file_exists(save_path) else null
	if not d is Dictionary: return
	save.open = clampi(int(d.get("open", 1)), 1, defs.size()); save.mute = bool(d.get("mute", false))
	for k in ["best", "stars"]:
		if d.get(k) is Dictionary:
			for i in d[k]: save[k][int(i)] = d[k][i]
func store() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(save))
func _apply_mute() -> void: sound.muted = save.mute; ui.set_muted(save.mute)
func _first_unbeaten() -> int:
	var i := 0
	while i < save.open - 1 and save.stars.has(i): i += 1
	return i

# ---- moving between screens ----
func show_screen(id: String) -> void:
	screen = id; release()
	if id == "levels": ui.fill_levels(defs.map(func(d): return d.name), save.open, save.stars)
	if id == "home": n = 0; L = Level.new(defs[0]); begin(); _ground.queue_redraw()
	ui.show_screen(id)
func start(i: int) -> void:
	n = i; L = Level.new(defs[i]); _ground.queue_redraw(); ui.start_level(i, L); restart()
func restart() -> void:
	var held := touches.duplicate(); var k := keys.duplicate()
	begin(); show_screen("play")
	touches = held; keys = k
func begin() -> void:
	S = Sim.new(L); bits.clear(); dust.clear(); dead_time = 0; shake = 0; leftover = 0; cam = Vector2(S.x + 170, S.y - 80)
func pause() -> void:
	if screen == "play": show_screen("paused")
func release() -> void: touches.clear(); keys.gas = false; keys.brake = false

func _win() -> void:
	var old: float = save.best.get(n, INF); var stars := 3 if S.t <= L.par * 1.35 else 2 if S.t <= L.par * 2 else 1
	save.best[n] = minf(old, S.t); save.stars[n] = maxi(stars, int(save.stars.get(n, 0))); save.open = maxi(save.open, mini(defs.size(), n + 2)); store()
	var info := "%.1fs, %s" % [S.t, "new best" if S.t < old else "best %.1fs" % old]
	if S.flips: info += ".  Flips: %d" % S.flips
	if stars < 3: info += "\nThree stars: %.1fs" % (L.par * 1.35)
	var last := n == defs.size() - 1
	ui.show_win("You beat it all!" if last else "Made it!", stars, info, last); sound.play("win"); show_screen("won")

func _wreck() -> void:
	dead_time = 0.001; shake = 16; sound.play("crash"); ui.shout("Gone!" if S.dead == "fall" else ["Wrecked!", "Ouch!", "Crunch!"].pick_random())
	for i in 14:
		var is_wheel := i < 2; var c := L.car
		bits.append({wheel = is_wheel, p = Vector2(S.px[i], S.py[i]) if is_wheel else Vector2(S.x + randf_range(-0.8, 0.8) * c.wb, S.y - randf() * c.h),
			v = Vector2(S.mvx * 0.5 + randf_range(-260, 260), -120 - randf() * 430), a = S.a, w = randf_range(-8, 8), r = c.r if is_wheel else randf_range(5, 17), c = CAR_COLORS[L.car_id] if i % 3 else PAPER})

# ---- input: each half of the screen is a pedal, and several fingers work at once ----
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var view := get_viewport_rect().size
		var icon = ui.icon_at(e.position) if e.pressed and screen == "play" else null
		if icon: icon.emit(); get_viewport().set_input_as_handled()
		elif e.pressed and screen == "play" and e.position.y > view.y * 0.2: touches[e.index] = "gas" if e.position.x > view.x / 2 else "brake"
		elif not e.pressed: touches.erase(e.index)
	elif e is InputEventKey and not e.echo:
		match e.keycode:
			KEY_RIGHT, KEY_D: keys.gas = e.pressed and screen == "play"
			KEY_LEFT, KEY_A: keys.brake = e.pressed and screen == "play"
			KEY_ESCAPE, KEY_P: if e.pressed: _back_pressed(false)
			KEY_R: if e.pressed and screen in ["play", "paused", "won"]: restart()
			KEY_ENTER, KEY_SPACE:
				if e.pressed: match screen:
					"home": ui.play_pressed.emit()
					"paused": show_screen("play")
					"won": ui.next_pressed.emit()
func _back_pressed(can_quit: bool) -> void:
	match screen:
		"play": pause()
		"paused": show_screen("play")
		"home": if can_quit: get_tree().quit()
		_: show_screen("home")
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: _back_pressed(true)
	elif what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and is_node_ready(): pause()

# ---- every frame ----
func _process(delta: float) -> void:
	delta = minf(delta, 0.05); clock += delta
	var held := touches.values(); var gas: bool = keys.gas or "gas" in held; var brake: bool = keys.brake or "brake" in held
	if screen in ["play", "home"]: _drive(delta, -1 if brake else 1 if gas else 0)
	ui.move_pedals(gas, brake, delta)
	if screen == "play": ui.set_time(S.t)
	sound.engine(screen == "play" and S.dead == "", Vector2(S.mvx, S.mvy).length(), gas or brake, delta)
	var view := get_viewport_rect().size
	zoom = clampf(minf(view.y / 560, view.x / 680) * (0.92 if L.car_id == "bus" else 1.0), 0.5, 1.7)
	var jolt := Vector2(randf() - 0.5, randf() - 0.5) * shake
	_world.transform = Transform2D(0, Vector2(zoom, zoom), 0, Vector2(view.x * (0.9 if screen == "home" else 0.52), view.y * 0.56) + (jolt - cam) * zoom)
	for c in [_sky, _back, _front]: c.queue_redraw()

func _drive(delta: float, gas: int) -> void:
	leftover += delta
	while leftover >= Sim.DT:
		leftover -= Sim.DT
		if S.dead != "" or S.win: continue
		var before := S.flips
		S.step(gas)
		if S.flips > before: ui.shout("Backflip!" if S.flip_dir < 0 else "Front flip!"); sound.play("flip")
		if S.dead != "": _wreck()
		elif S.win: _win(); return
	if S.dead == "" and S.ground > 0 and gas and randf() < 0.5:
		dust.append({p = Vector2(S.px[0], S.py[0] + L.car.r), v = Vector2(-gas * 60 - randf() * 60, -randf() * 50), life = 0.5})
	for d in dust: d.p += d.v * delta; d.life -= delta
	dust = dust.filter(func(d): return d.life > 0)
	for b in bits:
		var floor_y: float = _floor_at(b.p) - b.r
		b.v.y += L.gravity * delta; b.p += b.v * delta; b.a += b.w * delta
		if b.p.y > floor_y: b.p.y = floor_y; b.v *= Vector2(0.75, -0.45); b.w *= 0.6
	shake = maxf(0, shake - delta * 34)
	if dead_time > 0:
		dead_time += delta
		if dead_time > 1.35: restart(); return
	var k := 1 - exp(-delta * 6)
	cam.x += (S.x + 170 + S.mvx * 0.18 - cam.x) * k; cam.y += (minf(S.y, L.kill_y - 430) - 80 - cam.y) * k * 0.8

func _floor_at(p: Vector2) -> float:
	var best := 1e9
	for s: Level.Seg in L.grid.get(floori(p.x / 150), []):
		if s.x2 - s.x1 < 1 or p.x < s.x1 or p.x > s.x2: continue
		var y := s.y1 + (s.y2 - s.y1) * (p.x - s.x1) / (s.x2 - s.x1)
		if y > p.y - 25: best = minf(best, y)
	return best

# ---- drawing ----
var _boxes := {}
func _rbox(c: Node2D, r: Rect2, color: Color, radius := 6, border := 4) -> void:
	var key := [color, radius, border]
	if not _boxes.has(key): _boxes[key] = ui.box(color, radius, border)
	c.draw_style_box(_boxes[key], r)
func _dot(c: Node2D, p: Vector2, r: float, color: Color, border := 0.0) -> void:
	if border: c.draw_circle(p, r + border / 2, INK, true, -1, true); r -= border / 2
	c.draw_circle(p, r, color, true, -1, true)
func _col(i: int) -> Color: return Color(THEMES[L.theme][i])

func _draw_sky() -> void:
	var v := get_viewport_rect().size
	_sky.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(v.x, 0), v, Vector2(0, v.y)]), PackedColorArray([_col(0), _col(0), _col(1), _col(1)]))
	if L.theme == 3:
		for i in 60: _sky.draw_rect(Rect2(fposmod(i * 197.3 - cam.x * 0.03, v.x), fmod(i * 89.7, v.y * 0.7), 3, 3), Color(1, 1, 1, 0.3 + (i % 5) * 0.14))
		_dot(_sky, Vector2(v.x * 0.7, v.y * 0.24), 54, PAPER)
	else:
		for i in 6:
			var p := Vector2(fposmod(i * 440 - cam.x * 0.08, v.x + 500) - 250, v.y * (0.1 + (i % 3) * 0.09))
			_rbox(_sky, Rect2(p, Vector2(166, 34)), Color(1, 1, 1, 0.65), 17, 0); _rbox(_sky, Rect2(p + Vector2(36, -20), Vector2(80, 42)), Color(1, 1, 1, 0.65), 21, 0)
	for h in [[2, 0.12, 0.66, 0.09, 330.0], [3, 0.25, 0.8, 0.08, 230.0]]:
		var pts := PackedVector2Array([Vector2(v.x + 24, v.y + 400), Vector2(0, v.y + 400)])
		for i in range(0, int(v.x) + 25, 24):
			var q: float = (i + cam.x * h[1] * zoom) / h[4]
			pts.append(Vector2(i, v.y * h[2] - (sin(q) + sin(q * 2.3 + 1) * 0.45) * v.y * h[3] - cam.y * h[1] * 0.25))
		_sky.draw_colored_polygon(pts, _col(h[0]))

func _draw_back() -> void:
	for h in L.hazards:
		var z := Sim.hazard_pose(h, S.t); var o := Vector2(h.x, h.y)
		if h.k == "hammer":
			var p := Vector2(z.x, z.y)
			_back.draw_line(o, p, INK, 7, true); _dot(_back, o, 10, INK); _dot(_back, p, h.r, BERRY, 4); _dot(_back, p - Vector2(8, 8), 6, PAPER)
		else:
			var b: float = h.y - z.up; var left: float = h.x - h.w / 2 + (sin(S.t * 70) * 2 if z.warn else 0.0)
			_back.draw_rect(Rect2(h.x - 14, b - 900, 28, 850), INK); _rbox(_back, Rect2(left, b - 62, h.w, 48), BERRY if z.warn else PAPER)
			var teeth := roundi(h.w / 18); var tw: float = h.w / teeth
			for i in teeth: _back.draw_colored_polygon(PackedVector2Array([Vector2(left + i * tw, b - 15), Vector2(left + (i + 1) * tw, b - 15), Vector2(left + (i + 0.5) * tw, b)]), INK)
	var f := Vector2(L.finish_x, L.finish_y)
	_back.draw_rect(Rect2(f + Vector2(-3, -130), Vector2(6, 130)), INK)
	for i in 6:
		for j in 4: _back.draw_rect(Rect2(f + Vector2(3 + i * 10, -128 + j * 10 + sin(clock * 4.5 + i * 0.7) * i * 0.8), Vector2(10.5, 10.5)), INK if (i + j) % 2 else PAPER)

func _draw_ground() -> void:
	for i in L.polys.size():
		var top := L.polys[i].duplicate()
		if i == 0: top.insert(0, top[0] - Vector2(2500, 0))
		if i == L.polys.size() - 1: top.append(top[-1] + Vector2(2500, 0))
		var low := -INF
		for p in top: low = maxf(low, p.y)
		var body := top.duplicate(); body.append(Vector2(top[-1].x, low + 1500)); body.append(Vector2(top[0].x, low + 1500))
		_ground.draw_colored_polygon(body, _col(4)); _strip(top, _col(5), 11)
		for r in L.ice:
			var part := PackedVector2Array()
			for p in top: if p.x >= r.x - 1 and p.x <= r.y + 1: part.append(p)
			if part.size() > 1: _strip(part, Color("3fb9e0"), 14); _strip(part, Color("e8fbff"), 4)
func _strip(top: PackedVector2Array, color: Color, h: float) -> void:
	var p := top.duplicate()
	for i in range(top.size() - 1, -1, -1): p.append(top[i] + Vector2(0, h))
	_ground.draw_colored_polygon(p, color)

func _draw_front() -> void:
	for b in L.boosts:
		_rbox(_front, Rect2(b.x, b.y - 3, b.z, 14), Color("38c47c"), 4, 3)
		for i in 4:
			var q := b.x + 14 + i * 26 + fmod(S.t * 50, 12)
			_front.draw_polyline(PackedVector2Array([Vector2(q, b.y - 1), Vector2(q + 7, b.y + 4), Vector2(q, b.y + 9)]), PAPER, 4, true)
	for m in L.movers:
		var q := S.mover_pose(m)
		if m.k == "platform":
			_rbox(_front, Rect2(q.x, q.y, m.w, m.h), PAPER)
			for i in range(1, 5): _dot(_front, Vector2(q.x + m.w * i / 5, q.y + 11), 3, INK)
		elif m.k == "crumble":
			if q.y < L.kill_y + 300: _rbox(_front, Rect2(m.x, q.y, m.w, 15), Color("e8a06a") if q.touched else WOOD, 3, 3)
		else:
			var o := Vector2(m.x, m.y)
			_front.draw_colored_polygon(PackedVector2Array([o, o + Vector2(-26, 900), o + Vector2(26, 900)]), INK)
			_front.draw_set_transform(o, q.a); _rbox(_front, Rect2(-m.len / 2, 0, m.len, 15), WOOD, 5, 3); _front.draw_set_transform(Vector2.ZERO)
			_dot(_front, o + Vector2(0, 8), 8, BERRY, 3)
	for d in dust: _dot(_front, d.p, 12 - d.life * 10, Color(_col(5), d.life))
	if S.dead == "": _draw_car()
	for b in bits:
		if b.wheel: _wheel(b.p, b.r, b.a)
		else: _front.draw_set_transform(b.p, b.a); _rbox(_front, Rect2(-b.r, -b.r * 0.6, b.r * 2, b.r * 1.2), b.c, 3, 3); _front.draw_set_transform(Vector2.ZERO)

func _draw_car() -> void:
	var c := L.car; var color: Color = CAR_COLORS[L.car_id]; var wb: float = c.wb; var rw: float = c.rw; var t: float = -c.h - 9
	_front.draw_set_transform(Vector2(S.px[0] + S.px[1], S.py[0] + S.py[1]) / 2, S.a)
	if L.car_id == "bus":
		_rbox(_front, Rect2(-wb - 20, t, wb * 2 + 42, c.h + 8), color, 9)
		for i in 5: _rbox(_front, Rect2(-wb - 10 + i * 30, t + 8, 22, 17), GLASS, 3, 3)
		_front.draw_rect(Rect2(-wb - 16, t + 32, wb * 2 + 34, 4), INK)
	else:
		var hood := -24.0 if L.car_id == "monster" else -14.0
		var cabin := PackedVector2Array([Vector2(-rw - 9, hood), Vector2(-rw - 3, t + 3), Vector2(rw + 1, t + 3), Vector2(rw + 14, hood)])
		_front.draw_colored_polygon(cabin, GLASS); _dot(_front, Vector2(2, t + 17), 8, Color("f0b48c"))
		var cap := PackedVector2Array(); for i in 13: cap.append(Vector2(2, t + 15) + Vector2.from_angle(PI + PI * i / 12) * 9)
		_front.draw_colored_polygon(cap, INK); cabin.append(cabin[0]); _front.draw_polyline(cabin, INK, 4, true)
		_rbox(_front, Rect2(-rw - 9, t - 2, rw * 2 + 17, 8), INK, 4, 0)
		_rbox(_front, Rect2(-wb - 13, hood - 3, wb * 2 + 28, 22 if L.car_id == "monster" else 19), color, 7); _rbox(_front, Rect2(wb + 4, hood + 1, 10, 8), PAPER, 3, 2)
		if L.car_id == "monster":
			for d in [-1, 1]: _front.draw_line(Vector2(d * (wb - 18), -3), Vector2(d * wb, 0), INK, 5)
	_front.draw_set_transform(Vector2.ZERO)
	for i in 2: _wheel(Vector2(S.px[i], S.py[i]), c.r, S.wheel[i])

func _wheel(p: Vector2, r: float, angle: float) -> void:
	_dot(_front, p, r, INK); _dot(_front, p, r * 0.5, PAPER)
	for i in 3:
		var d := Vector2.from_angle(angle + i * PI / 3) * r * 0.5
		_front.draw_line(p - d, p + d, INK, r * 0.16, true)
	if r > 24:
		for i in 12: var d := Vector2.from_angle(angle + i * PI / 6); _front.draw_line(p + d * (r - 3), p + d * (r + 2), INK, 5)
