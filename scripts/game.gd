extends Node
## The game itself: input, winning and crashing, saving, and moving between screens.
## toon.gd makes the cartoon shapes, lab.gd is the home screen, world.gd draws the levels, ui.gd has the menus.

var defs := Levels.all()
var ui := UI.new()
var sound := Sound.new()
var lab := Lab.new()                      ## the 3D home screen
var world := World.new()                  ## the 3D level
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
var _last_thud := 0.0; var _last_boing := 0.0
var bits: Array[Dictionary] = []
var dust: Array[Dictionary] = []
var keys := {gas = false, brake = false}
var touches := {}                         ## finger number -> "gas" or "brake"
const LEVELS_VERSION := 3                  ## goes up when the levels change so much that old times mean nothing
var save := {levels = LEVELS_VERSION, open = 1, best = {}, stars = {}, mute = false, car = "buggy", all_cars = false, loved = [], paint = {}}
var map := 0                              ## the map picked on the PICK A MAP screen
var shown_car := "buggy"; var _garage_back := "maps"; var _speed := 0.0
var stop := 0; var run_time := 0.0; var crashes := 0   ## the last checkpoint, the clock for the whole level, and crashes so far
var save_path := "user://save.json"
var _sun := DirectionalLight3D.new(); var _air := Environment.new()

func _ready() -> void:
	_air.background_mode = Environment.BG_COLOR; _air.background_color = Color("14142a"); _air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; _air.ambient_light_color = Color("aab4e8"); _air.ambient_light_energy = 0.75; _air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new(); we.environment = _air; add_child(we)
	_sun.rotation_degrees = Vector3(-52, -32, 0); _sun.light_energy = 1.0; _sun.light_color = Color("fff0dc"); _sun.shadow_enabled = true; _sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; _sun.shadow_blur = 0.6; add_child(_sun)
	add_child(world); add_child(lab)
	# the menu steps: main screen > map > car > level
	lab.start_pressed.connect(func(): ui.doors(show_screen.bind("maps"))); ui.map_picked.connect(func(m): ui.doors(func(): map = m; show_screen("garage")))
	ui.garage_left.connect(func(): ui.doors(show_screen.bind(_garage_back)))
	ui.car_shown.connect(func(id): shown_car = id; sound.play("click"); _fill_garage()); ui.car_loved.connect(love)
	ui.car_equipped.connect(func(id): if owns(id): equip(id); ui.doors(show_screen.bind("levels"), 0.15))
	ui.car_painted.connect(paint); ui.full_screen_pressed.connect(Screen.toggle); var look := Timer.new(); look.wait_time = 0.4; look.autostart = true; look.timeout.connect(func(): ui.set_full_screen(Screen.mode())); add_child(look)   # full screen can also end by itself, with Esc or a swipe
	lab.sound_toggled.connect(func(): ui.sound_toggled.emit()); lab.clank.connect(sound.play); ui.doors_shut.connect(sound.play.bind("clank"))
	add_child(sound); add_child(ui); load_save()
	ui.level_picked.connect(func(i): ui.doors(start.bind(i)))
	ui.resume_pressed.connect(show_screen.bind("play")); ui.restart_pressed.connect(restart); ui.back_pressed.connect(to_stop); ui.pause_pressed.connect(pause)
	ui.next_pressed.connect(func(): ui.doors(show_screen.bind("maps") if _map_end() else start.bind(n + 1))); ui.goto.connect(func(id): ui.doors(show_screen.bind(id)))
	ui.sound_toggled.connect(func(): save.mute = not save.mute; _apply_mute(); store())
	ui.unlock_pressed.connect(func(): save.open = defs.size(); save.all_cars = true; store(); show_screen("levels"))
	lab.repaint(); _apply_mute(); show_screen("home"); lab.enter(true)

