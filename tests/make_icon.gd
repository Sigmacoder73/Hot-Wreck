extends SceneTree
## Photographs the cartoon car for the app icon: icon.png
func _init() -> void: run()
func run() -> void:
	var g = load("res://main.tscn").instantiate(); g.save_path = "user://icon_save.json"; root.add_child(g); await create_timer(0.2).timeout
	g.ui.visible = false; g.lab.set_process(false); g.lab._hinge.visible = false; g.lab._spot.light_energy = 2.5
	for w in g.lab._wind: w.visible = false
	for c in g.lab.get_children(): if c is MeshInstance3D: c.visible = false
	g.lab._drawer.visible = false; g.lab._table.rotation.y = -0.6; g._air.background_color = Color("4aa8ee")
	g.lab.cam.fov = 24; g.lab.cam.position = Vector3(6.2, 5.2, 21); g.lab.cam.look_at(Vector3(4.2, 2.65, 1.2))
	await process_frame; await process_frame; await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image(); im.resize(512, 512, Image.INTERPOLATE_LANCZOS); im.save_png("res://icon.png"); quit()
