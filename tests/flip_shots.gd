extends SceneTree
## Does real big flips in the game, the way a player would, and takes pictures. Run with a folder for the pictures after --
var g
func _init() -> void: run()
func shot(n: String, t := 0.0) -> void:
	if t > 0: await create_timer(t).timeout
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/f_%s.png" % n)
## Holds the gas over the first gold pad until the counter says so many turns, then lets go.
func flip(turns: int, name: String) -> void:
	g.start(0); g.world._intro = 0; g.flips = 0; g.big = 0; var pad: Vector3 = g.L.tricks[0]; var stop := 0
	for k in g.L.stops.size(): if g.L.stops[k].x < pad.x: stop = k
	g.stop = stop; g.to_stop(); g.keys.gas = true; var t0 := Time.get_ticks_msec()
	while not g.S.trick and Time.get_ticks_msec() - t0 < 9000: await process_frame
	while g.S.trick and g.S.turns() < turns: await process_frame
	g.keys.gas = false; await shot(name + "_air")
	while g.S.trick: await process_frame
	await shot(name + "_land", 0.1); print("%s: wanted %d, got %d, dead '%s'" % [name, turns, g.big, g.S.dead])
func run() -> void:
	g = load("res://main.tscn").instantiate(); g.save_path = "user://flip_shots.json"; root.add_child(g); g.save.tutorial = true; await create_timer(1.0).timeout
	for i in [2, 3, 4]: await flip(i, "flip%d" % i)
	await flip(99, "toolong"); await flip(4, "flip4"); g.crashes = 1; g.flips = 4; g.run_time = 33; g._win(); await shot("won", 1.2); quit()