# ---- saving ----
func load_save() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(save_path)) if FileAccess.file_exists(save_path) else null
	if not d is Dictionary: return
	save.open = clampi(int(d.get("open", 1)), 1, defs.size()); save.mute = bool(d.get("mute", false))
	for k in ["best", "stars"]:
		if d.get(k) is Dictionary:
			for i in d[k]: save[k][int(i)] = d[k][i]
	save.all_cars = bool(d.get("all_cars", false))
	if int(d.get("levels", 1)) == 2:  # from the levels with small jumps: only the best times start again
		save.best = {}
		if d.get("old_cars") is Array: save.old_cars = d.old_cars
	elif int(d.get("levels", 1)) < 2:  # from the 15 short levels: keep every car, but the new levels start fresh
		save.old_cars = Level.CARS.keys().filter(func(id): return save.stars.has(Level.CARS[id].win - 1)); save.stars = {}; save.best = {}
		save.open = defs.size() if int(d.get("open", 1)) >= 15 else 1
	elif d.get("old_cars") is Array: save.old_cars = d.old_cars
	save.car = str(d.get("car", "buggy"))
	save.loved = d.loved.filter(func(id): return Level.CARS.has(id)) if d.get("loved") is Array else []
	save.paint = {}; Toon.paints.clear()
	if d.get("paint") is Dictionary:
		for id in d.paint:
			if Level.CARS.has(id) and Color.html_is_valid(str(d.paint[id])): save.paint[id] = str(d.paint[id]); Toon.paints[id] = Color(save.paint[id])
	if not Level.CARS.has(save.car) or not owns(save.car): save.car = "buggy"
func store() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(save))
func _apply_mute() -> void: sound.muted = save.mute; ui.set_muted(save.mute); lab.set_muted(save.mute)
## Every map is open. Its first level is too, and each win opens the next one. (open = all of them means the testing button was used.)
func is_open(i: int) -> bool: return save.open >= defs.size() or i == 0 or defs[i].theme != defs[i - 1].theme or save.stars.has(i) or save.stars.has(i - 1)
func _map_end() -> bool: return n == defs.size() - 1 or defs[n].theme != defs[n + 1].theme
## Adds a car to your favourites, or takes it off again.
func love(id: String) -> void:
	if id in save.loved: save.loved.erase(id)
	else: save.loved.append(id); sound.play("flip")
	store(); _fill_garage()
## Paints a car. While a finger is still moving over the colours, done is false and nothing is saved yet.
func paint(id: String, color: Color, done: bool) -> void:
	if not owns(id): return
	if color.is_equal_approx(Toon.CAR_COLORS[id]): Toon.paints.erase(id); save.paint.erase(id)
	else: Toon.paints[id] = color; save.paint[id] = color.to_html(false)
	lab.repaint()
	if done: store()
## A car is yours once you have beaten its level.
func owns(id: String) -> bool: return Level.CARS[id].win == 0 or save.get("all_cars", false) or id in save.get("old_cars", []) or save.stars.has(Level.CARS[id].win - 1)
func equip(id: String) -> void:
	if not owns(id): return
	save.car = id; store(); sound.play("clank"); lab.poke(); _fill_garage()
func _fill_garage() -> void:
	if lab.car_id != shown_car or not owns(shown_car): lab.show_car(shown_car, owns(shown_car))
	ui.fill_garage(owns, save.get("car", "buggy"), shown_car, save.loved)
# ---- moving between screens ----
func show_screen(id: String) -> void:
	if id == "garage": _garage_back = "maps" if screen == "maps" else "levels"; shown_car = _prize if screen == "won" and _prize else save.get("car", "buggy")
	screen = id; release(); lab.garage = id == "garage"
	if id == "maps": ui.fill_maps(defs, save.stars)
	if id == "levels": ui.fill_levels(defs, map, is_open, save.stars, save.car)
	if id == "garage": _fill_garage()
	elif lab.car_id != save.get("car", "buggy"): lab.show_car(save.get("car", "buggy"), true)
	lab.visible = id in ["home", "maps", "levels", "garage"]; world.visible = not lab.visible
	_sun.directional_shadow_max_distance = 40.0 if lab.visible else 125.0
	if lab.visible: lab.enter(false)
	else: world.cam.current = true
	_far = -1.0
	if lab.visible or L == null: _light({sky = ["14142a"], sun = "fff0dc", sun_power = 1.0, shade = "aab4e8", shade_power = 0.75})
	ui.set_full_screen(Screen.mode()); ui.show_screen(id)
