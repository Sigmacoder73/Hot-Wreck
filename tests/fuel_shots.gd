extends SceneTree
## Pictures of the petrol cans, the fuel meter and the empty tank. Run with a folder for the pictures after --
var g
func _init() -> void: run()
func shot(n: String, t := 0.3) -> void:
	await create_timer(t).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/f_%s.png" % n)
func skip(x: float) -> void:
	var d: float = x - g.S.x; var y: float = g.L.road_y(x) - g.L.car.r - 2 - g.S.py[0]; g.S.x += d; g.cam.x = x + 170; g.cam.y = g.L.road_y(x) - 100
	for j in 4: g.S.px[j] += d; g.S.py[j] += y
	g.world.stream(x, true)
func run() -> void:
	g = load("res://main.tscn").instantiate(); g.save_path = "user://prize_shots.json"; root.add_child(g); g.save.tutorial = true; await create_timer(1.5).timeout
	g.start(0); g.world._intro = 0; g.fuel.left = 62; skip(g.L.cans[0].x - 260); await shot("can"); g.keys.gas = true; g.fuel.left = 30; await shot("take", 1.1); g.keys.gas = false
	g.start(23); g.world._intro = 0; g.fuel.left = 14; skip(g.L.cans[2].x - 260); await shot("lava")
	var air: Vector2 = g.L.cans[-1]; g.start(31); g.world._intro = 0; air = g.L.cans[-2]; skip(g.L.tricks[-2].x - 330); g.keys.gas = true; await shot("air", 2.0); g.keys.gas = false
	g.start(7); g.fuel.left = 0.05; g.world._intro = 0; g.keys.gas = true; await create_timer(2.5).timeout; await shot("empty", 1.0)
	g.map = 0; g.show_screen("levels"); await shot("levels"); quit()
