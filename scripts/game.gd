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
const LEVELS_VERSION := 9                  ## goes up when the levels change so much that old times mean nothing
var save := {levels = LEVELS_VERSION, open = 1, best = {}, stars = {}, mute = false, car = "buggy", all_cars = false, loved = [], paint = {}, cars = [], skins = [], skin = {}, crates = 0, early = 0, tutorial = false, coins = 0, upgrades = {}}
var coach: Coach   ## only there during the tutorial
const OLD_WIN := {"sedan": 1, "classic": 3, "bike": 5, "bus": 7, "monster": 10, "super": 13}   ## before crates, beating these levels gave a car (counted from 0)
var map := 0                              ## the map picked on the PICK A MAP screen
var shown_car := "buggy"; var _garage_back := "maps"; var _speed := 0.0
var flips := 0; var big := 0; var clean := true   ## flips landed in this run, and whether it still counts for a crate
var stop := 0; var run_time := 0.0; var crashes := 0   ## the last checkpoint, the clock for the whole level, and crashes so far
var save_path := "user://save.json"
var _sun := DirectionalLight3D.new(); var _air := Environment.new()

func _ready() -> void:
	_air.background_mode = Environment.BG_COLOR; _air.background_color = Color("14142a"); _air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; _air.ambient_light_color = Color("aab4e8"); _air.ambient_light_energy = 0.75; _air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new(); we.environment = _air; add_child(we)
	_sun.rotation_degrees = Vector3(-52, -32, 0); _sun.light_energy = 1.0; _sun.light_color = Color("fff0dc"); _sun.shadow_enabled = true; _sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; _sun.shadow_blur = 0.6; add_child(_sun)
	add_child(world); add_child(lab)
	# the menu steps: main screen > map > car > level
	lab.start_pressed.connect(func(): ui.doors(show_screen.bind("maps") if save.tutorial else start_tutorial)); ui.tutorial_pressed.connect(func(): ui.doors(start_tutorial)); ui.map_picked.connect(func(m): ui.doors(func(): map = m; show_screen("garage")))
	ui.garage_left.connect(func(): ui.doors(show_screen.bind(_garage_back)))
	ui.car_shown.connect(func(id): shown_car = id; sound.play("click"); _fill_garage()); ui.car_loved.connect(love)
	ui.car_equipped.connect(func(id): if owns(id): equip(id); ui.doors(show_screen.bind("levels"), 0.15))
	ui.upgrade_pressed.connect(upgrade); ui.skin_picked.connect(wear); ui.crate_pressed.connect(func(): open_crate()); ui.prize_pressed.connect(_use_prize); lab.crate_tapped.connect(func(): open_crate()); lab.crate_burst.connect(_show_prize); ui.crate_left.connect(func(): ui.doors(show_screen.bind(_crate_back)))
	ui.car_painted.connect(paint); ui.full_screen_pressed.connect(Screen.toggle); var look := Timer.new(); look.wait_time = 0.4; look.autostart = true; look.timeout.connect(func(): ui.set_full_screen(Screen.mode())); add_child(look)   # full screen can also end by itself, with Esc or a swipe
	lab.sound_toggled.connect(func(): ui.sound_toggled.emit()); lab.clank.connect(sound.play); ui.doors_shut.connect(sound.play.bind("clank"))
	add_child(sound); add_child(ui); load_save()
	ui.level_picked.connect(func(i): ui.doors(start.bind(i)))
	ui.resume_pressed.connect(show_screen.bind("play")); ui.restart_pressed.connect(restart); ui.back_pressed.connect(go_back); ui.pause_pressed.connect(pause); ui.nitro_pressed.connect(fire_nitro)
	ui.next_pressed.connect(func(): ui.doors(show_screen.bind("maps") if _map_end() else start.bind(n + 1))); ui.goto.connect(func(id): ui.doors(show_screen.bind(id)))
	ui.sound_toggled.connect(func(): save.mute = not save.mute; _apply_mute(); store())
	ui.unlock_pressed.connect(func(): save.open = defs.size(); save.all_cars = true; save.skins = Prizes.SKINS.keys(); save.coins = maxi(save.coins, 5000); store(); show_screen("levels"))
	lab.repaint(); _apply_mute(); show_screen("home"); lab.enter(true)

