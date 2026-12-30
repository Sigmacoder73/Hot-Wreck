extends SceneTree
## Pictures of the forks and caves. Run with a folder and spots after --  A spot is level:fork:place, and place is sign, hole, over, under, mid or out.
var g
func _init() -> void: run()
func run() -> void:
	var a := OS.get_cmdline_user_args(); g = load("res://main.tscn").instantiate(); g.save_path = "user://fork_shots.json"; root.add_child(g); g.save.tutorial = true; await process_frame
	for q in a.slice(1):
		var w := q.split(":"); g.start(int(w[0]) - 1); g.world._intro = 0; g.ui._tip.visible = false; g.screen = "x"; var f: Dictionary = g.L.forks[int(w[1])]; g.S = Sim.new(g.L, 0); g.S.t = 2
		var x: float = {sign = f.sign - 60, hole = f.x0 - 60, over = f.x0 + 900, under = f.x0 + 700, mid = (f.x0 + f.x1) / 2, out = f.x1 - 420}[w[2]]; var y: float = Level.y_on(f.line, x) if w[2] in ["under", "mid", "out"] else g.L.road_y(x)
		var dx: float = x - g.S.x; var dy: float = y - g.S.py[0] - g.L.car.r - 2
		for j in 4: g.S.px[j] += dx; g.S.py[j] += dy
		g.S.x = x; g.S.y = y - 30; g.cam = Vector2(x + 170, y - 100); g.world.stream(x, true)
		for k in 14: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/k_%s_%s_%s.png" % [a[0], w[0], w[1], w[2]])
	quit()
