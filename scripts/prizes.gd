class_name Prizes
## Crates and skins: what is inside, how rare it is, and what you must do to win one. Change the numbers here.

## chance = how many crates out of 100 have this skin. bits = the colours that fly off in a crash.
const SKINS := {
	"blaze": {name = "Blaze", rarity = "Common", chance = 15, kind = 0, bits = [Color("ff7a1f"), Color("2b2029")], color = Color("ff7a1f")},
	"frozen": {name = "Frozen", rarity = "Rare", chance = 10, kind = 1, bits = [Color("bfeaff"), Color("6cc3f2")], color = Color("4aaee8")},
	"galaxy": {name = "Galaxy", rarity = "Very rare", chance = 5, kind = 2, bits = [Color("b04bff"), Color("2a1a66")], color = Color("8a45e6")},
}
const FLIPS := 2            ## flips you must land for a crate
const TIME := 1.35          ## times par: the slowest run that still earns a crate, the same time as three stars
const EARLY_LEVELS := 2     ## levels 1 and 2 are easy, so together they give ...
const EARLY_CRATES := 2     ## ... only this many crates

## What is in the crate? luck goes from 0 to 1. Whatever is not a skin is a car: 70 out of 100.
static func roll(luck: float) -> String:
	var k := luck * 100
	for id: String in SKINS:
		k -= SKINS[id].chance
		if k < 0: return id
	return "car"
static func limit(par: float) -> float: return par * TIME