# ---- saving ----
func load_save() -> void:
	save.skin = save.get("skin", {}); Toon.skins = save.skin
	var d = JSON.parse_string(FileAccess.get_file_as_string(save_path)) if FileAccess.file_exists(save_path) else null
	if not d is Dictionary: return
	save.open = clampi(int(d.get("open", 1)), 1, defs.size()); save.mute = bool(d.get("mute", false))
	for k in ["best", "stars"]:
		if d.get(k) is Dictionary:
			for i in d[k]: save[k][int(i)] = d[k][i]
	save.all_cars = bool(d.get("all_cars", false)); save.tutorial = bool(d.get("tutorial", false))
	save.cars = d.cars.filter(func(id): return Level.CARS.has(id)) if d.get("cars") is Array else []
	save.skins = d.skins.filter(func(id): return Prizes.SKINS.has(id)) if d.get("skins") is Array else []
	save.crates = maxi(0, int(d.get("crates", 0))); save.early = maxi(0, int(d.get("early", 0)))
	var version := int(d.get("levels", 1))
	if version < 5: save.best = {}   # trick pads were added all through the levels, so times start again
	if version < 4:  # from before crates: keep every car and star, but the levels have a new ending, so times start again
		for id in OLD_WIN: if save.stars.has(OLD_WIN[id]) or (d.get("old_cars") is Array and id in d.old_cars): save.cars.append(id)
		if version < 2: save.stars = {}   # the 15 short levels were different ones
		var moved := {}   # every map got a new starter level in front, so the old levels moved up
		for i: int in save.stars: moved[i + i / 4 + 1] = save.stars[i]
		save.stars = moved
		for m in Maps.NAMES.size(): if range(m * 5 + 1, m * 5 + 5).all(func(i): return save.stars.has(i)): save.stars[m * 5] = 1   # a finished map stays finished
		save.best = {}; save.all_cars = false; save.open = 1   # the testing button would leave nothing to unlock
	if version < 6:  # 5 levels on a map became 8. The old ones moved along, and a finished map stays finished
		var place := [0, 1, 3, 5, 7]
		for k in ["best", "stars"]:
			var moved := {}
			for i: int in save[k]: if i < 20: moved[i / 5 * 8 + place[i % 5]] = save[k][i]
			save[k] = moved
		for m in Maps.NAMES.size(): if place.all(func(i): return save.stars.has(m * 8 + i)): for i in [2, 4, 6]: save.stars[m * 8 + i] = 1
		if version > 3 and save.open >= 20: save.open = defs.size()
	if version < 9:  # 8 levels on a map became 14. The old ones moved along, and a finished map stays finished
		var place := [0, 1, 3, 5, 7, 9, 10, 13]
		for k in ["best", "stars"]:
			var moved := {}
			for i: int in save[k]: if i < 32: moved[i / 8 * 14 + place[i % 8]] = save[k][i]
			save[k] = moved
		for m in Maps.NAMES.size(): if place.all(func(p): return save.stars.has(m * 14 + p)): for p in [2, 4, 6, 8, 11, 12]: save.stars[m * 14 + p] = 1
		if save.open >= 32: save.open = defs.size()
	if version < 4: for m in Maps.NAMES.size(): if map_done(m) and not owns(map_car(m)): save.cars.append(map_car(m))
	if version < 8: save.best = {}   # every level got two or more underground roads and is longer now. The stars stay
	save.upgrades = {}
	if d.get("upgrades") is Dictionary: for id in d.upgrades: if Level.CARS.has(id): save.upgrades[id] = clampi(int(d.upgrades[id]), 0, Level.UPGRADES)
	if d.has("coins"): save.coins = maxi(0, int(d.coins))
	else:   # from before coins: you still get paid for every level you finished
		save.coins = 0
		for i: int in save.stars: save.coins += Prizes.win_coins(place_of(i), true)
	save.levels = LEVELS_VERSION; save.car = str(d.get("car", "buggy"))
	save.loved = d.loved.filter(func(id): return Level.CARS.has(id)) if d.get("loved") is Array else []
	save.paint = {}; Toon.paints.clear()
	if d.get("paint") is Dictionary:
		for id in d.paint:
			if Level.CARS.has(id) and Color.html_is_valid(str(d.paint[id])): save.paint[id] = str(d.paint[id]); Toon.paints[id] = Color(save.paint[id])
	if not Level.CARS.has(save.car) or not owns(save.car): save.car = "buggy"
	save.skin = {}; Toon.skins = save.skin
	if d.get("skin") is Dictionary:
		for id in d.skin: if Level.CARS.has(id) and d.skin[id] in save.skins: save.skin[id] = d.skin[id]