var _far := -1.0; var _high := 0.0
func _light(look: Dictionary) -> void:
	_air.background_color = Color(look.sky[0]); _air.ambient_light_color = Color(look.shade); _air.ambient_light_energy = look.shade_power; _sun.light_color = Color(look.sun); _sun.light_energy = look.sun_power
	if RenderingServer.get_current_rendering_method() == "gl_compatibility": _soften_sun()
## Browsers add the sunlight on top of an already finished picture, which comes out far too bright.
## This makes the sun just strong enough that shade + sun gives the same colour as on a PC or phone.
func _soften_sun() -> void:
	var s := _sun.light_color.srgb_to_linear() * _sun.light_energy; var a := _air.ambient_light_color.srgb_to_linear() * _air.ambient_light_energy; var c := Color()
	for i in 3: c[i] = pow(maxf(0, pow(a[i] + s[i], 1 / 2.2) - pow(a[i], 1 / 2.2)), 2.2)
	var top := maxf(maxf(c.r, c.g), maxf(c.b, 0.001)); _sun.light_energy = top; c = Color(c.r / top, c.g / top, c.b / top); _sun.light_color = c.linear_to_srgb()
func start(i: int) -> void:
	n = i; map = defs[i].theme; L = Level.new(defs[i], save.get("car", "buggy")); world.load_level(L); ui.start_level(i, L); restart(); world.play_intro()
## From the very start of the level.
func restart() -> void: stop = 0; run_time = 0; crashes = 0; to_stop()
## From the last checkpoint. The clock keeps running.
func to_stop() -> void:
	var held := touches.duplicate(); var k := keys.duplicate()
	begin(); show_screen("play")
	touches = held; keys = k
func begin() -> void:
	S = Sim.new(L, stop); world.stream(S.x, true); ui.set_progress(L, stop); bits.clear(); dust.clear(); dead_time = 0; shake = 0; leftover = 0; _speed = 0; cam = Vector2(S.x + 170, S.y - 80)
func pause() -> void:
	if screen == "play": show_screen("paused")
func release() -> void: touches.clear(); keys.gas = false; keys.brake = false

var _prize := ""  ## the car you just won
func _win() -> void:
	_prize = ""
	for id in Level.CARS: if Level.CARS[id].win == n + 1 and not owns(id): _prize = id
	var old: float = save.best.get(n, INF); var stars := 3 if run_time <= L.par * 1.35 else 2 if run_time <= L.par * 2 else 1
	save.best[n] = minf(old, run_time); save.stars[n] = maxi(stars, int(save.stars.get(n, 0))); store()
	var info := "%s, %s" % [UI.clock(run_time), "new best" if run_time < old else "best " + UI.clock(old)]
	info += ".  Crashes: %d" % crashes if crashes else ".  No crashes!"
	if stars < 3: info += "\nThree stars: %s" % UI.clock(L.par * 1.35)
	var last := _map_end()
	ui.show_win("You beat it all!" if last and save.stars.size() == defs.size() else "Map complete!" if last else "Made it!", stars, info, last, Level.CARS[_prize].name if _prize else ""); sound.play("win"); show_screen("won")

## A heavy landing: thump, dust from under the wheels, and a small jolt of the camera.
func _thud(hit: float) -> void:
	if clock - _last_thud < 0.18: return
	_last_thud = clock; shake = maxf(shake, minf(hit / 32, 9)); sound.play("thud")
	for i in 5 + int(minf(hit / 40, 8)):
		var k := i % 2; dust.append({p = Vector2(S.px[k], S.py[k] + L.car.r * 0.8), v = Vector2(randf_range(-150, 150), -randf() * 70), life = 0.5, z = randf_range(-1.5, 1.6)})

