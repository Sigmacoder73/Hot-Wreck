extends SceneTree
## Drives into every kind of fork at many speeds, like a calm player, and shows where the car ends up.
## One letter for every 5 km/h, from 20 km/h up.
## O = over the top, u = through the cave, X = crashed near the trapdoor, x = crashed later on, . = the car cannot go that fast
## Run: godot --headless --path . --script res://tests/find_forks.gd
func _init() -> void:
	var a := OS.get_cmdline_user_args()   # a kind and a car, to try only those
	for kind in 3: for id: String in Level.CARS:
		if a.size() and (kind != int(a[0]) or id != a[1]): continue
		var L := Level.new({name = "", tip = "", theme = 0, par = 9, tricks = false, rooms = [Level.fork_spot.bind(kind)]}, id); var f: Dictionary = L.forks[0]; var line := ""
		for kmh in range(20, 185, 5):
			if kmh > Level.kmh(id): line += "."; continue
			var S := Sim.new(L); var want := kmh / Level.KMH; var way := "?"
			for i in 240 * 40:
				var gas := 0
				if S.ground > 0:   # before the hole: keep the speed. After it: an easy pace
					var aim: float = want if S.x < f.x0 else maxf(300, minf(want, 480)); gas = 1 if S.mvx < aim else -1 if S.mvx > aim + 60 else 0
				else: var lean := S.a + S.w * 0.3; gas = 1 if lean > 0.2 else -1 if lean < -0.2 else 0
				S.step(gas)
				if way == "?" and S.x > f.x0 + Level.HOLE + 150: way = "u" if S.y > L.road_y(S.x) + 40 else "O"
				if S.dead: way = "X" if S.x < f.x0 + 900 else "x"; break
				if S.win: break
			line += way if S.win or S.dead else "s"
		print("%d %-8s %s" % [kind, id, line])
	quit()