func store() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(save))
func _apply_mute() -> void: sound.muted = save.mute; ui.set_muted(save.mute); lab.set_muted(save.mute)
## In an open map the first level is open, and each win opens the next one. (open = all of them means the testing button was used.)
func is_open(i: int) -> bool: return save.open >= defs.size() or (map_open(defs[i].theme) and (i == 0 or defs[i].theme != defs[i - 1].theme or save.stars.has(i) or save.stars.has(i - 1)))
func levels_of(m: int) -> Array: return range(defs.size()).filter(func(i): return defs[i].theme == m)
## Is this the first level of its map (0), the second (1) ...?
func place_of(i: int) -> int: return levels_of(defs[i].theme).find(i)
func map_done(m: int) -> bool: return levels_of(m).all(func(i): return save.stars.has(i))
## A map opens when the one before it is finished. A map you already played stays open.
func map_open(m: int) -> bool: return save.open >= defs.size() or m == 0 or map_done(m - 1) or levels_of(m).any(func(i): return save.stars.has(i))
func map_car(m: int) -> String: return Level.CARS.keys().filter(func(id): return Level.CARS[id].map == m + 1)[0]
func _map_end() -> bool: return n == defs.size() - 1 or defs[n].theme != defs[n + 1].theme
## Adds a car to your favourites, or takes it off again.
func love(id: String) -> void:
	if id in save.loved: save.loved.erase(id)
	else: save.loved.append(id); sound.play("flip")
	store(); _fill_garage()
## Paints a car. While a finger is still moving over the colours, done is false and nothing is saved yet.
func paint(id: String, color: Color, done: bool) -> void:
	if not owns(id): return
	save.skin.erase(id)   # fresh paint goes over a skin
	if color.is_equal_approx(Toon.CAR_COLORS[id]): Toon.paints.erase(id); save.paint.erase(id)
	else: Toon.paints[id] = color; save.paint[id] = color.to_html(false)
	lab.repaint()
	if done: store()
## Puts a skin on a car, or takes it off ("").
func wear(id: String, skin: String) -> void:
	if not owns(id) or (skin and not skin in save.skins): return
	if skin: save.skin[id] = skin
	else: save.skin.erase(id)
	store(); sound.play("clank"); lab.poke()
	if screen == "garage": lab.repaint(); _fill_garage()
## Cars come from finishing a map, or out of a crate.
func owns(id: String) -> bool: return Level.CARS[id].map == 0 or save.get("all_cars", false) or id in save.get("cars", [])
func equip(id: String) -> void:
	if not owns(id): return
	save.car = id; store(); sound.play("clank"); lab.poke(); _fill_garage()
## Buys one more speed upgrade for a car.
func upgrade(id: String) -> void:
	var have := ups(id)
	if not owns(id) or have >= Level.UPGRADES or save.coins < Prizes.PRICES[have]: return
	save.coins -= Prizes.PRICES[have]; save.upgrades[id] = have + 1; store(); sound.play("big"); lab.poke(); _fill_garage()
func ups(id: String) -> int: return save.upgrades.get(id, 0)
func _fill_garage() -> void:
	if lab.car_id != shown_car or not owns(shown_car): lab.show_car(shown_car, owns(shown_car))
	ui.fill_garage(owns, save.get("car", "buggy"), shown_car, save.loved, save.skins, ups, save.coins)

# ---- crates ----
var _crate_back := "maps"; var _got := ""; var _got_new := false; var _got_coins := 0; var _opening := false
## Takes one crate and decides what is in it. It is saved at once, so closing the game half way loses nothing.
func open_crate(luck := randf()) -> void:
	if screen != "crate" or _opening or not lab.has_crate() or save.crates < 1: return
	_opening = true; save.crates -= 1; _got = Prizes.roll(luck); _got_new = true
	if _got == "car":
		var left: Array = Level.CARS.keys().filter(func(id): return not owns(id) and id != "super")   # the Super Car is only for finishing the last map
		_got_new = not left.is_empty(); _got = left.pick_random() if left else ""
		if _got: save.cars.append(_got)
	elif _got in save.skins: _got_new = false
	else: save.skins.append(_got)
	_got_coins = Prizes.crate_coins(_got_new); save.coins += _got_coins   # coins are in every crate
	store(); ui.fill_crate(save.crates + 1, true); lab.open_crate()
