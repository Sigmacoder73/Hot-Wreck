# Hot Wreck: Crazy Car Stunts

A 3D cartoon stunt driving game. Jump the gaps, dodge the hammers, and try to land on your wheels.

**[Play it in your browser](https://hotwreck.vercel.app)**

![The Hot Wreck main screen](docs/home.jpg)

- **4 maps:** Earth, Snow, Lava Falls and a Cruise Ship
- **16 levels** with checkpoints, from about 1 minute to over 5 minutes long
- **7 cars** to earn, each with its own speed and feel
- Low gravity, big jumps and plenty of crashes

![The buggy flying over a pool on the cruise ship](docs/jump.jpg)

## How to play

There are only two pedals. Get to the end of the level without wrecking your car.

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

| Earth | Snow |
|---|---|
| ![Earth](docs/earth.jpg) | ![Snow](docs/snow.jpg) |
| First Gear, Mind the Gap, Washboard, The Big Dipper | Seesaw, Crumble Bridge, Moon Buggy, Black Ice |

| Lava Falls | Cruise Ship |
|---|---|
| ![Lava Falls](docs/lava.jpg) | ![Cruise Ship](docs/ship.jpg) |
| Hot Rocks, Hammer Time, Launch Pad, Crush Hour | Pool Party, School Run, Monster Stairs, Total Wreck |

## The cars

![Picking a car](docs/garage.jpg)

| Car | Top speed | How to get it |
|---|---|---|
| Buggy | 110 km/h | Yours from the start |
| Sedan | 125 km/h | Beat level 2 |
| Classic | 118 km/h | Beat level 4 |
| Motorbike | 145 km/h | Beat level 6 |
| Bus | 90 km/h | Beat level 8 |
| Monster Truck | 100 km/h | Beat level 11 |
| Super Car | 170 km/h | Beat level 14 |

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
