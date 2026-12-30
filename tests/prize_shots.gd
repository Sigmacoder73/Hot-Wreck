extends SceneTree
## Pictures of locked maps, the crate challenge, crates and skins. Run with a folder for the pictures after --
var g
func _init() -> void: run()
func shot(n: String, t := 0.4) -> void:
	await create_timer(t).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/p_%s.png" % n)
func run() -> void:
	g = load("res://main.tscn").instantiate(); g.save_path = "user://prize_shots.json"; root.add_child(g); g.save.tutorial = true; await create_timer(2.5).timeout
	g.save.stars = {0: 3, 1: 3, 2: 2, 3: 3}; g.save.cars = ["sedan", "bike", "super"]; g.save.skins = ["blaze"]; g.save.crates = 2
	g.show_screen("maps"); await shot("maps"); g.map = 0; g.show_screen("levels"); await shot("levels")
	g.show_screen("maps"); g.show_screen("crate"); await shot("crate"); g.open_crate(0.27); await shot("shake", 0.8); await shot("burst", 0.5); await shot("prize", 1.2)
	g.show_screen("garage"); g.ui.open_skins(true); await shot("skins"); g.save.skins = ["blaze", "frozen", "galaxy"]
	for d in [["buggy", "blaze"], ["sedan", "frozen"], ["super", "galaxy"], ["bike", "blaze"], ["buggy", "frozen"], ["buggy", "galaxy"]]: g.lab._table.rotation.y = -0.5; g.ui.car_shown.emit(d[0]); g.wear(d[0], d[1]); await shot(d[0] + "_" + d[1], 1.0)
	g.save.car = "buggy"; g.start(0); g.world._intro = 0; var pad: Vector3 = g.L.tricks[0]; g.S.px = PackedFloat64Array(Array(g.S.px).map(func(v): return v + pad.x - 330 - g.S.x)); g.S.py = PackedFloat64Array(Array(g.S.py).map(func(v): return v + g.L.road_y(pad.x - 330) - g.L.stops[0].y)); g.keys.gas = true; await shot("pad", 0.9); await shot("hold", 0.6); await shot("flip", 0.45); g.keys.gas = false; await shot("land", 0.5)
	g._prize = "sedan"; g.run_time = 60; g.flips = 2; g.save.stars.erase(3); g.save.cars = []; g.n = 3; g._win(); await shot("won", 1.3); quit()
