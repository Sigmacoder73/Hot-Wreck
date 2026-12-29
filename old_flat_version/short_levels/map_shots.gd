extends SceneTree
## Takes a picture of every level part way along. Run with a folder for the pictures after --
func _init() -> void: run()
func run() -> void:
	var g = load("res://main.tscn").instantiate(); g.save_path = "user://shots_save.json"; root.add_child(g); await process_frame
	for i in 15:
		g.start(i); g.world._intro = 0; g.ui._tip.visible = false; g.screen = "x"; var at: float = [0.45, 0.0, 0.93][(i + 2 if i in [9, 10, 13] else i) % 3] * g.L.finish_x; var d: float = at - g.S.x if at else 0.0
		g.S.x += d; g.S.t = 0.9; var y: float = -g.world.map.road(g.S.x) / Toon.K - g.S.py[0] - 18
		for j in 4: g.S.px[j] += d; g.S.py[j] += y
		g.cam = Vector2(g.S.x + 170, g.S.py[0] - 60)
		for k in 3: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/m%d.png" % (i + 1))
	quit()
