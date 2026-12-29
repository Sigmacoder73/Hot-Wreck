"""Writes scripts/levels.gd: 16 levels made of short stretches, four levels for each map.
Run it only to make NEW levels: it replaces every change made by hand in levels.gd.
    python tests/make_levels.py [fixes.json]
fixes.json says which stretches to roll again, for example {"3.5": 2} for level 3, stretch 5."""
import json, random, sys
R = random.Random()
def u(a, b, step=10): return int(round(R.uniform(a, b) / step) * step)
def mix(a, b, d, step=2): return int(round((a + (b - a) * d * R.uniform(.75, 1.1)) / step) * step)
# Every set piece: (code, seconds it takes, height change). d = difficulty from 0 to 1
def hill(d):
    h = mix(50, 130, d); w = max(u(240, 340), h * 3); return f"curve({w}, {h}).flat({u(80,200)}).curve({w+40}, {-h})", 2.2, 0
def valley(d):
    h = mix(80, 190, d); w = h * 3 + 40; return f"curve({w}, {-h}).flat({u(60,140)}).curve({w+30}, {h})", 2.6, 0
def dipper(d):
    h = mix(150, 250, d); return f"curve({int(h*2.4)}, {-h}).flat(60).curve({int(h*1.7)}, {h//2}).flat(80).curve({int(h*1.6)}, {-(h//3)}).curve({int(h*2.4)}, {h-h//2+h//3})", 4.4, 0
def bumps(d):
    w = u(170, 240); return f"flat(100).bumps({R.randint(3,5)}, {w}, {int(w*(.17+.1*d))})", 3, 0
def ripple(d): return f"flat(80).bumps({R.randint(5,8)}, {u(90,120)}, {mix(9,15,d,1)})", 2, 0
def jump(d):
    h = mix(34, 50, d); g = mix(110, 175, d, 5); return f"flat({u(330,420)}).ramp(155, {h}).gap({g}, {-h}).flat({u(420,520)})", 3, 0
def double(d):
    a, b = jump(d * .8)[0], jump(d)[0]; return a + "." + b, 5.4, 0
def ledge(d):
    h = mix(60, 95, d); return f"flat(340).ramp(170, 62).gap({mix(140,185,d,5)}, {-h}).flat(420).curve(260, {h-62})", 3.4, 0
def table(d):
    h = mix(60, 110, d); return f"curve({h*3+40}, {h}).flat(220).gap({mix(60,105,d,5)}, {-(h//2)}).flat(320).curve(200, {-(h-h//2)})", 3.2, 0
def islands(d):
    g = mix(50, 78, d); return "flat(300)" + "".join(f".gap({g}, {R.choice([0,-6,-10])}).flat({u(230,330)})" for _ in range(R.randint(2, 4))) , 3.2, 0
def blocks(d):
    return "flat(90)" + "".join(f".block({u(70,120)}, {mix(11,17,d)}).flat({u(120,190)})" for _ in range(R.randint(2, 3))), 3.2, 0
def stairs(d):
    n = R.randint(3, 5); hs = [mix(11, 17, d) for _ in range(n)]
    return "flat(80)" + "".join(f".step({h}).flat({u(120,160)})" for h in hs) + f".flat(60).curve({sum(hs)*3+80}, {-sum(hs)})", 4.6, 0
def stairs_jump(d):
    hs = [mix(11, 17, d) for _ in range(3)]; s = sum(hs)
    return "flat(80)" + "".join(f".step({h}).flat(140)" for h in hs) + f".flat(260).ramp(150, 36).gap({mix(110,140,d,5)}, {-36-s//2}).flat(440).curve(180, {-(s-s//2)})", 5.4, 0
def seesaw(d):
    h = mix(40, 60, d); return f"flat(120).curve(190, {h}).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, {-h})", 3.6, 0
def seesaw2(d): return "flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50)", 5.2, 0
def crumble(d):
    n = R.randint(5, 9); w = 58; return f"flat({u(260,340)}).crumble({n}, {w}).gap({n*w}, 0).flat({u(240,340)})", 2.6, 0
def crumble2(d): return "flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300)", 3.4, 0
def crumble_jump(d): return f"flat(260).crumble(5, 60).gap(300, 0).flat(260).ramp(155, 42).gap({mix(110,150,d,5)}, -42).flat(440)", 4.2, 0
def ferry(d): return f"flat(150).gap(400, 0).platform({{x = -200, w = 240, ax = 84, T = {R.choice([5.5,6.0])}}}).flat(260)", 8, 0
def lift(d):
    h = u(90, 130); return f"flat(150).gap(230, {h}).platform({{x = -115, up = {-h//2}, w = 216, ay = {h//2+4}, T = 5.5}}).flat(240).curve({h*3}, {-h})", 7, 0
def boost(d):
    g = mix(300, 440, d); return f"flat(140).boost(130).ramp(200, 58).gap({g}, -58).flat(640)", 3.2, 0
