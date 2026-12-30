extends SceneTree
## How big can a flip get? Drives onto the first gold pad, holds the gas for a while, lets go, and touches nothing until it lands.
## Prints for every car how many seconds of holding give each number of flips. A dash is a crash.
## Run: godot --headless --path . --script res://tests/find_big_flips.gd            (or add  -- 1  for only level 1)
func copy(S: Sim) -> Sim:
	var C := Sim.new(S.L)
	for k in ["t", "dead", "win", "ground", "power", "spin", "flips", "flip_dir", "trick", "x", "y", "a", "mvx", "mvy", "w"]: C.set(k, S.get(k))
	for k in ["px", "py", "vx", "vy", "s", "wheel"]: C.set(k, S.get(k).duplicate())
	return C
func _init() -> void:
	var bad := 0
	for level in ([0, 8, 13] if OS.get_cmdline_user_args().is_empty() else [int(OS.get_cmdline_user_args()[0]) - 1]):   # normal gravity, snow, and the moon level
		for id: String in Level.CARS:
			var L := Level.new(Levels.all()[level], id); var stop := 0
			for k in L.stops.size(): if L.stops[k].x < L.tricks[0].x: stop = k
			var row := ""; var count := {}
			var H := Sim.new(L, stop)   # drives up to the pad once, then every try starts from a copy of that moment
			while not H.trick and H.dead == "" and H.t < 20: H.step(1)
			for i in 75:
				var S := copy(H)
				for j in 240 * 8:
					if not S.trick or S.dead: break
					S.step(0)
				for j in 60: S.step(0)
				row += "-" if S.dead else str(S.flips); if S.dead == "": count[S.flips] = count.get(S.flips, 0) + 1
				if not H.trick: break   # it already landed, so holding longer changes nothing
				for j in 12:
					if H.trick: H.step(1)
			var ok: bool = count.get(3, 0) >= 3 and count.get(4, 0) >= 2; bad += int(not ok)
			print("%2d %-8s %s  double %.2f s, triple %.2f s, quadruple %.2f s%s" % [level + 1, id, row, count.get(2, 0) * 0.05, count.get(3, 0) * 0.05, count.get(4, 0) * 0.05, "" if ok else "  TOO HARD"])
	print("TRIPLES AND QUADRUPLES CAN BE DONE WITH EVERY CAR" if bad == 0 else "%d TOO HARD" % bad); quit(1 if bad else 0)
