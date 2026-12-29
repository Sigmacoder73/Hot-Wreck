extends SceneTree
## Takes the four pictures used on the PICK A MAP screen. Run again if a map's look changes.
## Run: godot --path . --resolution 1280x720 --script res://tests/map_pictures.gd
func _init() -> void: run()
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://pictures")
	var g = load("res://main.tscn").instantiate(); g.save_path = "user://shots_save.json"; root.add_child(g); await process_frame
	for s in [[2, 0.33], [7, 0.62], [12, 0.62], [16, 0.62]]:
		g.start(s[0]); g.world._intro = 0; g.ui.visible = false; g.screen = "x"; g.S.t = 0.9
		var x: float = s[1] * g.L.finish_x; g.cam = Vector2(x, g.L.road_y(x) - 110); g.world.stream(x, true)
		for k in 4: await process_frame
		for p in g.world.cam.get_children(): p.visible = false
		await process_frame; await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://pictures/map%d.png" % g.L.theme)
		for p in g.world.cam.get_children(): p.visible = true
	quit()
