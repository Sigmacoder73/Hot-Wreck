extends SceneTree
## Replays a winning run for every car on all 15 levels, to prove each one can be beaten with any car.
## The runs were found by find_win.gd. Search again after changing a car or a level.
## Run: godot --headless --path . --script res://tests/test_levels.gd
func _init() -> void:
	var defs := Levels.all(); var bad := 0; var steps := 0; var t0 := Time.get_ticks_usec()
	var runs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/winning_runs.json"))
	for id: String in Level.CARS:
		var line := "%-8s" % id
		for n in 15:
			var path: String = runs.get("%d %s" % [n + 1, id], ""); var S := Sim.new(Level.new(defs[n], id)); var wet := false
			for ch in path:
				for i in 60:
					if S.win or S.dead: break
					S.step({"G": 1, "B": -1}.get(ch, 0)); steps += 1
					if S.y > S.L.water(S.x) + 12: wet = true
			var ok := S.win and not wet
			if not ok: bad += 1
			line += "%6.1f%s" % [S.t, " " if ok else "w" if wet else "X"]
		print(line)
	print("one second of driving costs %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0 / maxi(1, steps) * 240))
	print("ALL 15 LEVELS PASS WITH ALL %d CARS" % Level.CARS.size() if bad == 0 else "%d RUNS FAILED" % bad)
	quit(1 if bad else 0)
