extends SceneTree
## Plays every stretch of a level by itself, from each checkpoint to the next, and prints the winning buttons.
## If every stretch can be won from a standstill, the whole level can. Run again after changing a car or a level.
## Run: godot --headless --path . --script res://tests/find_win.gd -- 3 buggy            (level, car)
##      godot --headless --path . --script res://tests/find_win.gd -- 3 buggy 4,7        (only stretches 4 and 7)
##      buggy+3 is the Buggy with 3 speed upgrades
##      add  over  or  under  for a stretch with a fork: stay on top, or take the cave
##      add  free  at the end to allow driving past the petrol cans
var can := Vector2(INF, 0)   ## the can in this stretch
const KEY := {"G": 1, ".": 0, "B": -1}
var L: Level
var way := ""; var fork := {}   ## which road to take in this stretch
## 0 while the car is on the road it should take.
func lost(S: Sim) -> bool:
	if fork.is_empty() or S.x < fork.x0 + Level.HOLE + 90 or S.x > fork.x1 - Level.HOLE_OUT - 60: return false
	return (S.y > L.road_y(S.x) + 40) != (way == "under")
## The same car physics, but driving past a petrol can without taking it counts as a crash.
class Picker extends Sim:
	var has_can := false
func copy(S: Picker) -> Picker:
	var C := Picker.new(L)
	for k in ["t", "dead", "win", "ground", "power", "spin", "flips", "flip_dir", "trick", "x", "y", "has_can", "a", "mvx", "mvy", "w"]: C.set(k, S.get(k))
	for k in ["px", "py", "vx", "vy", "s", "wheel"]: C.set(k, S.get(k).duplicate())
	return C
## A steady driver, tried first because it is quick: keeps to one speed, and keeps the car level in the air.
func steady(stop: int, goal: float) -> Array:
	for tilt: float in [0.2, 0.35, 0.1]:
		for pace: float in [9999.0, 700.0, 600.0, 520.0, 440.0, 370.0, 300.0]:
			var S := Picker.new(L, stop); var path := ""
			while path.length() < 160:
				var lean := S.a + S.w * tilt
				var ch := ("G" if S.mvx < pace else "B" if S.mvx > pace + 60 else ".") if S.ground > 0 else "G" if lean > 0.2 else "B" if lean < -0.2 else "."
				var res := hold(S, ch, goal); path += ch
				if res > 0: return [S.t, path]
				if res < 0: break
	return []
## Holds one button for a quarter of a second. Returns 1 when the stretch is won, -1 after a crash.
func hold(S: Picker, ch: String, goal: float) -> int:
	for i in 60:
		S.step(KEY[ch])
		if S.dead or lost(S): return -1
		if not S.has_can and can.x < INF:
			if absf(can.x - S.x) < L.car.wb + 30 and absf(can.y - S.y) < 84: S.has_can = true
			elif S.x > can.x + L.car.wb + 40: return -1
		if S.x > goal: return 1
	return 0
## Tries one line, and steps back a little whenever it crashes. cruise = the speed this driver likes.
func drive(stop: int, goal: float, cruise: float, limit: int, level := false) -> Array:
	var stack: Array = []; var S0 := Picker.new(L, stop); var seen := {}
	for ch in [".", "B", "G"]: stack.append([S0, "", ch])
	while stack.size() and limit > 0:
		var n: Array = stack.pop_back(); limit -= 1; var S := copy(n[0]); var r := hold(S, n[2], goal); var path: String = n[1] + n[2]
		if r > 0: return [S.t, path]
		if r < 0 or path.length() > 160: continue
		var key := [roundi(S.x / 18), roundi(S.mvx / 45), roundi(S.y / 16), roundi(S.a * 4), roundi(S.w), roundi(S.t * 2)]
		if seen.has(key): continue
		seen[key] = true
		if S.ground <= 0 and level:   # in the air: keep the car level, like a player does
			var lean := S.a + S.w * 0.3
			for ch in (["G", ".", "B"] if lean < -0.15 else ["B", ".", "G"] if lean > 0.15 else ["B", "G", "."]): stack.append([S, path, ch])
			continue
		for ch in (["B", ".", "G"] if S.mvx < cruise else ["B", "G", "."] if S.mvx < cruise + 130 else ["G", ".", "B"]): stack.append([S, path, ch])
	return []
## A calm driver for forks: picks a speed before the trapdoor and an easy pace after it, and keeps the car level in the air.
func calm(stop: int, goal: float) -> Array:
	for pace in [480.0, 420.0, 540.0, 360.0, 600.0, 300.0]:
		for before in ([900.0, 520.0, 440.0] if way == "over" else [300.0, 250.0, 200.0, 150.0]):
			var S := Picker.new(L, stop); var path := ""
			while path.length() < 160:
				var aim: float = before if S.x < fork.x0 + 100 else pace; var lean := S.a + S.w * 0.3
				var ch := ("G" if S.mvx < aim else "B" if S.mvx > aim + 60 else ".") if S.ground > 0 else "G" if lean > 0.2 else "B" if lean < -0.2 else "."
				var res := hold(S, ch, goal); path += ch
				if res > 0: return [S.t, path]
				if res < 0: break
	return []
