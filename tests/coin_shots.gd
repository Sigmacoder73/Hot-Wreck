extends SceneTree
## Pictures of coins and upgrades. Run with a folder for the pictures after --
var g
func _init() -> void: run()
func shot(n: String, t := 0.4) -> void:
	await create_timer(t).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/c_%s.png" % n)
func run() -> void:
	g = load("res://main.tscn").instantiate(); g.save_path = "user://coin_shots.json"; root.add_child(g); g.save.tutorial = true; await create_timer(1.5).timeout
	g.save.stars = {0: 3, 1: 3, 2: 2, 3: 3}; g.save.cars = ["sedan", "bike", "bus"]; g.save.skins = ["blaze"]; g.save.crates = 2; g.save.coins = 1240; g.save.upgrades = {}
	g.show_screen("maps"); await shot("maps"); g.map = 0; g.show_screen("garage"); await shot("garage"); g.upgrade("buggy"); await shot("one"); g.upgrade("buggy"); g.upgrade("buggy"); await shot("full"); g.save.coins = 40; g.ui.car_shown.emit("sedan"); await shot("poor"); g.ui.car_shown.emit("super"); await shot("locked")
	g.show_screen("maps"); g.show_screen("crate"); await shot("crate"); g.open_crate(0.05); await shot("again", 3.0); g._use_prize(); g.show_screen("crate"); await shot("next"); g.open_crate(0.9); await shot("car", 3.0)
	g.save.crates = 1; g.start(0); g.world._intro = 0; var pad: Vector3 = g.L.tricks[0]; var stop := 0
	for k in g.L.stops.size(): if g.L.stops[k].x < pad.x: stop = k
	g.stop = stop; g.to_stop(); g.keys.gas = true; var t0 := Time.get_ticks_msec()
	while not g.S.trick and Time.get_ticks_msec() - t0 < 9000: await process_frame
	while g.S.trick and g.S.turns() < 3: await process_frame
	g.keys.gas = false
	while g.S.trick: await process_frame
	await shot("flip", 0.15); print("coins for a triple: %d" % g._earned)
	g.run_time = 33; g._prize = ""; g._win(); await shot("won", 1.2); g.save.stars.erase(7); for i in 7: g.save.stars[i] = 3
	g.save.cars = []; g.start(7); g.run_time = 60; g.flips = 2; g._win(); await shot("both", 1.2); quit()
