"""Writes scripts/levels.gd: 16 levels made of short stretches, plus the hand-made 30 second starter of each map.
The numbers in fixes.json count only the 16.
Run it only to make NEW levels: it replaces every change made by hand in levels.gd.
    python tests/make_levels.py [fixes.json]
fixes.json says which stretches to roll again, for example {"3.5": 2} for level 3, stretch 5."""
import json, random, sys
# levels.gd now also has the 12 levels from add_levels.py. Run that one again after this one.
R = random.Random()
def u(a, b, step=10): return int(round(R.uniform(a, b) / step) * step)
def mix(a, b, d, step=2): return int(round((a + (b - a) * d * R.uniform(.75, 1.1)) / step) * step)
# Every set piece: (code, seconds it takes, height change). d = difficulty from 0 to 1
def hill(d):
    h = mix(70, 160, d); w = max(u(240, 320), int(h * 2.5)); return f"curve({w}, {h}).flat({u(80,200)}).curve({w+40}, {-h})", 2.2, 0
def valley(d):
    h = mix(80, 190, d); w = h * 3 + 40; return f"curve({w}, {-h}).flat({u(60,140)}).curve({w+30}, {h})", 2.6, 0
def dipper(d):
    h = mix(150, 250, d); return f"curve({int(h*2.4)}, {-h}).flat(60).curve({int(h*1.7)}, {h//2}).flat(80).curve({int(h*1.6)}, {-(h//3)}).curve({int(h*2.4)}, {h-h//2+h//3})", 4.4, 0
def bumps(d):
    w = u(180, 250); return f"flat(100).bumps({R.randint(3,5)}, {w}, {int(w*(.17+.12*d))}).flat(200)", 3, 0
def ripple(d): return f"flat(80).bumps({R.randint(5,8)}, {u(90,120)}, {mix(9,16,d,1)})", 2, 0
def jump(d):   # the big one: a steep ramp, a long flight, then room to land
    h = mix(56, 84, d); g = mix(200, 350, d, 5); return f"flat({u(380,460)}).ramp(175, {h}).gap({g}, {-h}).flat({u(660,760)})", 4, 0
def double(d):
    a, b = jump(d * .8)[0], jump(d)[0]; return a + "." + b, 7.4, 0
def hops(d):   # jump, land on an island, jump again: too fast and you fly right over it
    h = mix(46, 66, d); g = mix(170, 270, d, 5); return f"flat(400).ramp(165, {h}).gap({g}, {-h}).flat({u(560,620)}).ramp(165, {h}).gap({g}, {-h}).flat(700)", 6.6, 0
def tower(d):   # jump up onto a high roof, then drop off the other side
    h = mix(60, 82, d); s = mix(20, 50, d); return f"flat(420).ramp(175, {h}).gap({mix(170,250,d,5)}, {s-h}).flat({u(560,660)}).gap({mix(110,190,d,5)}, {-s-10}).flat(560)", 6, 0
def ledge(d):
    h = mix(90, 150, d); return f"flat(380).ramp(180, 74).gap({mix(240,360,d,5)}, {-h}).flat(700).curve(260, {h-74})", 4.6, 0
def table(d):
    h = mix(80, 140, d); return f"curve({h*3+40}, {h}).flat(240).gap({mix(110,190,d,5)}, {-(h//2)}).flat(480).curve(240, {-(h-h//2)})", 3.8, 0
def islands(d):
    g = mix(80, 128, d); return "flat(340)" + "".join(f".gap({g}, {R.choice([-8,-12,-16])}).flat({u(240,330)})" for _ in range(R.randint(3, 4))) , 3.6, 0
def blocks(d):
    return "flat(90)" + "".join(f".block({u(70,120)}, {mix(12,21,d)}).flat({u(120,190)})" for _ in range(R.randint(2, 4))), 3.2, 0
def stairs(d):
    n = R.randint(3, 5); hs = [mix(12, 21, d) for _ in range(n)]
    return "flat(80)" + "".join(f".step({h}).flat({u(120,160)})" for h in hs) + f".flat(60).curve({sum(hs)*3+80}, {-sum(hs)})", 4.6, 0
