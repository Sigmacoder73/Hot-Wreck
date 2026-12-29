class_name Levels
## THE 15 LEVELS. Each one is a chain of road pieces, read left to right.
## flat(length)  curve(length, up)  ramp(length, up) launches the car  gap(width, up)
## theme picks the map: 0 earth, 1 snow, 2 lava falls, 3 cruise ship.
## Change a number, press F5 in Godot, and see what happens.

static func all() -> Array:
	return [
		{name = "First Gear", theme = 0, par = 5.1, tip = "Hold the gas pedal to go. Reach the flag.",
			make = func(b): b.flat(250).curve(260, 50).curve(260, -50).flat(150).curve(320, 60).flat(120).curve(460, -60).flat(120).bumps(2, 240, 12)},
		{name = "Mind the Gap", theme = 0, par = 5.5, tip = "Take a run-up. In the air, gas lifts the nose and brake drops it.",
			make = func(b): b.flat(350).ramp(150, 34).gap(120, -34).flat(480).ramp(160, 48).gap(170, -48).flat(520).ramp(150, 40).gap(140, 0).flat(260)},
		{name = "Washboard", theme = 0, par = 11.0, tip = "Too fast and you will land on your roof.",
			make = func(b): b.flat(100).bumps(4, 170, 34).flat(150).bumps(4, 210, 62).flat(150).curve(260, -120).bumps(3, 150, 40).flat(80)},
		{name = "The Big Dipper", theme = 0, par = 7.8, tip = "Use the drop to get up the other side.",
			make = func(b): b.curve(340, 130).flat(60).curve(460, -330).flat(120).curve(400, 270).flat(80).curve(260, -120).flat(200).ramp(170, 66).gap(190, -90).flat(420).curve(300, 160).flat(100)},
		{name = "Seesaw", theme = 1, par = 6.8, tip = "Roll past the middle and let it tip.",
			make = func(b): b.flat(160).curve(200, 60).gap(300, 0).seesaw(-150, 6, 280).flat(300).curve(160, 40).gap(320, 0).seesaw(-160, 6, 300).flat(300).ramp(150, 50).gap(420, -40).seesaw(-150, 0, 280).flat(200)},
		{name = "Crumble Bridge", theme = 1, par = 6.4, tip = "The planks fall. Do not stop.",
			make = func(b): b.flat(250).crumble(7, 60).gap(420, 0).flat(260).curve(200, 60).crumble(9, 55).gap(495, 0).flat(420).ramp(160, 55).gap(170, -60).flat(200).crumble(6, 60).gap(360, 0).flat(150)},
		{name = "All Aboard", theme = 1, par = 17.2, tip = "Wait for the platform, then park on it.",
			make = func(b): b.flat(200).gap(430, 0).platform({x = -215, w = 180, ax = 122, T = 5.5}).flat(320).gap(230, 170).platform({x = -115, up = -85, w = 200, ay = 88, T = 5}).flat(260)},
		{name = "Moon Buggy", theme = 1, par = 8.2, g = 300, tip = "Low gravity. Land on your wheels.",
			make = func(b): b.flat(250).ramp(180, 50).gap(330, -50).flat(520).bumps(2, 260, 60).flat(250).ramp(190, 62).gap(420, -62).flat(560)},
		{name = "Black Ice", theme = 1, par = 7.6, tip = "No grip on the ice. Bring speed with you.",
			make = func(b): b.flat(350).ice_start().curve(320, 70).flat(150).curve(260, -70).ice_end().flat(300).ramp(140, 45).gap(150, -45).flat(200).ice_start().flat(250).curve(300, 70).curve(300, -140).flat(150).ice_end().flat(160).ramp(150, 42).gap(150, -42).flat(260)},
		{name = "Hammer Time", theme = 2, par = 7.0, tip = "Stop, watch the swing, then go.",
			make = func(b): b.flat(400).hammer(0, 270, 215, 1.0, 2.6).flat(420).hammer(0, 270, 215, 1.0, 2.2, 1).flat(260).hammer(0, 270, 215, 1.0, 2.2, 2.4).flat(420).ramp(150, 45).gap(150, -45).flat(330).hammer(0, 270, 215, 1.0, 2.4, 0.5).flat(220)},
		{name = "Launch Pad", theme = 2, par = 4.9, tip = "Stay on the gas over the green pads.",
			make = func(b): b.flat(150).boost(130).ramp(200, 58).gap(430, -58).flat(620).boost(130).ramp(210, 64).gap(500, -90).flat(700)},
		{name = "Crush Hour", theme = 2, par = 7.8, car = "tiny", tip = "Small car, big crushers. Go as they rise.",
			make = func(b): b.flat(350).crusher(0, 190, 90, 2.6, 0.45).flat(300).crusher(0, 190, 90, 2.4, 0.8).flat(170).crusher(0, 190, 90, 2.4, 0.3).flat(300).curve(200, 60).curve(200, -60).flat(220).crusher(0, 190, 130, 2.6, 0.6).flat(300)},
		{name = "Monster Stairs", theme = 3, par = 11.4, car = "monster", tip = "Big wheels climb nearly anything.",
			make = func(b): b.flat(150).block(80, 20).flat(120).block(90, 28).flat(180).step(24).flat(130).step(26).flat(130).step(28).flat(130).step(30).flat(260).ramp(150, 40).gap(130, -40).flat(320).bumps(3, 190, 55).flat(80).line(20, -90).flat(300)},
		{name = "School Run", theme = 3, par = 8.9, car = "bus", tip = "It is long and heavy. Plan ahead.",
			make = func(b): b.flat(350).ramp(200, 36).gap(120, -36).flat(480).crumble(6, 70).gap(420, 0).flat(260).curve(260, 90).curve(300, -90).flat(380).ramp(200, 40).gap(140, -50).flat(480).bumps(2, 300, 50).flat(120)},
		{name = "Total Wreck", theme = 3, par = 9.3, tip = "Everything at once. Good luck.",
			make = func(b): b.flat(200).bumps(2, 190, 50).flat(160).boost(130).ramp(200, 58).gap(400, -58).flat(620).hammer(0, 270, 215, 1.0, 2.4).flat(320).crumble(7, 58).gap(406, 0).flat(280).crusher(0, 190, 100, 2.6).flat(280).curve(200, 60).gap(300, 0).seesaw(-150, 6, 280).flat(420).ramp(160, 50).gap(160, -60).flat(300)},
	]
