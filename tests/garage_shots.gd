extends SceneTree
## Pictures of the garage, the speedometer and winning a car. Run with a folder for the pictures after --
var g
func _init() -> void: run()
func shot(n: String) -> void:
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/g_%s.png" % n)
func run() -> void:
	g = load("res://main.tscn").instantiate(); g.save_path = "user://garage_shots.json"; root.add_child(g); g.save.tutorial = true; await create_timer(1.2).timeout
	g.save.stars = {0: 3, 1: 3, 2: 2, 3: 3}; g.save.open = 1; g.save.loved = []; g.save.car = "buggy"
	await create_timer(1.5).timeout; await shot("home"); g.show_screen("maps"); await shot("maps"); g.map = 0; g.show_screen("garage"); await create_timer(0.3).timeout; await shot("buggy")
	g.love("classic"); g.love("super"); g.ui.car_shown.emit("classic"); await create_timer(0.4).timeout; await shot("classic")
	g.ui.open_paint(true); await shot("paint"); g.ui._load_color(Color("ff9ad5")); g.ui._painted(true); await create_timer(0.3).timeout; await shot("pink"); g.ui.open_paint(false); await shot("pink_info"); g.ui.screens.help.visible = true; await shot("help"); g.ui.screens.help.visible = false
	g.ui.car_shown.emit("super"); await create_timer(0.4).timeout; await shot("locked")
	g.equip("classic"); g.show_screen("levels"); await shot("levels")
	g.save.stars.erase(27); g.save.car = "bus"; g.save.all_cars = true; g.start(27); g.save.all_cars = false; g.world._intro = 0
	g.keys.gas = true; await create_timer(2.2).timeout; await shot("drive"); g.keys.gas = false
	g.run_time = 131.0; g.crashes = 2; g._win(); await create_timer(0.8).timeout; await shot("won"); quit()