func _show_prize() -> void:
	_opening = false; sound.play("crash"); sound.play("win" if _got_new else "clank"); var skin := Prizes.SKINS.has(_got); var mine: String = save.get("car", "buggy")
	if skin: lab.show_car(mine, true, _got)
	elif _got: lab.show_car(_got, true)
	else: lab.show_car(mine, true)
	ui.show_prize(_got, _got_new, mine, save.crates, _got_coins); ui.set_coins(save.coins)
func _use_prize() -> void:
	if Prizes.SKINS.has(_got): wear(save.get("car", "buggy"), _got)
	elif _got: equip(_got)
	sound.play("clank"); ui.prize_used()
# ---- moving between screens ----
func show_screen(id: String) -> void:
	if not save.get("tutorial", false) and id in ["maps", "levels", "garage", "crate"]: id = "home"   # first the tutorial, then the rest
	if coach and id == "levels": id = "maps"
	if not id in ["play", "paused", "ready"]: coach = null
	if id == "garage": _garage_back = "maps" if screen == "maps" else "levels"; shown_car = _prize if screen == "won" and _prize else save.get("car", "buggy")
	if id == "crate": if screen != "crate": _crate_back = "won" if screen == "won" else "maps"   # the next crate goes back to the same place
	screen = id; release(); ui.set_coins(save.coins); lab.garage = id in ["garage", "crate"]
	if id == "maps": ui.fill_maps(defs, save.stars, map_open, save.crates)
	if id == "levels": ui.fill_levels(defs, map, is_open, save.stars, save.car, save.early < Prizes.EARLY_CRATES)
	if id == "won": ui.set_won_prizes(save.crates, Level.CARS[_prize].name if _prize else "")
	if id == "garage": lab.show_car(shown_car, owns(shown_car)); _fill_garage()
	else: lab.show_car(save.get("car", "buggy"), true)
	if id == "crate": lab.show_crate(); ui.fill_crate(save.crates, false)
	lab.visible = id in ["home", "maps", "levels", "garage", "crate"]; world.visible = not lab.visible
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
## Everybody plays this once. After that it is a button on the map screen.
func start_tutorial() -> void:
	n = -1; map = 0; coach = Coach.new(); L = Level.new(Levels.tutorial(), "buggy"); world.load_level(L); ui.start_level(-1, L, save.tutorial); restart(); world.play_intro()
func _tutorial_done() -> void:
	save.tutorial = true; store(); ui.set_coach("", ""); sound.play("win"); show_screen("ready")
func start(i: int) -> void:
	coach = null; n = i; map = defs[i].theme; L = Level.new(defs[i], save.car, ups(save.car)); world.load_level(L); ui.start_level(i, L); restart(); world.play_intro()
## From the very start of the level.
func restart() -> void:
	_flag_fuel = null; _flag_charge = 0.0; _told_nitro = false; stop = 0; run_time = 0; crashes = 0; flips = 0; big = 0; clean = true; _paid = {}; _earned = 0
	if coach: coach = Coach.new()
	to_stop()
var _paid := {}; var _earned := 0; var _pad := -1   ## what each gold pad has paid in this run, all coins of this run, and the pad you are flying from
## Coins for a flip. A pad pays only once in a run, so going back to the flag over and over does not make you rich. A bigger flip on the same pad pays the difference.
func _pay_flip(turns: int, from_pad: bool) -> void:
	if coach: return
	var spot := _pad if from_pad else -1 - stop; var pay: int = Prizes.flip_coins(turns) - _paid.get(spot, 0)
	if pay <= 0: return
	_paid[spot] = Prizes.flip_coins(turns); _earned += pay; save.coins += pay; store(); ui.set_coins(save.coins, pay)
## The corner button. On the last level of a map, going back to a flag costs the crate. At the start line it simply begins again.
func go_back() -> void:
	if stop == 0: restart(); return
	clean = false; to_stop()
