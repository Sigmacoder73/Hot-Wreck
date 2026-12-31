extends SceneTree
## Replays a winning run for every car on every stretch of all 56 levels, to prove each one can be beaten with any car.
## The runs were found by find_win.gd. Search again after changing a car or a level.
## Run: godot --headless --path . --script res://tests/test_levels.gd
## For cars with 3 speed upgrades, add  -- +3  at the end. Those runs have names like buggy+3.
## For some levels only, add them like this:  -- only=3,12  (before +3).
## Where the road forks, it drives the whole level twice: once over the top and once through the caves.
## It uses every processor core and takes two or three minutes.
var defs := Levels.all(); var cars: Array = Level.CARS.keys(); var runs: Dictionary; var found := {}; var lock := Mutex.new(); var up := 0
func replay(job: int) -> void:
	var n := job / cars.size(); var id: String = cars[job % cars.size()]; var L := Level.new(defs[n], id, up); var a := drive(L, n, id, "over")
	if L.forks: var b := drive(L, n, id, "under"); a.failed += b.failed; a.dry += b.dry; a.missed += b.missed; a.least = minf(a.least, b.least)
	print("RESULT " + JSON.stringify(a))
func drive(L: Level, n: int, id: String, way: String) -> Dictionary:
	var total := 0.0; var failed: Array = []; var tank := Fuel.new(L); var least := 100.0; var dry := 0; var missed: Array = []
	for k in L.stops.size():
		var S := Sim.new(L, k); var goal := L.stops[k + 1].x if k < L.stops.size() - 1 else L.finish_x
		var fork := {}; var lost := false
		for f in L.forks: if f.x0 > L.stops[k].x and f.x0 < goal: fork = f
		var end := "/" + way if fork else ""; var middle: float = (fork.x0 + fork.x1) / 2 if fork else 0.0
		for ch: String in runs.get("%d %d %s+%d%s" % [n + 1, k + 1, id, up, end], runs.get("%d %d %s%s" % [n + 1, k + 1, id, end], "")):   # with upgrades, most of the normal runs still work
			for i in 60:
				if S.dead or S.x > goal: break
				if fork and absf(S.x - middle) < 20 and (S.y > L.road_y(S.x) + 40) != (way == "under"): lost = true
				var pedal: int = {"G": 1, "B": -1}.get(ch, 0); tank.use(S, pedal); S.step(pedal)   # an empty tank is counted, and the run goes on
				if tank.left <= 0: dry += 1; tank.left = Fuel.FULL
				least = minf(least, tank.left)
		if S.dead or S.x <= goal or lost: failed.append(str(k + 1) + end)
		total += S.t
		for i in L.cans.size(): if L.cans[i].x > L.stops[k].x and L.cans[i].x < goal and absf(L.cans[i].y - L.road_y(L.cans[i].x)) < 60 and not tank.taken.has(i): missed.append(str(k + 1) + end)
	return {time = total, failed = failed, count = L.stops.size(), least = least, dry = dry, missed = missed, cans = "%d/%d" % [tank.taken.size(), L.cans.size()]}
## Starts another copy of this test for one level and one car, and waits for its answer.
func ask(job: int) -> void:
	var out: Array = []; OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/test_levels.gd", "--", str(job), "+%d" % up], out)
	var r = JSON.parse_string(str(out[0]).get_slice("RESULT ", 1).get_slice("\n", 0)); lock.lock(); found[job] = r if r is Dictionary else {time = 0.0, failed = [0], count = 0, least = 0.0, dry = 0, missed = [], cans = ""}; lock.unlock()
func _init() -> void:
	runs = JSON.parse_string(FileAccess.get_file_as_string("res://tests/winning_runs.json")); var bad := 0; var head := "  "; var a := OS.get_cmdline_user_args()
	if a.size() and a[-1].begins_with("+"): up = int(a[-1]); a.resize(a.size() - 1)
	var only := Array(a[0].trim_prefix("only=").split(",")).map(func(q): return int(q) - 1) if a.size() and a[0].begins_with("only=") else range(defs.size())
	if a.size() and not a[0].begins_with("only="): replay(int(a[0])); quit(); return
	var list: Array = []; for n in only: for c in cars.size(): list.append(n * cars.size() + c)
	var threads: Array[Thread] = []; var next := [list.size()]   # long levels are at the end, so they start first
	for i in maxi(1, OS.get_processor_count() - 2):
		var th := Thread.new(); threads.append(th); th.start(func():
			while true:
				lock.lock(); next[0] -= 1; var k: int = next[0]; lock.unlock()
				if k < 0: return
				ask(list[k]))
	for th in threads: th.wait_to_finish()
	print("minutes for a clean run")
	for id: String in cars: head += "%9s" % id
	print(head + "  stretches")
	for n: int in only:
		var line := "%2d" % (n + 1)
		for c in cars.size():
			var r: Dictionary = found[n * cars.size() + c]; bad += r.failed.size()
			if r.dry: bad += 1; print("   level %d %s RUNS OUT OF PETROL" % [n + 1, cars[c]])
			if r.failed: print("   level %d %s FAILED at stretch %s" % [n + 1, cars[c], r.failed])
			line += "%9s" % ("%d:%02d" % [int(r.time) / 60, int(r.time) % 60] if not r.failed else "X")
		print("petrol" + "".join(range(cars.size()).map(func(c): return "%4d %s" % [found[n * cars.size() + c].least, found[n * cars.size() + c].cans])))
		print(line + "%8d  %s" % [found[n * cars.size()].count, defs[n].name])
	if bad:  # a list for find_win.gd: level, car, stretches
		var f := FileAccess.open("user://to_find.txt", FileAccess.WRITE)
		for j in found: for k in (found[j].failed + found[j].missed if found[j].dry else found[j].failed): f.store_line("%d %s %d %s" % [j / cars.size() + 1, cars[j % cars.size()] + ("+%d" % up if up else ""), int(k), str(k).get_slice("/", 1) if "/" in str(k) else ""])
	print("ALL %d LEVELS PASS WITH ALL %d CARS" % [only.size(), cars.size()] if bad == 0 else "%d RUNS FAILED" % bad)
	quit(1 if bad else 0)
