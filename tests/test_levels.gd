extends SceneTree
## Replays a winning run for every car on every stretch of all 32 levels, to prove each one can be beaten with any car.
## The runs were found by find_win.gd. Search again after changing a car or a level.
## Run: godot --headless --path . --script res://tests/test_levels.gd
## For cars with 3 speed upgrades, add  -- +3  at the end. Those runs have names like buggy+3.
## It uses every processor core and takes two or three minutes.
var defs := Levels.all(); var cars: Array = Level.CARS.keys(); var runs: Dictionary; var found := {}; var lock := Mutex.new(); var up := 0
func replay(job: int) -> void:
	var n := job / cars.size(); var id: String = cars[job % cars.size()]; var L := Level.new(defs[n], id, up); var total := 0.0; var failed: Array = []; var tank := Fuel.new(L); var least := 100.0; var dry := 0; var missed: Array = []
	for k in L.stops.size():
		var S := Sim.new(L, k); var goal := L.stops[k + 1].x if k < L.stops.size() - 1 else L.finish_x
		for ch: String in runs.get("%d %d %s+%d" % [n + 1, k + 1, id, up], runs.get("%d %d %s" % [n + 1, k + 1, id], "")):   # with upgrades, most of the normal runs still work
			for i in 60:
				if S.dead or S.x > goal: break
				var pedal: int = {"G": 1, "B": -1}.get(ch, 0); tank.use(S, pedal); S.step(pedal)   # an empty tank is counted, and the run goes on
				if tank.left <= 0: dry += 1; tank.left = Fuel.FULL
				least = minf(least, tank.left)
		if S.dead or S.x <= goal: failed.append(k + 1)
		total += S.t
		for i in L.cans.size(): if L.cans[i].x > L.stops[k].x and L.cans[i].x < goal and absf(L.cans[i].y - L.road_y(L.cans[i].x)) < 60 and not tank.taken.has(i): missed.append(k + 1)
	print("RESULT " + JSON.stringify({time = total, failed = failed, count = L.stops.size(), least = least, dry = dry, missed = missed, cans = "%d/%d" % [tank.taken.size(), L.cans.size()]}))
## Starts another copy of this test for one level and one car, and waits for its answer.
func ask(job: int) -> void:
	var out: Array = []; OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/test_levels.gd", "--", str(job), "+%d" % up], out)
	var r = JSON.parse_string(str(out[0]).get_slice("RESULT ", 1).get_slice("\n", 0)); lock.lock(); found[job] = r if r is Dictionary else {time = 0.0, failed = [0], count = 0, least = 0.0, dry = 0, missed = [], cans = ""}; lock.unlock()
func _init() -> void:
	runs = JSON.parse_string(FileAccess.get_file_as_string("res://tests/winning_runs.json")); var bad := 0; var head := "  "; var a := OS.get_cmdline_user_args()
	if a.size() and a[-1].begins_with("+"): up = int(a[-1]); a.resize(a.size() - 1)
	if a.size(): replay(int(a[0])); quit(); return
	var threads: Array[Thread] = []; var next := [defs.size() * cars.size()]   # long levels are at the end, so they start first
	for i in maxi(1, OS.get_processor_count() - 2):
		var th := Thread.new(); threads.append(th); th.start(func():
			while true:
				lock.lock(); next[0] -= 1; var job: int = next[0]; lock.unlock()
				if job < 0: return
				ask(job))
	for th in threads: th.wait_to_finish()
	print("minutes for a clean run")
	for id: String in cars: head += "%9s" % id
	print(head + "  stretches")
	for n in defs.size():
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
		for j in found: for k in (found[j].failed + found[j].missed if found[j].dry else found[j].failed): f.store_line("%d %s %d" % [j / cars.size() + 1, cars[j % cars.size()] + ("+%d" % up if up else ""), int(k)])
	print("ALL %d LEVELS PASS WITH ALL %d CARS" % [defs.size(), cars.size()] if bad == 0 else "%d RUNS FAILED" % bad)
	quit(1 if bad else 0)
