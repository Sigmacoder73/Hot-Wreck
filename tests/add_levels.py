"""Rolls the 12 in-between levels (1:30, 2:30 and 3:30 on every map) and puts them into scripts/levels.gd.
The other levels are left alone. It uses the set pieces from make_levels.py.
    python tests/add_levels.py [fixes_between.json]
The fixes say which stretches to roll again, for example {"3.5": 2} for level 3 (as counted in the game), stretch 5."""
import json, re, sys
src = open("tests/make_levels.py", encoding="utf8").read()
exec(src.split("# name, map, seconds")[0]); exec("TRICKY = {" + src.split("TRICKY = {")[1].split("# the 30 second starters")[0])
# level number: name, map, seconds without the trick pads, difficulty at start and end, tip, opening pieces, the mix after that
NEW = {
 3: ("Hop Along", 0, 84, .2, .65, "Two small jumps in a row. Land, then go again.", [hops], [hill, hops, bumps, table, jump, islands, valley, jump]),
 5: ("Rooftops", 0, 138, .35, .85, "Jump up, drive across, drop down.", [tower], [tower, bumps, ledge, table, jump, stairs, hill, double, islands, seesaw]),
 7: ("Rough Road", 0, 192, .4, .95, "Take the bumps slowly and the jumps fast.", [blocks, jump], [blocks, bumps, jump, stairs_jump, tower, seesaw, hops, dipper, ledge, crumble, table, double, boost_hill]),
 11: ("Cold Start", 1, 84, .3, .7, "Roll over the ice. Turning the wheels does not help much.", [ice_hill], [ice_hill, jump, ice_bumps, seesaw, crumble, ice_jump, hops, bumps]),
 13: ("Frozen Steps", 1, 138, .4, .9, "Climb gently, then use the ice to speed up.", [stairs], [stairs, ice_jump, ice_blocks, hops, ice_slide, bridge_hop, stairs_jump, bumps, ledge, seesaw]),
 15: ("Avalanche", 1, 192, .4, 1, "Down the ice, and straight up the other side.", [ice_slide, jump], [ice_slide, tower, crumble_jump, ice_blocks, ledge, ice_jump, seesaw2, hops, boost_hill, ice_hill, islands, double, bumps]),
 19: ("Steam Jump", 2, 84, .3, .7, "Jump first, then watch for the fire.", [jump_geyser], [jump_geyser, bumps, geyser, hops, hammer, jump, boost]),
 21: ("Fire Walk", 2, 138, .4, .9, "Three fires in a row. Stop between them if you need to.", [geyser3], [geyser3, jump, crumble, jump_hammer, boost, tower, crusher, bridge_hop, bumps, jump_geyser]),
 23: ("Pressure Cooker", 2, 192, .4, 1, "Wait until it goes up, then drive under it.", [crusher, jump], [jump_crusher, hammer2, hops, boost, geyser3, ledge, crusher2, crumble_jump, tower, boost_hill, jump_hammer, seesaw, double]),
 27: ("Sun Deck", 3, 84, .3, .7, "Bounce up to the top deck.", [bounce_up], [bounce_up, jump, bumps, pool_bounce, hops, crumble, stairs]),
 29: ("Belly Flop", 3, 138, .4, .9, "Long pools! Take a good run-up.", [pool_bounce, jump], [pool_bounce, double, bridge_hop, bumps, tower, bounce_up, islands, ledge, crumble_jump, seesaw]),
 31: ("Rough Seas", 3, 192, .45, 1, "Bumps, bounces and pools. Keep the car level.", [bumps, bounce2], [bounce2, hops, stairs_jump, boost, tower, crumble_jump, bumps, pool_bounce, jump_hammer, ledge, seesaw2, bounce_up, double, crusher]),
}
fix = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else {}
def make(n):
    name, theme, secs, d0, d1, tip, first, pool = NEW[n]; R.seed(n * 1777); first = list(first); bag = []; last = None; plan = []; t = 0
    while t < secs:
        room = []; rt = 0; want = R.uniform(6.5, 9)
        while rt < want:
            if first: p = first.pop(0)
            else:
                if not bag: bag = list(pool); R.shuffle(bag)
                p = bag.pop()
                if p is last and bag: bag.insert(0, p); p = bag.pop()
            room.append(p); last = p; rt += p(.5)[1]
        spice = [p for p in pool if p in TRICKY]
        if not TRICKY & set(room): p = R.choice(spice); room.insert(R.randint(0, len(room)), p); rt += p(.5)[1]
        plan.append(room); t += rt
    out = [f'		{{name = "{name}", theme = {theme}, par = {fix.get("par", {}).get(str(n), secs)}, tip = "{tip}", rooms = [']
    for k, room in enumerate(plan):
        tries = fix.get(f"{n}.{k+1}", 0); R.seed(n * 1777 + k + 1 + tries * 7919); d = (d0 + (d1 - d0) * k / max(1, len(plan) - 1)) * .88 ** tries
        out.append(f"			func(b): b.{'.'.join(code(p, d)[0] for p in room)},  # {k+1}: {' + '.join(p.__name__ for p in room).replace('_', ' ')}")
    return "\n".join(out + ["		]},"]) + "\n"
text = open("scripts/levels.gd", encoding="utf8").read(); head, rest = text.split("	return [\n"); body, tail = rest.rsplit("	]\n", 1)
levels = [m.group(0) for m in re.finditer(r"\t\t\{name = .*?\n\t\t\]\},\n", body, re.S)]; assert "".join(levels) == body, "levels.gd has something I do not understand"
mine = {v[0] for v in NEW.values()}; old = [l for l in levels if re.search(r'name = "(.*?)"', l).group(1) not in mine]; assert len(old) == 20
out = []
for n in range(1, 33): out.append(make(n) if n in NEW else old.pop(0))
head = re.sub(r"## THE \d+ LEVELS.*", "## THE 32 LEVELS, eight for each map: about 0:30, 1:00, 1:30, 2:00, 2:30, 3:00, 3:30 and 5 to 6 minutes long.", head)
open("scripts/levels.gd", "w", encoding="utf8", newline="\n").write(head + "	return [\n" + "".join(out) + "	]\n" + tail)