def stairs_jump(d):
    hs = [mix(11, 17, d) for _ in range(3)]; s = sum(hs)
    return "flat(80)" + "".join(f".step({h}).flat(140)" for h in hs) + f".flat(300).ramp(170, 62).gap({mix(190,300,d,5)}, {-62-s//2}).flat(680).curve(180, {-(s-s//2)})", 6.4, 0
def seesaw(d):
    h = mix(40, 60, d); return f"flat(120).curve(190, {h}).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, {-h})", 3.6, 0
def seesaw2(d): return "flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50)", 5.2, 0
def crumble(d):
    n = R.randint(6, 10); w = 58; return f"flat({u(260,340)}).crumble({n}, {w}).gap({n*w}, 0).flat({u(240,340)})", 2.6, 0
def crumble2(d): return "flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300)", 3.4, 0
def crumble_jump(d): return f"flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap({mix(190,320,d,5)}, -66).flat(700)", 5.4, 0
def ferry(d): return f"flat(150).gap(400, 0).platform({{x = -200, w = 240, ax = 84, T = {R.choice([5.5,6.0])}}}).flat(260)", 8, 0
def lift(d):
    h = u(90, 130); return f"flat(150).gap(230, {h}).platform({{x = -115, up = {-h//2}, w = 216, ay = {h//2+4}, T = 5.5}}).flat(240).curve({h*3}, {-h})", 7, 0
def boost(d):
    g = mix(480, 740, d, 10); return f"flat(140).boost(130).ramp(210, 74).gap({g}, -74).flat(1150)", 4.6, 0
def boost_hill(d):
    h = mix(160, 250, d); return f"flat(120).boost(130).curve({int(h*2.6)}, {h}).flat(260).curve({h*3}, {-h})", 3.4, 0
def boost2(d): return f"flat(140).boost(130).ramp(210, 70).gap({mix(440,620,d,10)}, -70).flat(1050).boost(120).ramp(210, 76).gap({mix(480,680,d,10)}, -76).flat(1150)", 8.4, 0
def hammer(d): return f"flat(300).hammer(0, 275, 215, 1.2, {R.choice([2.5,2.7,2.9])}, {R.choice([0,.8,1.6,2.4])}).flat(280)", 2.4, 0
def hammer2(d): return f"flat(320).hammer(0, 275, 215, 1.2, {R.choice([2.6,2.9])}, {R.choice([0,.6,1.2])}).flat(430).hammer(0, 275, 215, 1.2, 2.7, {R.choice([1,2,3])}).flat(280)", 4.4, 0
def crusher(d): return f"flat(300).crusher(0, 190, {u(100,120)}, 2.5, {R.choice([0,.25,.5,.75])}).flat(280)", 2.4, 0
def crusher2(d): return f"flat(320).crusher(0, 190, 100, 2.5, {R.choice([.1,.4,.7])}).flat(380).crusher(0, 190, 100, 2.5, {R.choice([0,.3,.6])}).flat(280)", 4.6, 0
def geyser(d): return f"flat(300).geyser(0, {u(60,90)}, {R.choice([2.4,2.7])}, {R.choice([0,.3,.6])}).flat(280)", 2, 0
def geyser3(d): return "flat(320)" + "".join(f".geyser(0, 60, 2.7, {p}).flat(330)" for p in R.choice([[0,.75,.5],[.5,.25,0],[.2,0,.8]])), 4.6, 0
def ice_hill(d):
    h = mix(45, 75, d); return f"flat(340).ice_start().curve(320, {h}).flat({u(100,180)}).curve(300, {-h}).ice_end().flat(140)", 3.6, 0
def ice_jump(d):
    h = mix(54, 72, d); return f"flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, {h}).gap({mix(180,290,d,5)}, {-h}).flat(480).ice_start().flat(240).ice_end().flat(80)", 3.6, 0
def ice_bumps(d): return f"flat(320).ice_start().bumps({R.randint(2,3)}, 230, {mix(22,34,d)}).ice_end().flat(120)", 3, 0
def ice_slide(d):
    h = mix(120, 190, d); return f"flat(80).ice_start().curve({h*3}, {-h}).flat(160).ice_end().curve({h*3}, {h})", 3.8, 0
