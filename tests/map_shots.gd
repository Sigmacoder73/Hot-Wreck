extends SceneTree
## Takes pictures at chosen spots. Run with a folder and spots after --  A spot is level:part of the way, or level:kind of obstacle.
## Example: ... --script res://tests/map_shots.gd -- C:/shots 4:0.9 9:geyser 13:bounce 16:stop
func _init() -> void: run()
func spot(L: Level, what: String) -> float:
	if what.is_valid_float(): return float(what) * L.finish_x
	if what.begins_with("gap"): var i := int(what.substr(3)); return (L.polys[i][-1].x + L.polys[i + 1][0].x) / 2 + 20
	if what == "bounce": return L.bouncers[0].x + 60
	if what == "stop": return L.stops[2].x
	for h in L.hazards + L.movers: if h.k == what: return h.x
	return 300.0
func run() -> void:
	var a := OS.get_cmdline_user_args(); var g = load("res://main.tscn").instantiate(); g.save_path = "user://shots_save.json"; root.add_child(g); await process_frame
	for q in a.slice(1):
		var w := q.split(":"); g.start(int(w[0]) - 1); g.world._intro = 0; g.ui._tip.visible = false; g.screen = "x"; var x := spot(g.L, w[1]) - (0.0 if w[1].is_valid_float() else 170.0); g.S = Sim.new(g.L, 0); g.S.t = 2.45
		var d: float = x - g.S.x; var y: float = g.L.road_y(x) - g.S.py[0] - 18
		g.S.x = x; g.S.y = g.L.road_y(x) - 30
		for j in 4: g.S.px[j] += d; g.S.py[j] += y
		g.cam = Vector2(x + 170, g.L.road_y(x) - 98); g.world.stream(x, true)
		for k in 14: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/m_%s_%s.png" % [a[0], w[0], w[1]])
	quit()