func beam(stop: int, goal: float, width: int, wide: bool) -> Array:
	var all: Array = [[Picker.new(L, stop), ""]]
	for k in 130:
		var next: Array = []
		for b in all:
			for ch in ["G", ".", "B"]:
				var S := copy(b[0]); var r := hold(S, ch, goal)
				if r > 0: return [S.t, b[1] + ch]
				if r == 0: next.append([S, b[1] + ch])
		next.sort_custom(func(p, q): return p[0].x + p[0].mvx * 0.15 > q[0].x + q[0].mvx * 0.15)
		var seen := {}; all = []
		for r in next:
			var key = [roundi(r[0].x / 45), roundi(r[0].mvx / 90), roundi(r[0].y / 40)] if wide else roundi(r[0].x / 45); seen[key] = seen.get(key, 0) + 1
			if seen[key] <= (2 if wide else 3): all.append(r)
			if all.size() >= width: break
		if all.is_empty(): break
	return []
## The way a person takes a ferry or a lift: wait, drive on, brake, ride along, drive off.
func ride(stop: int, goal: float) -> Array:
	var wait := Picker.new(L, stop)
	for a in 24:
		var on := copy(wait)
		for b in 9:
			if hold(on, "G", goal) != 0: break
			if b < 1: continue
			var brake := copy(on)
			for c in 5:
				var ride := copy(brake)
				for d in 16:
					var off := copy(ride); var r := 0; var e := 0
					while r == 0 and e < 24: r = hold(off, "G", goal); e += 1
					if r > 0: return [off.t, ".".repeat(a) + "G".repeat(b + 1) + "B".repeat(c) + ".".repeat(d) + "G".repeat(e)]
					if hold(ride, ".", goal) != 0: break
				if hold(brake, "B", goal) != 0: break
		hold(wait, ".", goal)
	return []
## The word  all  in place of the stretches: the whole level, both roads at every fork. Cans are taken where that is easy.
func search_all(n: int, id: String) -> void:
	for k in L.stops.size():
		var goal := L.stops[k + 1].x if k < L.stops.size() - 1 else L.finish_x; var here := {}
		for f in L.forks: if f.x0 > L.stops[k].x and f.x0 < goal: here = f
		for w in (["over", "under"] if here else [""]):
			way = w; fork = here; var got: Array = []; var first := Vector2(INF, 0)
			for c in L.cans: if first.x == INF and c.x > L.stops[k].x and c.x < goal and absf(c.y - L.road_y(c.x)) < 60: first = c
			if w == "under": first = L.cans[here.can]
			for c in [first, Vector2(INF, 0)]:
				can = c
				if not got: got = calm(k, goal) if here else steady(k, goal)
			if not got and L.movers.any(func(m): return m.k == "platform" and m.x > L.stops[k].x and m.x < goal): got = ride(k, goal)
			for cruise in ([] if got else [9999.0, 560.0, 470.0, 400.0, 330.0, 270.0]):
				got = drive(k, goal, cruise, 350, true)
				if got: break
			for cruise in ([] if got else [9999.0, 370.0, 270.0, 540.0]):
				got = drive(k, goal, cruise, 600)
				if got: break
			var tag := "%d %s %d" % [n + 1, id + ("/" + w if w else ""), k + 1]
			print(tag + (" WIN %.2f %s" % got if got else " NONE"))
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var n := int(a[0]) - 1; var id := a[1]; L = Level.new(Levels.all()[n], id.get_slice("+", 0), int(id.get_slice("+", 1)) if "+" in id else 0); var bad := 0
	for w in ["over", "under"]: if w in a: way = w; a.remove_at(a.find(w))
	if a.size() > 2 and a[2] == "all": search_all(n, id); quit(); return
	for k in L.stops.size():
		if a.size() > 2 and not str(k + 1) in a[2].split(","): continue
		var goal := L.stops[k + 1].x if k < L.stops.size() - 1 else L.finish_x; var got: Array = []
		can = Vector2(INF, 0); fork = {}
		if way: for f in L.forks: if f.x0 > L.stops[k].x and f.x0 < goal: fork = f
		if a.size() < 4: for c in L.cans: if can.x == INF and c.x > L.stops[k].x and c.x < goal and absf(c.y - L.road_y(c.x)) < 60: can = c
		if a.size() < 4 and way == "under" and fork: can = L.cans[fork.can]
		if L.movers.any(func(m): return m.k == "platform" and m.x > L.stops[k].x and m.x < goal): got = ride(k, goal)
		if fork: got = calm(k, goal)
		for cruise in ([] if got else [9999.0, 560.0, 470.0, 400.0, 330.0, 270.0]):
			got = drive(k, goal, cruise, 350, true)
			if got: break
		for cruise in ([] if got else [9999.0, 470.0, 370.0, 270.0]):
			got = drive(k, goal, cruise, 450)
			if got: break
		for cruise in ([] if got else [9999.0, 370.0, 270.0, 320.0, 420.0, 540.0, 220.0, 620.0]):
			got = drive(k, goal, cruise, 1000)
			if got: break
		if not got: got = beam(k, goal, 24, false)
		if not got: got = beam(k, goal, 90, true)
		if got: print("%d %s %d WIN %.2f %s" % [n + 1, id + ("/" + way if way else ""), k + 1, got[0], got[1]])
		else: print("%d %s %d NONE" % [n + 1, id + ("/" + way if way else ""), k + 1]); bad += 1
	quit(1 if bad else 0)