def ice_blocks(d):   # brake before the ice, or the blocks throw you over
    h = mix(60, 110, d); return f"flat(120).ice_start().curve({h*3}, {-h}).flat(120).ice_end()" + "".join(f".block({u(80,120)}, {mix(11,17,d)}).flat({u(120,170)})" for _ in range(2)) + f".curve({h*3}, {h})", 4.6, 0
def moon_jump(d):
    h = mix(60, 84, d); return f"flat(380).ramp(185, {h}).gap({mix(300,470,d,5)}, {-h}).flat(860)", 5.6, 0
def moon_bumps(d): return f"flat(200).bumps(2, 270, {mix(40,58,d)}).flat(260)", 3.4, 0
def pool_bounce(d): return f"flat(300).bounce(120, {R.choice([350,370,390])}).gap({mix(260,430,d,5)}, 0).flat(720)", 4, 0
def bounce_up(d):
    h = mix(90, 140, d); return f"flat(280).bounce(130, {330+h}).flat(150).step({h}).flat(480).curve({h*3}, {-h})", 3.8, 0
def bounce2(d): return "flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720)", 6.4, 0
def jump_geyser(d): return f"{jump(d*.7)[0]}.geyser(0, 70, 2.6, {R.choice([0,.3,.6])}).flat(280)", 5.6, 0
def jump_hammer(d): return f"{jump(d*.7)[0]}.hammer(0, 275, 215, 1.2, 2.8, {R.choice([0,.8,1.6,2.4])}).flat(280)", 5.6, 0
def jump_crusher(d): return f"{jump(d*.7)[0]}.crusher(0, 190, 100, 2.5, {R.choice([0,.25,.5,.75])}).flat(280)", 5.8, 0
def bridge_hop(d): return f"flat(400).ramp(165, 54).gap({mix(170,230,d,5)}, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320)", 5, 0
# name, map, seconds, difficulty at start and end, tip, gravity, opening set pieces, the mix after that
LEVELS = [
 ("First Gear", 0, 57, .1, .5, "Let go of the gas in the air, or you will flip over!", 0, [hill, jump], [hill, bumps, jump, table, jump, valley]),
 ("Mind the Gap", 0, 114, .3, .8, "Take a run-up. In the air, gas lifts the nose and brake drops it.", 0, [jump, islands], [jump, hops, islands, ledge, table, double, hill, tower, blocks, bumps]),
 ("Washboard", 0, 171, .4, .9, "Too fast and you will land on your roof.", 0, [bumps, jump], [bumps, hops, blocks, jump, stairs, tower, bumps, hill, ledge, seesaw, stairs_jump]),
 ("The Big Dipper", 0, 318, .4, 1.1, "A long one! Use each drop to get up the other side.", 0, [dipper], [dipper, jump, hops, hill, ledge, bumps, islands, bridge_hop, seesaw, dipper, double, tower, crumble, boost_hill, table, stairs_jump]),
 ("Seesaw", 1, 57, .3, .6, "Roll past the middle and let it tip.", 0, [seesaw, jump], [seesaw, bumps, ice_jump, ledge, seesaw2, ice_blocks]),
 ("Crumble Bridge", 1, 114, .4, .8, "The planks fall. Do not stop.", 0, [crumble], [crumble, bridge_hop, crumble2, bumps, crumble_jump, ledge, seesaw, ice_jump, tower, ice_blocks]),
 ("Moon Buggy", 1, 171, .3, 1, "Even less gravity here. Land on your wheels.", 300, [moon_jump], [moon_jump, moon_bumps, valley, moon_jump, crumble, hops, hill, table]),
 ("Black Ice", 1, 318, .4, 1.1, "A long one! No grip on the ice, so bring speed with you.", 0, [ice_hill, ice_jump], [ice_hill, ice_blocks, bridge_hop, ice_slide, jump, stairs_jump, ledge, ice_jump, hops, crumble_jump, ferry, bumps, ice_blocks, islands, lift, boost_hill, ice_bumps, tower]),
 ("Hot Rocks", 2, 57, .3, .6, "The ground bubbles before the fire comes up.", 0, [geyser, jump], [geyser, jump, boost, geyser3, jump_geyser]),
 ("Hammer Time", 2, 114, .4, .8, "Stop, watch the swing, then go.", 0, [hammer], [hammer, jump, jump_geyser, hammer2, jump_hammer, crumble, hops, bumps]),
 ("Launch Pad", 2, 171, .4, .9, "Stay on the gas over the green pads.", 0, [boost], [boost, jump_geyser, boost_hill, hops, boost2, ledge, jump_hammer, islands, boost, bridge_hop]),
 ("Crush Hour", 2, 318, .4, 1.1, "A long one! Go under the crushers as they rise.", 0, [crusher], [crusher, jump, jump_geyser, crusher2, boost, jump_hammer, crumble_jump, jump_crusher, tower, geyser3, seesaw, crusher2, ledge, hammer2, hops, boost_hill]),
 ("Pool Party", 3, 57, .3, .6, "Bouncy pads throw you over the pools.", 0, [pool_bounce, jump], [pool_bounce, bumps, bounce_up, jump, bridge_hop, hops]),
 ("School Run", 3, 114, .4, .8, "Pools ahead. Keep your speed up.", 0, [jump, crumble], [crumble, hops, pool_bounce, tower, seesaw, bounce_up, crumble_jump, bumps, islands, double]),
 ("Monster Stairs", 3, 171, .5, 1, "Climb the steps, then slow down for the bumps.", 0, [stairs], [stairs, hops, stairs_jump, bounce_up, bumps, tower, crumble, jump, pool_bounce, stairs_jump, blocks]),
 ("Total Wreck", 3, 318, .5, 1.1, "A long one! Everything at once. Good luck.", 0, [bumps, boost], [boost, jump_hammer, bridge_hop, jump_crusher, seesaw, double, bounce2, stairs_jump, hammer2, pool_bounce, ledge, crusher2, dipper, ferry, boost2, crumble_jump, tower, hops, lift, bounce_up]),
]
TRICKY = {hops, tower, jump_geyser, jump_hammer, jump_crusher, bridge_hop, hammer, hammer2, geyser, geyser3, crusher, crusher2, boost, boost2, boost_hill, ledge, stairs, stairs_jump, blocks, pool_bounce, bounce_up, bounce2, ice_blocks, moon_jump, moon_bumps, islands, bumps, double, ferry, lift}
def code(piece, d):
    c = piece(d)
    # islands sink a little; climb back so the whole level stays level
    import re
    up = sum(int(m) for m in re.findall(r"gap\(\d+, (-?\d+)\)", c[0])) + sum(int(m) for m in re.findall(r"(?:curve|ramp)\(\d+, (-?\d+)\)", c[0])) + sum(int(m) for m in re.findall(r"\bstep\((\d+)\)", c[0]))
    return (c[0] + (f".curve({max(140, abs(up)*4)}, {-up})" if up else ""), c[1], 0)