def boost_hill(d):
    h = mix(150, 230, d); return f"flat(120).boost(130).curve({int(h*2.6)}, {h}).flat(260).curve({h*3}, {-h})", 3.4, 0
def boost2(d): return f"flat(140).boost(130).ramp(200, 56).gap({mix(280,360,d)}, -56).flat(560).boost(120).ramp(200, 60).gap({mix(300,400,d)}, -60).flat(660)", 5.6, 0
def hammer(d): return f"flat(300).hammer(0, 275, 215, 1.2, {R.choice([3.0,3.2,3.4])}, {R.choice([0,.8,1.6,2.4])}).flat(280)", 2.4, 0
def hammer2(d): return f"flat(320).hammer(0, 275, 215, 1.2, {R.choice([3.0,3.3])}, {R.choice([0,.6,1.2])}).flat(430).hammer(0, 275, 215, 1.2, 3.0, {R.choice([1,2,3])}).flat(280)", 4.4, 0
def crusher(d): return f"flat(300).crusher(0, 190, {u(90,110)}, 2.8, {R.choice([0,.25,.5,.75])}).flat(280)", 2.4, 0
def crusher2(d): return f"flat(320).crusher(0, 190, 90, 2.8, {R.choice([.1,.4,.7])}).flat(380).crusher(0, 190, 90, 2.8, {R.choice([0,.3,.6])}).flat(280)", 4.6, 0
def geyser(d): return f"flat(300).geyser(0, {u(50,80)}, {R.choice([2.6,3.0])}, {R.choice([0,.3,.6])}).flat(280)", 2, 0
def geyser3(d): return "flat(320)" + "".join(f".geyser(0, 50, 3.0, {p}).flat(330)" for p in R.choice([[0,.75,.5],[.5,.25,0],[.2,0,.8]])), 4.6, 0
def ice_hill(d):
    h = mix(45, 75, d); return f"flat(340).ice_start().curve(320, {h}).flat({u(100,180)}).curve(300, {-h}).ice_end().flat(140)", 3.6, 0
def ice_jump(d):
    h = mix(36, 46, d); return f"flat(360).ice_start().flat(180).ice_end().flat(60).ramp(150, {h}).gap({mix(110,145,d,5)}, {-h}).flat(280).ice_start().flat(240).ice_end().flat(80)", 3.6, 0
def ice_bumps(d): return f"flat(320).ice_start().bumps({R.randint(2,3)}, 230, {mix(22,34,d)}).ice_end().flat(120)", 3, 0
def ice_slide(d):
    h = mix(120, 190, d); return f"flat(80).ice_start().curve({h*3}, {-h}).flat(160).ice_end().curve({h*3}, {h})", 3.8, 0
def ice_blocks(d):   # brake before the ice, or the blocks throw you over
    h = mix(60, 110, d); return f"flat(120).ice_start().curve({h*3}, {-h}).flat(120).ice_end()" + "".join(f".block({u(80,120)}, {mix(11,17,d)}).flat({u(120,170)})" for _ in range(2)) + f".curve({h*3}, {h})", 4.6, 0
def moon_jump(d):
    h = mix(44, 60, d); return f"flat(330).ramp(180, {h}).gap({mix(210,320,d)}, {-h}).flat(560)", 3.8, 0
def moon_bumps(d): return f"flat(200).bumps(2, 270, {mix(40,58,d)}).flat(260)", 3.4, 0
def pool_bounce(d): return f"flat(300).bounce(120, {R.choice([360,380,400])}).gap({mix(170,240,d)}, 0).flat(560)", 3, 0
def bounce_up(d):
    h = mix(60, 85, d); return f"flat(280).bounce(130, {460+h}).flat(150).step({h}).flat(480).curve({h*3}, {-h})", 3.8, 0
