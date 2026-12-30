extends SceneTree
## Proves flips are easy for a person. On every trick pad it drives on, holds the gas for a while, lets go, and touches nothing until it lands.
## It tries every length of hold. The answer is how many seconds you have to let go: a person needs at least half a second.
## Run: godot --headless --path . --script res://tests/find_flips.gd -- buggy        (one car, all levels)   or   -- buggy 1   (only level 1)
func copy(S: Sim) -> Sim:
	var C := Sim.new(S.L)
	for k in ["t", "dead", "win", "ground", "power", "spin", "flips", "flip_dir", "trick", "x", "y", "a", "mvx", "mvy", "w"]: C.set(k, S.get(k))
	for k in ["px", "py", "vx", "vy", "s", "wheel"]: C.set(k, S.get(k).duplicate())
	return C
func _init() -> void:
	var defs := Levels.all(); var a := OS.get_cmdline_user_args(); var bad := 0; var worst := 99.0; var pads := 0; var id := a[0]; var known := {}
	for n in (range(defs.size()) if a.size() < 2 else [int(a[1]) - 1]):
		var L := Level.new(defs[n], id.get_slice("+", 0), int(id.get_slice("+", 1)) if "+" in id else 0); var least := 99.0
		for k in L.stops.size():
			var end := L.stops[k + 1].x if k < L.stops.size() - 1 else L.finish_x; var mine := L.tricks.filter(func(p): return p.x > L.stops[k].x and p.x < end)
			if mine.is_empty(): continue
			for pedal in [1, -1]:
				var S := Sim.new(L, k)
				for pad in mine:
					pads += 1
					while not S.trick and S.dead == "" and S.t < 20: S.step(1)
					var air := S.trick; var good := 0; var first := 0.0; var H := copy(S)
					for i in 30:   # one more tenth of a second of holding each time
						var U := copy(H); var was := U.flips
						for j in 240 * 5:
							U.step(0)
							if U.dead or not U.trick: break
						for j in 60: U.step(1)
						if air and U.dead == "" and U.flips > was: good += 1; first = i * 0.1 if good == 1 else first
						for j in 24: H.step(pedal)
						if H.dead or not H.trick: break
					least = minf(least, good * 0.1)
					for i in 240 * 5:   # do a flip here and drive on to the next pad
						S.step(pedal if i < 216 else 0)
						if S.dead or not S.trick: break
		if least < 0.5: bad += 1
		worst = minf(worst, least); print("%2d  %s  %d pads, at least %.2f s to let go%s" % [n + 1, id, L.tricks.size(), least, "" if least >= 0.5 else "  TOO HARD"])
	print("%s: FLIPS ARE EASY ON EVERY PAD (%.2f s)" % [id, worst] if bad == 0 else "%s: %d LEVELS TOO HARD" % [id, bad]); quit(1 if bad else 0)