# the 30 second starters, made by hand: map -> name, tip, stretches
STARTERS = {
 0: [
  "Warm Up",
  "Right side is gas, left side is brake.",
  [
   "curve(260, 70).flat(160).curve(300, -70).flat(420).ramp(175, 54).gap(180, -54).flat(700)",
   "flat(100).bumps(3, 220, 36).flat(200).curve(260, 70).flat(240).gap(100, -35).flat(480).curve(240, -35)",
   "flat(420).ramp(175, 56).gap(190, -56).flat(700).curve(300, -80).flat(90).curve(330, 80)"
  ]
 ],
 1: [
  "First Frost",
  "Ice has no grip, so get your speed up first.",
  [
   "flat(340).ice_start().curve(320, 45).flat(140).curve(300, -45).ice_end().flat(540).ramp(175, 56).gap(200, -56).flat(700)",
   "flat(120).curve(190, 42).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -42).flat(280).crumble(6, 58).gap(348, 0).flat(300)",
   "flat(420).ramp(175, 60).gap(220, -60).flat(800).bumps(3, 220, 38).flat(200)"
  ]
 ],
 2: [
  "Small Spark",
  "Wait for the fire to go down, then drive.",
  [
   "flat(300).geyser(0, 60, 2.7, 0.3).flat(680).ramp(175, 58).gap(210, -58).flat(700)",
   "flat(140).boost(130).ramp(210, 74).gap(480, -74).flat(1150)",
   "flat(300).hammer(0, 275, 215, 1.2, 2.9, 0.8).flat(700).ramp(175, 60).gap(220, -60).flat(700)"
  ]
 ],
 3: [
  "All Aboard",
  "The bouncy pads throw you over the pools.",
  [
   "flat(300).bounce(120, 350).gap(260, 0).flat(820).bumps(3, 220, 38).flat(200)",
   "flat(400).ramp(165, 50).gap(190, -50).flat(600).ramp(165, 50).gap(190, -50).flat(700)",
   "flat(280).bounce(130, 425).flat(150).step(95).flat(480).curve(285, -95)"
  ]
 ]
}
fix = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else {}
scale = fix.get("scale", {})
out = ['class_name Levels', '## THE 20 LEVELS, five for each map: about 30 seconds, then 1, 2, 3 and 5 to 6 minutes long.', '## A level is a list of stretches with a checkpoint flag between them. Each stretch is a chain of road pieces, read left to right.',
 '## flat(length)  curve(length, up)  ramp(length, up) launches the car  gap(width, up)  See level.gd for all the pieces.', '## theme picks the map: 0 earth, 1 snow, 2 lava falls, 3 cruise ship. par is a good time in seconds, without the trick pads that level.gd adds at the end.', '## Change a number, press F5 in Godot, and see what happens. Then run tests/find_win.gd to check it can still be won.', '', 'static func all() -> Array:', '	return [']
