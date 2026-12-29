extends SceneTree
## Proves the crate challenge can be done: every car must land two flips on the trick pads at the end of every level, inside the time.
## It plays that last stretch the way a person does: drive, hold a pedal to flip on the way up, then let go or steer against it.
## Run: godot --headless --path . --script res://tests/find_flips.gd -- buggy        (one car, all levels)   or   -- buggy 1   (only level 1)
var bad := 0
func copy(S: Sim) -> Sim:
	var C := Sim.new(S.L)
	for k in ["t", "dead", "win", "ground", "power", "spin", "flips", "flip_dir", "x", "y", "a", "mvx", "mvy", "w"]: C.set(k, S.get(k))
	for k in ["px", "py", "vx", "vy", "s", "wheel"]: C.set(k, S.get(k).duplicate())
	return C
## Drives to the next pad at about this speed. False if something went wrong on the way.
func to_pad(S: Sim, pad: float, speed: float) -> bool:
	for i in 240 * 8:
		S.step(1 if S.mvx < speed else 0)
		if S.dead: return false
		if S.x > pad - 60 and S.ground <= 0 and S.mvy < -200: return true
	return false
## One flip and a safe landing. Returns the car after it, or null.
func flip(S0: Sim) -> Sim:
	for hold in range(120, 420, 20):
		var S := copy(S0)
		for i in hold: S.step(-1)
		for against in [0, 40, 80, 120]:
			var U := copy(S)
			for i in 240 * 4:
				U.step(1 if i < against else 0)
				if U.dead or U.ground > 0: break
			if U.dead or U.flips <= S0.flips: continue
			for i in 120: U.step(0)
			if not U.dead: return U
	return null
func _init() -> void:
	var defs := Levels.all(); var a := OS.get_cmdline_user_args()
	for n in (range(defs.size()) if a.size() < 2 else [int(a[1]) - 1]):
		var line := "%2d" % (n + 1)
		for id: String in [a[0]]:
			var L := Level.new(defs[n], id); var done := false
			for speed in [330.0, 400.0, 260.0]:
				var S := Sim.new(L, L.stops.size() - 1); var ok := true
				for pad in L.bouncers.slice(-2):
					ok = to_pad(S, pad.x, speed); if not ok: break
					S = flip(S); ok = S != null; if not ok: break
				if not ok: continue
				while not S.win and not S.dead and S.t < 40: S.step(1 if S.mvx < 560 else 0)
				if S.win and S.flips >= 2: line += "  %s %.1fs" % [id, S.t]; done = true; break
			if not done: line += "  %s NO" % id; bad += 1
		print(line)
	print("TWO FLIPS CAN BE DONE EVERYWHERE" if bad == 0 else "%d NOT POSSIBLE" % bad); quit(1 if bad else 0)
