extends SceneTree
## Plays the real game with pretend taps and checks every button. Uses its own save file, never yours.
## Run: godot --path . --script res://tests/play_test.gd -- <folder for screenshots>
var g; var out: String; var fails := 0
func _init() -> void: run()
var until := 0  # wait by the clock, not by counting frames
func wait(t: float) -> void:   # and on until the doors have stopped, because a busy PC can be slow
	await create_timer(t).timeout
	while g and g.ui and g.ui.busy: await process_frame
	await process_frame; await process_frame
func check(what: String, ok: bool) -> void:
	print(("ok    " if ok else "FAIL  ") + what); fails += 0 if ok else 1
func shot(id: String) -> void:
	if DisplayServer.get_name() == "headless": return   # with --headless nothing is drawn, and nobody using the PC can disturb the test
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/" + id + ".png")
func touch(p: Vector2, down: bool, finger := 0) -> void:
	var e := InputEventScreenTouch.new(); e.index = finger; e.position = root.get_screen_transform() * p; e.pressed = down; Input.parse_input_event(e)
func find(text: String, node: Node = null) -> Button:
	for c in (node if node else g.ui).get_children():
		if c is Button and c.text == text and c.is_visible_in_tree(): return c
		var f := find(text, c)
		if f: return f
	return null
func map(k: int) -> Button: return g.ui._maps.get_child(k)
func car(id: String) -> Button:
	for b in g.ui._car_row.get_children(): if b.get_meta("car") == id: return b
	return null
func tap(b: Button) -> void:
	if b == null: check("button found (screen: %s)" % g.screen, false); return
	var p := b.get_global_rect().get_center(); touch(p, true); await wait(0.06); touch(p, false); await wait(0.12)
func skip(x: float) -> void:  # puts the car somewhere else on the road
	var d: float = x - g.S.x; var y: float = g.L.road_y(x) - g.L.car.r - 2 - g.S.py[0]; g.S.x += d; g.cam.x = x + 170
	for j in 4: g.S.px[j] += d; g.S.py[j] += y
	g.world.stream(x, true)
func tap3(id: String) -> void:  # tap something in the 3D lab
	var p: Vector2 = g.lab.screen_rect(id).get_center(); touch(p, true); await wait(0.05); touch(p, false); await wait(0.1)
## Wins a level straight away, as if it was driven like this.
func finish(level: int, time: float, flips: int, crash := false, back := false) -> int:
	var had: int = g.save.crates; g.start(level)
	if back: g.stop = 1; g.go_back()
	if crash: g.S.dead = "roof"; g._wreck()
	g.run_time = time; g.flips = flips; g._win(); return g.save.crates - had