## From the last checkpoint. The clock keeps running.
func to_stop() -> void:
	var held := touches.duplicate(); var k := keys.duplicate()
	begin(); show_screen("play")
	touches = held; keys = k
var _flag_charge := 0.0; var _told_nitro := false   ## what was in the rocket at the last flag
var fuel: Fuel; var _flag_fuel: Fuel; var _empty := 0.0   ## petrol now, petrol when you reached the last flag, and seconds with an empty tank
var _fork_said := {}   ## what the big words already said about each fork: 1 = choose, 2 = in the cave
func begin() -> void:
	_fork_said = {}
	fuel = Fuel.new(L, _flag_fuel); _empty = 0; world.taken = fuel.taken; ui.set_fuel(fuel.left)
	S = Sim.new(L, stop); S.charge = _flag_charge; ui.set_nitro(S.charge, false); world.stream(S.x, true); ui.set_progress(L, stop); bits.clear(); dust.clear(); dead_time = 0; shake = 0; leftover = 0; _speed = 0; cam = Vector2(S.x + 170, S.y - 80)
## SPACE or the NITRO button.
func fire_nitro() -> void:
	if screen == "play" and S.fire(): sound.play("whoosh"); ui.shout("NITRO!"); shake = maxf(shake, 7)
func pause() -> void:
	if screen == "play": show_screen("paused")
func release() -> void: touches.clear(); keys.gas = false; keys.brake = false

var _prize := ""  ## the car you just won
func _win() -> void:
	if coach: _tutorial_done(); return
	_prize = ""; var had := map_done(map); var pay := Prizes.win_coins(place_of(n), not save.stars.has(n)); save.coins += pay; _earned += pay
	var old: float = save.best.get(n, INF); var crate_time := Prizes.limit(L.par); var stars := 3 if run_time <= crate_time else 2 if run_time <= L.par * 2 else 1
	save.best[n] = minf(old, run_time); save.stars[n] = maxi(stars, int(save.stars.get(n, 0)))
	if map_done(map) and not had:  # a whole map finished: its car, or another one if a crate already gave you that
		var left: Array = Level.CARS.keys().filter(func(id): return not owns(id) and (id != "super" or map_car(map) == "super")); _prize = map_car(map) if not owns(map_car(map)) else left[0] if left else ""
		if _prize: save.cars.append(_prize)
	var early := n < Prizes.EARLY_LEVELS; var room: bool = not early or save.early < Prizes.EARLY_CRATES; var strict := strict_level(); var won_crate := room and (clean or not strict) and flips >= Prizes.FLIPS and run_time <= crate_time
	if won_crate: save.crates += 1; save.early += int(early)
	store()
	var info := "%s, %s" % [UI.clock(run_time), "new best" if run_time < old else "best " + UI.clock(old)]
	info += ".  Crashes: %d" % crashes if crashes else ".  No crashes!"
	if big > 1: info += "%s  Best trick: %s" % ["." if crashes else "", flip_name(big, 1).to_lower()]
	if won_crate: info += "\nChallenge complete! You won a crate."
	elif not room: info += "\nYou have both crates from levels 1 and 2."
	else: info += "\nFor a crate: under %s, %s%d flips (you did %d)" % [UI.clock(crate_time), "no crashes, " if strict else "", Prizes.FLIPS, flips]
	var last := _map_end()
	ui.show_win("You beat it all!" if last and save.stars.size() == defs.size() else "Map complete!" if last else "Made it!", stars, info, last, _earned); sound.play("win"); show_screen("won")

## What a trick is called when it lands.
static func flip_name(count: int, dir: float) -> String:
	return ["", "Backflip" if dir < 0 else "Front flip", "Double flip", "Triple flip", "Quadruple flip", "Quintuple flip"][count] if count < 6 else "%d flips" % count