## Into the pool, or into the lava.
func _splash() -> void:
	sound.play("splash"); var drops: Array = [Color("ff8a24"), Color("ffd75a"), Color("e8450f")] if L.theme == 2 else [Color("8fe0fb"), Color("ffffff"), Color("4fc3f2")]
	for i in 40: dust.append({p = Vector2(S.x + randf_range(-40, 40), S.y), v = Vector2(randf_range(-190, 190), -160 - randf() * 420), life = 0.4 + randf() * 0.7, z = randf_range(-2, 2.2), c = drops[i % 3], g = 900.0})

func _wreck() -> void:
	dead_time = 0.001; shake = 16; crashes += 1; sound.play("crash"); ui.shout(Maps.FALL_WORDS[L.theme] if S.dead == "fall" else ["Wrecked!", "Ouch!", "Crunch!"].pick_random())
	for i in 34:
		var is_wheel := i < 2; var c := L.car
		bits.append({wheel = is_wheel, p = Vector2(S.px[i], S.py[i]) if is_wheel else Vector2(S.x + randf_range(-0.8, 0.8) * c.wb, S.y - randf() * c.h),
			v = Vector2(S.mvx * 0.5 + randf_range(-260, 260), -120 - randf() * 430), a = S.a, w = randf_range(-8, 8), r = c.r * 0.7 if is_wheel else randf_range(4, 10), z = randf_range(-1.6, 1.4), c = Toon.TYRE if is_wheel else [Toon.paint_of(L.car_id), Toon.paint_of(L.car_id), Toon.STEEL, Toon.HUB].pick_random()})

# ---- input: each half of the screen is a pedal, and several fingers work at once ----
func _input(e: InputEvent) -> void:
	if ui.busy: return
	if screen in ["home", "garage"] and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		if not (e is InputEventScreenTouch and e.pressed and ui.covers(e.position)): lab.touch(e)
		return
	if e is InputEventScreenTouch:
		var view := get_viewport().get_visible_rect().size
		var icon = ui.icon_at(e.position) if e.pressed and screen == "play" else null
		if icon: icon.emit(); get_viewport().set_input_as_handled()
		elif e.pressed and screen == "play" and e.position.y > view.y * 0.2: touches[e.index] = "gas" if e.position.x > view.x / 2 else "brake"
		elif not e.pressed: touches.erase(e.index)
	elif e is InputEventKey and not e.echo:
		match e.keycode:
			KEY_RIGHT, KEY_D: keys.gas = e.pressed and screen == "play"
			KEY_LEFT, KEY_A: keys.brake = e.pressed and screen == "play"
			KEY_ESCAPE, KEY_P: if e.pressed: _back_pressed(false)
			KEY_F: if e.pressed: Screen.toggle()
			KEY_R: if e.pressed and screen in ["play", "paused"]: to_stop()
			KEY_ENTER, KEY_SPACE:
				if e.pressed: match screen:
					"home": lab.use("start")
					"paused": show_screen("play")
					"won": ui.next_pressed.emit()
func _back_pressed(can_quit: bool) -> void:
	if ui.busy: return
	match screen:
		"play": pause()
		"paused": show_screen("play")
		"home": if can_quit: get_tree().quit()
		"garage": ui.garage_left.emit()
		"levels": ui.doors(show_screen.bind("maps"))
		_: ui.doors(show_screen.bind("home"))
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: _back_pressed(true)
	elif what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and is_node_ready(): pause()