func crates() -> void:
	var n := {car = 0, blaze = 0, frozen = 0, galaxy = 0}
	for i in 1000: n[Prizes.roll((i + 0.5) / 1000)] += 1
	check("crates: 70%% car, 15%% Blaze, 10%% Frozen, 5%% Galaxy (%s)" % n, n.car == 700 and n.blaze == 150 and n.frozen == 100 and n.galaxy == 50)
	var t: float = Prizes.limit(Level.par_of(g.defs[2], g.save.car))
	check("last level of a map: no crate after a crash", finish(13, 20, 2, true) == 0); check("other levels: a crash is fine", finish(2, 20, 2, true) == 1); g.save.crates -= 1; check("no crate when too slow", finish(2, t + 1, 2) == 0); check("no crate with one flip", finish(2, 20, 1) == 0); check("no crate after going back to a flag", finish(13, 20, 2, false, true) == 0)
	check("levels 1 and 2 give two crates", finish(0, 20, 2) + finish(1, 20, 3) == 2); check("and never more", finish(0, 20, 2) + finish(1, 20, 2) == 0); check("later levels still do", finish(2, t - 1, 2) == 1)
	await wait(0.6); await tap(g.ui._crate_button); await wait(0.8); check("the win screen leads to the crates", g.screen == "crate" and g.lab.has_crate()); g.open_crate(0.2); check("a skin is saved before the crate even opens", g.save.skins == ["frozen"] and g.save.crates == 2)
	g.open_crate(0.0); check("tapping twice opens only one", g.save.crates == 2); await wait(2.2); check("then you see it on your car", not g.lab.has_crate() and g.lab.car.body.material_override is ShaderMaterial)
	await tap(find("Put it on the Sedan")); check("the skin goes on", g.save.skin == {"sedan": "frozen"}); await tap(find("Next crate (2 left)")); await wait(0.8); g.open_crate(0.9); await wait(2.2)
	var new_car: String = g.save.cars[-1]; check("the other 70%% is a new car, never the Super Car (%s)" % new_car, g.save.cars.size() == 2 and new_car != "super" and g.lab.car_id == new_car)
	await tap(find("Next crate (1 left)")); await wait(0.8); await tap3("car"); check("tapping the crate itself opens it", g.save.crates == 0); await wait(2.2); await tap(find("Done")); await wait(0.9); check("Done goes back", g.screen == "won")
	g.show_screen("garage"); g.save.skins = ["frozen", "galaxy"]; g._fill_garage(); await wait(0.2); await tap(find("Skins")); await tap(g.ui._skin_rows.galaxy.button); check("skins go on in the garage", g.save.skin.sedan == "galaxy"); check("a skin you do not have stays locked", g.ui._skin_rows.blaze.button.disabled); await tap(g.ui._skin_rows.galaxy.button); check("and come off again", g.save.skin.is_empty() and not g.lab.car.body.material_override is ShaderMaterial)
	g.wear("sedan", "galaxy"); g.load_save(); check("skins, crates and cars are saved", g.save.skin == {"sedan": "galaxy"} and g.save.skins.size() == 2 and g.save.early == 2 and "sedan" in g.save.cars); g.start(0); check("the skin is on in the level", g.world._car.body.material_override is ShaderMaterial)
	g.paint("sedan", Color("ff0000"), true); check("painting goes over a skin", g.save.skin.is_empty() and g.save.paint.sedan == "ff0000")
	g.start(0); var s := Sim.new(g.L); for i in 40: s.step(0)
	s.spin = TAU * 2; s.ground = 0.07; s.step(0); check("a double flip counts as two", s.flips == 2)
	for i in [3, 4, 6]: s.flips = 0; s.spin = TAU * i; s.ground = 0.07; s.w = 0; s.step(0); check("%d turns count as %s" % [i, g.flip_name(i, 1)], s.flips == i)
	s.flips = 0; s.spin = TAU * 3; s.ground = 0.07; s.w = 14; s.step(0); check("landing while it spins too fast does not count", s.flips == 0)
	# coins and upgrades
	g.start(0); g.save.coins = 0; g._pad = 0; g._pay_flip(1, true); check("a flip pays 10 coins", g.save.coins == 10); g._pay_flip(1, true); check("the same pad does not pay twice", g.save.coins == 10)
	g._pay_flip(3, true); check("a triple there pays the difference", g.save.coins == 50); g.to_stop(); g._pay_flip(3, true); check("going back to the flag does not help", g.save.coins == 50); g._pad = 1; g._pay_flip(4, true); check("another pad pays again, and a quadruple pays 100", g.save.coins == 150 and g._earned == 150)
	g.save.stars.erase(0); g._win(); check("the first win pays double", g.save.coins == 170); g.start(0); g._win(); check("the next win pays the normal coins", g.save.coins == 180); await wait(0.5)
	g.save.crates = 3; g.show_screen("maps"); g.show_screen("crate"); g.save.skins = ["blaze"]; var purse: int = g.save.coins; g.open_crate(0.2); check("every crate has coins", g.save.coins - purse >= 50 and g.save.coins - purse <= 150); await wait(2.4)
	g.show_screen("maps"); g.show_screen("crate"); await wait(0.3); purse = g.save.coins; g.open_crate(0.05); check("a skin you already have gives extra coins", g.save.coins - purse >= 200); await wait(2.4)
	g.show_screen("maps"); g.show_screen("garage"); g.shown_car = "buggy"; g.save.coins = 360; g.save.upgrades = {}; g._fill_garage(); await wait(0.5)
	await tap(g.ui._faster); check("an upgrade costs 100 coins and adds 4 km/h", g.save.coins == 260 and g.save.upgrades == {"buggy": 1} and "114" in g.ui._car_speed.text); await tap(g.ui._faster); check("the second one costs 250", g.save.coins == 10 and g.ups("buggy") == 2)
	check("too few coins: the button is off", g.ui._faster.disabled); g.upgrade("buggy"); check("and nothing is bought", g.save.coins == 10 and g.ups("buggy") == 2); g.save.coins = 9999; g.upgrade("buggy"); g.upgrade("buggy"); check("three upgrades is the most", g.ups("buggy") == 3 and g.save.coins == 9499)
	g.save.cars.erase("super"); g.save.all_cars = false; g.upgrade("super"); check("no upgrades for a car you do not have", g.ups("super") == 0); g.save.car = "buggy"; g.start(0); check("the upgraded car is faster in the level", is_equal_approx(g.L.car.vmax * Level.KMH, 122.0))
	g.save.upgrades.buggy = 3; g.store(); g.save.upgrades = {}; g.save.coins = 0; g.load_save(); check("coins and upgrades are saved", g.save.coins == 9499 and g.ups("buggy") == 3); g.save.upgrades = {}; g.save.coins = 0; g.save.car = "sedan"
	# forks: over the trapdoor, or through the cave
	g.start(1); var fork: Dictionary = g.L.forks[0]
	for fast in [true, false]:
		g.begin(); g.show_screen("play"); g.world._intro = 0; skip(fork.x0 - (300 if fast else 190)); g.cam.y = g.S.y - 80; g.world.stream(g.S.x, true); for j in 4: g.S.vx[j] = 520.0 if fast else 200.0
		g.keys.gas = fast; await wait(0.35); g.keys.gas = true
		for i in 400:
			await process_frame
			if g.S.dead or g.S.x > fork.x0 + 750: break
		var below: bool = g.S.y > g.L.road_y(g.S.x) + 90; check("fast: the trapdoor stays shut" if fast else "slow: it opens and you are in the cave", g.S.dead == "" and below != fast and (g.S.s[fork.i] == 0) == fast)
		await shot("over" if fast else "under")
	g.fuel.left = 30; var dy: float = g.L.cans[fork.can].y + 10 - g.S.y; var dx: float = g.L.cans[fork.can].x - g.S.x; for j in 4: g.S.px[j] += dx; g.S.py[j] += dy
	await wait(0.15); check("the can in the cave fills the tank", g.fuel.left > 85); g.keys.gas = false; check("you only get the can on your own road", not g.fuel.taken.has(range(g.L.cans.size()).filter(func(i): return i != fork.can and g.L.cans[i].x > fork.x0 and g.L.cans[i].x < fork.x1).front() if range(g.L.cans.size()).any(func(i): return i != fork.can and g.L.cans[i].x > fork.x0 and g.L.cans[i].x < fork.x1) else -1))
	check("every level has at least 2 undergrounds", g.defs.all(func(d): return Level.new(d).forks.size() >= 2))
	var ship := Level.new(g.defs[43]); check("no pool under a trapdoor on the ship, and still one in every gap", ship.forks.all(func(f): return ship.water(f.x0 + 100) == INF and ship.water(f.x1 - 100) == INF) and range(ship.polys.size() - 1).any(func(i): return ship.water(ship.polys[i][-1].x + 5) < INF))
	check("a full tank is empty after 15 to 17 seconds of gas", 100.0 / Fuel.GAS > 15 and 100.0 / Fuel.GAS < 17)
	# petrol
	g.start(0); check("you start with a full tank", g.fuel.left == 100.0); g.fuel.left = 30.0; g._flag_fuel = null; skip(g.L.cans[0].x - 90); g.keys.gas = true
	for i in 120:
		await process_frame
		if g.fuel.taken.size(): break
	check("driving into a can fills the tank", g.fuel.left > 80 and g.fuel.taken.size() == 1); g._flag_fuel = Fuel.new(g.L, g.fuel); g.fuel.left = 5; g.fuel.taken[1] = true; g.to_stop(); check("a crash gives back the petrol you had at the flag", g.fuel.left > 80 and g.fuel.taken.size() == 1)
	g.restart(); check("starting again fills the tank and puts the cans back", g.fuel.left == 100.0 and g.fuel.taken.is_empty())
	g.keys.gas = false; await wait(0.6); g.fuel.left = 0.05; g.keys.gas = true; await wait(2.5); check("an empty tank ends the run", g.screen == "empty"); await shot("empty"); g.keys.gas = false; await tap(find("Try again")); await wait(0.3); check("Try again starts from the beginning", g.screen == "play" and g.stop == 0 and g.fuel.left > 99)
	g.start(0); var pad: Vector3 = g.L.tricks[0]; skip(pad.x - 160); g.flips = 0; g.keys.gas = true
	for i in 300:
		await process_frame
		if g.S.trick and g.S.spin < -3.6: break
	g.keys.gas = false; check("holding the gas on a gold pad starts a flip", g.S.trick and g.S.dead == "")
	for i in 300:
		await process_frame
		if not g.S.trick: break
	await wait(0.5); check("letting go lands it on its wheels, and it counts", g.flips == 1 and g.S.dead == "" and absf(g.S.a) < 0.4)
