class_name Coach
extends RefCounted
## The teacher in the tutorial: gas, brake, jumping, petrol and a flip, one thing at a time.
## You can only go on after doing each thing. The road itself is at the bottom of levels.gd.

var step := "gas"
var text := ""        ## what the bubble says
var point := ""       ## what the arrow points at: "gas", "brake", "fuel" or nothing
var _held := 0.0; var _late := 0.0; var _from := 0.0; var _again := false
var _keys := not DisplayServer.is_touchscreen_available()   ## no touch screen? Then name the keys as well

## While you learn to brake, the gas does nothing.
func pedal(gas: int) -> int: return 0 if step == "brake" and gas > 0 else gas

## Called every frame. g is the game.
func watch(g, delta: float, brake: bool) -> void:
	var S: Sim = g.S; var L: Level = g.L; g.fuel.left = maxf(g.fuel.left, 10)   # the tank never runs dry in here
	if S.dead != "": text = "No problem! You go back to the last flag."; point = ""; _again = true; return
	match step:
		"gas":
			text = "Hold the RIGHT side to drive" + (" (or the right arrow key)" if _keys else ""); point = "gas"
			if S.x > L.stops[0].x + 420: step = "brake"
		"brake":
			text = "Now hold the LEFT side to stop" + (" (or the left arrow key)" if _keys else ""); point = "brake"
			_held = _held + delta if brake else 0.0
			if _held > 0.15 and absf(S.mvx) < 40: step = "jump"; g.sound.play("flip"); g.ui.shout("Nice!")
		"jump":
			point = "gas" if S.ground > 0 else ""
			if g.stop == 0: text = "Good! Hold the gas again and drive to the flag"
			elif S.ground <= 0: text = "Let go in the air to land on your wheels"; point = ""
			else: text = "Flags save your place. Take a run-up and jump the gap!"
			if g.stop >= 2: step = "fuel"; g.fuel.left = 30; g._flag_fuel = Fuel.new(L, g.fuel)
		"fuel":
			text = "Gas uses petrol, and you are almost out. Grab the red can!"; point = "fuel"
			if g.fuel.left > 50: text = "Full again! If you run out, you start over"; point = ""
			if g.stop >= 3: step = "flip"; _again = false
		"flip":
			var pad: Vector3 = L.tricks[0]; point = ""
			if S.trick and absf(S.spin) < 3.6: text = "Keep holding the gas to flip!"; point = "gas"
			elif S.trick: text = "Now let go!"
			else: text = "Almost! Hold the gas in the air until it says let go" if _again else "Now a flip! Hold the gas over the gold pad and in the air"; point = "gas"
			if g.flips > 0: step = "finish"; return
			_late = _late + delta if S.x > pad.x + 320 and S.ground > 0 and not S.trick else 0.0
			if _late > 0.5: _late = 0; _again = true; g.to_stop()
		"finish": text = "You did it! Drive to the finish"; point = "gas"
