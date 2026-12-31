class_name Prizes
## Coins, crates and skins: what is inside, how rare it is, and what you must do to win one. Change the numbers here.

## chance = how many crates out of 100 have this skin. bits = the colours that fly off in a crash.
const SKINS := {
	"blaze": {name = "Blaze", rarity = "Common", chance = 15, kind = 0, bits = [Color("ff7a1f"), Color("2b2029")], color = Color("ff7a1f")},
	"frozen": {name = "Frozen", rarity = "Rare", chance = 10, kind = 1, bits = [Color("bfeaff"), Color("6cc3f2")], color = Color("4aaee8")},
	"galaxy": {name = "Galaxy", rarity = "Very rare", chance = 5, kind = 2, bits = [Color("b04bff"), Color("2a1a66")], color = Color("8a45e6")},
}
const FLIPS := 2            ## flips you must land for a crate
const TIME := 1.15          ## times par: the slowest run that still earns a crate, the same time as three stars
const EARLY_LEVELS := 2     ## levels 1 and 2 are easy, so together they give ...
const EARLY_CRATES := 2     ## ... only this many crates

## What is in the crate? luck goes from 0 to 1. Whatever is not a skin is a car: 70 out of 100.
static func roll(luck: float) -> String:
	var k := luck * 100
	for id: String in SKINS:
		k -= SKINS[id].chance
		if k < 0: return id
	return "car"

## COINS. Every flip pays, and a bigger one pays more: nothing, single, double, triple and so on. The last number is for anything bigger.
const FLIP_COINS := [0, 10, 25, 50, 100, 150, 250]
const WIN_COINS := [10, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 80, 100]   ## for finishing the first, second ... level of a map. The first time pays double
const CRATE_COINS := [50, 150]     ## every crate has this many coins, from ... to ...
const DOUBLE_COINS := 150          ## and this many extra when you already have the prize
const PRICES := [100, 250, 500]    ## what the first, second and third speed upgrade of a car cost
static func flip_coins(turns: int) -> int: return FLIP_COINS[mini(turns, FLIP_COINS.size() - 1)]
static func win_coins(place: int, first: bool) -> int: return WIN_COINS[mini(place, WIN_COINS.size() - 1)] * (2 if first else 1)
static func crate_coins(is_new: bool) -> int: return randi_range(CRATE_COINS[0] / 10, CRATE_COINS[1] / 10) * 10 + (0 if is_new else DOUBLE_COINS)
static func limit(par: float) -> float: return par * TIME