def bounce2(d): return "flat(300).bounce(120, 340).flat(620).bounce(120, 380).gap(180, 0).flat(560)", 4.6, 0
# name, map, seconds, difficulty at start and end, tip, gravity, opening set pieces, the mix after that
LEVELS = [
 ("First Gear", 0, 57, 0, .3, "Hold the gas pedal to go. Flags save your place.", 0, [hill, ripple, jump], [hill, bumps, jump, valley, ripple, table]),
 ("Mind the Gap", 0, 114, .1, .55, "Take a run-up. In the air, gas lifts the nose and brake drops it.", 0, [jump, islands], [jump, ledge, islands, table, blocks, double, hill, ledge, valley, bumps]),
 ("Washboard", 0, 171, .2, .7, "Too fast and you will land on your roof.", 0, [bumps, ripple], [bumps, ripple, blocks, valley, stairs, jump, bumps, hill, table, seesaw]),
 ("The Big Dipper", 0, 318, .2, 1, "A long one! Use each drop to get up the other side.", 0, [dipper], [dipper, valley, jump, hill, ledge, bumps, islands, seesaw, dipper, double, blocks, crumble, boost_hill, table, stairs]),
 ("Seesaw", 1, 57, .1, .4, "Roll past the middle and let it tip.", 0, [seesaw, ice_hill], [seesaw, bumps, ice_hill, ledge, seesaw2, ice_blocks]),
 ("Crumble Bridge", 1, 114, .2, .6, "The planks fall. Do not stop.", 0, [crumble], [crumble, ice_blocks, crumble2, bumps, crumble_jump, ledge, seesaw, blocks, ice_slide, stairs]),
 ("Moon Buggy", 1, 171, .1, .8, "Low gravity. Land on your wheels.", 450, [moon_jump], [moon_jump, moon_bumps, valley, moon_jump, crumble, ice_slide, hill, table]),
 ("Black Ice", 1, 318, .2, 1, "A long one! No grip on the ice, so bring speed with you.", 0, [ice_hill, ice_jump], [ice_hill, ice_blocks, crumble, ice_slide, seesaw, stairs, ledge, ice_jump, blocks, crumble_jump, ferry, bumps, ice_blocks, islands, lift, boost_hill, ice_bumps, table]),
 ("Hot Rocks", 2, 57, .1, .4, "The ground bubbles before the fire comes up.", 0, [geyser, jump], [geyser, jump, hill, geyser, boost, geyser3]),
 ("Hammer Time", 2, 114, .2, .6, "Stop, watch the swing, then go.", 0, [hammer], [hammer, jump, geyser, hammer2, hill, crumble, hammer, bumps]),
 ("Launch Pad", 2, 171, .2, .7, "Stay on the gas over the green pads.", 0, [boost], [boost, geyser, boost_hill, jump, boost2, valley, hammer, islands, boost, crumble]),
 ("Crush Hour", 2, 318, .2, 1, "A long one! Go under the crushers as they rise.", 0, [crusher], [crusher, jump, geyser, crusher2, boost, hammer, crumble_jump, crusher, valley, geyser3, seesaw, crusher2, ledge, hammer2, islands, boost_hill]),
 ("Pool Party", 3, 57, .1, .4, "Bouncy pads throw you over the pools.", 0, [pool_bounce, hill], [pool_bounce, bumps, bounce_up, jump, crumble, stairs]),
 ("School Run", 3, 114, .2, .6, "Win this one to earn the Super Car.", 0, [jump, crumble], [crumble, jump, pool_bounce, hill, seesaw, bounce_up, crumble_jump, bumps, islands]),
 ("Monster Stairs", 3, 171, .3, .8, "Climb the steps, then slow down for the bumps.", 0, [stairs], [stairs, blocks, stairs_jump, bounce_up, bumps, stairs, crumble, jump, pool_bounce, stairs_jump, seesaw]),
 ("Total Wreck", 3, 318, .3, 1, "A long one! Everything at once. Good luck.", 0, [bumps, boost], [boost, hammer, crumble, crusher, seesaw, jump, bounce2, stairs, hammer2, pool_bounce, ledge, crusher2, dipper, ferry, boost2, crumble_jump, stairs_jump, islands, lift, bounce_up]),
]
TRICKY = {hammer, hammer2, geyser, geyser3, crusher, crusher2, boost, boost2, boost_hill, ledge, stairs, stairs_jump, blocks, pool_bounce, bounce_up, bounce2, ice_blocks, moon_jump, moon_bumps, islands, bumps, double, ferry, lift}
def code(piece, d):
    c = piece(d)
    # islands sink a little; climb back so the whole level stays level
    import re
    up = sum(int(m) for m in re.findall(r"gap\(\d+, (-?\d+)\)", c[0])) + sum(int(m) for m in re.findall(r"(?:curve|ramp)\(\d+, (-?\d+)\)", c[0])) + sum(int(m) for m in re.findall(r"\bstep\((\d+)\)", c[0]))
    return (c[0] + (f".curve({max(140, abs(up)*4)}, {-up})" if up else ""), c[1], 0)
fix = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else {}
scale = fix.get("scale", {})
out = ['class_name Levels', '## THE 16 LEVELS, four for each map: about 1, 2, 3 and then 5 to 6 minutes long.', '## A level is a list of stretches with a checkpoint flag between them. Each stretch is a chain of road pieces, read left to right.',
 '## flat(length)  curve(length, up)  ramp(length, up) launches the car  gap(width, up)  See level.gd for all the pieces.', '## theme picks the map: 0 earth, 1 snow, 2 lava falls, 3 cruise ship. par is a good time in seconds.', '## Change a number, press F5 in Godot, and see what happens. Then run tests/find_win.gd to check it can still be won.', '', 'static func all() -> Array:', '	return [']
for n, (name, theme, secs, d0, d1, tip, g, opening, pool) in enumerate(LEVELS, 1):
    secs *= scale.get(str(n), 1); rooms = []; t = 0; R.seed(n * 1000); bag = []; last = None; first = list(opening); plan = []
    base = None; more = fix.get("more", {}).get(str(n), 0)  # more: extra stretches at the end, the others stay the same
    while base is None or len(plan) < base + more:
        if t >= secs and base is None: base = len(plan); continue
        room = []; rt = 0; want = R.uniform(9, 13)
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