## Only the last level of each map asks for a run without crashes.
func strict_level() -> bool: return n >= 0 and n == levels_of(map)[-1]
## The tank is empty and the car has stopped: this run is over, from the very start.
func _run_dry() -> void:
	release(); sound.play("clank"); ui.show_empty(run_time); show_screen("empty")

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
	dead_time = 0.001; shake = 16; crashes += 1; clean = false; sound.play("crash"); ui.shout(Maps.FALL_WORDS[L.theme] if S.dead == "fall" else ["Wrecked!", "Ouch!", "Crunch!"].pick_random())
	for i in 34:
		var is_wheel := i < 2; var c := L.car
		bits.append({wheel = is_wheel, p = Vector2(S.px[i], S.py[i]) if is_wheel else Vector2(S.x + randf_range(-0.8, 0.8) * c.wb, S.y - randf() * c.h),
			v = Vector2(S.mvx * 0.5 + randf_range(-260, 260), -120 - randf() * 430), a = S.a, w = randf_range(-8, 8), r = c.r * 0.7 if is_wheel else randf_range(4, 10), z = randf_range(-1.6, 1.4), c = Toon.TYRE if is_wheel else (Toon.bits_of(L.car_id) + [Toon.STEEL, Toon.HUB]).pick_random()})

# ---- input: each half of the screen is a pedal, and several fingers work at once ----
func _input(e: InputEvent) -> void:
	if ui.busy: return
	if screen in ["home", "garage", "crate"] and (e is InputEventScreenTouch or e is InputEventScreenDrag):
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
			KEY_R: if e.pressed and screen in ["play", "paused"]: go_back()
			KEY_ENTER, KEY_SPACE:
				if e.pressed: match screen:
					"play": if e.keycode == KEY_SPACE: fire_nitro(); get_viewport().set_input_as_handled()
					"home": lab.use("start")
					"paused": show_screen("play")
					"won": ui.next_pressed.emit()
					"empty": restart()
					"ready": ui.goto.emit("maps")
func _back_pressed(can_quit: bool) -> void:
	if ui.busy: return
	match screen:
		"play": pause()
		"paused": show_screen("play")
		"home": if can_quit: get_tree().quit()
		"garage": ui.garage_left.emit()
		"crate": if not _opening: ui.crate_left.emit()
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
		if coach: coach.watch(self, delta, brake); ui.set_coach(coach.text, coach.point)
		ui.set_nitro(S.charge, S.nitro > 0)
		if S.charge >= 1 and not _told_nitro and not coach: _told_nitro = true; ui.shout("Tap NITRO!" if DisplayServer.is_touchscreen_available() else "Press SPACE!")
		ui.set_fuel(fuel.left); ui.set_time(run_time, S.x); _show_challenge(); var now := 0.0 if S.dead else Vector2(S.mvx, S.mvy).length() if S.ground > 0 else absf(S.mvx)
		_speed = lerpf(_speed, now * Level.KMH, 1 - exp(-delta * 14)); ui.set_speed(_speed, Level.kmh(L.car_id, ups(L.car_id) if not coach else 0))
	sound.engine(screen == "play" and S.dead == "", Vector2(S.mvx, S.mvy).length() if S else 0.0, (gas and fuel != null and fuel.left > 0) or brake, delta)
	if lab.visible or L == null: return
	# each map has its own light, and on long levels it gets dark on the way
	var far := clampf(cam.x / L.finish_x, 0, 1)
	if absf(far - _far) > 0.004: _far = far; var look := Maps.light(L, far); _light(look); world.set_sky(look.sky)
	var view := get_viewport().get_visible_rect().size
	var high := clampf((L.road_y(S.x) - S.y - 90) / 260, 0, 1) if S.dead == "" else _high   # the camera backs away during big jumps
	_high += (high - _high) * (1 - exp(-delta * 3.2))
	zoom = clampf(minf(view.y / 560, view.x / 680) * (0.92 if L.car.wb > 60 else 1.0), 0.5, 1.7) * lerpf(1, 0.7, _high)
	world.pedals_to(gas, brake, delta, ui.margins()); world.sync(S, cam, zoom, shake, bits, dust, clock, stop)

## The small crate sign in the corner while you drive.
func _show_challenge() -> void:
	if coach: ui.set_challenge("", true); return
	var limit := Prizes.limit(L.par)
	if n < Prizes.EARLY_LEVELS and save.early >= Prizes.EARLY_CRATES: ui.set_challenge("", true)
	elif not clean and strict_level(): ui.set_challenge("No crate: crashed" if crashes else "No crate: went back", false)
	elif run_time > limit: ui.set_challenge("No crate: too slow", false)
	else: ui.set_challenge("Under %s, %sflips %d/%d" % [UI.clock(limit), "no crashes, " if strict_level() else "", mini(flips, Prizes.FLIPS), Prizes.FLIPS], true)

