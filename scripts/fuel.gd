class_name Fuel
extends RefCounted
## The petrol tank of one run. Pressing gas uses petrol, and cans on the road fill it up again.
## When it is empty the gas pedal stops working, and game.gd ends the run once the car has rolled to a stop.

const FULL := 100.0
const GAS := 5.0       ## used each second with the gas pressed (bigger = harder)
const IDLE := 0.8      ## used each second without gas
const CAN := 65.0      ## how much one can gives
const LOW := 25.0      ## from here the meter flashes

var L: Level
var left := FULL
var taken := {}        ## numbers of the cans that are gone
var _rate := 1.0

func _init(level: Level, from: Fuel = null) -> void:
	L = level; _rate = 1 / maxf(1, 110.0 / Level.kmh(L.car_id))   # slow cars need more time, so they use less
	if from: left = from.left; taken = from.taken.duplicate()
## Call before every physics step. Gives back the pedal that really works. true in got = a can was picked up.
var got := false
func use(S: Sim, gas: int) -> int:
	left = maxf(0, left - (GAS if gas > 0 else IDLE) * _rate * Sim.DT); got = false
	for i: int in L.can_grid.get(floori(S.x / 300), []):
		if taken.has(i): continue
		var c := L.cans[i]
		if absf(c.x - S.x) < L.car.wb + 34 and absf(c.y - S.y) < 90: taken[i] = true; left = minf(FULL, left + CAN); got = true
	return 0 if gas > 0 and left <= 0 else gas
