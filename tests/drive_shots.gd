extends SceneTree
## Slides the camera along whole levels at full speed, to check that the world loads in time. Prints stutters and takes pictures.
## Run: godot --path . --resolution 1280x720 --disable-vsync --script res://tests/drive_shots.gd -- <folder> [level,level]
func _init() -> void: run()
func run() -> void:
	var a := OS.get_cmdline_user_args(); var g = load("res://main.tscn").instantiate(); g.save_path = "user://shots_save.json"; root.add_child(g); await create_timer(1.0).timeout
	var list: Array = Array(a[1].split(",")).map(func(v): return int(v) - 1) if a.size() > 1 else range(16)
	for i: int in list:
		var t0 := Time.get_ticks_usec(); g.start(i); var made := (Time.get_ticks_usec() - t0) / 1000.0
		g.world._intro = 0; g.ui._tip.visible = false; g.screen = "x"; g.world.worst_wait = 0; var x: float = g.S.x; var worst := 0.0; var slow := 0; var frames := 0; var shots := 0; var total := 0.0; var last := Time.get_ticks_usec()
		while x < g.L.finish_x:
			var d: float = 900.0 / 60; x += d
			for j in 4: g.S.px[j] += d; g.S.py[j] = g.L.road_y(x) - 18
			g.S.x = x; g.S.t += 1 / 60.0; g.cam = Vector2(x + 170, g.L.road_y(x) - 90)
			await process_frame
			var now := Time.get_ticks_usec(); var ms := (now - last) / 1000.0; last = now
			if frames > 5: worst = maxf(worst, ms); total += ms; slow += int(ms > 20)
			frames += 1
			var left := 1000000.0 / 60 - ms * 1000
			if left > 0: OS.delay_usec(int(left)); last = Time.get_ticks_usec()
			if x > g.L.finish_x * (shots * 0.24 + 0.1) and shots < 4: shots += 1; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/r%02d_%d.png" % [a[0], i + 1, shots]); last = Time.get_ticks_usec()
		print("level %2d: start %.0f ms, %.1f ms a frame, worst %.0f ms, %d of %d over 20 ms, world late %d, nodes %d, memory %d MB" % [i + 1, made, total / frames, worst, slow, frames, g.world.worst_wait, root.get_child_count() + g.world._stage.get_child_count(), Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6])
	quit()
