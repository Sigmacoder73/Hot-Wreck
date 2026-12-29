extends SceneTree
## Measures how heavy the 3D is: level building time, blocks drawn and frame time.
func _init() -> void: run()
func run() -> void:
	var g = load("res://main.tscn").instantiate(); g.save_path = "user://speed_save.json"; root.add_child(g)
	await create_timer(3.0).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/home169.png"); await measure("home")
	for i in [0, 7, 11, 15]:
		var t := Time.get_ticks_msec(); g.start(i); print("level %d built in %d ms" % [i + 1, Time.get_ticks_msec() - t]); await create_timer(1.5).timeout; await measure("level %d" % (i + 1))
	quit()
func measure(what: String) -> void:
	var t := Time.get_ticks_usec()
	for i in 200: await process_frame
	print("%s: %.2f ms a frame, %d triangles, %d draw calls" % [what, (Time.get_ticks_usec() - t) / 200000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