for n, (name, theme, secs, d0, d1, tip, g, opening, pool) in enumerate(LEVELS, 1):
    if (n - 1) % 4 == 0:
        s = STARTERS[theme]; out.append(f'		{{name = "{s[0]}", theme = {theme}, par = 21, tip = "{s[1]}", rooms = [  # the 30 second starter'); out += [f"			func(b): b.{r}," for r in s[2]] + ["		]},"]
    secs *= scale.get(str(n), 1); rooms = []; t = 0; R.seed(n * 1000); bag = []; last = None; first = list(opening); plan = []
    base = None; more = fix.get("more", {}).get(str(n), 0)  # more: extra stretches at the end, the others stay the same
    while base is None or len(plan) < base + more:
        if t >= secs and base is None: base = len(plan); continue
        room = []; rt = 0; want = R.uniform(6.5, 9)
        while rt < want:
            if first: p = first.pop(0)
            else:
                if not bag: bag = list(pool); R.shuffle(bag)
                p = bag.pop()
                if p is last and bag: bag.insert(0, p); p = bag.pop()
            if p in (ferry, lift):   # waiting for a platform is a stretch of its own
                if room: bag.append(p); break
                room = [p]; rt = 9; break
            room.append(p); last = p; rt += p(.5)[1]
        spice = [p for p in pool if p in TRICKY and p not in (ferry, lift)]   # every stretch needs something to think about
        if n > 1 and spice and not TRICKY & set(room): p = R.choice(spice); room.insert(R.randint(0, len(room)), p); rt += p(.5)[1]
        plan.append(room); t += rt
    for k, room in enumerate(plan):
        d = d0 + (d1 - d0) * min(1, k / max(1, base - 1)); tries = fix.get(f"{n}.{k+1}", 0); R.seed(n * 1000 + k + 1 + tries * 7919); d *= .88 ** tries
        rooms.append((".".join(code(p, d)[0] for p in room), " + ".join(p.__name__ for p in room)))
    out.append(f'		{{name = "{name}", theme = {theme}, par = {fix.get("par", {}).get(str(n), secs)},{f" g = {g}," if g else ""} tip = "{tip}", rooms = [')
    out += [f"			func(b): b.{c},  # {k+1}: {what.replace('_', ' ')}" for k, (c, what) in enumerate(rooms)]
    out.append("		]},")
out.append("	]")
open("scripts/levels.gd", "w", encoding="utf8", newline="\n").write("\n".join(out) + "\n")