## Plays the tutorial from the bubble's words only, the way a new player would.
func tutorial() -> void:
	for id in ["maps", "levels", "garage", "crate"]: g.show_screen(id); check("no way to %s before the tutorial" % id, g.screen == "home")
	await tap3("start"); await wait(0.8); check("PLAY starts the tutorial first", g.screen == "play" and g.coach != null and g.L.title == "Tutorial")
	await tap(g.ui.icons.pause.button); await wait(0.5); check("its pause screen has no way around it", g.screen == "paused" and find("Levels") == null and find("Car") == null and find("Resume") != null and find("Home") != null); await tap(find("Resume"))
	var v: Vector2 = root.get_visible_rect().size; var right := v * Vector2(0.92, 0.85); var left := v * Vector2(0.08, 0.85); var seen := []; var crashed := false; var lazy := false
	until = Time.get_ticks_msec() + 90000
	while g.screen == "play" and Time.get_ticks_msec() < until:
		var c: Coach = g.coach
		if not c.step in seen: seen.append(c.step); await shot("tut_" + c.step)
		if c.step == "jump" and g.stop == 1 and not crashed: crashed = true; g.S.dead = "roof"; g._wreck(); await wait(1.6); check("a crash in the tutorial goes back to the flag", g.stop == 1 and g.coach.step == "jump" and g.S.dead == "")
		if c.step == "flip" and not lazy:   # first time: drive over the pad without a flip
			touch(right, true); var x0: float = g.L.tricks[0].x
			while g.S.x < x0 - 60: await process_frame
			touch(right, false); await wait(4.5); lazy = true; check("no flip? Then you try again from the flag", g.stop == 3 and g.coach.step == "flip" and g.flips == 0 and g.S.x < x0); continue
		var b := c.step == "brake"; touch(left, b, 1); touch(right, not b and not c.text.begins_with("Now let go") and not c.text.begins_with("Let go"), 0); await process_frame
	touch(left, false, 1); touch(right, false, 0)
	check("gas, brake, jump, petrol, flip and finish, in that order (%s)" % [seen], seen == ["gas", "brake", "jump", "fuel", "flip", "finish"]); check("then you are ready", g.screen == "ready" and g.save.tutorial); await wait(0.6); await shot("ready"); await tap(find("Let's go!")); await wait(0.8); check("and the maps open", g.screen == "maps" and g.coach == null)
	await tap(find("Tutorial")); await wait(0.8); check("you can play it again", g.coach != null and g.screen == "play"); await tap(g.ui.icons.pause.button); await wait(0.5); await tap(find("Levels")); await wait(0.8); check("and leave it when you want", g.screen == "maps" and g.coach == null); await tap(find("Back")); await wait(0.8)