func _drive(delta: float, gas: int) -> void:
	leftover += delta; run_time += delta; if coach: gas = coach.pedal(gas)
	while leftover >= Sim.DT:
		leftover -= Sim.DT
		if S.dead != "" or S.win: continue
		var before := S.flips; var fall := S.mvy; var was := S.trick; var turned := absf(S.spin); var count := S.turns()
		var had := fuel.left; S.step(fuel.use(S, gas))
		if fuel.got: sound.play("flip"); ui.fuel_pop(); for i in 10: dust.append({p = Vector2(S.x, S.y - 20), v = Vector2(randf_range(-190, 190), randf_range(-240, 40)), life = 0.4, z = randf_range(-1, 2), c = Toon.AMBER if i % 2 else Toon.RED})
		if fuel.left < Fuel.LOW and had >= Fuel.LOW: ui.shout("Low petrol!"); sound.play("clank")
		if fuel.left <= 0:   # rolling on without gas. A can or the finish line can still save you
			if had > 0: ui.shout("Empty!")
			_empty += Sim.DT
			if S.dead == "" and not S.win and ((S.ground > 0 and absf(S.mvx) < 15 and _empty > 0.7) or _empty > 5): _run_dry(); return
		else: _empty = 0
		for i in L.forks.size():
			var f: Dictionary = L.forks[i]
			if _fork_said.get(i, 0) == 0 and S.x > f.sign - 60 and S.x < f.x0: _fork_said[i] = 1; ui.shout("Over or under?")
			elif _fork_said.get(i, 0) < 2 and S.x > f.x0 + 300 and S.x < f.x1 - 300 and S.y > L.road_y(S.x) + 90: _fork_said[i] = 2; ui.shout("Underground!")
		if S.trick and not was:
			_pad = 0
			for i in L.tricks.size(): if absf(L.tricks[i].x - S.x) < absf(L.tricks[_pad].x - S.x): _pad = i
			if flips < Prizes.FLIPS: ui.shout("Hold gas!")
		if S.trick and gas and turned < 3.6 and absf(S.spin) >= 3.6 and flips < Prizes.FLIPS: ui.shout("Let go!")
		if fall - S.mvy > 70: _thud(fall - S.mvy)
		if S.flips > before: flips += S.flips - before; big = maxi(big, S.flips - before); ui.shout(flip_name(S.flips - before, S.flip_dir) + "!"); sound.play("big" if S.flips - before > 2 else "flip"); _pay_flip(S.flips - before, was)
		elif S.wild and S.dead == "": ui.shout("Too fast!")
		elif S.trick and S.turns() > maxi(count, 1): ui.shout("x%d" % S.turns())   # counts along while you keep spinning
		if S.bounced and S.t - _last_boing > 0.2: _last_boing = S.t; sound.play("boing"); shake = maxf(shake, 3)
		if S.dead == "fall" and L.theme >= 2: _splash()
		if S.dead == "" and stop < L.stops.size() - 1 and S.x > L.stops[stop + 1].x: stop += 1; _flag_fuel = Fuel.new(L, fuel); _flag_charge = S.charge; ui.set_progress(L, stop); ui.shout(("Trick pad!" if coach else "Trick pads!") if stop == L.stops.size() - 1 else "Trick pad!" if L.tricks.any(func(p): return p.x > L.stops[stop].x and p.x < L.stops[stop + 1].x) else "Checkpoint!"); sound.play("flip")
		if S.dead != "": _wreck()
		elif S.win: _win(); return
	if S.dead == "" and S.nitro > 0:   # the rocket's blue jet
		var back := Vector2.from_angle(S.a); var up := Vector2(back.y, -back.x); var from: Vector2 = Vector2(S.x, S.y) - back * (L.car.wb + 34) + up * L.car.h * 0.3
		for i in 3: dust.append({p = from + Vector2(randf_range(-7, 7), randf_range(-7, 7)), v = -back * randf_range(250, 520) + Vector2(S.mvx, S.mvy) * 0.4, life = randf_range(0.12, 0.4), z = randf_range(-0.6, 0.6), c = [Color("ffffff"), Color("8fe0fb"), Color("4f8dfd")][i]})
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
