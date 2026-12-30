# Hot Wreck: Crazy Car Stunts

A 3D cartoon stunt driving game. Jump the gaps, dodge the hammers, and try to land on your wheels.

**[Play it in your browser](https://hotwreck.vercel.app)**

![The Hot Wreck main screen](docs/home.jpg)

- **4 maps:** Earth, Snow, Lava Falls and a Cruise Ship
- **32 levels** with checkpoints, from 50 seconds to 6 minutes long
- A short tutorial that teaches the pedals, petrol and flips
- **7 cars** to earn, each with its own speed and feel
- **3 skins** to find in prize crates: Blaze, Frozen and Galaxy
- **Coins** for flips, wins and crates, and speed upgrades to spend them on
- **Two roads** in every level, at least twice: stay on top or go underground, past buried secrets
- A petrol tank to keep filled
- Low gravity, big jumps and plenty of crashes

![The buggy flying over a pool on the cruise ship](docs/jump.jpg)

## How to play

The first time you press PLAY, a short tutorial shows you everything. You can play it again from the map screen.

There are only two pedals. Get to the end of the level without wrecking your car.

The rocket on the back fills up while you fly. Press **Space** (or tap **NITRO**) for a huge boost.

| | Phone | Keyboard |
|---|---|---|
| Gas | Right side of the screen | Right arrow or D |
| Brake | Left side of the screen | Left arrow or A |
| Back to the last checkpoint | Round arrow button | R |
| Pause | Pause button | Esc or P |

**Tips**

- In the air, gas lifts the nose and brake drops it.
- Let go of the gas on big jumps. If you hold it the whole way, you will flip over.
- Flags save your place, so a crash only takes you back to the last one.
- Fast is not always best. Watch how a hammer or crusher moves, then go.

## The maps

Finish all eight levels of a map to open the next one. They get longer as you go: 0:50, 1:30, 2:00, 2:30, 3:00, 3:45, 4:00 and then 6 minutes.

| Earth | Snow |
|---|---|
| ![Earth](docs/earth.jpg) | ![Snow](docs/snow.jpg) |
| Warm Up, First Gear, Hop Along, Mind the Gap, Rooftops, Washboard, Rough Road, The Big Dipper | First Frost, Seesaw, Cold Start, Crumble Bridge, Frozen Steps, Moon Buggy, Avalanche, Black Ice |

| Lava Falls | Cruise Ship |
|---|---|
| ![Lava Falls](docs/lava.jpg) | ![Cruise Ship](docs/ship.jpg) |
| Small Spark, Hot Rocks, Steam Jump, Hammer Time, Fire Walk, Launch Pad, Pressure Cooker, Crush Hour | All Aboard, Pool Party, Sun Deck, School Run, Belly Flop, Monster Stairs, Rough Seas, Total Wreck |

## The cars

![Picking a car](docs/garage.jpg)

| Car | Top speed | How to get it |
|---|---|---|
| Buggy | 110 km/h | Yours from the start |
| Sedan | 125 km/h | Finish Earth, or a crate |
| Classic | 118 km/h | Found in crates |
| Motorbike | 145 km/h | Finish Snow, or a crate |
| Bus | 90 km/h | Found in crates |
| Monster Truck | 100 km/h | Finish Lava Falls, or a crate |
| Super Car | 170 km/h | Finish the Cruise Ship |

## Two roads: over or under

Every level has at least two striped trapdoors in the road, and the long ones have three or four. On the Cruise Ship they lead below deck.

- **Fast** (60 km/h or more): the trapdoor stays shut and you drive over the top.
- **Slow**: it slides open and you roll down into the cave.

Both roads meet again, and each has its own petrol can. The soil is full of buried things: treasure chests, skeletons, UFOs, dinosaur skulls and more. They are drawn in `scripts/buried.gd`.

To add a fork to a level, put `forks = {3: 0}` in `scripts/levels.gd`. That means after stretch 3, with cave shape 0 (there are three). `tests/find_forks.gd` drives into every shape at every speed.

## Coins and upgrades

You earn coins for flips, for finishing levels and from crates:

| What | Coins |
|---|---|
| Single, double, triple, quadruple flip | 10, 25, 50, 100 |
| Five flips in one jump, six or more | 150, 250 |
| Finishing a level | 10 for the shortest up to 100 for the longest, double the first time |
| A crate | 50 to 150, and 150 extra if you already have the prize |

A gold pad pays once in a run, so going back to the flag to flip again does not pay twice. A bigger flip there pays the difference.

Spend them in the garage. Every car can have three speed upgrades of 4 km/h each. They cost 100, 250 and 500 coins.

The prices and rewards are in `scripts/prizes.gd`. The size of an upgrade is `FASTER` in `scripts/level.gd`: test every level again after changing that one.

## Petrol

The meter next to the speedometer shows how much petrol is left. Pressing gas uses it up. Drive into the red cans to fill up, and look out for the ones high above the gold pads.

If the tank is empty and the car stops, the run is over and you start the level again. After a crash you get back the petrol you had at the last flag.

To make it easier or harder, change the numbers at the top of `scripts/fuel.gd`.

## Prize crates and skins

Every level has a challenge. Do all of it in one run and you win a crate:

1. Beat the crate time shown on the level card.
2. On the last level of each map: do not crash, and do not go back to a flag. On the other levels a crash is fine.
3. Land at least 2 flips. The gold **FLIP** pads make this easy: hold the gas in the air, then let go, and the car lands on its wheels. Every level has at least three.

Want to show off? Keep holding on a **FLIP** pad for a double, triple, quadruple or even more. The car spins faster and faster, so let go in time: land while it still spins too fast and it does not count, or you crash.

Levels 1 and 2 give 2 crates in total. The other levels give one every time.

| In a crate | Chance |
|---|---|
| A new car | 70% |
| Blaze skin | 15% |
| Frozen skin | 10% |
| Galaxy skin | 5% |

A skin goes on any car you own. If you already have what comes out, you get extra coins instead.

## Run it on your computer

1. Get [Godot 4.7](https://godotengine.org/download) (the standard version).
2. Download this project: press the green **Code** button, then **Download ZIP**, and unzip it.
3. Open Godot, press **Import**, and pick the `project.godot` file.
4. Press **F5** to play.

The game is still being made, so there is no ready-made app to download yet.

To update the web version after a change, run this and push the `web` folder:

```
godot --headless --path . --export-release Web web/index.html
```

## What is in the folders

| Folder | What it is |
|---|---|
| `scripts` | The game itself, written in GDScript |
| `tests` | Checks for the buttons, and proof that every level can be won with every car |
| `pictures` | Map pictures used in the menus |
| `web` | The browser version, which Vercel shows |
| `docs` | Pictures for this page |
| `design` | Screenshots from along the way |
| `old_flat_version` | Older versions, kept for reference |

To check that every level can still be won:

```
godot --headless --path . --script res://tests/test_levels.gd
```

Add `-- +3` at the end to test cars with all three speed upgrades.

To check that the two flips can be done on every level, with one car:

```
godot --headless --path . --script res://tests/find_flips.gd -- buggy
```

To see how big a flip every car can do:

```
godot --headless --path . --script res://tests/find_big_flips.gd
```
