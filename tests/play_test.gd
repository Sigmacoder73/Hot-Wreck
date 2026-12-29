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
	await tap3("start"); await create_timer(0.12).timeout; await shot("doors"); await wait(0.7); await tap(map(3)); await wait(0.9); await tap(car("super")); check("locked car cannot be driven", find("Beat level 14") != null and find("Beat level 14").disabled)
	await tap(g.ui._love); check("big heart adds a favourite", g.save.loved == ["super"] and g.ui._car_row.get_child(0) == car("super"))
	await tap(car("bus").get_meta("heart")); check("small heart adds one, without picking that car", g.save.loved == ["super", "bus"] and g.shown_car == "super"); await tap(car("bus").get_meta("heart")); check("pressing again removes it", g.save.loved == ["super"])
	check("a locked car cannot be painted", find("Paint this car").disabled); await tap(car("buggy")); await tap(find("Paint this car")); check("Paint this car opens the colours", g.ui._shades.is_visible_in_tree())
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
		await tap(map(k)); await wait(0.8); check("map %d leads to the cars" % k, g.screen == "garage" and g.map == k); await tap(find("Drive this car")); await wait(1.0); check("then its levels", g.screen == "levels" and g.ui._grid.get_child_count() == 4 and not g.ui._grid.get_child(0).disabled and g.ui._grid.get_child(1).disabled); await tap(find("Maps")); await wait(0.8)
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
	check("level 1 gives no car", not g.ui._new_car.visible); g.start(1); g.run_time = 6.0; g._win(); await wait(0.6); check("level 2 wins the Sedan", g.owns("sedan") and g.ui._new_car.visible); await tap(g.ui._new_car); await wait(0.8)
	check("the garage shows the new car", g.screen == "garage" and g.shown_car == "sedan"); await tap(find("Drive this car")); await wait(1.0); check("Drive this car works", g.save.car == "sedan" and g.lab.car_id == "sedan" and g.screen == "levels")
	for i in 3: g.start(i); check("Sedan is used on level %d" % (i + 1), g.L.car_id == "sedan" and g.L.car.vmax == Level.CARS.sedan.vmax)
	g.start(0); g._win(); await wait(0.5); await tap(find("Next level"))
	until = Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < until:
		if g.n == 1 and not g.ui.busy: break
		await process_frame
	check("Next level opens level 2", g.screen == "play" and g.n == 1)
	await tap(icons[1]); await wait(0.4); await tap(find("Levels")); await wait(0.8); await shot("levels")
	await tap(find("Unlock all (testing)")); check("Unlock all works", g.save.open == 16)
	g.start(3); g._win(); await wait(0.5); check("last level of a map offers a new map", g.ui._next.text == "Pick a new map"); await tap(g.ui._next)
	var reached := 0
	for i in 6:
		until = Time.get_ticks_msec() + 4000
		while (g.screen != "maps" or g.ui.busy) and Time.get_ticks_msec() < until: await process_frame
		reached += int(g.screen == "maps")
		if i < 5: await wait(0.4); g.start(3); g._win(); await wait(0.5); await tap(g.ui._next)
	check("and goes to the maps (%d of 6 times)" % reached, reached == 6)
	g.start(9); var hx: float = g.L.hazards.filter(func(h): return h.k == "hammer")[0].x; skip(hx - 60)
	for i in 900:
		if g.dead_time > 0.35: break
		if g.dead_time == 0 and g.S.dead == "": skip(hx)
		await process_frame
	check("hammer wrecks the car", g.S.dead == "hammer"); await shot("wreck"); await wait(1.4); check("restarts by itself after a wreck", g.S.dead == "" and g.screen == "play")
	g.save = {open = 1, best = {}, stars = {}, mute = false, car = "buggy", all_cars = false, loved = []}; g.load_save(); check("favourites are saved", g.save.loved == ["super"]); check("progress and car are saved", g.save.open == 16 and g.save.stars.has(0) and g.save.car == "sedan")
	for i in 13: g.save.stars[i] = 3
	g.save.all_cars = false; check("Super Car needs level 14", not g.owns("super")); g.save.stars[13] = 1; check("level 14 gives the Super Car", g.owns("super"))
	g.start(13); g.world._intro = 0; var pool := Vector3(g.L.polys[0][-1].x, g.L.polys[1][0].x, -g.L.water((g.L.polys[0][-1].x + g.L.polys[1][0].x) / 2) * Toon.K); g.L.movers.clear(); g.L.mgrid.clear(); skip((pool.x + pool.y) / 2)
	for j in 4: g.S.vy[j] = 200.0
	for i in 90:
		if g.S.dead: break
		await process_frame
	await wait(0.12); check("falling in a pool makes a splash", g.S.dead == "fall" and g.dust.size() > 20 and g.S.y < -pool.z / Toon.K + 60); await shot("splash")
	g.save.stars = {}; g.save.car = "buggy"
	var f := FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({open = 1, best = {"1": 6.0}, stars = {"0": 3, "1": 3, "3": 1}, car = "classic", loved = ["bus"]})); f.close()
	g.save = {levels = 2, open = 1, best = {}, stars = {}, mute = false, car = "buggy", all_cars = false, loved = []}; g.load_save()
	check("a save from the short levels keeps its cars, and the new levels start fresh", g.owns("sedan") and g.owns("classic") and not g.owns("super") and g.save.car == "classic" and g.save.stars.is_empty() and g.save.loved == ["bus"])
	g.store(); g.load_save(); check("and still does the next time", g.owns("sedan") and g.save.car == "classic")
	f = FileAccess.open(g.save_path, FileAccess.WRITE); f.store_string(JSON.stringify({levels = 2, open = 6, best = {"1": 90.0}, stars = {"0": 3, "1": 2}, car = "sedan", loved = [], old_cars = ["bus"]})); f.close(); g.load_save()
	check("the update to big jumps keeps stars, cars and open levels, and clears old times", g.save.open == 6 and g.save.stars.size() == 2 and g.owns("bus") and g.owns("sedan") and g.save.car == "sedan" and g.save.best.is_empty())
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