# ---- every frame ----
func _process(delta: float) -> void:
	delta = minf(delta, 0.05); clock += delta
	var held := touches.values(); var gas: bool = keys.gas or "gas" in held; var brake: bool = keys.brake or "brake" in held
	if screen == "play" and not ui.busy: _drive(delta, -1 if brake else 1 if gas else 0)
	if screen == "play":
		ui.set_time(run_time, S.x); var now := 0.0 if S.dead else Vector2(S.mvx, S.mvy).length() if S.ground > 0 else absf(S.mvx)
		_speed = lerpf(_speed, now * Level.KMH, 1 - exp(-delta * 14)); ui.set_speed(_speed, Level.kmh(L.car_id))
	sound.engine(screen == "play" and S.dead == "", Vector2(S.mvx, S.mvy).length() if S else 0.0, gas or brake, delta)
	if lab.visible or L == null: return
	# each map has its own light, and on long levels it gets dark on the way
	var far := clampf(cam.x / L.finish_x, 0, 1)
	if absf(far - _far) > 0.004: _far = far; var look := Maps.light(L, far); _light(look); world.set_sky(look.sky)
	var view := get_viewport().get_visible_rect().size
	var high := clampf((L.road_y(S.x) - S.y - 90) / 260, 0, 1) if S.dead == "" else _high   # the camera backs away during big jumps
	_high += (high - _high) * (1 - exp(-delta * 3.2))
	zoom = clampf(minf(view.y / 560, view.x / 680) * (0.92 if L.car.wb > 60 else 1.0), 0.5, 1.7) * lerpf(1, 0.7, _high)
	world.pedals_to(gas, brake, delta, ui.margins()); world.sync(S, cam, zoom, shake, bits, dust, clock, stop)

func _drive(delta: float, gas: int) -> void:
	leftover += delta; run_time += delta
	while leftover >= Sim.DT:
		leftover -= Sim.DT
		if S.dead != "" or S.win: continue
		var before := S.flips; var fall := S.mvy
		S.step(gas)
		if fall - S.mvy > 70: _thud(fall - S.mvy)
		if S.flips > before: ui.shout("Backflip!" if S.flip_dir < 0 else "Front flip!"); sound.play("flip")
		if S.bounced and S.t - _last_boing > 0.2: _last_boing = S.t; sound.play("boing"); shake = maxf(shake, 3)
		if S.dead == "fall" and L.theme >= 2: _splash()
		if S.dead == "" and stop < L.stops.size() - 1 and S.x > L.stops[stop + 1].x: stop += 1; ui.set_progress(L, stop); ui.shout("Checkpoint!"); sound.play("flip")
		if S.dead != "": _wreck()
		elif S.win: _win(); return
	if S.dead == "" and S.ground > 0 and gas and randf() < 0.5:
		dust.append({p = Vector2(S.px[0], S.py[0] + L.car.r), v = Vector2(-gas * 60 - randf() * 60, -randf() * 50), life = 0.5, z = randf_range(-1.5, 1.5)})
	for d in dust: d.v.y += d.get("g", 0.0) * delta; d.p += d.v * delta; d.life -= delta
	dust = dust.filter(func(d): return d.life > 0)
	for b in bits:
		var floor_y: float = _floor_at(b.p) - b.r
		b.v.y += L.gravity * delta; b.p += b.v * delta; b.a += b.w * delta
		if b.p.y > floor_y: b.p.y = floor_y; b.v *= Vector2(0.75, -0.45); b.w *= 0.6
	shake = maxf(0, shake - delta * 34)
	if dead_time > 0:
		dead_time += delta
		if dead_time > 1.35: to_stop(); return
	var k := 1 - exp(-delta * 6)
	cam.x += (S.x + 170 + S.mvx * 0.18 - cam.x) * k; cam.y += (minf(S.y, L.low(S.x) + 90) - 80 + _high * 90 - cam.y) * k * 0.8

func _floor_at(p: Vector2) -> float:
	var best := 1e9
	for s: Level.Seg in L.grid.get(floori(p.x / 150), []):
		if s.x2 - s.x1 < 1 or p.x < s.x1 or p.x > s.x2: continue
		var y := s.y1 + (s.y2 - s.y1) * (p.x - s.x1) / (s.x2 - s.x1)
		if y > p.y - 25: best = minf(best, y)
	return best