func run() -> void:
	out = OS.get_cmdline_user_args()[0]
	g = load("res://main.tscn").instantiate(); g.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	root.add_child(g); await wait(0.35); await shot("home0"); await wait(0.5); await shot("home1"); await wait(1.6); await shot("home"); await wait(0.17); await shot("home2")
	for id in ["start", "sound", "car"]: check(id + " is a big enough target", minf(g.lab.screen_rect(id).size.x, g.lab.screen_rect(id).size.y) >= 72)
	var m: bool = g.save.mute; await tap3("sound"); check("sound switch works", g.save.mute != m); await tap3("sound")
	var yaw: float = g.lab._table.rotation.y; var c: Vector2 = g.lab.screen_rect("car").get_center(); touch(c, true)
	for i in 10: var e := InputEventScreenDrag.new(); e.index = 0; e.position = root.get_screen_transform() * (c + Vector2(i * 12, 0)); e.relative = Vector2(12, 0); Input.parse_input_event(e); await process_frame
	touch(c, false); await wait(0.1); check("dragging spins the car", g.lab._table.rotation.y - yaw > 0.5 and g.screen == "home")
	for i in 5: await tap3("car")
	check("poking the car knocks a wheel off", g.lab._loose >= 0); await wait(0.25); await shot("poke"); await wait(1.0)
	await tutorial()
	await tap3("start"); await create_timer(0.12).timeout; await shot("doors"); await wait(0.7); check("only Earth is open at the start", not map(0).disabled and map(1).disabled and map(2).disabled and map(3).disabled); await tap(map(3)); await wait(0.6); check("tapping a locked map does nothing", g.screen == "maps"); await tap(map(0)); await wait(0.9); await tap(car("super")); check("locked car cannot be driven", find("Finish Cruise Ship") != null and find("Finish Cruise Ship").disabled)
	await tap(g.ui._love); check("big heart adds a favourite", g.save.loved == ["super"] and g.ui._car_row.get_child(0) == car("super"))
	await tap(car("bus").get_meta("heart")); check("small heart adds one, without picking that car", g.save.loved == ["super", "bus"] and g.shown_car == "super"); await tap(car("bus").get_meta("heart")); check("pressing again removes it", g.save.loved == ["super"])
	check("a locked car cannot be painted", find("Paint").disabled); await tap(car("buggy")); await tap(find("Paint")); check("Paint opens the colours", g.ui._shades.is_visible_in_tree())
	var sh: Rect2 = g.ui._shades.get_global_rect(); var ra: Rect2 = g.ui._rainbow.get_global_rect(); touch(ra.position + ra.size * Vector2(0.5, 0.5), true); await wait(0.06); touch(ra.position + ra.size * Vector2(0.5, 0.5), false); await wait(0.1)
	touch(sh.position + sh.size * Vector2(0.8, 0.2), true); await wait(0.06); touch(sh.position + sh.size * Vector2(0.8, 0.2), false); await wait(0.1); var got: Color = Toon.paint_of("buggy")
	check("tapping the colours paints the car (%s)" % got.to_html(false), absf(got.h - 0.5) < 0.02 and absf(got.s - 0.8) < 0.03 and absf(got.v - 0.8) < 0.03)
	var cols: PackedColorArray = g.lab.car.body.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]; var n_new := 0; var n_old := 0; var n_glass := 0
	for q in cols: n_new += int(Toon._same(q, got)); n_old += int(Toon._same(q, Toon.CAR_COLORS.buggy)); n_glass += int(Toon._same(q, Toon.GLASS))
	check("only the paintwork changes", n_new > 500 and n_old == 0 and n_glass > 50)
	var held: String = g.save.paint.buggy; g.save.paint = {}; Toon.paints.clear(); g.load_save(); check("paint is saved", g.save.paint.get("buggy", "") == held and Toon.paints.has("buggy"))
	await tap(find("Original")); check("Original brings the first colour back", not Toon.paints.has("buggy") and not g.save.paint.has("buggy"))
	for b in g.ui._paint_box.find_children("*", "Button", true, false): if b.get_meta("paint", "") == "18b6c9": await tap(b)
	check("a ready-mixed paint works", g.save.paint.get("buggy", "") == "18b6c9"); await tap(find("Done")); check("Done closes the paint shop", find("Drive this car") != null)
	await tap(car("super"))
	g.equip("super"); check("still driving the buggy", g.save.car == "buggy"); await tap(find("Back")); await wait(0.8); check("Back goes to the maps", g.screen == "maps"); await tap(find("Back")); await wait(0.8); check("Back again goes to the main screen", g.screen == "home")
	await tap3("start"); await wait(0.8); check("PLAY opens the maps", g.screen == "maps")
	for k in 4:
		await tap(map(k)); await wait(0.8); check("map %d leads to the cars" % k, g.screen == "garage" and g.map == k); await tap(find("Drive this car")); await wait(1.0); check("then its levels", g.screen == "levels" and g.ui._grid.get_child_count() == 14 and not g.ui._grid.get_child(0).disabled and g.ui._grid.get_child(1).disabled)
		var five: Array = g.levels_of(k)
		for i in five.slice(0, 13): g.save.stars[i] = 1
		check("map %d stays locked until all 14 levels are done" % (k + 1), k == 3 or not g.map_open(k + 1)); g.save.stars[five[13]] = 1; check("and then it opens", k == 3 or g.map_open(k + 1)); await tap(find("Maps")); await wait(0.8)
	g.save.stars = {}; g.show_screen("maps")
	await tap(map(0)); await wait(0.8); await tap(find("Drive this car")); await wait(1.0); await tap(g.ui._grid.get_child(0)); await wait(0.45); await shot("arrive"); await wait(0.5); check("picking a level starts it", g.screen == "play" and g.n == 0)
	var v: Vector2 = root.get_visible_rect().size; var right := v * Vector2(0.92, 0.85); var left := v * Vector2(0.08, 0.85)
	touch(right, true, 0); await wait(0.9)
	check("right side drives forward", g.S.mvx > 100); check("speedometer follows the car", absf(g.ui._kmh - g.S.mvx * Level.KMH) < 12 and g.ui._kmh > 10); check("gas pedal is down, brake is up", g.world.pedals.gas.k == 1.0 and g.world.pedals.brake.k == 0.0)
	await shot("gas"); touch(left, true, 1); await wait(0.3); check("two fingers work at once", g.touches.size() == 2 and g.world.pedals.brake.k == 1.0); await shot("both")
	touch(left, false, 1); touch(right, false, 0); await wait(0.2); check("pedals spring back up", g.world.pedals.gas.k == 0.0 and g.world.pedals.brake.k == 0.0)
	var icons := [g.ui.icons.restart.button, g.ui.icons.pause.button]
	await tap(icons[1]); await wait(0.5); check("pause button pauses", g.screen == "paused"); await shot("paused")
	var t0: float = g.S.t; await wait(0.3); check("time is frozen while paused", g.S.t == t0)
	await tap(find("Resume")); check("Resume continues", g.screen == "play" and g.S.t > t0)
	await tap(icons[0]); check("restart button goes back", g.S.t < 0.5 and g.screen == "play")
	await tap(icons[1]); await wait(0.4); await tap(find("Restart level")); check("Restart level restarts", g.S.t < 0.5 and g.screen == "play")
	touch(right, true, 0); await wait(0.2); touch(icons[1].get_global_rect().get_center(), true, 1); await wait(0.05)
	check("pause works while holding gas", g.screen == "paused"); touch(icons[1].get_global_rect().get_center(), false, 1); touch(right, false, 0); await wait(0.1)
	var missed := 0
	for i in 40:
		g.show_screen("play"); touch(icons[0].get_global_rect().get_center(), true); touch(icons[0].get_global_rect().get_center(), false); touch(icons[1].get_global_rect().get_center(), true); touch(icons[1].get_global_rect().get_center(), false)
		await process_frame; await process_frame
		if g.screen != "paused": missed += 1
	check("restart then pause, 40 times (missed %d)" % missed, missed == 0); g.restart()
	await wait(4.2); skip(g.L.stops[1].x - 120); touch(right, true)   # only the last bit: holding gas all the way flips the car now
	until = Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < until:
		if g.stop == 1: break
		await process_frame
	await wait(0.15); await shot("checkpoint"); check("driving to the first flag saves your place", g.stop == 1 and g.run_time > 4); touch(right, false); var was: int = g.crashes; g.S.dead = "roof"; g._wreck(); await wait(1.6)
	check("a crash puts you back at that flag, not at the start", g.screen == "play" and g.S.dead == "" and absf(g.S.x - g.L.stops[1].x) < 60 and g.crashes == was + 1); check("the clock keeps running", g.run_time > 5 and g.S.t < 1)
	await tap(icons[0]); check("corner button: back to the flag", absf(g.S.x - g.L.stops[1].x) < 60 and g.stop == 1)
	await tap(icons[1]); await wait(0.4); await tap(find("Last checkpoint")); check("Last checkpoint does the same", g.screen == "play" and g.stop == 1)
	await tap(icons[1]); await wait(0.4); await tap(find("Restart level")); check("Restart level goes to the very start", g.stop == 0 and g.S.x < 300 and g.run_time < 0.5 and g.crashes == 0)
	skip(g.L.finish_x - 260); touch(right, true)
	until = Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < until:
		if g.screen == "won": break
		await process_frame
	touch(right, false); await wait(1.0); check("reaching the flag wins", g.screen == "won" and g.is_open(1) and not g.is_open(2)); await shot("won")
	check("one level gives no car", not g.ui._new_car.visible); check("no flips, no crate", g.save.crates == 0)
	for i in range(1, 13): g.start(i); g.run_time = 6.0; g._win(); check("no car after level %d either" % (i + 1), g.save.cars.is_empty() and not g.ui._new_car.visible)
	g.start(13); g.run_time = 6.0; g._win(); await wait(0.6); check("finishing the whole map wins the Sedan", g.save.cars == ["sedan"] and g.ui._new_car.visible); await tap(g.ui._new_car); await wait(0.8)
	check("the garage shows the new car", g.screen == "garage" and g.shown_car == "sedan"); await tap(find("Drive this car")); await wait(1.0); check("Drive this car works", g.save.car == "sedan" and g.lab.car_id == "sedan" and g.screen == "levels")
	for i in 3: g.start(i); check("Sedan is used on level %d" % (i + 1), g.L.car_id == "sedan" and g.L.car.vmax == Level.CARS.sedan.vmax)
	await crates()
	g.start(0); g._win(); await wait(0.5); await tap(find("Next level"))
	until = Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < until:
		if g.n == 1 and not g.ui.busy: break
		await process_frame
	check("Next level opens level 2", g.screen == "play" and g.n == 1)
	await tap(icons[1]); await wait(0.4); await tap(find("Levels")); await wait(0.8); await shot("levels")
	await tap(find("Unlock all (testing)")); check("Unlock all works", g.save.open == 56)
	g.start(13); g._win(); await wait(0.5); check("last level of a map offers a new map", g.ui._next.text == "Pick a new map"); await tap(g.ui._next)
	var reached := 0
	for i in 6:
		until = Time.get_ticks_msec() + 4000
		while (g.screen != "maps" or g.ui.busy) and Time.get_ticks_msec() < until: await process_frame
		reached += int(g.screen == "maps")
		if i < 5: await wait(0.4); g.start(13); g._win(); await wait(0.5); await tap(g.ui._next)
	check("and goes to the maps (%d of 6 times)" % reached, reached == 6)
	g.start(33); var hx: float = g.L.hazards.filter(func(h): return h.k == "hammer")[0].x; skip(hx - 60)
	for i in 900:
		if g.dead_time > 0.35: break
		if g.dead_time == 0 and g.S.dead == "": skip(hx)
		await process_frame
	check("hammer wrecks the car", g.S.dead == "hammer"); await shot("wreck"); await wait(1.4); check("restarts by itself after a wreck", g.S.dead == "" and g.screen == "play")
	g.save = {open = 1, best = {}, stars = {}, mute = false, car = "buggy", all_cars = false, loved = [], tutorial = true}; g.load_save(); check("favourites are saved", g.save.loved == ["super"]); check("progress and car are saved", g.save.open == 56 and g.save.stars.has(0) and g.save.car == "sedan")
	for i in 55: g.save.stars[i] = 3
	g.save.stars.erase(55); g.save.all_cars = false; g.save.cars = []; check("Super Car needs the last map", not g.owns("super")); g.start(55); g._win(); check("finishing the Cruise Ship gives the Super Car", g.save.cars == ["super"])
	g.start(47); g.world._intro = 0; var pool := Vector3(g.L.polys[0][-1].x, g.L.polys[1][0].x, -g.L.water((g.L.polys[0][-1].x + g.L.polys[1][0].x) / 2) * Toon.K); g.L.movers.clear(); g.L.mgrid.clear(); skip((pool.x + pool.y) / 2)
	for j in 4: g.S.vy[j] = 200.0
	for i in 90:
		if g.S.dead: break
		await process_frame
	await wait(0.12); check("falling in a pool makes a splash", g.S.dead == "fall" and g.dust.size() > 20 and g.S.y < -pool.z / Toon.K + 60); await shot("splash")
	g.save.stars = {}; g.save.car = "buggy"
	var f := FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({open = 1, best = {"1": 6.0}, stars = {"0": 3, "1": 3, "3": 1}, car = "classic", loved = ["bus"]})); f.close()
	g.save = {levels = 2, open = 1, best = {}, stars = {}, mute = false, car = "buggy", all_cars = false, loved = [], tutorial = true}; g.load_save()
	check("a save from the short levels keeps its cars, and the new levels start fresh", g.owns("sedan") and g.owns("classic") and not g.owns("super") and g.save.car == "classic" and g.save.stars.is_empty() and g.save.loved == ["bus"])
	g.store(); g.load_save(); check("and still does the next time", g.owns("sedan") and g.save.car == "classic")
	f = FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({levels = 2, open = 6, best = {"1": 90.0}, stars = {"0": 3, "1": 2}, car = "sedan", loved = [], old_cars = ["bus"]})); f.close(); g.load_save()
	check("an older save keeps stars and cars, moves the stars along, and clears old times", g.save.stars.keys() == [1, 5] and g.save.stars[1] == 3 and g.owns("bus") and g.owns("sedan") and g.save.car == "sedan" and g.save.best.is_empty())
	f = FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({levels = 3, open = 16, all_cars = true, best = {"1": 90.0}, stars = {"0": 3, "1": 2, "2": 1, "3": 2, "4": 3}, car = "super", loved = [], paint = {"buggy": "18b6c9"}})); f.close(); g.load_save()
	check("yesterday's save: Earth stays finished, Snow is open, Lava Falls is locked", g.map_done(0) and g.map_open(1) and not g.map_open(2) and g.save.stars[15] == 3 and g.save.stars[13] == 2)
	check("it keeps earned cars and paint, not the ones from the testing button", g.owns("sedan") and g.owns("classic") and not g.owns("super") and g.save.car == "buggy" and g.save.paint.has("buggy"))
	f = FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({levels = 5, open = 1, best = {"2": 100.0, "4": 300.0, "5": 25.0}, stars = {"0": 3, "1": 2, "2": 1, "3": 2, "4": 3, "5": 2}, cars = ["sedan"], car = "sedan", crates = 2})); f.close(); g.save.stars = {}; g.save.best = {}; g.load_save()
	check("a save with 5 levels a map moves to 14: stars, times, cars and crates stay", g.save.best.is_empty() and g.save.stars[13] == 3 and g.save.stars[3] == 1 and g.map_done(0) and g.map_open(1) and g.is_open(15) and not g.is_open(16) and g.save.cars == ["sedan"] and g.save.crates == 2)
	check("levels finished before there were coins still pay (%d)" % g.save.coins, g.save.coins > 0)
	f = FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({levels = 6, best = {"0": 30.0, "1": 70.0}, stars = {"0": 3, "1": 2}, tutorial = false, coins = 77})); f.close(); var old_save: Dictionary = g.save.duplicate(true); g.save.best = {}; g.save.stars = {}; g.load_save()
	check("the longer levels start their best times again, stars and coins stay", g.save.best.is_empty() and g.save.stars.size() == 2 and int(g.save.stars[1]) == 2 and g.save.coins == 77); g.save = old_save; g.store()
	check("but it plays the tutorial once", not g.save.tutorial); g.store(); g.load_save(); g.save.best = {2: 50.0}; g.store(); g.load_save(); check("and moves only once", g.save.best == {2: 50.0})
	# nothing may float: no gap of any level may have a tree or a sign standing in it
	var bad := 0
	for d in g.defs:
		var lv := Level.new(d); var mp := Maps.new(); mp.L = lv
		for i in lv.polys.size() - 1: if mp.solid(lv.polys[i][-1].x - 40, lv.polys[i + 1][0].x + 40): bad += 1
		mp.free()
	check("no trees or signs in the gaps", bad == 0)
	var one := Level.new({name = "", tip = "", theme = 0, par = 9, rooms = [func(b): b.flat(420).ramp(175, 70).gap(250, -70).flat(2000)]}); var js := Sim.new(one); var air := 0.0
	for i in 240 * 6: js.step(1 if js.ground > 0 else 0); air += Sim.DT if js.x > one.polys[0][-1].x and js.x < one.polys[1][0].x + 600 and js.ground <= 0 else 0.0
	check("a big jump lasts more than a second (%.1f)" % air, air > 1.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	print("ALL CHECKS PASS" if fails == 0 else "%d CHECKS FAILED" % fails); quit(1 if fails else 0)
