extends SceneTree
## Searches for a way to beat one level, using the real Godot physics. Handy after you change a level or a car.
## Run: godot --headless --path . --script res://tests/find_win.gd -- 3 buggy   (level, car)
func copy(S: Sim) -> Sim:
	var C := Sim.new(S.L)
	for k in ["t", "dead", "win", "ground", "power", "spin", "flips", "flip_dir", "x", "y", "a", "mvx", "mvy", "w"]: C.set(k, S.get(k))
	for k in ["px", "py", "vx", "vy", "s", "wheel"]: C.set(k, S.get(k).duplicate())
	return C
func _init() -> void:
	var wide := OS.get_cmdline_user_args().size() > 3  # add "wide 110" for levels where you must wait
	var n := int(OS.get_cmdline_user_args()[0]) - 1
	var car := OS.get_cmdline_user_args()[1]
	var beam: Array = [[Sim.new(Level.new(Levels.all()[n], car)), ""]]
	for k in 110:
		var next: Array = []
		for b in beam:
			for ch: String in ["G", ".", "B"]:
				var S := copy(b[0])
				for i in 60:
					S.step({"G": 1, "B": -1}.get(ch, 0))
					if S.dead or S.win: break
				if S.dead or (wide and S.y > 40): continue  # already falling into the pit
				if S.win:
					print("%d %s WIN %.2fs %s" % [n + 1, car, S.t, b[1] + ch]); quit(0); return
				next.append([S, b[1] + ch])
		next.sort_custom(func(p, q): return p[0].x + p[0].mvx * 0.15 > q[0].x + q[0].mvx * 0.15)
		var seen := {}; beam = []
		for r in next:
			var key = [roundi(r[0].x / 45), roundi(r[0].mvx / 90), roundi(r[0].y / 40)] if wide else roundi(r[0].x / 45); seen[key] = seen.get(key, 0) + 1
			if seen[key] <= (2 if wide else 3): beam.append(r)
			if beam.size() >= (int(OS.get_cmdline_user_args()[3]) if wide else 26): break
		if beam.is_empty(): break
		if k % 8 == 7: printerr("  %d s: %d px of %d" % [k / 4 + 1, beam[0][0].x, beam[0][0].L.finish_x])
	print("%d %s no win found" % [n + 1, car]); quit(1)
