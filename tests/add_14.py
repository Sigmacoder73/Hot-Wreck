"""Grew every map from 8 levels to 14: rolls 6 new ones per map and slots them in by length. The other levels are left alone.
    python tests/add_14.py [fixes_14.json]
Fixes say which stretches to roll again, for example {"3.5": 2} for level 3 (as counted in the game), stretch 5.
It can be run again on the finished file: it replaces only its own levels."""
import json, re, sys
src = open("tests/make_levels.py", encoding="utf8").read()
exec(src.split("# name, map, seconds")[0]); exec("TRICKY = {" + src.split("TRICKY = {")[1].split("# the 30 second starters")[0])
ORDER = [0, 1, None, 2, None, 3, None, 4, None, 5, 6, None, None, 7]   # where the old 8 sit; None = a new one
SECS = [68, 95, 115, 145, 210, 230]   # length of the new ones without forks and trick pads
FORKS = [2, 2, 3, 3, 3, 4]
NAMES = [["Mud Run", "Log Jam", "Quarry Road", "Sky Hop", "Double Trouble", "Tumbleweed"],
         ["Snow Day", "Slip and Slide", "Icicle Alley", "Polar Hop", "Whiteout", "Yeti Trail"],
         ["Warm Toes", "Smoke Signal", "Magma Hop", "Red Alert", "Furnace Run", "Volcano Vault"],
         ["Life Raft", "Splash Zone", "Top Deck", "Anchor Drop", "Big Wave", "Captain's Run"]]
TIPS = [["Hills first, jumps after.", "Bumps and blocks. Keep your nose level.", "Climb the steps, then fly.", "Jump from island to island.", "Two big jumps back to back.", "A bit of everything. Watch your petrol."],
        ["Ice first, then fly.", "No grip here. Bring your speed with you.", "The bridges will not wait.", "Short hops on the snow.", "Stay calm on the ice.", "The long way over the mountain."],
        ["Watch the fire, then jump.", "Bubbles mean fire is coming.", "Hop over the lava.", "Hammers ahead. Time it right.", "Under the crushers as they rise.", "Everything here is hot. Good luck."],
        ["Bounce over the water.", "Do not get wet.", "Up and over the decks.", "Planks that fall, pools below.", "Bounces and bumps. Stay level.", "The last trip before the big one."]]
MIX = [[hill, bumps, jump, table, valley, hops, blocks, islands, double, tower, ledge, stairs, seesaw, stairs_jump, dipper],
       [ice_hill, jump, ice_bumps, seesaw, crumble, ice_jump, hops, ice_blocks, ice_slide, bridge_hop, ledge, stairs, crumble_jump, seesaw2, islands],
       [jump_geyser, geyser, boost, hammer, jump, hops, geyser3, jump_hammer, crumble, crusher, boost_hill, bridge_hop, hammer2, ledge, jump_crusher],
       [pool_bounce, jump, bumps, bounce_up, hops, crumble, bridge_hop, tower, seesaw, islands, double, ledge, crumble_jump, stairs, bounce2]]
def jumpy(code):   # the same changes that made the other levels jumpy
    code = re.sub(r"(ramp\([^)]*\)\.gap\([^)]*\))\.flat\((6[4-9]\d|[7-9]\d\d)\)(?=$|\.curve\(|\.flat\((?:80|9\d|[1-4]\d\d)\)\.(?!gap\(1?\d\d, 0\)|hammer|geyser|crusher|platform|crumble))", r"\1.land(\2)", code)
    code = re.sub(r"curve\((\d+), (\d+)\)(?=\.flat|$)", lambda m: f"ramp({m[1]}, {m[2]})" if int(m[2]) >= 60 else m[0], code)
    return re.sub(r"bumps\((\d+), (\d+), (\d+)\)", lambda m: f"bumps({m[1]}, {m[2]}, {round(int(m[3])*1.2)})", code)
fix = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else {}
def make(n, theme, k):
    R.seed(theme * 100 + k + 5000); d0 = .25 + .06 * k; d1 = .6 + .08 * k; secs = SECS[k]; pool = MIX[theme]
    bag = []; last = None; plan = []; t = 0
    while t < secs:
        room = []; rt = 0; want = R.uniform(6.5, 9)
        while rt < want:
            if not bag: bag = list(pool); R.shuffle(bag)
            p = bag.pop()
            if p is last and bag: bag.insert(0, p); p = bag.pop()
            room.append(p); last = p; rt += p(.5)[1]
        spice = [p for p in pool if p in TRICKY]
        if not TRICKY & set(room): p = R.choice(spice); room.insert(R.randint(0, len(room)), p); rt += p(.5)[1]
        plan.append(room); t += rt
    f = FORKS[k]; spots = [round(len(plan) * (j + 1) / (f + 1)) for j in range(f)]; kinds = [(k + j + theme) % 3 for j in range(f)]
    forks = ", ".join(f"{a}: {b}" for a, b in zip(spots, kinds))
    out = [f'\t\t{{name = "{NAMES[theme][k]}", theme = {theme}, par = {secs}, forks = {{{forks}}}, tip = "{TIPS[theme][k]}", rooms = [']
    for i, room in enumerate(plan):
        tries = fix.get(f"{n}.{i+1}", 0); R.seed(n * 977 + i + 1 + tries * 7919); d = (d0 + (d1 - d0) * i / max(1, len(plan) - 1)) * .85 ** tries
        out.append(f"\t\t\tfunc(b): b.{jumpy('.'.join(code(p, d)[0] for p in room))},  # {i+1}: {' + '.join(p.__name__ for p in room).replace('_', ' ')}")
    return "\n".join(out + ["\t\t]},"]) + "\n"
text = open("scripts/levels.gd", encoding="utf8").read(); head, rest = text.split("\treturn [\n", 1); body, tail = rest.split("\n\t]\n", 1); body += "\n"
levels = [m.group(0) for m in re.finditer(r"\t\t\{name = .*?\n\t\t\]\},\n", body, re.S)]; assert "".join(levels) == body, "levels.gd has something I do not understand"
mine = {n for row in NAMES for n in row}; old = [l for l in levels if re.search(r'name = "(.*?)"', l).group(1) not in mine]; assert len(old) == 32, len(old)
out = []
for theme in range(4):
    new = 0
    for place, o in enumerate(ORDER):
        if o is None: out.append(make(theme * 14 + place + 1, theme, new)); new += 1
        else: out.append(old[theme * 8 + o])
head = re.sub(r"## THE \d+ LEVELS.*", "## THE 56 LEVELS, fourteen for each map, from 50 seconds up to 6 minutes long.", head)
open("scripts/levels.gd", "w", encoding="utf8", newline="\n").write(head + "\treturn [\n" + "".join(out) + "\t]\n" + tail)
