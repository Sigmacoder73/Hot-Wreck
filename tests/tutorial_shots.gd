extends SceneTree
## Pictures of the tutorial and the level screens. Run with a folder for the pictures after --
var g
func _init() -> void: run()
func shot(n: String, t := 0.3) -> void:
	await create_timer(t).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/t_%s.png" % n)
func run() -> void:
	g = load("res://main.tscn").instantiate(); g.save_path = "user://tutorial_shots.json"; root.add_child(g); await create_timer(1.0).timeout
	g.start_tutorial(); g.world._intro = 0; var seen := []; var t0 := Time.get_ticks_msec()
	while g.screen == "play" and Time.get_ticks_msec() - t0 < 60000:
		var c: Coach = g.coach; var b := c.step == "brake"
		if not c.step in seen: seen.append(c.step); g.keys.gas = false; g.keys.brake = false; await shot(c.step, 0.5 if g.S.ground > 0 else 0.05)
		if c.text == "Now let go!" and not "go" in seen: seen.append("go"); g.keys.gas = false; await shot("go", 0.01)
		g.keys.brake = b; g.keys.gas = not b and not c.text.begins_with("Now let go") and not c.text.begins_with("Let go"); await process_frame
	await shot("ready", 0.8); for i in 5: g.save.stars[i] = 3 - i % 2
	g.show_screen("maps"); await shot("maps"); g.show_screen("levels"); await shot("levels"); quit()
