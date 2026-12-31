class_name Levels
## THE 56 LEVELS, fourteen for each map, from 50 seconds up to 6 minutes long.
## A level is a list of stretches with a checkpoint flag between them. Each stretch is a chain of road pieces, read left to right.
## flat(length)  curve(length, up)  ramp(length, up) launches the car  gap(width, up)  See level.gd for all the pieces.
## theme picks the map: 0 earth, 1 snow, 2 lava falls, 3 cruise ship. par is a good time in seconds, without the trick pads that level.gd adds at the end.
## forks = {3: 0} puts a choice after stretch 3: over the top or through a cave. The second number, 0 to 2, picks the shape (see fork_spot in level.gd).
## more_cans = [4, 40] puts an extra petrol can at the flags where stretches 4 and 40 start (forks and trick pads count as stretches too).
## Change a number, press F5 in Godot, and see what happens. Then run tests/find_win.gd to check it can still be won.

static func all() -> Array:
	return [
		{name = "Warm Up", theme = 0, par = 21, forks = {1: 0, 2: 1}, tip = "Right side is gas, left side is brake.", rooms = [  # the 30 second starter
			func(b): b.ramp(260, 70).flat(160).curve(300, -70).flat(420).ramp(175, 54).gap(180, -54).land(700),
			func(b): b.flat(100).bumps(3, 220, 43).flat(200).ramp(260, 70).flat(240).gap(100, -35).flat(480).curve(240, -35),
			func(b): b.flat(420).ramp(175, 56).gap(190, -56).land(700).curve(300, -80).flat(90).ramp(330, 80),
		]},
		{name = "First Gear", theme = 0, par = 56, forks = {2: 1, 5: 2}, tip = "Let go of the gas in the air, or you will flip over!", rooms = [
			func(b): b.ramp(240, 80).flat(170).curve(280, -80).flat(450).ramp(175, 58).gap(210, -58).land(740).curve(310, -90).flat(90).ramp(340, 90),  # 1: hill + jump + valley
			func(b): b.flat(100).bumps(4, 220, 49).flat(200).flat(400).ramp(175, 60).gap(220, -60).land(670).ramp(310, 90).flat(240).gap(120, -45).flat(480).curve(240, -45),  # 2: bumps + jump + table
			func(b): b.flat(440).ramp(175, 62).gap(230, -62).land(700).ramp(240, 90).flat(120).curve(280, -90).curve(352, -104).flat(100).ramp(382, 104),  # 3: jump + hill + valley
			func(b): b.ramp(320, 94).flat(150).curve(360, -94).flat(400).ramp(175, 64).gap(240, -64).land(740).flat(100).bumps(3, 240, 59).flat(200),  # 4: hill + jump + bumps
			func(b): b.ramp(340, 100).flat(240).gap(140, -50).flat(480).curve(240, -50).flat(430).ramp(175, 66).gap(260, -66).land(760),  # 5: table + jump
			func(b): b.ramp(260, 104).flat(80).curve(300, -104).curve(436, -132).flat(90).ramp(466, 132).flat(100).bumps(3, 180, 47).flat(200),  # 6: hill + valley + bumps
			func(b): b.ramp(376, 112).flat(240).gap(150, -56).flat(480).curve(240, -56).flat(440).ramp(175, 70).gap(280, -70).land(740).flat(430).ramp(175, 68).gap(280, -68).land(720),  # 7: table + jump + jump
		]},
		{name = "Mud Run", theme = 0, par = 68, forks = {2: 0, 5: 1}, tip = "Hills first, jumps after.", rooms = [
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(90).block(90, 14).flat(170).block(100, 14).flat(180).flat(340).gap(94, -12).flat(240).gap(94, -8).flat(290).gap(94, -16).flat(310).gap(94, -8).flat(310).curve(176, 44),  # 1: seesaw + blocks + islands
			func(b): b.flat(100).bumps(5, 200, 49).flat(200).flat(390).ramp(175, 62).gap(235, -62).land(670).flat(420).ramp(175, 64).gap(240, -64).land(670),  # 2: bumps + double
			func(b): b.flat(80).step(12).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(220, -82).land(680).curve(180, -20).ramp(280, 106).flat(190).curve(320, -106),  # 3: stairs jump + hill
			func(b): b.flat(400).ramp(165, 52).gap(210, -52).flat(580).ramp(165, 52).gap(210, -52).land(700).ramp(352, 104).flat(240).gap(140, -52).flat(480).curve(240, -52),  # 4: hops + table
			func(b): b.curve(430, -130).flat(90).ramp(460, 130).flat(400).ramp(175, 70).gap(275, -70).land(660).flat(380).ramp(180, 74).gap(290, -120).land(700).curve(260, 46),  # 5: valley + jump + ledge
			func(b): b.flat(420).ramp(175, 72).gap(205, -36).flat(570).gap(145, -46).flat(560).curve(140, 10).flat(80).step(18).flat(140).step(16).flat(140).step(16).flat(130).step(16).flat(150).flat(60).curve(278, -66),  # 6: tower + stairs
			func(b): b.curve(470, -196).flat(60).ramp(333, 98).flat(80).curve(313, -65).ramp(470, 163).flat(420).ramp(175, 72).gap(210, -36).flat(580).gap(150, -46).flat(560).curve(140, 10).flat(450).ramp(175, 70).gap(270, -70).land(680),  # 7: dipper + tower + jump
		]},
		{name = "Hop Along", theme = 0, par = 84, forks = {3: 2, 5: 0}, tip = "Two small jumps in a row. Land, then go again.", rooms = [
			func(b): b.flat(400).ramp(165, 50).gap(190, -50).flat(610).ramp(165, 50).gap(190, -50).land(700).ramp(290, 86).flat(150).curve(330, -86),  # 1: hops + hill
			func(b): b.flat(380).ramp(175, 62).gap(240, -62).land(710).ramp(328, 96).flat(240).gap(135, -48).flat(480).curve(240, -48).flat(410).ramp(175, 62).gap(235, -62).land(710).flat(100).bumps(4, 180, 43).flat(200),  # 2: jump + table + jump + bumps
			func(b): b.flat(100).bumps(5, 220, 55).flat(200).curve(364, -108).flat(110).ramp(394, 108).flat(340).gap(94, -8).flat(320).gap(94, -8).flat(290).gap(94, -8).flat(290).gap(94, -8).flat(260).curve(140, 32),  # 3: bumps + valley + islands
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(570).ramp(165, 54).gap(205, -54).land(700),  # 4: hops
			func(b): b.flat(430).ramp(175, 66).gap(270, -66).land(670).flat(340).gap(102, -16).flat(290).gap(102, -16).flat(320).gap(102, -16).flat(310).curve(192, 48).flat(400).ramp(165, 54).gap(215, -54).flat(570).ramp(165, 54).gap(215, -54).land(700),  # 5: jump + islands + hops
			func(b): b.ramp(352, 104).flat(240).gap(150, -52).flat(480).curve(240, -52).ramp(290, 112).flat(90).curve(330, -112).flat(420).ramp(175, 68).gap(270, -68).land(680).flat(400).ramp(165, 56).gap(215, -56).flat(610).ramp(165, 56).gap(215, -56).land(700),  # 6: table + hill + jump + hops
			func(b): b.curve(448, -136).flat(70).ramp(478, 136).flat(100).bumps(4, 200, 58).flat(200).flat(400).ramp(165, 58).gap(225, -58).flat(570).ramp(165, 58).gap(225, -58).land(700),  # 7: valley + bumps + hops
			func(b): b.curve(478, -146).flat(130).ramp(508, 146).flat(400).ramp(165, 56).gap(240, -56).flat(580).ramp(165, 56).gap(240, -56).land(700).ramp(394, 118).flat(240).gap(160, -59).flat(480).curve(240, -59).flat(380).ramp(175, 70).gap(275, -70).land(680),  # 8: valley + hops + table + jump
		]},
		{name = "Log Jam", theme = 0, par = 95, forks = {3: 1, 7: 2}, tip = "Bumps and blocks. Keep your nose level.", rooms = [
			func(b): b.flat(380).ramp(180, 74).gap(280, -108).land(700).curve(260, 34).flat(90).block(110, 14).flat(170).block(90, 14).flat(180).block(80, 14).flat(190).flat(80).step(14).flat(140).step(14).flat(130).step(14).flat(140).step(14).flat(140).flat(60).curve(248, -56),  # 1: ledge + blocks + stairs
			func(b): b.flat(420).ramp(175, 68).gap(195, -38).flat(640).gap(130, -40).flat(560).curve(140, 10).flat(440).ramp(175, 62).gap(245, -62).land(670).flat(410).ramp(175, 66).gap(255, -66).land(740),  # 2: tower + double
			func(b): b.flat(100).bumps(3, 200, 52).flat(200).ramp(290, 96).flat(170).curve(330, -96).flat(390).ramp(175, 66).gap(255, -66).land(700),  # 3: bumps + hill + jump
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(610).ramp(165, 54).gap(205, -54).land(700).curve(400, -120).flat(110).ramp(430, 120),  # 4: hops + valley
			func(b): b.flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).ramp(352, 104).flat(240).gap(145, -52).flat(480).curve(240, -52).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(235, -83).land(680).curve(180, -21),  # 5: seesaw + table + stairs jump
			func(b): b.flat(340).gap(104, -8).flat(320).gap(104, -12).flat(240).gap(104, -12).flat(290).gap(104, -8).flat(290).curve(160, 40).curve(475, -198).flat(60).ramp(336, 99).flat(80).curve(316, -66).ramp(475, 165),  # 6: islands + dipper
			func(b): b.curve(460, -140).flat(100).ramp(490, 140).flat(90).block(110, 16).flat(150).block(90, 16).flat(150).flat(80).step(16).flat(150).step(16).flat(150).step(16).flat(150).flat(60).curve(224, -48),  # 7: valley + blocks + stairs
			func(b): b.ramp(388, 116).flat(240).gap(160, -58).flat(480).curve(240, -58).flat(380).ramp(180, 74).gap(305, -118).land(700).curve(260, 44),  # 8: table + ledge
			func(b): b.flat(450).ramp(175, 68).gap(285, -68).land(750).flat(430).ramp(175, 72).gap(285, -72).land(750),  # 9: double
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(450).ramp(175, 74).gap(300, -74).land(670).flat(100).bumps(3, 240, 72).flat(200),  # 10: seesaw + jump + bumps
		]},
		{name = "Mind the Gap", theme = 0, par = 110, forks = {4: 0, 7: 1}, tip = "Take a run-up. In the air, gas lifts the nose and brake drops it.", rooms = [
			func(b): b.flat(380).ramp(175, 64).gap(240, -64).land(730).flat(340).gap(96, -16).flat(320).gap(96, -16).flat(300).gap(96, -16).flat(250).curve(192, 48).flat(100).bumps(3, 210, 52).flat(200),  # 1: jump + islands + bumps
			func(b): b.flat(440).ramp(175, 64).gap(240, -64).land(720).flat(430).ramp(175, 66).gap(255, -66).land(660).flat(90).block(120, 14).flat(130).block(90, 14).flat(140).block(90, 16).flat(160),  # 2: double + blocks
			func(b): b.ramp(334, 98).flat(240).gap(145, -49).flat(480).curve(240, -49).flat(380).ramp(180, 74).gap(280, -114).land(700).curve(260, 40),  # 3: table + ledge
			func(b): b.flat(400).ramp(175, 68).gap(270, -68).land(700).flat(400).ramp(165, 54).gap(215, -54).flat(600).ramp(165, 54).gap(215, -54).land(700),  # 4: jump + hops
			func(b): b.flat(340).gap(102, -12).flat(260).gap(102, -16).flat(280).gap(102, -8).flat(280).curve(144, 36).ramp(290, 116).flat(190).curve(330, -116).flat(420).ramp(175, 68).gap(215, -36).flat(560).gap(145, -42).flat(560).curve(140, 10),  # 5: islands + hill + tower
			func(b): b.ramp(290, 116).flat(190).curve(330, -116).flat(340).gap(102, -16).flat(260).gap(102, -12).flat(270).gap(102, -8).flat(290).curve(144, 36).flat(380).ramp(180, 74).gap(295, -124).land(700).curve(260, 50),  # 6: hill + islands + ledge
			func(b): b.flat(450).ramp(175, 70).gap(290, -70).land(750).flat(400).ramp(165, 58).gap(230, -58).flat(600).ramp(165, 58).gap(230, -58).land(700),  # 7: jump + hops
			func(b): b.flat(100).bumps(5, 240, 71).flat(200).flat(420).ramp(175, 76).gap(225, -40).flat(600).gap(155, -46).flat(560).curve(140, 10),  # 8: bumps + tower
			func(b): b.ramp(388, 116).flat(240).gap(170, -58).flat(480).curve(240, -58).flat(410).ramp(175, 72).gap(290, -72).land(730).flat(430).ramp(175, 74).gap(310, -74).land(680),  # 9: table + double
			func(b): b.flat(90).block(110, 18).flat(160).block(90, 20).flat(190).ramp(360, 144).flat(140).curve(400, -144).flat(420).ramp(175, 70).gap(295, -70).land(750).flat(400).ramp(175, 72).gap(310, -72).land(680),  # 10: blocks + hill + double
			func(b): b.flat(340).gap(116, -12).flat(260).gap(116, -8).flat(300).gap(116, -8).flat(270).curve(140, 28).ramp(400, 120).flat(240).gap(165, -60).flat(480).curve(240, -60).flat(410).ramp(175, 74).gap(290, -74).land(750),  # 11: islands + table + jump
		]},
		{name = "Quarry Road", theme = 0, par = 115, forks = {3: 2, 6: 0, 8: 1}, tip = "Climb the steps, then fly.", rooms = [
			func(b): b.curve(400, -120).flat(120).ramp(430, 120).flat(80).step(12).flat(140).step(14).flat(140).step(12).flat(140).flat(300).ramp(170, 62).gap(230, -81).land(680).curve(180, -19),  # 1: valley + stairs jump
			func(b): b.ramp(290, 110).flat(90).curve(330, -110).flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(420).ramp(175, 68).gap(205, -38).flat(620).gap(145, -40).flat(560).curve(140, 10),  # 2: hill + seesaw + tower
			func(b): b.flat(90).block(120, 16).flat(180).block(90, 16).flat(150).flat(340).gap(104, -16).flat(310).gap(104, -16).flat(290).gap(104, -8).flat(250).gap(104, -8).flat(280).curve(192, 48).curve(470, -196).flat(60).ramp(333, 98).flat(80).curve(313, -65).ramp(470, 163),  # 3: blocks + islands + dipper
			func(b): b.flat(80).step(16).flat(140).step(16).flat(130).step(16).flat(130).step(16).flat(160).step(16).flat(140).flat(60).curve(320, -80).flat(460).ramp(175, 64).gap(260, -64).land(740).flat(430).ramp(175, 70).gap(260, -70).land(670),  # 4: stairs + double
			func(b): b.flat(100).bumps(5, 200, 55).flat(200).flat(400).ramp(175, 70).gap(270, -70).land(680),  # 5: bumps + jump
			func(b): b.flat(380).ramp(180, 74).gap(310, -118).land(700).curve(260, 44).flat(400).ramp(165, 58).gap(230, -58).flat(570).ramp(165, 58).gap(230, -58).land(700),  # 6: ledge + hops
			func(b): b.ramp(400, 120).flat(240).gap(150, -60).flat(480).curve(240, -60).flat(400).ramp(165, 58).gap(225, -58).flat(620).ramp(165, 58).gap(225, -58).land(700),  # 7: table + hops
			func(b): b.curve(494, -206).flat(60).ramp(350, 103).flat(80).curve(329, -68).ramp(494, 171).flat(420).ramp(175, 72).gap(210, -36).flat(600).gap(165, -46).flat(560).curve(140, 10),  # 8: dipper + tower
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(410).ramp(175, 68).gap(280, -68).land(720).flat(430).ramp(175, 74).gap(295, -74).land(700),  # 9: seesaw + double
			func(b): b.flat(340).gap(108, -16).flat(260).gap(108, -8).flat(300).gap(108, -12).flat(240).gap(108, -8).flat(250).curve(176, 44).flat(80).step(18).flat(140).step(18).flat(160).step(18).flat(120).step(18).flat(130).flat(60).curve(296, -72),  # 10: islands + stairs
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).land(680).curve(180, -24).ramp(355, 142).flat(190).curve(395, -142).flat(440).ramp(175, 80).gap(315, -80).land(750).ramp(382, 114).flat(240).gap(170, -57).flat(480).curve(240, -57),  # 11: stairs jump + hill + jump + table
		]},
		{name = "Rooftops", theme = 0, par = 138, forks = {5: 1, 9: 2}, tip = "Jump up, drive across, drop down.", rooms = [
			func(b): b.flat(420).ramp(175, 68).gap(195, -40).flat(630).gap(140, -38).flat(560).curve(140, 10).flat(430).ramp(175, 64).gap(245, -64).land(710).flat(420).ramp(175, 66).gap(250, -66).land(700),  # 1: tower + double
			func(b): b.flat(100).bumps(3, 220, 56).flat(200).ramp(260, 98).flat(120).curve(300, -98).flat(420).ramp(175, 68).gap(195, -38).flat(640).gap(145, -40).flat(560).curve(140, 10),  # 2: bumps + hill + tower
			func(b): b.ramp(352, 104).flat(240).gap(140, -52).flat(480).curve(240, -52).flat(340).gap(98, -12).flat(300).gap(98, -8).flat(330).gap(98, -8).flat(310).gap(98, -16).flat(260).curve(176, 44),  # 3: table + islands
			func(b): b.flat(380).ramp(180, 74).gap(285, -118).land(700).curve(260, 44).flat(80).step(16).flat(150).step(16).flat(150).step(16).flat(150).step(16).flat(140).flat(60).curve(272, -64),  # 4: ledge + stairs
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(400).ramp(175, 70).gap(275, -70).land(680).flat(340).gap(104, -8).flat(290).gap(104, -8).flat(240).gap(104, -16).flat(250).curve(140, 32),  # 5: seesaw + jump + islands
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(100).bumps(3, 210, 59).flat(200).flat(420).ramp(175, 72).gap(210, -34).flat(580).gap(155, -48).flat(560).curve(140, 10),  # 6: seesaw + bumps + tower
			func(b): b.flat(450).ramp(175, 66).gap(270, -66).land(670).flat(440).ramp(175, 72).gap(280, -72).land(750),  # 7: double
			func(b): b.ramp(370, 110).flat(240).gap(155, -55).flat(480).curve(240, -55).flat(380).ramp(180, 74).gap(305, -126).land(700).curve(260, 52).ramp(300, 120).flat(140).curve(340, -120),  # 8: table + ledge + hill
			func(b): b.flat(80).step(18).flat(140).step(16).flat(140).step(16).flat(160).step(18).flat(120).step(18).flat(150).flat(60).curve(338, -86).flat(460).ramp(175, 72).gap(310, -72).land(700),  # 9: stairs + jump
			func(b): b.flat(420).ramp(175, 74).gap(230, -34).flat(590).gap(160, -50).flat(560).curve(140, 10).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 10: tower + seesaw
			func(b): b.ramp(345, 138).flat(130).curve(385, -138).flat(380).ramp(180, 74).gap(330, -128).land(700).curve(260, 54).flat(420).ramp(175, 74).gap(320, -74).land(690),  # 11: hill + ledge + jump
			func(b): b.flat(340).gap(112, -16).flat(240).gap(112, -8).flat(280).gap(112, -16).flat(320).gap(112, -16).flat(320).curve(224, 56).flat(410).ramp(175, 70).gap(275, -70).land(710).flat(440).ramp(175, 76).gap(305, -76).land(740),  # 12: islands + double
			func(b): b.ramp(400, 120).flat(240).gap(180, -60).flat(480).curve(240, -60).flat(100).bumps(3, 240, 77).flat(200).flat(80).step(18).flat(140).step(18).flat(140).step(18).flat(160).step(20).flat(120).flat(60).curve(302, -74),  # 13: table + bumps + stairs
			func(b): b.flat(100).bumps(4, 200, 65).flat(200).flat(420).ramp(175, 72).gap(310, -72).land(690).flat(430).ramp(175, 80).gap(320, -80).land(750),  # 14: bumps + double
		]},
		{name = "Sky Hop", theme = 0, par = 145, forks = {4: 0, 7: 1, 10: 2}, tip = "Jump from island to island.", rooms = [
			func(b): b.flat(80).step(16).flat(130).step(16).flat(160).step(14).flat(120).step(16).flat(160).step(16).flat(150).flat(60).curve(314, -78).flat(90).block(100, 16).flat(160).block(100, 16).flat(190).block(110, 16).flat(120).block(90, 16).flat(140),  # 1: stairs + blocks
			func(b): b.curve(412, -124).flat(90).ramp(442, 124).flat(390).ramp(175, 66).gap(245, -66).land(750).flat(380).ramp(175, 68).gap(255, -68).land(760),  # 2: valley + double
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(240, -83).land(680).curve(180, -21).flat(420).ramp(175, 72).gap(210, -38).flat(660).gap(150, -44).flat(560).curve(140, 10),  # 3: stairs jump + tower
			func(b): b.flat(340).gap(106, -12).flat(270).gap(106, -12).flat(290).gap(106, -12).flat(260).curve(144, 36).flat(380).ramp(180, 74).gap(295, -114).land(700).curve(260, 40),  # 4: islands + ledge
			func(b): b.flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).ramp(358, 106).flat(240).gap(150, -53).flat(480).curve(240, -53).flat(420).ramp(175, 72).gap(220, -38).flat(580).gap(155, -44).flat(560).curve(140, 10),  # 5: seesaw + table + tower
			func(b): b.flat(100).bumps(4, 190, 54).flat(200).curve(508, -212).flat(60).ramp(360, 106).flat(80).curve(339, -70).ramp(508, 176).flat(420).ramp(175, 68).gap(270, -68).land(710),  # 6: bumps + dipper + jump
			func(b): b.flat(400).ramp(165, 60).gap(235, -60).flat(560).ramp(165, 60).gap(235, -60).land(700).ramp(325, 130).flat(190).curve(365, -130).flat(80).step(18).flat(120).step(16).flat(140).step(18).flat(130).flat(60).curve(236, -52),  # 7: hops + hill + stairs
			func(b): b.curve(496, -152).flat(140).ramp(526, 152).flat(80).step(16).flat(150).step(18).flat(150).step(18).flat(120).flat(60).curve(236, -52).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).curve(513, -214).flat(60).ramp(363, 107).flat(80).curve(342, -71).ramp(513, 178),  # 8: valley + stairs + seesaw + dipper
			func(b): b.flat(100).bumps(3, 200, 60).flat(200).flat(420).ramp(175, 76).gap(215, -38).flat(630).gap(165, -48).flat(560).curve(140, 10),  # 9: bumps + tower
			func(b): b.flat(400).ramp(165, 58).gap(240, -58).flat(620).ramp(165, 58).gap(240, -58).land(700).flat(390).ramp(175, 70).gap(275, -70).land(710).flat(400).ramp(175, 74).gap(290, -74).land(670),  # 10: hops + double
			func(b): b.flat(340).gap(114, -8).flat(290).gap(114, -12).flat(310).gap(114, -16).flat(310).gap(114, -8).flat(310).curve(176, 44).flat(410).ramp(175, 74).gap(315, -74).land(760).ramp(350, 140).flat(170).curve(390, -140),  # 11: islands + jump + hill
			func(b): b.flat(90).block(90, 18).flat(130).block(110, 18).flat(190).flat(80).step(16).flat(140).step(14).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(260, -85).land(680).curve(180, -23),  # 12: blocks + stairs jump
			func(b): b.ramp(430, 130).flat(240).gap(170, -65).flat(480).curve(240, -65).flat(380).ramp(180, 74).gap(345, -130).land(700).curve(260, 56),  # 13: table + ledge
			func(b): b.flat(420).ramp(175, 78).gap(225, -32).flat(650).gap(170, -56).flat(560).curve(140, 10).curve(586, -182).flat(100).ramp(616, 182),  # 14: tower + valley
		]},
		{name = "Washboard", theme = 0, par = 163, forks = {4: 2, 8: 0, 13: 1}, more_cans = [14], tip = "Too fast and you will land on your roof.", rooms = [
			func(b): b.flat(100).bumps(4, 200, 52).flat(200).flat(460).ramp(175, 64).gap(260, -64).land(700).flat(80).step(16).flat(130).step(16).flat(150).step(16).flat(160).step(16).flat(150).flat(60).curve(272, -64),  # 1: bumps + jump + stairs
			func(b): b.flat(410).ramp(175, 66).gap(265, -66).land(670).flat(90).block(110, 16).flat(120).block(70, 16).flat(160).block(110, 16).flat(170).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48),  # 2: jump + blocks + seesaw
			func(b): b.flat(420).ramp(175, 70).gap(205, -36).flat(620).gap(150, -44).flat(560).curve(140, 10).flat(400).ramp(165, 56).gap(205, -56).flat(620).ramp(165, 56).gap(205, -56).land(700),  # 3: tower + hops
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(250, -83).land(680).curve(180, -21).flat(380).ramp(180, 74).gap(300, -120).land(700).curve(260, 46),  # 4: stairs jump + ledge
			func(b): b.ramp(310, 118).flat(120).curve(350, -118).flat(100).bumps(3, 200, 55).flat(200).flat(100).bumps(3, 240, 66).flat(200),  # 5: hill + bumps + bumps
			func(b): b.flat(440).ramp(175, 72).gap(285, -72).land(750).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(100).bumps(3, 220, 62).flat(200),  # 6: jump + seesaw + bumps
			func(b): b.flat(380).ramp(180, 74).gap(300, -124).land(700).curve(260, 50).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).land(680).curve(180, -21),  # 7: ledge + stairs jump
			func(b): b.flat(400).ramp(165, 56).gap(215, -56).flat(590).ramp(165, 56).gap(215, -56).land(700).flat(90).block(100, 16).flat(130).block(120, 16).flat(130),  # 8: hops + blocks
			func(b): b.flat(100).bumps(4, 210, 62).flat(200).flat(80).step(18).flat(160).step(18).flat(130).step(18).flat(130).step(18).flat(150).step(18).flat(120).flat(60).curve(350, -90),  # 9: bumps + stairs
			func(b): b.ramp(325, 130).flat(170).curve(365, -130).flat(100).bumps(5, 210, 62).flat(200).flat(420).ramp(175, 74).gap(220, -38).flat(640).gap(170, -46).flat(560).curve(140, 10),  # 10: hill + bumps + tower
			func(b): b.flat(420).ramp(175, 72).gap(305, -72).land(750).flat(420).ramp(175, 78).gap(215, -38).flat(600).gap(170, -50).flat(560).curve(140, 10),  # 11: jump + tower
			func(b): b.flat(80).step(14).flat(140).step(16).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(270, -84).land(680).curve(180, -22).flat(80).step(18).flat(160).step(18).flat(160).step(18).flat(150).flat(60).curve(242, -54),  # 12: stairs jump + stairs
			func(b): b.flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).ramp(355, 142).flat(190).curve(395, -142).flat(100).bumps(3, 180, 56).flat(200),  # 13: seesaw + hill + bumps
			func(b): b.flat(90).block(100, 18).flat(180).block(90, 20).flat(150).flat(100).bumps(3, 210, 67).flat(200).flat(400).ramp(165, 64).gap(235, -64).flat(580).ramp(165, 64).gap(235, -64).land(700),  # 14: blocks + bumps + hops
			func(b): b.flat(380).ramp(180, 74).gap(340, -140).land(700).ramp(260, 66).flat(80).step(18).flat(140).step(20).flat(140).step(20).flat(140).step(20).flat(140).flat(60).curve(314, -78),  # 15: ledge + stairs
			func(b): b.flat(380).ramp(180, 74).gap(330, -142).land(700).ramp(260, 68).flat(80).step(14).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(280, -85).land(680).curve(180, -23),  # 16: ledge + stairs jump
			func(b): b.flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58).ramp(330, 132).flat(170).curve(370, -132).flat(90).block(100, 20).flat(160).block(110, 20).flat(190).block(110, 20).flat(140).block(80, 20).flat(150),  # 17: seesaw + hill + blocks
		]},
		{name = "Rough Road", theme = 0, par = 192, forks = {5: 0, 10: 1, 14: 2}, tip = "Take the bumps slowly and the jumps fast.", rooms = [
			func(b): b.flat(90).block(90, 16).flat(170).block(110, 14).flat(140).flat(440).ramp(175, 68).gap(250, -68).land(760).flat(120).boost(130).ramp(494, 190).flat(260).curve(570, -190),  # 1: blocks + jump + boost hill
			func(b): b.ramp(364, 108).flat(240).gap(140, -54).flat(480).curve(240, -54).flat(80).step(14).flat(140).step(14).flat(140).step(12).flat(140).flat(300).ramp(170, 62).gap(240, -82).land(680).curve(180, -20),  # 2: table + stairs jump
			func(b): b.flat(100).bumps(3, 180, 48).flat(200).flat(420).ramp(175, 70).gap(200, -38).flat(650).gap(140, -42).flat(560).curve(140, 10),  # 3: bumps + tower
			func(b): b.flat(330).crumble(9, 58).gap(522, 0).flat(260).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(380).ramp(180, 74).gap(295, -120).land(700).curve(260, 46),  # 4: crumble + seesaw + ledge
			func(b): b.curve(470, -196).flat(60).ramp(333, 98).flat(80).curve(313, -65).ramp(470, 163).flat(90).block(80, 16).flat(160).block(120, 16).flat(130),  # 5: dipper + blocks
			func(b): b.flat(430).ramp(175, 66).gap(270, -66).land(750).flat(400).ramp(175, 68).gap(285, -68).land(740),  # 6: double
			func(b): b.flat(400).ramp(165, 56).gap(235, -56).flat(590).ramp(165, 56).gap(235, -56).land(700).flat(450).ramp(175, 70).gap(280, -70).land(720),  # 7: hops + jump
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(260, -83).land(680).curve(180, -21).flat(390).ramp(175, 74).gap(295, -74).land(750),  # 8: stairs jump + jump
			func(b): b.flat(420).ramp(175, 76).gap(225, -36).flat(660).gap(150, -50).flat(560).curve(140, 10).flat(280).crumble(6, 58).gap(348, 0).flat(260),  # 9: tower + crumble
			func(b): b.ramp(394, 118).flat(240).gap(155, -59).flat(480).curve(240, -59).flat(100).bumps(4, 230, 68).flat(200).flat(380).ramp(180, 74).gap(325, -126).land(700).curve(260, 52),  # 10: table + bumps + ledge
			func(b): b.flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(400).ramp(165, 58).gap(235, -58).flat(580).ramp(165, 58).gap(235, -58).land(700),  # 11: seesaw + hops
			func(b): b.curve(552, -230).flat(60).ramp(391, 115).flat(80).curve(368, -76).ramp(552, 191).flat(90).block(90, 18).flat(130).block(90, 20).flat(150).flat(430).ramp(175, 70).gap(280, -70).land(750).flat(440).ramp(175, 72).gap(315, -72).land(670),  # 12: dipper + blocks + double
			func(b): b.flat(120).boost(130).ramp(572, 220).flat(260).curve(660, -220).flat(90).block(110, 18).flat(160).block(120, 18).flat(180).curve(513, -214).flat(60).ramp(363, 107).flat(80).curve(342, -71).ramp(513, 178),  # 13: boost hill + blocks + dipper
			func(b): b.flat(380).ramp(180, 74).gap(315, -132).land(700).curve(260, 58).flat(420).ramp(175, 76).gap(230, -38).flat(570).gap(165, -48).flat(560).curve(140, 10),  # 14: ledge + tower
			func(b): b.ramp(424, 128).flat(240).gap(170, -64).flat(480).curve(240, -64).flat(100).bumps(4, 200, 64).flat(200).flat(440).ramp(175, 78).gap(315, -78).land(670),  # 15: table + bumps + jump
			func(b): b.flat(120).boost(130).ramp(613, 236).flat(260).curve(708, -236).flat(400).ramp(165, 62).gap(260, -62).flat(580).ramp(165, 62).gap(260, -62).land(700),  # 16: boost hill + hops
			func(b): b.flat(270).crumble(9, 58).gap(522, 0).flat(260).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(400).ramp(175, 72).gap(295, -72).land(730).flat(410).ramp(175, 80).gap(325, -80).land(720),  # 17: crumble + seesaw + double
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).land(680).curve(180, -24).flat(390).ramp(175, 82).gap(325, -82).land(710),  # 18: stairs jump + jump
			func(b): b.curve(595, -248).flat(60).ramp(421, 124).flat(80).curve(396, -82).ramp(595, 206).flat(380).ramp(175, 76).gap(300, -76).land(700).flat(400).ramp(175, 82).gap(310, -82).land(750),  # 19: dipper + double
		]},
		{name = "Double Trouble", theme = 0, par = 210, forks = {5: 1, 10: 2, 15: 0}, tip = "Two big jumps back to back.", rooms = [
			func(b): b.curve(418, -126).flat(110).ramp(448, 126).flat(400).ramp(165, 54).gap(220, -54).flat(610).ramp(165, 54).gap(220, -54).land(700),  # 1: valley + hops
			func(b): b.flat(420).ramp(175, 70).gap(210, -36).flat(610).gap(150, -44).flat(560).curve(140, 10).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50),  # 2: tower + seesaw
			func(b): b.flat(440).ramp(175, 72).gap(265, -72).land(680).flat(340).gap(106, -12).flat(330).gap(106, -8).flat(310).gap(106, -16).flat(280).curve(144, 36),  # 3: jump + islands
			func(b): b.curve(465, -194).flat(60).ramp(329, 97).flat(80).curve(310, -64).curve(465, 161).ramp(300, 120).flat(160).curve(340, -120).flat(100).bumps(3, 220, 62).flat(200),  # 4: dipper + hill + bumps
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(240, -83).land(680).curve(180, -21).flat(80).step(16).flat(140).step(18).flat(140).step(18).flat(160).flat(60).curve(236, -52),  # 5: stairs jump + stairs
			func(b): b.flat(90).block(80, 16).flat(140).block(100, 16).flat(160).block(80, 18).flat(120).flat(390).ramp(175, 70).gap(265, -70).land(710).flat(390).ramp(175, 72).gap(290, -72).land(710),  # 6: blocks + double
			func(b): b.flat(380).ramp(180, 74).gap(310, -126).land(700).curve(260, 52).ramp(370, 110).flat(240).gap(150, -55).flat(480).curve(240, -55).flat(80).step(14).flat(140).step(14).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -84).land(680).curve(180, -22),  # 7: ledge + table + stairs jump
			func(b): b.flat(100).bumps(3, 190, 56).flat(200).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).curve(484, -148).flat(130).ramp(514, 148),  # 8: bumps + seesaw + valley
			func(b): b.flat(80).step(18).flat(150).step(16).flat(120).step(18).flat(150).step(18).flat(130).step(16).flat(160).flat(60).curve(338, -86).flat(90).block(70, 16).flat(170).block(100, 18).flat(140).flat(420).ramp(175, 76).gap(290, -76).land(690),  # 9: stairs + blocks + jump
			func(b): b.flat(430).ramp(175, 70).gap(265, -70).land(670).flat(440).ramp(175, 74).gap(310, -74).land(740).ramp(340, 136).flat(150).curve(380, -136),  # 10: double + hill
			func(b): b.flat(420).ramp(175, 74).gap(220, -36).flat(620).gap(155, -48).flat(560).curve(140, 10).flat(340).gap(106, -16).flat(290).gap(106, -8).flat(270).gap(106, -8).flat(300).curve(140, 32),  # 11: tower + islands
			func(b): b.flat(400).ramp(165, 62).gap(235, -62).flat(580).ramp(165, 62).gap(235, -62).land(700).flat(380).ramp(180, 74).gap(310, -136).land(700).ramp(260, 62),  # 12: hops + ledge
			func(b): b.flat(420).ramp(175, 76).gap(230, -38).flat(600).gap(175, -48).flat(560).curve(140, 10).ramp(394, 118).flat(240).gap(170, -59).flat(480).curve(240, -59).curve(537, -224).flat(60).ramp(380, 112).flat(80).curve(358, -74).ramp(537, 186),  # 13: tower + table + dipper
			func(b): b.flat(90).block(90, 20).flat(150).block(120, 18).flat(140).block(80, 18).flat(120).block(80, 18).flat(150).curve(526, -162).flat(120).curve(556, 162).ramp(355, 142).flat(100).curve(395, -142).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56),  # 14: blocks + valley + hill + seesaw
			func(b): b.flat(400).ramp(165, 60).gap(240, -60).flat(570).ramp(165, 60).gap(240, -60).land(700).flat(420).ramp(175, 80).gap(235, -42).flat(660).gap(170, -48).flat(560).curve(140, 10),  # 15: hops + tower
			func(b): b.flat(80).step(18).flat(150).step(18).flat(150).step(18).flat(150).step(20).flat(160).step(20).flat(130).flat(60).curve(362, -94).flat(440).ramp(175, 80).gap(335, -80).land(730),  # 16: stairs + jump
			func(b): b.ramp(418, 126).flat(240).gap(165, -63).flat(480).curve(240, -63).flat(380).ramp(180, 74).gap(350, -142).land(700).ramp(260, 68),  # 17: table + ledge
			func(b): b.flat(340).gap(118, -12).flat(320).gap(118, -8).flat(330).gap(118, -12).flat(330).gap(118, -8).flat(320).curve(160, 40).flat(90).block(80, 20).flat(130).block(90, 20).flat(170).block(90, 20).flat(130).block(110, 18).flat(180).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(285, -86).land(680).curve(180, -24),  # 18: islands + blocks + stairs jump
			func(b): b.flat(440).ramp(175, 74).gap(315, -74).land(720).flat(430).ramp(175, 78).gap(345, -78).land(670).curve(547, -228).flat(60).ramp(387, 114).flat(80).curve(364, -76).ramp(547, 190),  # 19: double + dipper
			func(b): b.flat(100).bumps(3, 200, 67).flat(200).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(400).ramp(165, 64).gap(245, -64).flat(570).ramp(165, 64).gap(245, -64).land(700),  # 20: bumps + seesaw + hops
		]},
		{name = "Tumbleweed", theme = 0, par = 230, forks = {4: 2, 9: 0, 13: 1, 18: 2}, tip = "A bit of everything. Watch your petrol.", rooms = [
			func(b): b.ramp(310, 124).flat(150).curve(350, -124).ramp(364, 108).flat(240).gap(155, -54).flat(480).curve(240, -54).flat(340).gap(100, -12).flat(290).gap(100, -8).flat(310).gap(100, -8).flat(310).curve(140, 28),  # 1: hill + table + islands
			func(b): b.flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).flat(400).ramp(165, 56).gap(230, -56).flat(600).ramp(165, 56).gap(230, -56).land(700),  # 2: seesaw + hops
			func(b): b.curve(460, -140).flat(70).ramp(490, 140).flat(440).ramp(175, 72).gap(265, -72).land(740).flat(100).bumps(3, 220, 64).flat(200),  # 3: valley + jump + bumps
			func(b): b.flat(80).step(16).flat(130).step(16).flat(160).step(16).flat(160).step(18).flat(130).flat(60).curve(278, -66).curve(499, -208).flat(60).ramp(353, 104).flat(80).curve(332, -69).ramp(499, 173),  # 4: stairs + dipper
			func(b): b.flat(380).ramp(180, 74).gap(310, -120).land(700).curve(260, 46).flat(90).block(110, 18).flat(140).block(110, 16).flat(190).block(120, 18).flat(150).block(100, 18).flat(150),  # 5: ledge + blocks
			func(b): b.flat(410).ramp(175, 72).gap(270, -72).land(720).flat(410).ramp(175, 70).gap(305, -70).land(750),  # 6: double
			func(b): b.flat(420).ramp(175, 74).gap(215, -36).flat(570).gap(165, -48).flat(560).curve(140, 10).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(250, -86).land(680).curve(180, -24),  # 7: tower + stairs jump
			func(b): b.flat(100).bumps(5, 210, 64).flat(200).flat(80).step(14).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -85).land(680).curve(180, -23),  # 8: bumps + stairs jump
			func(b): b.flat(90).block(110, 18).flat(170).block(100, 18).flat(160).block(70, 18).flat(160).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(400).ramp(165, 62).gap(245, -62).flat(600).ramp(165, 62).gap(245, -62).land(700),  # 9: blocks + seesaw + hops
			func(b): b.ramp(394, 118).flat(240).gap(155, -59).flat(480).curve(240, -59).flat(420).ramp(175, 76).gap(220, -36).flat(620).gap(175, -50).flat(560).curve(140, 10),  # 10: table + tower
			func(b): b.curve(504, -210).flat(60).ramp(357, 105).flat(80).curve(336, -70).curve(504, 175).ramp(340, 136).flat(80).curve(380, -136).flat(80).step(18).flat(140).step(18).flat(140).step(18).flat(130).flat(60).curve(242, -54),  # 11: dipper + hill + stairs
			func(b): b.flat(390).ramp(175, 78).gap(310, -78).land(720).flat(340).gap(114, -8).flat(310).gap(114, -8).flat(290).gap(114, -16).flat(300).gap(114, -8).flat(290).curve(160, 40).flat(380).ramp(175, 70).gap(285, -70).land(710).flat(390).ramp(175, 74).gap(315, -74).land(690),  # 12: jump + islands + double
			func(b): b.flat(380).ramp(180, 74).gap(325, -134).land(700).curve(260, 60).curve(526, -162).flat(100).curve(556, 162).ramp(394, 118).flat(240).gap(175, -59).flat(480).curve(240, -59),  # 13: ledge + valley + table
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(285, -86).land(680).curve(180, -24).flat(90).block(70, 20).flat(120).block(80, 18).flat(170).block(110, 18).flat(140).block(80, 18).flat(170),  # 14: stairs jump + blocks
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -86).land(680).curve(180, -24).flat(390).ramp(175, 76).gap(325, -76).land(700).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).curve(566, -236).flat(60).ramp(401, 118).flat(80).curve(377, -78).ramp(566, 196),  # 15: stairs jump + jump + seesaw + dipper
			func(b): b.flat(380).ramp(180, 74).gap(335, -144).land(700).curve(260, 70).curve(496, -152).flat(80).ramp(526, 152).flat(400).ramp(165, 60).gap(250, -60).flat(600).ramp(165, 60).gap(250, -60).land(700),  # 16: ledge + valley + hops
			func(b): b.flat(340).gap(120, -8).flat(260).gap(120, -12).flat(250).gap(120, -8).flat(250).curve(140, 28).flat(420).ramp(175, 78).gap(235, -30).flat(640).gap(180, -58).flat(560).curve(140, 10),  # 17: islands + tower
			func(b): b.flat(80).step(18).flat(130).step(20).flat(140).step(20).flat(130).flat(60).curve(254, -58).flat(380).ramp(175, 74).gap(285, -74).land(720).flat(450).ramp(175, 80).gap(350, -80).land(690),  # 18: stairs + double
			func(b): b.ramp(345, 138).flat(170).curve(385, -138).flat(100).bumps(5, 240, 80).flat(200).curve(556, -232).flat(60).ramp(394, 116).flat(80).curve(371, -77).ramp(556, 193),  # 19: hill + bumps + dipper
			func(b): b.flat(90).block(100, 20).flat(180).block(70, 20).flat(170).flat(380).ramp(180, 74).gap(355, -138).land(700).ramp(260, 64),  # 20: blocks + ledge
			func(b): b.ramp(380, 152).flat(190).curve(420, -152).flat(120).curve(190, 60).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -60).flat(80).step(16).flat(140).step(16).flat(140).step(18).flat(140).flat(300).ramp(170, 62).gap(295, -87).land(680).curve(180, -25),  # 21: hill + seesaw + stairs jump
			func(b): b.flat(400).ramp(165, 68).gap(255, -68).flat(560).ramp(165, 68).gap(255, -68).land(700).flat(460).ramp(175, 86).gap(320, -86).land(740),  # 22: hops + jump
		]},
		{name = "The Big Dipper", theme = 0, par = 313, forks = {7: 1, 13: 2, 20: 0, 26: 1}, tip = "A long one! Use each drop to get up the other side.", rooms = [
			func(b): b.curve(446, -186).flat(60).ramp(316, 93).flat(80).curve(297, -62).ramp(446, 155).flat(80).step(12).flat(140).step(12).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(235, -81).land(680).curve(180, -19).ramp(352, 104).flat(240).gap(145, -52).flat(480).curve(240, -52),  # 1: dipper + stairs jump + table
			func(b): b.flat(420).ramp(175, 70).gap(205, -38).flat(640).gap(135, -42).flat(560).curve(140, 10).ramp(300, 108).flat(90).curve(340, -108).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48),  # 2: tower + hill + seesaw
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(230, -83).land(680).curve(180, -21).flat(440).ramp(175, 64).gap(250, -64).land(720).flat(440).ramp(175, 66).gap(255, -66).land(740),  # 3: stairs jump + double
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(100).bumps(5, 200, 54).flat(200),  # 4: bridge hop + bumps
			func(b): b.flat(340).gap(106, -16).flat(290).gap(106, -16).flat(250).gap(106, -8).flat(270).curve(160, 40).flat(310).crumble(10, 58).gap(580, 0).flat(260).curve(465, -194).flat(60).ramp(329, 97).flat(80).curve(310, -64).ramp(465, 161),  # 5: islands + crumble + dipper
			func(b): b.flat(400).ramp(165, 56).gap(225, -56).flat(580).ramp(165, 56).gap(225, -56).land(700).flat(380).ramp(180, 74).gap(290, -114).land(700).curve(260, 40),  # 6: hops + ledge
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(580).ramp(165, 54).gap(215, -54).land(700).flat(430).ramp(175, 68).gap(285, -68).land(720).curve(499, -208).flat(60).ramp(353, 104).flat(80).curve(332, -69).ramp(499, 173),  # 7: hops + jump + dipper
			func(b): b.flat(120).boost(130).ramp(540, 208).flat(260).curve(624, -208).flat(420).ramp(175, 72).gap(205, -38).flat(610).gap(155, -44).flat(560).curve(140, 10),  # 8: boost hill + tower
			func(b): b.flat(380).ramp(180, 74).gap(295, -122).land(700).curve(260, 48).ramp(310, 116).flat(180).curve(350, -116).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 9: ledge + hill + seesaw
			func(b): b.flat(120).boost(130).ramp(561, 216).flat(260).curve(648, -216).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(255, -83).land(680).curve(180, -21),  # 10: boost hill + stairs jump
			func(b): b.flat(400).ramp(175, 68).gap(275, -68).land(710).flat(450).ramp(175, 70).gap(300, -70).land(750),  # 11: double
			func(b): b.flat(100).bumps(5, 230, 68).flat(200).curve(532, -222).flat(60).ramp(377, 111).flat(80).curve(355, -74).ramp(532, 185),  # 12: bumps + dipper
			func(b): b.ramp(406, 122).flat(240).gap(165, -61).flat(480).curve(240, -61).flat(340).gap(112, -12).flat(330).gap(112, -12).flat(270).gap(112, -16).flat(300).gap(112, -16).flat(310).curve(224, 56).flat(290).crumble(7, 58).gap(406, 0).flat(310),  # 13: table + islands + crumble
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(400).ramp(165, 58).gap(245, -58).flat(610).ramp(165, 58).gap(245, -58).land(700),  # 14: bridge hop + hops
			func(b): b.curve(528, -220).flat(60).ramp(374, 110).flat(80).curve(352, -73).ramp(528, 183).flat(390).ramp(175, 74).gap(285, -74).land(700).flat(340).gap(108, -16).flat(270).gap(108, -16).flat(270).gap(108, -8).flat(260).curve(160, 40),  # 15: dipper + jump + islands
			func(b): b.flat(340).gap(110, -16).flat(260).gap(110, -12).flat(310).gap(110, -8).flat(240).curve(144, 36).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).curve(504, -210).flat(60).ramp(357, 105).flat(80).curve(336, -70).ramp(504, 175),  # 16: islands + seesaw + dipper
			func(b): b.flat(400).ramp(165, 62).gap(250, -62).flat(610).ramp(165, 62).gap(250, -62).land(700).flat(100).bumps(3, 230, 72).flat(200),  # 17: hops + bumps
			func(b): b.flat(340).gap(114, -16).flat(290).gap(114, -8).flat(290).gap(114, -16).flat(290).gap(114, -8).flat(240).curve(192, 48).curve(552, -230).flat(60).ramp(391, 115).flat(80).curve(368, -76).ramp(552, 191).flat(420).ramp(175, 74).gap(230, -30).flat(620).gap(160, -54).flat(560).curve(140, 10),  # 18: islands + dipper + tower
			func(b): b.flat(120).boost(130).ramp(582, 224).flat(260).curve(672, -224).ramp(424, 128).flat(240).gap(170, -64).flat(480).curve(240, -64).flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 19: boost hill + table + bridge hop
			func(b): b.flat(440).ramp(175, 72).gap(285, -72).land(690).flat(420).ramp(175, 82).gap(315, -82).land(670).ramp(340, 136).flat(190).curve(380, -136),  # 20: double + hill
			func(b): b.flat(380).ramp(180, 74).gap(355, -148).land(700).ramp(260, 74).flat(320).crumble(8, 58).gap(464, 0).flat(240).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).land(680).curve(180, -24),  # 21: ledge + crumble + stairs jump
			func(b): b.flat(400).ramp(175, 78).gap(315, -78).land(760).flat(420).ramp(175, 76).gap(315, -76).land(680).flat(420).ramp(175, 76).gap(310, -76).land(670),  # 22: jump + double
			func(b): b.flat(420).ramp(175, 78).gap(230, -32).flat(570).gap(180, -56).flat(560).curve(140, 10).curve(561, -234).flat(60).ramp(397, 117).flat(80).curve(374, -78).ramp(561, 195),  # 23: tower + dipper
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).curve(532, -222).flat(60).ramp(377, 111).flat(80).curve(355, -74).ramp(532, 185),  # 24: bridge hop + dipper
			func(b): b.flat(420).ramp(175, 78).gap(340, -78).land(750).flat(340).gap(122, -16).flat(330).gap(122, -12).flat(260).gap(122, -8).flat(280).curve(144, 36),  # 25: jump + islands
			func(b): b.flat(400).ramp(165, 68).gap(275, -68).flat(580).ramp(165, 68).gap(275, -68).land(700).ramp(466, 142).flat(240).gap(175, -71).flat(480).curve(240, -71),  # 26: hops + table
			func(b): b.ramp(350, 140).flat(150).curve(390, -140).flat(100).bumps(4, 190, 66).flat(200).flat(270).crumble(7, 58).gap(406, 0).flat(280),  # 27: hill + bumps + crumble
			func(b): b.flat(80).step(18).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(300, -87).land(680).curve(180, -25).flat(120).curve(190, 60).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -60),  # 28: stairs jump + seesaw
			func(b): b.flat(120).boost(130).ramp(681, 262).flat(260).curve(786, -262).flat(380).ramp(180, 74).gap(365, -150).land(700).ramp(260, 76),  # 29: boost hill + ledge
			func(b): b.flat(120).boost(130).ramp(691, 266).flat(260).curve(798, -266).flat(400).ramp(165, 66).gap(280, -66).flat(610).ramp(165, 66).gap(280, -66).land(700),  # 30: boost hill + hops
			func(b): b.curve(638, -266).flat(60).ramp(452, 133).flat(80).curve(425, -88).ramp(638, 221).flat(400).ramp(165, 54).gap(240, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 31: dipper + bridge hop
			func(b): b.ramp(496, 152).flat(240).gap(195, -76).flat(480).curve(240, -76).flat(340).gap(132, -8).flat(320).gap(132, -8).flat(240).gap(132, -16).flat(260).gap(132, -16).flat(320).curve(192, 48),  # 32: table + islands
			func(b): b.flat(80).step(18).flat(140).step(16).flat(140).step(18).flat(140).flat(300).ramp(170, 62).gap(285, -88).land(680).curve(180, -26).flat(420).ramp(175, 86).gap(245, -34).flat(660).gap(190, -62).flat(560).curve(140, 10),  # 33: stairs jump + tower
		]},
		{name = "First Frost", theme = 1, par = 21, forks = {1: 2, 2: 0}, tip = "Ice has no grip, so get your speed up first.", rooms = [  # the 30 second starter
			func(b): b.flat(340).ice_start().curve(320, 45).flat(140).curve(300, -45).ice_end().flat(540).ramp(175, 56).gap(200, -56).land(700),
			func(b): b.flat(120).curve(190, 42).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -42).flat(280).crumble(6, 58).gap(348, 0).flat(300),
			func(b): b.flat(420).ramp(175, 60).gap(220, -60).flat(800).bumps(3, 220, 46).flat(200),
		]},
		{name = "Seesaw", theme = 1, par = 52, forks = {2: 0, 3: 1}, tip = "Roll past the middle and let it tip.", rooms = [
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(380).ramp(180, 74).gap(275, -108).land(700).curve(260, 34).flat(390).ramp(175, 64).gap(235, -64).land(720),  # 1: seesaw + ledge + jump
			func(b): b.flat(380).ramp(180, 74).gap(280, -112).land(700).curve(260, 38).flat(120).ice_start().curve(240, -80).flat(120).ice_end().block(80, 14).flat(140).block(120, 12).flat(130).ramp(240, 80),  # 2: ledge + ice blocks
			func(b): b.flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(110, 14).flat(140).block(110, 14).flat(150).ramp(234, 78).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(220, -62).flat(480).ice_start().flat(240).ice_end().flat(80),  # 3: ice blocks + seesaw + ice jump
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(100).bumps(4, 200, 55).flat(200).flat(380).ramp(180, 74).gap(300, -118).land(700).curve(260, 44),  # 4: seesaw2 + bumps + ledge
			func(b): b.flat(120).ice_start().curve(252, -84).flat(120).ice_end().block(80, 14).flat(140).block(90, 14).flat(160).ramp(252, 84).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(100).bumps(3, 220, 64).flat(200),  # 5: ice blocks + seesaw + bumps
		]},
		{name = "Snow Day", theme = 1, par = 68, forks = {2: 1, 5: 2}, tip = "Ice first, then fly.", rooms = [
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(120).ice_start().curve(216, -72).flat(120).ice_end().block(110, 12).flat(140).block(110, 12).flat(150).ramp(216, 72),  # 1: seesaw + ice blocks
			func(b): b.flat(340).crumble(8, 58).gap(464, 0).flat(290).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(225, -66).land(700).flat(400).ramp(165, 54).gap(185, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 2: crumble + crumble jump + bridge hop
			func(b): b.flat(80).step(16).flat(130).step(14).flat(130).step(14).flat(150).flat(60).curve(212, -44).flat(340).ice_start().curve(320, 56).flat(150).curve(300, -56).ice_end().flat(140),  # 3: stairs + ice hill
			func(b): b.flat(340).gap(100, -16).flat(310).gap(100, -8).flat(280).gap(100, -16).flat(260).curve(160, 40).flat(400).ramp(165, 52).gap(210, -52).flat(620).ramp(165, 52).gap(210, -52).land(700),  # 4: islands + hops
			func(b): b.flat(80).ice_start().curve(438, -146).flat(160).ice_end().ramp(438, 146).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 5: ice slide + bridge hop
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(380).ramp(180, 74).gap(300, -118).land(700).curve(260, 44),  # 6: seesaw2 + ledge
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(230, -64).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 60).gap(225, -60).flat(610).ramp(165, 60).gap(225, -60).land(700).flat(320).ice_start().bumps(3, 230, 34).ice_end().flat(120).flat(440).ramp(175, 68).gap(280, -68).land(690),  # 7: ice jump + hops + ice bumps + jump
		]},
		{name = "Cold Start", theme = 1, par = 84, forks = {2: 1, 5: 2}, tip = "Roll over the ice. Turning the wheels does not help much.", rooms = [
			func(b): b.flat(340).ice_start().curve(320, 52).flat(110).curve(300, -52).ice_end().flat(140).flat(320).ice_start().bumps(3, 230, 31).ice_end().flat(120).flat(400).ramp(165, 52).gap(200, -52).flat(580).ramp(165, 52).gap(200, -52).land(700),  # 1: ice hill + ice bumps + hops
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 60).gap(220, -60).flat(480).ice_start().flat(240).ice_end().flat(80).flat(430).ramp(175, 66).gap(240, -66).land(700).flat(100).bumps(4, 210, 53).flat(200).flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46),  # 2: ice jump + jump + bumps + seesaw
			func(b): b.flat(260).crumble(8, 58).gap(464, 0).flat(250).flat(100).bumps(4, 210, 55).flat(200).flat(340).ice_start().curve(320, 58).flat(180).curve(300, -58).ice_end().flat(140),  # 3: crumble + bumps + ice hill
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(610).ramp(165, 54).gap(215, -54).land(700).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).flat(450).ramp(175, 68).gap(275, -68).land(760),  # 4: hops + seesaw + jump
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(235, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 56).gap(220, -56).flat(590).ramp(165, 56).gap(220, -56).land(700),  # 5: ice jump + hops
			func(b): b.flat(340).ice_start().ramp(320, 60).flat(110).curve(300, -60).ice_end().flat(140).flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120).flat(100).bumps(3, 190, 55).flat(200),  # 6: ice hill + ice bumps + bumps
			func(b): b.flat(400).ramp(165, 58).gap(225, -58).flat(560).ramp(165, 58).gap(225, -58).flat(700).flat(310).crumble(9, 58).gap(522, 0).flat(300).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(240, -64).flat(480).ice_start().flat(240).ice_end().flat(80),  # 7: hops + crumble + seesaw + ice jump
		]},
		{name = "Slip and Slide", theme = 1, par = 95, forks = {3: 2, 6: 0}, tip = "No grip here. Bring your speed with you.", rooms = [
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 60).gap(215, -60).flat(480).ice_start().flat(240).ice_end().flat(80).flat(340).gap(96, -12).flat(260).gap(96, -16).flat(250).gap(96, -8).flat(320).curve(144, 36).flat(320).ice_start().bumps(2, 230, 31).ice_end().flat(120),  # 1: ice jump + islands + ice bumps
			func(b): b.flat(120).ice_start().curve(222, -74).flat(120).ice_end().block(100, 12).flat(140).block(80, 14).flat(160).ramp(222, 74).flat(320).crumble(9, 58).gap(522, 0).flat(320).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 2: ice blocks + crumble + seesaw2
			func(b): b.flat(410).ramp(175, 68).gap(250, -68).land(680).flat(400).ramp(165, 52).gap(210, -52).flat(580).ramp(165, 52).gap(210, -52).land(700),  # 3: jump + hops
			func(b): b.flat(80).ice_start().curve(456, -152).flat(160).ice_end().ramp(456, 152).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(240, -66).land(700).flat(340).gap(104, -8).flat(310).gap(104, -16).flat(280).gap(104, -8).flat(310).gap(104, -12).flat(290).curve(176, 44),  # 4: ice slide + seesaw + crumble jump + islands
			func(b): b.flat(80).step(16).flat(150).step(16).flat(140).step(16).flat(160).step(16).flat(120).flat(60).curve(272, -64).flat(340).ice_start().curve(320, 58).flat(110).curve(300, -58).ice_end().flat(140),  # 5: stairs + ice hill
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(380).ramp(180, 74).gap(295, -118).land(700).curve(260, 44),  # 6: bridge hop + ledge
			func(b): b.flat(330).crumble(10, 58).gap(580, 0).flat(290).flat(80).step(16).flat(140).step(16).flat(130).step(16).flat(130).step(16).flat(120).flat(60).curve(272, -64).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).land(700),  # 7: crumble + stairs + crumble jump
			func(b): b.flat(120).ice_start().curve(282, -94).flat(120).ice_end().block(80, 14).flat(170).block(110, 14).flat(140).ramp(282, 94).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(245, -64).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 58).gap(230, -58).flat(620).ramp(165, 58).gap(230, -58).land(700),  # 8: ice blocks + ice jump + hops
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(340).gap(110, -12).flat(300).gap(110, -16).flat(260).gap(110, -12).flat(320).curve(160, 40),  # 9: seesaw2 + islands
		]},
		{name = "Crumble Bridge", theme = 1, par = 116, forks = {4: 2, 8: 0}, tip = "The planks fall. Do not stop.", rooms = [
			func(b): b.flat(320).crumble(8, 58).gap(464, 0).flat(330).flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300).flat(120).ice_start().curve(228, -76).flat(120).ice_end().block(110, 14).flat(150).block(120, 12).flat(140).ramp(228, 76).flat(290).crumble(7, 58).gap(406, 0).flat(280),  # 1: crumble + crumble2 + ice blocks + crumble
			func(b): b.flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(110, 14).flat(120).block(110, 14).flat(160).ramp(234, 78).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).land(700),  # 2: seesaw + ice blocks + crumble jump
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(235, -64).flat(480).ice_start().flat(240).ice_end().flat(80).flat(100).bumps(4, 230, 62).flat(200).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 3: ice jump + bumps + bridge hop
			func(b): b.flat(380).ramp(180, 74).gap(295, -118).land(700).curve(260, 44).flat(420).ramp(175, 72).gap(215, -38).flat(590).gap(145, -44).flat(560).curve(140, 10),  # 4: ledge + tower
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(245, -64).flat(480).ice_start().flat(240).ice_end().flat(80),  # 5: bridge hop + ice jump
			func(b): b.flat(380).ramp(180, 74).gap(305, -118).land(700).curve(260, 44).flat(120).ice_start().curve(246, -82).flat(120).ice_end().block(110, 14).flat(150).block(100, 14).flat(120).ramp(246, 82),  # 6: ledge + ice blocks
			func(b): b.flat(420).ramp(175, 72).gap(215, -30).flat(620).gap(155, -52).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(270, -66).land(700),  # 7: tower + crumble jump
			func(b): b.flat(300).crumble(7, 58).gap(406, 0).flat(270).flat(120).ice_start().curve(276, -92).flat(120).ice_end().block(90, 16).flat(170).block(110, 16).flat(160).ramp(276, 92).flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 8: crumble + ice blocks + crumble2 + seesaw
			func(b): b.flat(100).bumps(5, 220, 67).flat(200).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).land(700),  # 9: bumps + crumble jump
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(250, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(380).ramp(180, 74).gap(315, -126).land(700).curve(260, 52),  # 10: ice jump + ledge
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(290).crumble(9, 58).gap(522, 0).flat(320).flat(120).ice_start().curve(300, -100).flat(120).ice_end().block(110, 14).flat(160).block(100, 16).flat(150).ramp(300, 100),  # 11: bridge hop + crumble + ice blocks
			func(b): b.flat(100).bumps(5, 240, 76).flat(200).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300),  # 12: bumps + seesaw + crumble2
		]},
		{name = "Icicle Alley", theme = 1, par = 115, forks = {3: 0, 6: 1, 8: 2}, tip = "The bridges will not wait.", rooms = [
			func(b): b.flat(80).step(14).flat(140).step(16).flat(140).step(16).flat(130).flat(60).curve(218, -46).flat(390).ramp(175, 66).gap(250, -66).land(730),  # 1: stairs + jump
			func(b): b.flat(340).gap(100, -8).flat(330).gap(100, -16).flat(300).gap(100, -8).flat(330).gap(100, -8).flat(260).curve(160, 40).flat(400).ramp(165, 54).gap(190, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 2: islands + bridge hop
			func(b): b.flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(110, 14).flat(130).block(110, 14).flat(150).ramp(234, 78).flat(340).crumble(9, 58).gap(522, 0).flat(270).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 3: ice blocks + crumble + seesaw2
			func(b): b.flat(380).ramp(180, 74).gap(285, -120).land(700).curve(260, 46).flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(110, 14).flat(150).block(120, 14).flat(140).ramp(234, 78),  # 4: ledge + ice blocks
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(320).ice_start().bumps(3, 230, 31).ice_end().flat(120).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(235, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(80).ice_start().curve(450, -150).flat(160).ice_end().ramp(450, 150),  # 5: bridge hop + ice bumps + ice jump + ice slide
			func(b): b.flat(340).ice_start().curve(320, 58).flat(140).curve(300, -58).ice_end().flat(140).flat(400).ramp(165, 56).gap(225, -56).flat(620).ramp(165, 56).gap(225, -56).land(700),  # 6: ice hill + hops
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(120).ice_start().curve(258, -86).flat(120).ice_end().block(100, 14).flat(130).block(100, 14).flat(160).ramp(258, 86).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).land(700),  # 7: seesaw + ice blocks + crumble jump
			func(b): b.flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).land(700).flat(340).gap(110, -8).flat(270).gap(110, -8).flat(260).gap(110, -8).flat(250).curve(140, 24),  # 8: ice bumps + crumble jump + islands
			func(b): b.flat(380).ramp(180, 74).gap(320, -134).land(700).ramp(260, 60).flat(330).crumble(10, 58).gap(580, 0).flat(330),  # 9: ledge + crumble
			func(b): b.flat(120).ice_start().curve(288, -96).flat(120).ice_end().block(90, 16).flat(140).block(80, 14).flat(140).ramp(288, 96).flat(400).ramp(175, 74).gap(280, -74).land(700),  # 10: ice blocks + jump
			func(b): b.flat(340).gap(116, -16).flat(250).gap(116, -12).flat(310).gap(116, -12).flat(260).gap(116, -8).flat(240).curve(192, 48).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(400).ramp(165, 60).gap(235, -60).flat(580).ramp(165, 60).gap(235, -60).land(700),  # 11: islands + seesaw + hops
		]},
		{name = "Frozen Steps", theme = 1, par = 138, forks = {5: 0, 9: 1}, tip = "Climb gently, then use the ice to speed up.", rooms = [
			func(b): b.flat(80).step(14).flat(130).step(16).flat(140).step(16).flat(150).flat(60).curve(218, -46).flat(100).bumps(4, 190, 49).flat(200).flat(400).ramp(165, 54).gap(210, -54).flat(580).ramp(165, 54).gap(210, -54).land(700),  # 1: stairs + bumps + hops
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(160).step(16).flat(150).flat(60).curve(272, -64).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(230, -62).flat(480).ice_start().flat(240).ice_end().flat(80),  # 2: stairs + ice jump
			func(b): b.flat(380).ramp(180, 74).gap(285, -118).land(700).curve(260, 44).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48),  # 3: ledge + seesaw
			func(b): b.flat(80).ice_start().curve(456, -152).flat(160).ice_end().ramp(456, 152).flat(120).ice_start().curve(252, -84).flat(120).ice_end().block(90, 14).flat(170).block(80, 14).flat(120).ramp(252, 84).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).land(680).curve(180, -21),  # 4: ice slide + ice blocks + stairs jump
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(80).step(16).flat(140).step(18).flat(140).step(16).flat(120).step(16).flat(150).flat(60).curve(278, -66),  # 5: bridge hop + stairs
			func(b): b.flat(80).ice_start().curve(462, -154).flat(160).ice_end().ramp(462, 154).flat(400).ramp(165, 56).gap(230, -56).flat(590).ramp(165, 56).gap(230, -56).land(700),  # 6: ice slide + hops
			func(b): b.flat(380).ramp(180, 74).gap(315, -128).land(700).curve(260, 54).flat(100).bumps(5, 210, 61).flat(200),  # 7: ledge + bumps
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(245, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 8: ice jump + bridge hop
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(120).ice_start().curve(294, -98).flat(120).ice_end().block(90, 16).flat(160).block(80, 14).flat(140).ramp(294, 98),  # 9: seesaw + ice blocks
			func(b): b.flat(80).step(16).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(270, -84).land(680).curve(180, -22).flat(380).ramp(180, 74).gap(315, -126).land(700).curve(260, 52),  # 10: stairs jump + ledge
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(400).ramp(165, 58).gap(235, -58).flat(620).ramp(165, 58).gap(235, -58).land(700),  # 11: seesaw + hops
			func(b): b.flat(80).step(20).flat(120).step(18).flat(130).step(20).flat(130).step(18).flat(120).flat(60).curve(308, -76).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -86).land(680).curve(180, -24),  # 12: stairs + stairs jump
			func(b): b.flat(120).ice_start().curve(294, -98).flat(120).ice_end().block(110, 16).flat(160).block(120, 16).flat(140).ramp(294, 98).flat(400).ramp(165, 54).gap(225, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 13: ice blocks + bridge hop
			func(b): b.flat(80).ice_start().curve(552, -184).flat(160).ice_end().ramp(552, 184).flat(100).bumps(3, 230, 76).flat(200).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 70).gap(275, -70).flat(480).ice_start().flat(240).ice_end().flat(80),  # 14: ice slide + bumps + ice jump
		]},
		{name = "Polar Hop", theme = 1, par = 145, forks = {3: 1, 6: 2, 10: 0}, tip = "Short hops on the snow.", rooms = [
			func(b): b.flat(400).ramp(165, 52).gap(205, -52).flat(570).ramp(165, 52).gap(205, -52).land(700).flat(80).ice_start().curve(450, -150).flat(160).ice_end().ramp(450, 150),  # 1: hops + ice slide
			func(b): b.flat(80).step(16).flat(160).step(16).flat(140).step(16).flat(160).step(16).flat(120).flat(60).curve(272, -64).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 60).gap(225, -60).flat(480).ice_start().flat(240).ice_end().flat(80),  # 2: stairs + ice jump
			func(b): b.flat(380).ramp(180, 74).gap(305, -112).land(700).curve(260, 38).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(245, -66).land(700),  # 3: ledge + crumble jump
			func(b): b.flat(340).gap(106, -12).flat(280).gap(106, -16).flat(280).gap(106, -8).flat(280).curve(144, 36).flat(320).ice_start().bumps(2, 230, 34).ice_end().flat(120).flat(340).ice_start().ramp(320, 62).flat(140).curve(300, -62).ice_end().flat(140),  # 4: islands + ice bumps + ice hill
			func(b): b.flat(340).gap(104, -12).flat(270).gap(104, -12).flat(310).gap(104, -8).flat(260).gap(104, -16).flat(280).curve(192, 48).flat(320).crumble(6, 58).gap(348, 0).flat(260).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 5: islands + crumble + seesaw + seesaw2
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(120).ice_start().curve(270, -90).flat(120).ice_end().block(100, 14).flat(140).block(90, 14).flat(150).ramp(270, 90),  # 6: bridge hop + ice blocks
			func(b): b.flat(450).ramp(175, 70).gap(300, -70).land(670).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 7: jump + bridge hop
			func(b): b.flat(80).ice_start().curve(480, -160).flat(160).ice_end().ramp(480, 160).flat(80).step(18).flat(140).step(18).flat(130).step(18).flat(150).flat(60).curve(242, -54),  # 8: ice slide + stairs
			func(b): b.flat(400).ramp(165, 56).gap(245, -56).flat(600).ramp(165, 56).gap(245, -56).land(700).flat(340).ice_start().ramp(320, 62).flat(170).curve(300, -62).ice_end().flat(140).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56),  # 9: hops + ice hill + seesaw
			func(b): b.flat(380).ramp(180, 74).gap(320, -136).land(700).ramp(260, 62).flat(340).gap(118, -16).flat(330).gap(118, -16).flat(280).gap(118, -12).flat(250).curve(176, 44).flat(120).ice_start().curve(300, -100).flat(120).ice_end().block(110, 14).flat(120).block(90, 16).flat(160).ramp(300, 100),  # 10: ledge + islands + ice blocks
			func(b): b.flat(80).step(18).flat(160).step(18).flat(140).step(18).flat(140).step(18).flat(130).flat(60).curve(296, -72).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).flat(700).flat(270).crumble(10, 58).gap(580, 0).flat(300),  # 11: stairs + crumble jump + crumble
			func(b): b.flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 68).gap(275, -68).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(380).ramp(175, 72).gap(320, -72).land(680),  # 12: ice bumps + ice jump + bridge hop + jump
			func(b): b.flat(400).ramp(165, 64).gap(250, -64).flat(610).ramp(165, 64).gap(250, -64).land(700).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 13: hops + seesaw2
		]},
		{name = "Moon Buggy", theme = 1, par = 167, forks = {5: 1, 10: 2, 14: 0}, g = 300, tip = "Even less gravity here. Land on your wheels.", rooms = [
			func(b): b.flat(380).ramp(185, 66).gap(345, -66).land(860).ramp(270, 96).flat(160).curve(310, -96),  # 1: moon jump + hill
			func(b): b.flat(330).crumble(10, 58).gap(580, 0).flat(240).flat(200).bumps(2, 270, 53).flat(260).curve(388, -116).flat(140).ramp(418, 116),  # 2: crumble + moon bumps + valley
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(620).ramp(165, 54).gap(200, -54).land(700),  # 3: hops
			func(b): b.ramp(340, 100).flat(240).gap(135, -50).flat(480).curve(240, -50).flat(380).ramp(185, 70).gap(360, -70).land(860),  # 4: table + moon jump
			func(b): b.flat(380).ramp(185, 70).gap(365, -70).land(860).ramp(346, 102).flat(240).gap(145, -51).flat(480).curve(240, -51),  # 5: moon jump + table
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(560).ramp(165, 54).gap(210, -54).land(700).flat(380).ramp(185, 72).gap(395, -72).land(860),  # 6: hops + moon jump
			func(b): b.flat(300).crumble(10, 58).gap(580, 0).flat(270).ramp(305, 122).flat(150).curve(345, -122).flat(200).bumps(2, 270, 60).flat(260).curve(442, -134).flat(100).ramp(472, 134),  # 7: crumble + hill + moon bumps + valley
			func(b): b.flat(380).ramp(185, 74).gap(400, -74).land(860).curve(484, -148).flat(80).ramp(514, 148).flat(400).ramp(165, 56).gap(215, -56).flat(620).ramp(165, 56).gap(215, -56).land(700),  # 8: moon jump + valley + hops
			func(b): b.ramp(310, 118).flat(130).curve(350, -118).flat(200).bumps(2, 270, 62).flat(260).flat(330).crumble(10, 58).gap(580, 0).flat(270).flat(380).ramp(185, 74).gap(405, -74).land(860),  # 9: hill + moon bumps + crumble + moon jump
			func(b): b.ramp(412, 124).flat(240).gap(150, -62).flat(480).curve(240, -62).flat(380).ramp(185, 78).gap(400, -78).land(860),  # 10: table + moon jump
			func(b): b.flat(200).bumps(2, 270, 65).flat(260).ramp(394, 118).flat(240).gap(165, -59).flat(480).curve(240, -59),  # 11: moon bumps + table
			func(b): b.flat(380).ramp(185, 76).gap(440, -76).land(860).curve(544, -168).flat(110).ramp(574, 168),  # 12: moon jump + valley
			func(b): b.flat(380).ramp(185, 80).gap(405, -80).land(860).ramp(365, 146).flat(100).curve(405, -146),  # 13: moon jump + hill
			func(b): b.flat(400).ramp(165, 58).gap(240, -58).flat(600).ramp(165, 58).gap(240, -58).flat(700).flat(310).crumble(10, 58).gap(580, 0).flat(250),  # 14: hops + crumble
			func(b): b.ramp(412, 124).flat(240).gap(180, -62).flat(480).curve(240, -62).ramp(365, 146).flat(150).curve(405, -146).flat(400).ramp(165, 60).gap(265, -60).flat(580).ramp(165, 60).gap(265, -60).land(700),  # 15: table + hill + hops
			func(b): b.flat(200).bumps(2, 270, 65).flat(260).curve(520, -160).flat(100).ramp(550, 160).flat(380).ramp(185, 82).gap(435, -82).land(860),  # 16: moon bumps + valley + moon jump
			func(b): b.flat(270).crumble(9, 58).gap(522, 0).flat(320).flat(380).ramp(185, 82).gap(455, -82).land(860),  # 17: crumble + moon jump
			func(b): b.ramp(370, 148).flat(150).curve(410, -148).flat(200).bumps(2, 270, 65).flat(260).flat(380).ramp(185, 86).gap(475, -86).land(860),  # 18: hill + moon bumps + moon jump
			func(b): b.curve(628, -196).flat(80).curve(658, 196).ramp(472, 144).flat(240).gap(180, -72).flat(480).curve(240, -72).flat(400).ramp(165, 62).gap(270, -62).flat(580).ramp(165, 62).gap(270, -62).land(700),  # 19: valley + table + hops
		]},
		{name = "Avalanche", theme = 1, par = 192, forks = {5: 2, 10: 0, 14: 1}, tip = "Down the ice, and straight up the other side.", rooms = [
			func(b): b.flat(80).ice_start().curve(438, -146).flat(160).ice_end().ramp(438, 146).flat(400).ramp(175, 66).gap(265, -66).land(730).flat(340).ice_start().curve(320, 56).flat(140).curve(300, -56).ice_end().flat(140).flat(120).boost(130).ramp(509, 196).flat(260).curve(588, -196),  # 1: ice slide + jump + ice hill + boost hill
			func(b): b.flat(390).ramp(175, 64).gap(250, -64).land(730).flat(400).ramp(175, 70).gap(270, -70).land(670).flat(340).gap(96, -16).flat(290).gap(96, -8).flat(260).gap(96, -8).flat(310).gap(96, -8).flat(250).curve(160, 40),  # 2: double + islands
			func(b): b.flat(380).ramp(180, 74).gap(290, -112).land(700).curve(260, 38).flat(420).ramp(175, 68).gap(205, -34).flat(630).gap(140, -44).flat(560).curve(140, 10),  # 3: ledge + tower
			func(b): b.flat(120).ice_start().curve(240, -80).flat(120).ice_end().block(90, 14).flat(130).block(110, 14).flat(130).ramp(240, 80).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 4: ice blocks + seesaw2
			func(b): b.flat(100).bumps(4, 210, 59).flat(200).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(235, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).land(700),  # 5: bumps + ice jump + crumble jump
			func(b): b.flat(120).boost(130).ramp(514, 198).flat(260).curve(594, -198).flat(400).ramp(165, 56).gap(230, -56).flat(610).ramp(165, 56).gap(230, -56).land(700),  # 6: boost hill + hops
			func(b): b.flat(80).ice_start().curve(480, -160).flat(160).ice_end().ramp(480, 160).flat(420).ramp(175, 70).gap(210, -30).flat(650).gap(155, -50).flat(560).curve(140, 10),  # 7: ice slide + tower
			func(b): b.flat(420).ramp(175, 72).gap(280, -72).land(740).flat(460).ramp(175, 70).gap(295, -70).land(700),  # 8: double
			func(b): b.flat(80).ice_start().curve(498, -166).flat(160).ice_end().ramp(498, 166).flat(120).boost(130).ramp(535, 206).flat(260).curve(618, -206).flat(380).ramp(180, 74).gap(300, -132).land(700).curve(260, 58),  # 9: ice slide + boost hill + ledge
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(100).bumps(4, 210, 64).flat(200),  # 10: seesaw2 + bumps
			func(b): b.flat(420).ramp(175, 76).gap(220, -36).flat(660).gap(160, -50).flat(560).curve(140, 10).flat(340).ice_start().ramp(320, 64).flat(120).curve(300, -64).ice_end().flat(140).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).land(700),  # 11: tower + ice hill + crumble jump
			func(b): b.flat(340).gap(120, -16).flat(330).gap(120, -12).flat(300).gap(120, -16).flat(290).curve(176, 44).flat(400).ramp(165, 60).gap(245, -60).flat(560).ramp(165, 60).gap(245, -60).land(700),  # 12: islands + hops
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 68).gap(260, -68).flat(480).ice_start().flat(240).ice_end().flat(80).flat(120).ice_start().curve(300, -100).flat(120).ice_end().block(110, 14).flat(130).block(100, 16).flat(130).ramp(300, 100),  # 13: ice jump + ice blocks
			func(b): b.flat(80).ice_start().curve(546, -182).flat(160).ice_end().ramp(546, 182).flat(390).ramp(175, 74).gap(285, -74).land(680).flat(430).ramp(175, 80).gap(330, -80).land(680),  # 14: ice slide + double
			func(b): b.flat(100).bumps(4, 220, 72).flat(200).flat(400).ramp(165, 62).gap(235, -62).flat(590).ramp(165, 62).gap(235, -62).land(700),  # 15: bumps + hops
			func(b): b.flat(120).ice_start().curve(294, -98).flat(120).ice_end().block(120, 16).flat(160).block(110, 16).flat(160).ramp(294, 98).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 16: ice blocks + seesaw2
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).land(700).flat(420).ramp(175, 80).gap(230, -30).flat(610).gap(175, -60).flat(560).curve(140, 10),  # 17: crumble jump + tower
			func(b): b.flat(340).ice_start().ramp(320, 74).flat(130).curve(300, -74).ice_end().flat(140).flat(340).gap(128, -8).flat(250).gap(128, -16).flat(290).gap(128, -8).flat(240).curve(140, 32).flat(120).boost(130).ramp(618, 238).flat(260).curve(714, -238),  # 18: ice hill + islands + boost hill
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 72).gap(300, -72).flat(480).ice_start().flat(240).ice_end().flat(80).flat(380).ramp(180, 74).gap(360, -146).land(700).ramp(260, 72),  # 19: ice jump + ledge
		]},
		{name = "Whiteout", theme = 1, par = 210, forks = {5: 2, 10: 0, 14: 1}, tip = "Stay calm on the ice.", rooms = [
			func(b): b.flat(390).ramp(175, 68).gap(280, -68).land(750).flat(400).ramp(165, 56).gap(210, -56).flat(580).ramp(165, 56).gap(210, -56).land(700),  # 1: jump + hops
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(80).ice_start().curve(456, -152).flat(160).ice_end().ramp(456, 152).flat(340).gap(100, -12).flat(270).gap(100, -8).flat(300).gap(100, -12).flat(330).curve(140, 32),  # 2: seesaw2 + ice slide + islands
			func(b): b.flat(280).crumble(6, 58).gap(348, 0).flat(310).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(245, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(380).ramp(180, 74).gap(295, -122).land(700).curve(260, 48),  # 3: crumble + ice jump + ledge
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(340).gap(106, -16).flat(310).gap(106, -16).flat(260).gap(106, -12).flat(310).curve(176, 44),  # 4: seesaw + islands
			func(b): b.flat(340).ice_start().ramp(320, 60).flat(110).curve(300, -60).ice_end().flat(140).flat(80).step(16).flat(150).step(18).flat(140).step(16).flat(150).step(18).flat(120).step(18).flat(140).flat(60).curve(338, -86),  # 5: ice hill + stairs
			func(b): b.flat(320).ice_start().bumps(2, 230, 34).ice_end().flat(120).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).land(700).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 6: ice bumps + crumble jump + bridge hop
			func(b): b.flat(120).ice_start().curve(276, -92).flat(120).ice_end().block(120, 14).flat(140).block(80, 14).flat(120).ramp(276, 92).flat(340).ice_start().ramp(320, 64).flat(170).curve(300, -64).ice_end().flat(140).flat(340).gap(106, -12).flat(250).gap(106, -16).flat(240).gap(106, -12).flat(240).gap(106, -12).flat(250).curve(208, 52),  # 7: ice blocks + ice hill + islands
			func(b): b.flat(400).ramp(165, 58).gap(225, -58).flat(600).ramp(165, 58).gap(225, -58).flat(700).flat(310).crumble(9, 58).gap(522, 0).flat(280),  # 8: hops + crumble
			func(b): b.flat(80).step(18).flat(130).step(18).flat(120).step(18).flat(130).flat(60).curve(242, -54).flat(320).ice_start().bumps(3, 230, 34).ice_end().flat(120).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(275, -66).land(700),  # 9: stairs + ice bumps + crumble jump
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(120).ice_start().curve(288, -96).flat(120).ice_end().block(100, 16).flat(130).block(110, 14).flat(140).ramp(288, 96),  # 10: seesaw2 + ice blocks
			func(b): b.flat(80).step(18).flat(120).step(18).flat(130).step(18).flat(160).step(18).flat(130).flat(60).curve(296, -72).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 11: stairs + seesaw
			func(b): b.flat(380).ramp(180, 74).gap(315, -130).land(700).curve(260, 56).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 12: ledge + bridge hop
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 68).gap(265, -68).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 60).gap(240, -60).flat(600).ramp(165, 60).gap(240, -60).land(700).flat(80).ice_start().curve(522, -174).flat(160).ice_end().ramp(522, 174).flat(410).ramp(175, 78).gap(310, -78).land(670),  # 13: ice jump + hops + ice slide + jump
			func(b): b.flat(120).ice_start().curve(312, -104).flat(120).ice_end().block(110, 16).flat(150).block(90, 16).flat(120).ramp(312, 104).flat(430).ramp(175, 74).gap(325, -74).land(660),  # 14: ice blocks + jump
			func(b): b.flat(320).ice_start().bumps(3, 230, 38).ice_end().flat(120).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(270, -66).land(700).flat(80).ice_start().curve(522, -174).flat(160).ice_end().ramp(522, 174).flat(400).ramp(165, 60).gap(235, -60).flat(620).ramp(165, 60).gap(235, -60).land(700),  # 15: ice bumps + crumble jump + ice slide + hops
			func(b): b.flat(80).step(18).flat(150).step(20).flat(160).step(18).flat(140).step(20).flat(130).flat(60).curve(308, -76).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56),  # 16: stairs + seesaw
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(380).ramp(180, 74).gap(350, -138).land(700).ramp(260, 64).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 70).gap(270, -70).flat(480).ice_start().flat(240).ice_end().flat(80),  # 17: seesaw2 + ledge + ice jump
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(340).ice_start().ramp(320, 68).flat(100).curve(300, -68).ice_end().flat(140),  # 18: bridge hop + ice hill
			func(b): b.flat(340).gap(122, -8).flat(280).gap(122, -12).flat(270).gap(122, -8).flat(300).curve(140, 28).flat(400).ramp(165, 66).gap(270, -66).flat(590).ramp(165, 66).gap(270, -66).land(700),  # 19: islands + hops
		]},
		{name = "Yeti Trail", theme = 1, par = 230, forks = {4: 0, 8: 1, 12: 2, 16: 0}, tip = "The long way over the mountain.", rooms = [
			func(b): b.flat(380).ramp(180, 74).gap(310, -122).land(700).curve(260, 48).flat(80).ice_start().curve(462, -154).flat(160).ice_end().ramp(462, 154).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 1: ledge + ice slide + bridge hop
			func(b): b.flat(400).ramp(165, 56).gap(220, -56).flat(610).ramp(165, 56).gap(220, -56).flat(700).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(245, -66).land(700),  # 2: hops + crumble jump
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(430).ramp(175, 70).gap(275, -70).land(720).flat(340).gap(110, -12).flat(270).gap(110, -12).flat(260).gap(110, -8).flat(250).gap(110, -8).flat(290).curve(160, 40),  # 3: seesaw + jump + islands
			func(b): b.flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120).flat(120).ice_start().curve(252, -84).flat(120).ice_end().block(80, 14).flat(130).block(90, 14).flat(150).ramp(252, 84),  # 4: ice bumps + ice blocks
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(240, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(340).ice_start().ramp(320, 62).flat(180).curve(300, -62).ice_end().flat(140).flat(340).gap(106, -16).flat(270).gap(106, -8).flat(260).gap(106, -12).flat(310).gap(106, -8).flat(330).curve(176, 44),  # 5: ice jump + ice hill + islands
			func(b): b.flat(380).ramp(180, 74).gap(325, -122).land(700).curve(260, 48).flat(320).crumble(8, 58).gap(464, 0).flat(310).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 6: ledge + crumble + seesaw2
			func(b): b.flat(80).step(18).flat(120).step(18).flat(120).step(18).flat(150).step(18).flat(130).step(18).flat(130).flat(60).curve(350, -90).flat(120).ice_start().curve(288, -96).flat(120).ice_end().block(120, 16).flat(160).block(90, 16).flat(140).ramp(288, 96),  # 7: stairs + ice blocks
			func(b): b.flat(380).ramp(180, 74).gap(310, -130).land(700).curve(260, 56).flat(340).ice_start().ramp(320, 66).flat(100).curve(300, -66).ice_end().flat(140).flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120).flat(430).ramp(175, 74).gap(295, -74).land(670),  # 8: ledge + ice hill + ice bumps + jump
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 9: seesaw2 + bridge hop
			func(b): b.flat(340).gap(118, -12).flat(270).gap(118, -16).flat(290).gap(118, -16).flat(320).curve(176, 44).flat(400).ramp(165, 62).gap(240, -62).flat(580).ramp(165, 62).gap(240, -62).land(700),  # 10: islands + hops
			func(b): b.flat(400).ramp(165, 62).gap(235, -62).flat(590).ramp(165, 62).gap(235, -62).land(700).flat(80).ice_start().curve(486, -162).flat(160).ice_end().ramp(486, 162).flat(320).crumble(10, 58).gap(580, 0).flat(310).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(250, -66).flat(480).ice_start().flat(240).ice_end().flat(80),  # 11: hops + ice slide + crumble + ice jump
			func(b): b.flat(80).step(18).flat(150).step(18).flat(130).step(18).flat(160).flat(60).curve(242, -54).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 12: stairs + seesaw
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(310, -66).land(700).flat(380).ramp(180, 74).gap(345, -130).land(700).curve(260, 56),  # 13: crumble jump + ledge
			func(b): b.flat(340).gap(124, -12).flat(240).gap(124, -8).flat(280).gap(124, -8).flat(330).curve(140, 28).flat(380).ramp(180, 74).gap(330, -138).land(700).ramp(260, 64).flat(400).ramp(165, 60).gap(260, -60).flat(600).ramp(165, 60).gap(260, -60).land(700),  # 14: islands + ledge + hops
			func(b): b.flat(320).ice_start().bumps(2, 230, 41).ice_end().flat(120).flat(80).ice_start().curve(540, -180).flat(160).ice_end().ramp(540, 180).flat(80).step(18).flat(150).step(18).flat(130).step(20).flat(130).step(18).flat(150).step(20).flat(130).flat(60).curve(362, -94),  # 15: ice bumps + ice slide + stairs
			func(b): b.flat(290).crumble(9, 58).gap(522, 0).flat(340).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(290, -66).flat(480).ice_start().flat(240).ice_end().flat(80),  # 16: crumble + bridge hop + ice jump
			func(b): b.flat(120).ice_start().curve(324, -108).flat(120).ice_end().block(90, 16).flat(160).block(120, 16).flat(130).ramp(324, 108).flat(390).ramp(175, 78).gap(320, -78).land(700).flat(340).ice_start().ramp(320, 76).flat(140).curve(300, -76).ice_end().flat(140),  # 17: ice blocks + jump + ice hill
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(80).step(20).flat(160).step(20).flat(150).step(20).flat(130).step(18).flat(150).step(20).flat(140).flat(60).curve(374, -98),  # 18: seesaw2 + stairs
			func(b): b.flat(80).step(20).flat(150).step(22).flat(120).step(22).flat(150).step(20).flat(140).step(20).flat(140).flat(60).curve(392, -104).flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(330, -66).land(700),  # 19: stairs + seesaw + crumble jump
			func(b): b.flat(120).ice_start().curve(330, -110).flat(120).ice_end().block(90, 16).flat(150).block(120, 16).flat(130).ramp(330, 110).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 68).gap(265, -68).flat(480).ice_start().flat(240).ice_end().flat(80).flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58),  # 20: ice blocks + ice jump + seesaw
		]},
		{name = "Black Ice", theme = 1, more_cans = [4, 40], par = 309, forks = {7: 0, 14: 1, 21: 2, 28: 0}, tip = "A long one! No grip on the ice, so bring speed with you.", rooms = [
			func(b): b.flat(340).ice_start().curve(320, 56).flat(170).curve(300, -56).ice_end().flat(140).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(215, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(340).gap(98, -12).flat(300).gap(98, -16).flat(310).gap(98, -12).flat(240).gap(98, -8).flat(310).curve(192, 48),  # 1: ice hill + ice jump + islands
			func(b): b.flat(80).ice_start().curve(444, -148).flat(160).ice_end().ramp(444, 148).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 60).gap(225, -60).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 2: ice slide + ice jump + bridge hop
			func(b): b.flat(340).ice_start().curve(320, 56).flat(140).curve(300, -56).ice_end().flat(140).flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(120, 14).flat(130).block(100, 14).flat(140).ramp(234, 78),  # 3: ice hill + ice blocks
			func(b): b.flat(320).ice_start().bumps(3, 230, 34).ice_end().flat(120).flat(400).ramp(165, 54).gap(215, -54).flat(600).ramp(165, 54).gap(215, -54).land(700),  # 4: ice bumps + hops
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).land(680).curve(180, -21).flat(120).boost(130).ramp(509, 196).flat(260).curve(588, -196),  # 5: stairs jump + boost hill
			func(b): b.flat(380).ramp(180, 74).gap(285, -116).land(700).curve(260, 42).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).land(700),  # 6: ledge + crumble jump
			func(b): b.flat(390).ramp(175, 70).gap(285, -70).land(700).flat(420).ramp(175, 72).gap(205, -38).flat(560).gap(150, -44).flat(560).curve(140, 10),  # 7: jump + tower
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 8: ferry
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 9: lift
			func(b): b.flat(100).bumps(3, 200, 58).flat(200).flat(120).ice_start().curve(270, -90).flat(120).ice_end().block(90, 14).flat(120).block(100, 14).flat(150).ramp(270, 90),  # 10: bumps + ice blocks
			func(b): b.flat(380).ramp(180, 74).gap(295, -124).land(700).curve(260, 50).flat(400).ramp(165, 56).gap(220, -56).flat(620).ramp(165, 56).gap(220, -56).land(700),  # 11: ledge + hops
			func(b): b.flat(120).ice_start().curve(258, -86).flat(120).ice_end().block(110, 14).flat(150).block(120, 14).flat(160).ramp(258, 86).flat(420).ramp(175, 72).gap(225, -36).flat(620).gap(150, -46).flat(560).curve(140, 10),  # 12: ice blocks + tower
			func(b): b.flat(120).boost(130).ramp(540, 208).flat(260).curve(624, -208).flat(340).ice_start().ramp(320, 66).flat(160).curve(300, -66).ice_end().flat(140),  # 13: boost hill + ice hill
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 6.0}).flat(260),  # 14: ferry
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).land(700).flat(420).ramp(175, 76).gap(230, -36).flat(580).gap(160, -50).flat(560).curve(140, 10),  # 15: crumble jump + tower
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 16: lift
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(340).gap(112, -16).flat(290).gap(112, -8).flat(270).gap(112, -8).flat(250).curve(140, 32).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).land(680).curve(180, -24),  # 17: bridge hop + islands + stairs jump
			func(b): b.flat(390).ramp(175, 74).gap(295, -74).land(730).flat(80).ice_start().curve(504, -168).flat(160).ice_end().ramp(504, 168).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120),  # 18: jump + ice slide + bridge hop + ice bumps
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(275, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(100).bumps(3, 230, 73).flat(200).flat(120).ice_start().curve(282, -94).flat(120).ice_end().block(100, 16).flat(130).block(110, 16).flat(130).ramp(282, 94),  # 19: ice jump + bumps + ice blocks
			func(b): b.flat(420).ramp(175, 80).gap(225, -40).flat(590).gap(170, -50).flat(560).curve(140, 10).flat(120).ice_start().curve(312, -104).flat(120).ice_end().block(90, 16).flat(160).block(100, 16).flat(170).ramp(312, 104),  # 20: tower + ice blocks
			func(b): b.flat(100).bumps(5, 210, 68).flat(200).flat(340).ice_start().ramp(320, 68).flat(130).curve(300, -68).ice_end().flat(140).flat(80).ice_start().curve(546, -182).flat(160).ice_end().ramp(546, 182),  # 21: bumps + ice hill + ice slide
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(275, -86).land(680).curve(180, -24).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).land(700),  # 22: stairs jump + crumble jump
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 23: ferry
			func(b): b.flat(410).ramp(175, 84).gap(340, -84).land(740).flat(340).gap(114, -16).flat(250).gap(114, -16).flat(270).gap(114, -8).flat(280).curve(160, 40),  # 24: jump + islands
			func(b): b.flat(150).gap(230, 100).platform({x = -115, up = -50, w = 216, ay = 54, T = 5.5}).flat(240).curve(300, -100),  # 25: lift
			func(b): b.flat(400).ramp(165, 62).gap(250, -62).flat(560).ramp(165, 62).gap(250, -62).land(700).flat(400).ramp(165, 54).gap(230, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 26: hops + bridge hop
			func(b): b.flat(120).ice_start().curve(330, -110).flat(120).ice_end().block(110, 16).flat(160).block(110, 18).flat(150).ramp(330, 110).flat(320).ice_start().bumps(3, 230, 36).ice_end().flat(120).flat(120).boost(130).ramp(629, 242).flat(260).curve(726, -242),  # 27: ice blocks + ice bumps + boost hill
			func(b): b.flat(380).ramp(180, 74).gap(350, -150).land(700).ramp(260, 76).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 70).gap(275, -70).flat(480).ice_start().flat(240).ice_end().flat(80),  # 28: ledge + ice jump
			func(b): b.flat(420).ramp(175, 84).gap(235, -30).flat(570).gap(185, -64).flat(560).curve(140, 10),  # 29: tower
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 30: lift
			func(b): b.flat(120).ice_start().curve(348, -116).flat(120).ice_end().block(100, 16).flat(150).block(120, 18).flat(130).ramp(348, 116).flat(100).bumps(5, 230, 82).flat(200).flat(340).ice_start().ramp(320, 72).flat(120).curve(300, -72).ice_end().flat(140),  # 31: ice blocks + bumps + ice hill
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).land(700).flat(400).ramp(165, 66).gap(270, -66).flat(600).ramp(165, 66).gap(270, -66).land(700),  # 32: crumble jump + hops
			func(b): b.flat(120).ice_start().curve(336, -112).flat(120).ice_end().block(100, 18).flat(160).block(100, 18).flat(160).ramp(336, 112),  # 33: ice blocks
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 6.0}).flat(260),  # 34: ferry
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 72).gap(275, -72).flat(480).ice_start().flat(240).ice_end().flat(80).flat(390).ramp(175, 84).gap(350, -84).land(700).flat(120).boost(130).ramp(670, 258).flat(260).curve(774, -258).flat(80).ice_start().curve(534, -178).flat(160).ice_end().ramp(534, 178),  # 35: ice jump + jump + boost hill + ice slide
		]},
		{name = "Small Spark", theme = 2, par = 21, forks = {1: 1, 2: 2}, tip = "Wait for the fire to go down, then drive.", rooms = [  # the 30 second starter
			func(b): b.flat(300).geyser(0, 60, 2.7, 0.3).flat(680).ramp(175, 58).gap(210, -58).land(700),
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(480, -74).flat(1150),
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 0.8).flat(700).ramp(175, 60).gap(220, -60).land(700),
		]},
		{name = "Hot Rocks", theme = 2, par = 52, forks = {2: 2, 5: 0}, tip = "The ground bubbles before the fire comes up.", rooms = [
			func(b): b.flat(300).geyser(0, 60, 2.7, 0).flat(280).flat(430).ramp(175, 64).gap(245, -64).land(710).flat(140).boost(130).ramp(210, 74).gap(560, -74).flat(1150),  # 1: geyser + jump + boost
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330).flat(410).ramp(175, 66).gap(250, -66).land(730),  # 2: geyser3 + jump
			func(b): b.flat(300).geyser(0, 80, 2.4, 0).flat(280).flat(430).ramp(175, 64).gap(240, -64).flat(750).geyser(0, 70, 2.6, 0.6).flat(280).flat(450).ramp(175, 66).gap(255, -66).land(710),  # 3: geyser + jump geyser + jump
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(300).geyser(0, 70, 2.4, 0.3).flat(280).flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330),  # 4: boost + geyser + geyser3
			func(b): b.flat(400).ramp(175, 66).gap(260, -66).flat(710).geyser(0, 70, 2.6, 0).flat(280).flat(460).ramp(175, 70).gap(260, -70).land(750),  # 5: jump geyser + jump
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(410).ramp(175, 66).gap(265, -66).flat(740).geyser(0, 70, 2.6, 0.3).flat(280),  # 6: geyser3 + jump geyser
			func(b): b.flat(300).geyser(0, 70, 2.4, 0).flat(280).flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150).flat(410).ramp(175, 66).gap(255, -66).flat(760).geyser(0, 70, 2.6, 0.6).flat(280),  # 7: geyser + boost + jump geyser
		]},
		{name = "Warm Toes", theme = 2, par = 68, forks = {2: 2, 4: 0}, tip = "Watch the fire, then jump.", rooms = [
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.5).flat(280).flat(380).ramp(180, 74).gap(270, -106).land(700).curve(260, 32).flat(400).ramp(175, 60).gap(220, -60).flat(720).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280),  # 1: crusher + ledge + jump hammer
			func(b): b.flat(460).ramp(175, 62).gap(235, -62).flat(730).geyser(0, 70, 2.6, 0).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.7, 0).flat(280),  # 2: jump geyser + hammer
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 3: geyser3 + bridge hop
			func(b): b.flat(120).boost(130).ramp(520, 200).flat(260).curve(600, -200).flat(320).hammer(0, 275, 215, 1.2, 2.6, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(430).ramp(175, 64).gap(245, -64).flat(760).crusher(0, 190, 100, 2.5, 0.75).flat(280),  # 4: boost hill + hammer2 + jump crusher
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(630, -74).flat(1150).flat(300).geyser(0, 70, 2.7, 0.3).flat(280).flat(400).ramp(165, 56).gap(220, -56).flat(590).ramp(165, 56).gap(220, -56).land(700),  # 5: boost + geyser + hops
			func(b): b.flat(410).ramp(175, 72).gap(290, -72).flat(720).flat(330).crumble(10, 58).gap(580, 0).flat(310).flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 6: jump + crumble + hammer2
		]},
		{name = "Steam Jump", theme = 2, par = 84, forks = {3: 0, 6: 1}, tip = "Jump first, then watch for the fire.", rooms = [
			func(b): b.flat(460).ramp(175, 60).gap(230, -60).flat(680).geyser(0, 70, 2.6, 0.6).flat(280).flat(430).ramp(175, 62).gap(235, -62).land(680),  # 1: jump geyser + jump
			func(b): b.flat(420).ramp(175, 64).gap(230, -64).flat(720).geyser(0, 70, 2.6, 0).flat(280).flat(100).bumps(5, 190, 48).flat(200),  # 2: jump geyser + bumps
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(580).ramp(165, 54).gap(205, -54).land(700).flat(140).boost(130).ramp(210, 74).gap(560, -74).flat(1150),  # 3: hops + boost
			func(b): b.flat(300).geyser(0, 70, 2.7, 0).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.7, 0).flat(280).flat(300).geyser(0, 80, 2.7, 0.3).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.9, 0.8).flat(280).flat(100).bumps(3, 190, 50).flat(200),  # 4: geyser + hammer + geyser + hammer + bumps
			func(b): b.flat(390).ramp(175, 68).gap(275, -68).land(700).flat(400).ramp(175, 66).gap(250, -66).flat(750).geyser(0, 70, 2.6, 0.6).flat(280),  # 5: jump + jump geyser
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150).flat(400).ramp(165, 58).gap(230, -58).flat(600).ramp(165, 58).gap(230, -58).land(700),  # 6: boost + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(400).ramp(165, 56).gap(225, -56).flat(600).ramp(165, 56).gap(225, -56).land(700),  # 7: boost + hops
			func(b): b.flat(400).ramp(175, 76).gap(305, -76).land(710).flat(100).bumps(5, 210, 62).flat(200),  # 8: jump + bumps
			func(b): b.flat(300).geyser(0, 80, 2.4, 0.6).flat(280).flat(450).ramp(175, 70).gap(275, -70).flat(750).geyser(0, 70, 2.6, 0.3).flat(280),  # 9: geyser + jump geyser
		]},
		{name = "Smoke Signal", theme = 2, par = 95, forks = {3: 0, 7: 1}, tip = "Bubbles mean fire is coming.", rooms = [
			func(b): b.flat(460).ramp(175, 62).gap(235, -62).flat(730).crusher(0, 190, 100, 2.5, 0.5).flat(280).flat(420).ramp(175, 62).gap(235, -62).flat(680).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 1: jump crusher + jump hammer
			func(b): b.flat(400).ramp(165, 52).gap(200, -52).flat(620).ramp(165, 52).gap(200, -52).land(700).flat(120).boost(130).ramp(504, 194).flat(260).curve(582, -194),  # 2: hops + boost hill
			func(b): b.flat(410).ramp(175, 64).gap(265, -64).flat(660).flat(300).hammer(0, 275, 215, 1.2, 2.5, 1.6).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280),  # 3: jump + hammer + hammer2
			func(b): b.flat(300).crumble(6, 58).gap(348, 0).flat(290).flat(400).ramp(175, 64).gap(250, -64).flat(670).geyser(0, 70, 2.6, 0.6).flat(280),  # 4: crumble + jump geyser
			func(b): b.flat(300).geyser(0, 80, 2.4, 0.3).flat(280).flat(300).crusher(0, 190, 110, 2.5, 0).flat(280).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 5: geyser + crusher + geyser3
			func(b): b.flat(380).ramp(180, 74).gap(295, -120).land(700).curve(260, 46).flat(140).boost(130).ramp(210, 74).gap(590, -74).flat(1150),  # 6: ledge + boost
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(460).ramp(175, 66).gap(260, -66).flat(700).crusher(0, 190, 100, 2.5, 0).flat(280),  # 7: bridge hop + jump crusher
			func(b): b.flat(300).crusher(0, 190, 100, 2.5, 0).flat(280).flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(300).geyser(0, 80, 2.7, 0.3).flat(280),  # 8: crusher + boost + geyser
			func(b): b.flat(430).ramp(175, 66).gap(260, -66).flat(690).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(400).ramp(165, 56).gap(235, -56).flat(570).ramp(165, 56).gap(235, -56).land(700),  # 9: jump hammer + hops
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330).flat(380).ramp(180, 74).gap(315, -134).land(700).ramp(260, 60),  # 10: geyser3 + ledge
		]},
		{name = "Hammer Time", theme = 2, par = 107, forks = {4: 1, 8: 2}, tip = "Stop, watch the swing, then go.", rooms = [
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.7, 0).flat(280).flat(430).ramp(175, 68).gap(250, -68).flat(720).flat(280).crumble(10, 58).gap(580, 0).flat(250),  # 1: hammer + jump + crumble
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.7, 0.8).flat(280).flat(400).ramp(165, 52).gap(205, -52).flat(620).ramp(165, 52).gap(205, -52).land(700),  # 2: hammer + hops
			func(b): b.flat(390).ramp(175, 66).gap(235, -66).flat(700).geyser(0, 70, 2.6, 0.3).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 3: jump geyser + hammer2
			func(b): b.flat(100).bumps(5, 220, 60).flat(200).flat(450).ramp(175, 66).gap(240, -66).flat(710).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(440).ramp(175, 66).gap(250, -66).flat(680).geyser(0, 70, 2.6, 0).flat(280),  # 4: bumps + jump hammer + jump geyser
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 2.4).flat(280).flat(100).bumps(4, 190, 53).flat(200).flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 5: hammer + bumps + hammer2
			func(b): b.flat(440).ramp(175, 66).gap(250, -66).flat(760).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(400).ramp(165, 56).gap(220, -56).flat(580).ramp(165, 56).gap(220, -56).land(700),  # 6: jump hammer + hops
			func(b): b.flat(420).ramp(175, 70).gap(280, -70).flat(690).flat(300).crumble(8, 58).gap(464, 0).flat(260).flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 7: jump + crumble + hammer2
			func(b): b.flat(420).ramp(175, 70).gap(290, -70).flat(690).flat(300).hammer(0, 275, 215, 1.2, 2.9, 0).flat(280).flat(100).bumps(5, 220, 65).flat(200),  # 8: jump + hammer + bumps
			func(b): b.flat(400).ramp(165, 58).gap(230, -58).flat(570).ramp(165, 58).gap(230, -58).land(700),  # 9: hops
			func(b): b.flat(410).ramp(175, 70).gap(265, -70).flat(700).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(440).ramp(175, 72).gap(275, -72).flat(670).geyser(0, 70, 2.6, 0.3).flat(280),  # 10: jump hammer + jump geyser
			func(b): b.flat(300).crumble(7, 58).gap(406, 0).flat(270).flat(100).bumps(4, 230, 72).flat(200).flat(440).ramp(175, 74).gap(295, -74).land(700),  # 11: crumble + bumps + jump
			func(b): b.flat(400).ramp(165, 60).gap(250, -60).flat(610).ramp(165, 60).gap(250, -60).flat(700).flat(300).hammer(0, 275, 215, 1.2, 2.9, 0).flat(280),  # 12: hops + hammer
		]},
		{name = "Magma Hop", theme = 2, par = 115, forks = {2: 1, 5: 2, 8: 0}, tip = "Hop over the lava.", rooms = [
			func(b): b.flat(430).ramp(175, 62).gap(240, -62).flat(750).crusher(0, 190, 100, 2.5, 0.25).flat(280).flat(300).crumble(7, 58).gap(406, 0).flat(320).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 1: jump crusher + crumble + geyser3
			func(b): b.flat(400).ramp(165, 52).gap(210, -52).flat(570).ramp(165, 52).gap(210, -52).land(700).flat(140).boost(130).ramp(210, 74).gap(590, -74).flat(1150),  # 2: hops + boost
			func(b): b.flat(430).ramp(175, 66).gap(235, -66).flat(710).geyser(0, 70, 2.6, 0.3).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.7, 2.4).flat(280).flat(450).ramp(175, 64).gap(245, -64).flat(670).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 3: jump geyser + hammer + jump hammer
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(300).geyser(0, 90, 2.4, 0).flat(280),  # 4: crusher + bridge hop + geyser
			func(b): b.flat(120).boost(130).ramp(546, 210).flat(260).curve(630, -210).flat(380).ramp(180, 74).gap(295, -116).land(700).curve(260, 42).flat(320).hammer(0, 275, 215, 1.2, 2.6, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 5: boost hill + ledge + hammer2
			func(b): b.flat(450).ramp(175, 72).gap(265, -72).land(730).flat(380).ramp(180, 74).gap(315, -126).land(700).curve(260, 52),  # 6: jump + ledge
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280).flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(400).ramp(165, 56).gap(225, -56).flat(610).ramp(165, 56).gap(225, -56).land(700),  # 7: crusher + boost + hops
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 0).flat(280).flat(120).boost(130).ramp(587, 226).flat(260).curve(678, -226).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 8: hammer + boost hill + hammer2
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(410).ramp(175, 70).gap(260, -70).flat(720).crusher(0, 190, 100, 2.5, 0).flat(280),  # 9: bridge hop + jump crusher
			func(b): b.flat(330).crumble(6, 58).gap(348, 0).flat(320).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(430).ramp(175, 70).gap(280, -70).flat(690).geyser(0, 70, 2.6, 0.6).flat(280),  # 10: crumble + geyser3 + jump geyser
		]},
		{name = "Fire Walk", theme = 2, par = 138, forks = {5: 2, 10: 0}, tip = "Three fires in a row. Stop between them if you need to.", rooms = [
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(400).ramp(165, 54).gap(190, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 1: geyser3 + bridge hop
			func(b): b.flat(450).ramp(175, 66).gap(265, -66).land(740).flat(410).ramp(175, 62).gap(235, -62).flat(700).geyser(0, 70, 2.6, 0.6).flat(280),  # 2: jump + jump geyser
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330).flat(310).crumble(10, 58).gap(580, 0).flat(290),  # 3: geyser3 + crumble
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(100).bumps(3, 220, 60).flat(200),  # 4: boost + bumps
			func(b): b.flat(450).ramp(175, 66).gap(255, -66).flat(740).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280).flat(300).crusher(0, 190, 110, 2.5, 0.25).flat(280),  # 5: jump hammer + crusher
			func(b): b.flat(420).ramp(175, 74).gap(205, -38).flat(590).gap(150, -46).flat(560).curve(140, 10).flat(300).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 6: tower + crusher
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(450).ramp(175, 68).gap(265, -68).flat(710).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280),  # 7: bridge hop + jump hammer
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(610, -74).flat(1150).flat(100).bumps(4, 210, 62).flat(200),  # 8: boost + bumps
			func(b): b.flat(310).crumble(9, 58).gap(522, 0).flat(340).flat(390).ramp(175, 74).gap(280, -74).flat(670).flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280),  # 9: crumble + jump + crusher
			func(b): b.flat(420).ramp(175, 72).gap(230, -32).flat(610).gap(170, -50).flat(560).curve(140, 10).flat(420).ramp(175, 70).gap(265, -70).flat(690).geyser(0, 70, 2.6, 0).flat(280),  # 10: tower + jump geyser
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(400).ramp(175, 78).gap(315, -78).land(720).flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150),  # 11: geyser3 + jump + boost
			func(b): b.flat(100).bumps(5, 190, 60).flat(200).flat(320).crumble(8, 58).gap(464, 0).flat(250).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 12: bumps + crumble + bridge hop
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330).flat(450).ramp(175, 74).gap(285, -74).flat(690).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 13: geyser3 + jump hammer
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280).flat(420).ramp(175, 78).gap(230, -32).flat(570).gap(185, -56).flat(560).curve(140, 10).flat(450).ramp(175, 72).gap(270, -72).flat(710).geyser(0, 70, 2.6, 0.6).flat(280),  # 14: crusher + tower + jump geyser
			func(b): b.flat(420).ramp(175, 80).gap(225, -40).flat(630).gap(180, -50).flat(560).curve(140, 10).flat(100).bumps(5, 250, 83).flat(200),  # 15: tower + bumps
		]},
		{name = "Red Alert", theme = 2, par = 145, forks = {4: 2, 8: 0, 11: 1}, tip = "Hammers ahead. Time it right.", rooms = [
			func(b): b.flat(380).ramp(180, 74).gap(285, -116).land(700).curve(260, 42).flat(300).hammer(0, 275, 215, 1.2, 2.7, 1.6).flat(280).flat(330).crumble(8, 58).gap(464, 0).flat(260),  # 1: ledge + hammer + crumble
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(580).ramp(165, 54).gap(220, -54).flat(700).flat(300).crusher(0, 190, 110, 2.5, 0.25).flat(280),  # 2: hops + crusher
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 3: boost + bridge hop
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(460).ramp(175, 66).gap(245, -66).flat(660).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 4: geyser3 + jump hammer
			func(b): b.flat(120).boost(130).ramp(520, 200).flat(260).curve(600, -200).flat(440).ramp(175, 64).gap(250, -64).flat(680).crusher(0, 190, 100, 2.5, 0.75).flat(280),  # 5: boost hill + jump crusher
			func(b): b.flat(420).ramp(175, 68).gap(275, -68).flat(720).flat(320).hammer(0, 275, 215, 1.2, 2.6, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280),  # 6: jump + hammer2
			func(b): b.flat(300).geyser(0, 60, 2.4, 0).flat(280).flat(420).ramp(175, 66).gap(250, -66).flat(750).geyser(0, 70, 2.6, 0).flat(280).flat(400).ramp(175, 74).gap(275, -74).land(720),  # 7: geyser + jump geyser + jump
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(440).ramp(175, 66).gap(255, -66).flat(760).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 8: geyser3 + jump hammer
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(630, -74).flat(1150).flat(400).ramp(165, 60).gap(235, -60).flat(580).ramp(165, 60).gap(235, -60).land(700),  # 9: boost + hops
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.5, 2.4).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(430).ramp(175, 70).gap(260, -70).flat(700).crusher(0, 190, 100, 2.5, 0.75).flat(280),  # 10: hammer + hammer2 + jump crusher
			func(b): b.flat(380).ramp(175, 70).gap(280, -70).flat(710).geyser(0, 70, 2.6, 0).flat(280).flat(300).crusher(0, 190, 100, 2.5, 0).flat(280),  # 11: jump geyser + crusher
			func(b): b.flat(380).ramp(180, 74).gap(320, -126).land(700).curve(260, 52).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 12: ledge + bridge hop
			func(b): b.flat(300).geyser(0, 80, 2.4, 0.6).flat(280).flat(120).boost(130).ramp(572, 220).flat(260).curve(660, -220).flat(290).crumble(8, 58).gap(464, 0).flat(260),  # 13: geyser + boost hill + crumble
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 2.4).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330),  # 14: hammer + hammer2 + geyser3
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(660, -74).flat(1150).flat(420).ramp(175, 72).gap(290, -72).flat(670).geyser(0, 70, 2.6, 0.6).flat(280),  # 15: boost + jump geyser
		]},
		{name = "Launch Pad", theme = 2, par = 166, forks = {5: 0, 10: 1, 15: 2}, tip = "Stay on the gas over the green pads.", rooms = [
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(570, -74).flat(1150).flat(140).boost(130).ramp(210, 70).gap(500, -70).flat(1050).boost(120).ramp(210, 76).gap(560, -76).flat(1150),  # 1: boost + boost2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150).flat(430).ramp(175, 64).gap(240, -64).flat(690).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 2: boost + jump hammer
			func(b): b.flat(120).boost(130).ramp(535, 206).flat(260).curve(618, -206).flat(460).ramp(175, 66).gap(240, -66).flat(680).geyser(0, 70, 2.6, 0.6).flat(280),  # 3: boost hill + jump geyser
			func(b): b.flat(400).ramp(165, 56).gap(210, -56).flat(600).ramp(165, 56).gap(210, -56).land(700).flat(340).gap(98, -16).flat(280).gap(98, -12).flat(250).gap(98, -16).flat(270).curve(176, 44),  # 4: hops + islands
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(380).ramp(180, 74).gap(295, -120).land(700).curve(260, 46),  # 5: bridge hop + ledge
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(580, -74).flat(1150).flat(420).ramp(175, 64).gap(250, -64).flat(750).geyser(0, 70, 2.6, 0.6).flat(280),  # 6: boost + jump geyser
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(610, -74).flat(1150).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 7: boost + bridge hop
			func(b): b.flat(440).ramp(175, 66).gap(250, -66).flat(660).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280).flat(380).ramp(180, 74).gap(300, -126).land(700).curve(260, 52),  # 8: jump hammer + ledge
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(530, -70).flat(1050).boost(120).ramp(210, 76).gap(590, -76).flat(1150),  # 9: boost2
			func(b): b.flat(120).boost(130).ramp(561, 216).flat(260).curve(648, -216).flat(340).gap(114, -12).flat(260).gap(114, -12).flat(250).gap(114, -16).flat(300).curve(160, 40).flat(400).ramp(165, 58).gap(225, -58).flat(590).ramp(165, 58).gap(225, -58).land(700),  # 10: boost hill + islands + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(430).ramp(175, 68).gap(260, -68).flat(720).geyser(0, 70, 2.6, 0.6).flat(280),  # 11: boost + jump geyser
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(680, -74).flat(1150).flat(400).ramp(165, 62).gap(225, -62).flat(590).ramp(165, 62).gap(225, -62).land(700),  # 12: boost + hops
			func(b): b.flat(340).gap(120, -8).flat(310).gap(120, -8).flat(330).gap(120, -12).flat(270).gap(120, -12).flat(290).curve(160, 40).flat(120).boost(130).ramp(592, 228).flat(260).curve(684, -228).flat(390).ramp(175, 72).gap(280, -72).flat(670).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 13: islands + boost hill + jump hammer
			func(b): b.flat(380).ramp(180, 74).gap(325, -130).land(700).curve(260, 56).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 14: ledge + bridge hop
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(570, -70).flat(1050).boost(120).ramp(210, 76).gap(660, -76).flat(1150),  # 15: boost2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(730, -74).flat(1150).flat(380).ramp(180, 74).gap(335, -138).land(700).ramp(260, 64),  # 16: boost + ledge
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(590, -70).flat(1050).boost(120).ramp(210, 76).gap(640, -76).flat(1150),  # 17: boost2
			func(b): b.flat(400).ramp(165, 54).gap(230, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(450).ramp(175, 76).gap(295, -76).flat(680).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 18: bridge hop + jump hammer
			func(b): b.flat(400).ramp(165, 60).gap(250, -60).flat(610).ramp(165, 60).gap(250, -60).land(700).flat(140).boost(130).ramp(210, 74).gap(720, -74).flat(1150),  # 19: hops + boost
			func(b): b.flat(120).boost(130).ramp(644, 248).flat(260).curve(744, -248).flat(340).gap(118, -12).flat(320).gap(118, -12).flat(250).gap(118, -12).flat(280).curve(144, 36).flat(380).ramp(175, 76).gap(290, -76).flat(740).geyser(0, 70, 2.6, 0).flat(280),  # 20: boost hill + islands + jump geyser
		]},
		{name = "Pressure Cooker", theme = 2, par = 192, forks = {4: 1, 9: 2, 14: 0}, tip = "Wait until it goes up, then drive under it.", rooms = [
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.75).flat(280).flat(410).ramp(175, 64).gap(255, -64).land(670).flat(390).ramp(175, 62).gap(235, -62).flat(680).crusher(0, 190, 100, 2.5, 0.25).flat(280),  # 1: crusher + jump + jump crusher
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 2: seesaw + crusher2
			func(b): b.flat(420).ramp(175, 68).gap(200, -38).flat(650).gap(150, -40).flat(560).curve(140, 10).flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150),  # 3: tower + boost
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(380).ramp(180, 74).gap(290, -122).land(700).curve(260, 48),  # 4: geyser3 + ledge
			func(b): b.flat(400).ramp(175, 66).gap(250, -66).land(690).flat(410).ramp(175, 70).gap(265, -70).land(660),  # 5: double
			func(b): b.flat(120).boost(130).ramp(546, 210).flat(260).curve(630, -210).flat(320).hammer(0, 275, 215, 1.2, 2.6, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(400).ramp(165, 56).gap(220, -56).flat(610).ramp(165, 56).gap(220, -56).land(700),  # 6: boost hill + hammer2 + hops
			func(b): b.flat(440).ramp(175, 68).gap(260, -68).flat(740).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(255, -66).land(700),  # 7: jump hammer + crumble jump
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 8: hammer2 + geyser3
			func(b): b.flat(420).ramp(175, 70).gap(260, -70).flat(700).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(400).ramp(165, 58).gap(245, -58).flat(600).ramp(165, 58).gap(245, -58).land(700),  # 9: jump hammer + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(400).ramp(175, 72).gap(270, -72).land(730).flat(430).ramp(175, 72).gap(290, -72).land(740),  # 10: boost + seesaw + double
			func(b): b.flat(380).ramp(180, 74).gap(320, -136).land(700).ramp(260, 62).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).land(700),  # 11: ledge + crumble jump
			func(b): b.flat(120).boost(130).ramp(577, 222).flat(260).curve(666, -222).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280),  # 12: boost hill + crusher2
			func(b): b.flat(450).ramp(175, 68).gap(270, -68).flat(760).crusher(0, 190, 100, 2.5, 0.75).flat(280).flat(420).ramp(175, 78).gap(220, -38).flat(580).gap(170, -50).flat(560).curve(140, 10),  # 13: jump crusher + tower
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(300, -66).flat(700).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 14: crumble jump + geyser3
			func(b): b.flat(120).boost(130).ramp(624, 240).flat(260).curve(720, -240).flat(400).ramp(165, 60).gap(235, -60).flat(570).ramp(165, 60).gap(235, -60).land(700),  # 15: boost hill + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(710, -74).flat(1150).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280),  # 16: boost + hammer2
			func(b): b.flat(390).ramp(175, 74).gap(290, -74).flat(680).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(380).ramp(175, 72).gap(300, -72).flat(660).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 17: jump hammer + jump crusher
			func(b): b.flat(420).ramp(175, 84).gap(255, -34).flat(590).gap(180, -60).flat(560).curve(140, 10).flat(450).ramp(175, 76).gap(300, -76).land(680).flat(420).ramp(175, 86).gap(350, -86).land(760),  # 18: tower + double
		]},
		{name = "Furnace Run", theme = 2, par = 210, forks = {6: 0, 11: 1, 16: 2}, tip = "Under the crushers as they rise.", rooms = [
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(570).ramp(165, 54).gap(220, -54).flat(700).flat(340).crumble(8, 58).gap(464, 0).flat(270),  # 1: hops + crumble
			func(b): b.flat(380).ramp(180, 74).gap(295, -116).land(700).curve(260, 42).flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150),  # 2: ledge + boost
			func(b): b.flat(440).ramp(175, 66).gap(245, -66).flat(680).geyser(0, 70, 2.6, 0).flat(280).flat(300).crusher(0, 190, 120, 2.5, 0).flat(280),  # 3: jump geyser + crusher
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 1.6).flat(280).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 4: hammer + geyser3 + hammer2
			func(b): b.flat(300).geyser(0, 70, 2.7, 0.3).flat(280).flat(440).ramp(175, 66).gap(265, -66).flat(680).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 5: geyser + jump crusher
			func(b): b.flat(410).ramp(175, 68).gap(270, -68).land(720).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 6: jump + bridge hop
			func(b): b.flat(430).ramp(175, 68).gap(265, -68).flat(730).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(120).boost(130).ramp(525, 202).flat(260).curve(606, -202),  # 7: jump hammer + boost hill
			func(b): b.flat(440).ramp(175, 68).gap(260, -68).flat(750).crusher(0, 190, 100, 2.5, 0).flat(280).flat(460).ramp(175, 68).gap(255, -68).flat(720).geyser(0, 70, 2.6, 0).flat(280),  # 8: jump crusher + jump geyser
			func(b): b.flat(120).boost(130).ramp(577, 222).flat(260).curve(666, -222).flat(300).hammer(0, 275, 215, 1.2, 2.5, 2.4).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280),  # 9: boost hill + hammer + hammer2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150).flat(390).ramp(175, 70).gap(265, -70).flat(710).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 10: boost + jump hammer
			func(b): b.flat(380).ramp(180, 74).gap(325, -126).land(700).curve(260, 52).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 11: ledge + geyser3
			func(b): b.flat(400).ramp(165, 58).gap(245, -58).flat(580).ramp(165, 58).gap(245, -58).flat(700).flat(300).crusher(0, 190, 120, 2.5, 0.75).flat(280),  # 12: hops + crusher
			func(b): b.flat(300).geyser(0, 70, 2.4, 0.3).flat(280).flat(340).crumble(9, 58).gap(522, 0).flat(340).flat(460).ramp(175, 78).gap(285, -78).land(750),  # 13: geyser + crumble + jump
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150),  # 14: bridge hop + boost
			func(b): b.flat(380).ramp(180, 74).gap(320, -132).land(700).curve(260, 58).flat(120).boost(130).ramp(561, 216).flat(260).curve(648, -216).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 15: ledge + boost hill + geyser3
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(320).crumble(7, 58).gap(406, 0).flat(240).flat(300).hammer(0, 275, 215, 1.2, 2.5, 2.4).flat(280),  # 16: bridge hop + crumble + hammer
			func(b): b.flat(420).ramp(175, 72).gap(290, -72).flat(720).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(390).ramp(175, 68).gap(285, -68).flat(690).geyser(0, 70, 2.6, 0.6).flat(280),  # 17: jump hammer + jump geyser
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(300).geyser(0, 80, 2.4, 0).flat(280).flat(390).ramp(175, 74).gap(290, -74).flat(660).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 18: hammer2 + geyser + jump crusher
			func(b): b.flat(400).ramp(165, 64).gap(255, -64).flat(600).ramp(165, 64).gap(255, -64).flat(700).flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280),  # 19: hops + crusher
			func(b): b.flat(450).ramp(175, 76).gap(330, -76).land(670).flat(380).ramp(175, 70).gap(280, -70).flat(720).crusher(0, 190, 100, 2.5, 0).flat(280),  # 20: jump + jump crusher
			func(b): b.flat(400).ramp(165, 66).gap(245, -66).flat(600).ramp(165, 66).gap(245, -66).land(700).flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 21: hops + bridge hop
			func(b): b.flat(300).geyser(0, 70, 2.4, 0).flat(280).flat(420).ramp(175, 82).gap(320, -82).land(740).flat(120).boost(130).ramp(624, 240).flat(260).curve(720, -240),  # 22: geyser + jump + boost hill
		]},
		{name = "Volcano Vault", theme = 2, par = 230, forks = {5: 1, 10: 2, 15: 0, 20: 1}, tip = "Everything here is hot. Good luck.", rooms = [
			func(b): b.flat(400).ramp(175, 66).gap(250, -66).flat(750).geyser(0, 70, 2.6, 0.6).flat(280).flat(290).crumble(9, 58).gap(522, 0).flat(340),  # 1: jump geyser + crumble
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280).flat(140).boost(130).ramp(210, 74).gap(610, -74).flat(1150),  # 2: hammer2 + boost
			func(b): b.flat(300).geyser(0, 90, 2.4, 0.6).flat(280).flat(380).ramp(180, 74).gap(300, -126).land(700).curve(260, 52).flat(300).hammer(0, 275, 215, 1.2, 2.5, 2.4).flat(280),  # 3: geyser + ledge + hammer
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 4: geyser3 + bridge hop
			func(b): b.flat(430).ramp(175, 72).gap(300, -72).flat(700).flat(300).crusher(0, 190, 110, 2.5, 0.5).flat(280).flat(430).ramp(175, 68).gap(265, -68).flat(670).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 5: jump + crusher + jump hammer
			func(b): b.flat(420).ramp(175, 68).gap(255, -68).flat(700).crusher(0, 190, 100, 2.5, 0.5).flat(280).flat(120).boost(130).ramp(561, 216).flat(260).curve(648, -216),  # 6: jump crusher + boost hill
			func(b): b.flat(400).ramp(165, 60).gap(240, -60).flat(620).ramp(165, 60).gap(240, -60).land(700),  # 7: hops
			func(b): b.flat(280).crumble(8, 58).gap(464, 0).flat(300).flat(300).geyser(0, 80, 2.4, 0).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.5, 2.4).flat(280).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 8: crumble + geyser + hammer + bridge hop
			func(b): b.flat(430).ramp(175, 68).gap(280, -68).flat(670).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 9: jump hammer + geyser3
			func(b): b.flat(380).ramp(180, 74).gap(315, -128).land(700).curve(260, 54).flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150),  # 10: ledge + boost
			func(b): b.flat(120).boost(130).ramp(551, 212).flat(260).curve(636, -212).flat(390).ramp(175, 68).gap(285, -68).flat(670).crusher(0, 190, 100, 2.5, 0.75).flat(280),  # 11: boost hill + jump crusher
			func(b): b.flat(440).ramp(175, 68).gap(285, -68).flat(680).geyser(0, 70, 2.6, 0.3).flat(280).flat(460).ramp(175, 76).gap(325, -76).land(750),  # 12: jump geyser + jump
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.5).flat(280).flat(400).ramp(165, 60).gap(240, -60).flat(570).ramp(165, 60).gap(240, -60).land(700),  # 13: crusher + hops
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.6, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 14: hammer2 + bridge hop
			func(b): b.flat(300).geyser(0, 80, 2.7, 0).flat(280).flat(120).boost(130).ramp(624, 240).flat(260).curve(720, -240).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 15: geyser + boost hill + geyser3
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.75).flat(280).flat(400).ramp(175, 78).gap(320, -78).land(690).flat(400).ramp(165, 60).gap(260, -60).flat(570).ramp(165, 60).gap(260, -60).land(700),  # 16: crusher + jump + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150).flat(300).hammer(0, 275, 215, 1.2, 2.7, 2.4).flat(280),  # 17: boost + hammer
			func(b): b.flat(430).ramp(175, 72).gap(270, -72).flat(660).geyser(0, 70, 2.6, 0).flat(280).flat(290).crumble(8, 58).gap(464, 0).flat(280),  # 18: jump geyser + crumble
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280).flat(380).ramp(180, 74).gap(355, -140).land(700).ramp(260, 66),  # 19: hammer2 + ledge
			func(b): b.flat(400).ramp(175, 72).gap(300, -72).flat(750).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280).flat(410).ramp(175, 72).gap(280, -72).flat(660).crusher(0, 190, 100, 2.5, 0).flat(280),  # 20: jump hammer + jump crusher
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 0).flat(280).flat(140).boost(130).ramp(210, 74).gap(670, -74).flat(1150),  # 21: hammer + boost
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(440).ramp(175, 84).gap(350, -84).land(760),  # 22: hammer2 + jump
			func(b): b.flat(120).boost(130).ramp(660, 254).flat(260).curve(762, -254).flat(380).ramp(180, 74).gap(340, -146).land(700).ramp(260, 72),  # 23: boost hill + ledge
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(400).ramp(165, 54).gap(230, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 24: geyser3 + bridge hop
			func(b): b.flat(300).crumble(10, 58).gap(580, 0).flat(310).flat(420).ramp(175, 76).gap(280, -76).flat(760).crusher(0, 190, 100, 2.5, 0).flat(280).flat(400).ramp(165, 66).gap(270, -66).flat(560).ramp(165, 66).gap(270, -66).land(700),  # 25: crumble + jump crusher + hops
		]},
		{name = "Crush Hour", theme = 2, par = 309, forks = {8: 2, 16: 0, 24: 1, 32: 2}, tip = "A long one! Go under the crushers as they rise.", rooms = [
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.25).flat(280).flat(380).ramp(180, 74).gap(275, -114).land(700).curve(260, 40),  # 1: crusher + ledge
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(570, -74).flat(1150).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 2: boost + geyser3
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(450).ramp(175, 62).gap(245, -62).flat(700).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 3: hammer2 + jump crusher
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(590).ramp(165, 54).gap(210, -54).flat(700).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280),  # 4: hops + crusher2
			func(b): b.flat(420).ramp(175, 68).gap(200, -36).flat(600).gap(150, -42).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(255, -66).land(700),  # 5: tower + crumble jump
			func(b): b.flat(410).ramp(175, 66).gap(260, -66).flat(670).geyser(0, 70, 2.6, 0).flat(280).flat(120).boost(130).ramp(535, 206).flat(260).curve(618, -206),  # 6: jump geyser + boost hill
			func(b): b.flat(400).ramp(175, 66).gap(245, -66).flat(740).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(420).ramp(175, 72).gap(275, -72).land(680),  # 7: jump hammer + jump
			func(b): b.flat(300).crusher(0, 190, 100, 2.5, 0.5).flat(280).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(320).crusher(0, 190, 100, 2.5, 0.1).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 8: crusher + seesaw + crusher2
			func(b): b.flat(120).boost(130).ramp(551, 212).flat(260).curve(636, -212).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 9: boost hill + crusher2
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(320).crusher(0, 190, 100, 2.5, 0.7).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 10: hammer2 + crusher2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150).flat(380).ramp(180, 74).gap(315, -130).land(700).curve(260, 56),  # 11: boost + ledge
			func(b): b.flat(460).ramp(175, 70).gap(275, -70).flat(750).geyser(0, 70, 2.6, 0.3).flat(280).flat(420).ramp(175, 72).gap(210, -36).flat(630).gap(155, -46).flat(560).curve(140, 10),  # 12: jump geyser + tower
			func(b): b.flat(400).ramp(165, 58).gap(240, -58).flat(590).ramp(165, 58).gap(240, -58).land(700).flat(450).ramp(175, 68).gap(255, -68).flat(680).crusher(0, 190, 100, 2.5, 0).flat(280),  # 13: hops + jump crusher
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).flat(700).flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330),  # 14: crumble jump + geyser3
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.25).flat(280).flat(460).ramp(175, 70).gap(265, -70).flat(690).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 15: crusher + jump hammer
			func(b): b.flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(410).ramp(175, 72).gap(300, -72).flat(750).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280),  # 16: seesaw + jump + crusher2
			func(b): b.flat(410).ramp(175, 68).gap(275, -68).flat(700).crusher(0, 190, 100, 2.5, 0).flat(280).flat(120).boost(130).ramp(603, 232).flat(260).curve(696, -232),  # 17: jump crusher + boost hill
			func(b): b.flat(420).ramp(175, 76).gap(235, -32).flat(590).gap(170, -54).flat(560).curve(140, 10).flat(300).crusher(0, 190, 100, 2.5, 0.75).flat(280),  # 18: tower + crusher
			func(b): b.flat(410).ramp(175, 76).gap(310, -76).land(740).flat(440).ramp(175, 72).gap(275, -72).flat(750).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 19: jump + jump hammer
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(700, -74).flat(1150).flat(320).crusher(0, 190, 100, 2.5, 0.7).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 20: boost + crusher2
			func(b): b.flat(380).ramp(175, 70).gap(295, -70).flat(740).geyser(0, 70, 2.6, 0).flat(280).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).land(700),  # 21: jump geyser + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(330, -144).land(700).ramp(260, 70).flat(400).ramp(165, 62).gap(255, -62).flat(560).ramp(165, 62).gap(255, -62).land(700),  # 22: ledge + hops
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54),  # 23: geyser3 + seesaw
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 24: hammer2 + crusher2
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.25).flat(280).flat(120).boost(130).ramp(613, 236).flat(260).curve(708, -236).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(295, -66).land(700),  # 25: crusher + boost hill + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(335, -146).land(700).ramp(260, 72).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 26: ledge + geyser3
			func(b): b.flat(400).ramp(175, 72).gap(290, -72).flat(690).crusher(0, 190, 100, 2.5, 0.75).flat(280).flat(120).curve(190, 62).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -62),  # 27: jump crusher + seesaw
			func(b): b.flat(450).ramp(175, 76).gap(295, -76).flat(670).geyser(0, 70, 2.6, 0).flat(280).flat(410).ramp(175, 76).gap(280, -76).flat(730).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 28: jump geyser + jump hammer
			func(b): b.flat(400).ramp(165, 62).gap(265, -62).flat(600).ramp(165, 62).gap(265, -62).land(700).flat(420).ramp(175, 82).gap(255, -34).flat(570).gap(200, -58).flat(560).curve(140, 10),  # 29: hops + tower
			func(b): b.flat(320).crusher(0, 190, 100, 2.5, 0.1).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280).flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150),  # 30: crusher2 + boost
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(390).ramp(175, 80).gap(360, -80).land(730),  # 31: hammer2 + jump
			func(b): b.flat(390).ramp(175, 76).gap(315, -76).flat(690).crusher(0, 190, 100, 2.5, 0.5).flat(280).flat(120).curve(190, 62).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -62),  # 32: jump crusher + seesaw
			func(b): b.flat(420).ramp(175, 86).gap(255, -30).flat(560).gap(205, -66).flat(560).curve(140, 10).flat(140).boost(130).ramp(210, 74).gap(740, -74).flat(1150),  # 33: tower + boost
			func(b): b.flat(120).boost(130).ramp(618, 238).flat(260).curve(714, -238).flat(430).ramp(175, 80).gap(370, -80).land(710).flat(390).ramp(175, 78).gap(310, -78).flat(760).geyser(0, 70, 2.6, 0.6).flat(280),  # 34: boost hill + jump + jump geyser
			func(b): b.flat(410).ramp(175, 78).gap(305, -78).flat(720).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 35: jump hammer + crusher2
			func(b): b.flat(380).ramp(180, 74).gap(365, -142).land(700).ramp(260, 68).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280),  # 36: ledge + hammer2
			func(b): b.flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 37: crusher2 + geyser3
			func(b): b.flat(400).ramp(165, 64).gap(275, -64).flat(560).ramp(165, 64).gap(275, -64).flat(700).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).land(700),  # 38: hops + crumble jump
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280).flat(460).ramp(175, 82).gap(380, -82).land(660),  # 39: crusher + hammer2 + jump
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(315, -66).flat(700).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 40: crumble jump + geyser3
		]},
		{name = "All Aboard", theme = 3, par = 21, forks = {1: 0, 2: 1}, tip = "The bouncy pads throw you over the pools.", rooms = [  # the 30 second starter
			func(b): b.flat(300).bounce(120, 350).gap(260, 0).flat(820).bumps(3, 220, 46).flat(200),
			func(b): b.flat(400).ramp(165, 50).gap(190, -50).flat(600).ramp(165, 50).gap(190, -50).land(700),
			func(b): b.flat(280).bounce(130, 425).flat(150).step(95).flat(480).curve(285, -95),
		]},
		{name = "Pool Party", theme = 3, par = 55, forks = {2: 1, 5: 2}, tip = "Bouncy pads throw you over the pools.", rooms = [
			func(b): b.flat(300).bounce(120, 390).gap(315, 0).flat(720).flat(390).ramp(175, 62).gap(240, -62).land(750),  # 1: pool bounce + jump
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(280).bounce(130, 434).flat(150).step(104).flat(480).curve(312, -104),  # 2: bridge hop + bounce up
			func(b): b.flat(100).bumps(5, 250, 65).flat(200).flat(400).ramp(165, 54).gap(210, -54).flat(620).ramp(165, 54).gap(210, -54).land(700),  # 3: bumps + hops
			func(b): b.flat(300).bounce(120, 370).gap(340, 0).flat(720).flat(440).ramp(175, 70).gap(265, -70).land(690),  # 4: pool bounce + jump
			func(b): b.flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114).flat(100).bumps(3, 200, 55).flat(200).flat(400).ramp(165, 56).gap(215, -56).flat(570).ramp(165, 56).gap(215, -56).land(700),  # 5: bounce up + bumps + hops
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(300).bounce(120, 390).gap(360, 0).flat(720),  # 6: bridge hop + pool bounce
			func(b): b.flat(410).ramp(175, 70).gap(270, -70).land(710).flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114),  # 7: jump + bounce up
		]},
		{name = "Life Raft", theme = 3, par = 68, forks = {2: 0, 5: 1}, tip = "Bounce over the water.", rooms = [
			func(b): b.flat(340).gap(94, -8).flat(310).gap(94, -16).flat(300).gap(94, -8).flat(320).gap(94, -16).flat(250).curve(192, 48).flat(400).ramp(165, 52).gap(195, -52).flat(580).ramp(165, 52).gap(195, -52).land(700),  # 1: islands + hops
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(400).ramp(165, 54).gap(190, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(80).step(14).flat(130).step(14).flat(120).step(14).flat(140).step(14).flat(140).step(14).flat(160).flat(60).curve(290, -70),  # 2: seesaw + bridge hop + stairs
			func(b): b.flat(410).ramp(175, 66).gap(250, -66).land(670).flat(410).ramp(175, 62).gap(250, -62).land(750).flat(460).ramp(175, 66).gap(250, -66).land(710),  # 3: jump + double
			func(b): b.flat(420).ramp(175, 70).gap(205, -38).flat(600).gap(145, -42).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(235, -66).land(700),  # 4: tower + crumble jump
			func(b): b.flat(270).crumble(9, 58).gap(522, 0).flat(320).flat(280).bounce(130, 438).flat(150).step(108).flat(480).curve(324, -108).flat(300).bounce(120, 350).gap(330, 0).flat(720),  # 5: crumble + bounce up + pool bounce
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(100).bumps(3, 190, 53).flat(200),  # 6: bounce2 + bumps
			func(b): b.flat(380).ramp(180, 74).gap(295, -126).land(700).curve(260, 52).flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114),  # 7: ledge + bounce up
		]},
		{name = "Sun Deck", theme = 3, more_cans = [14], par = 84, forks = {3: 2, 7: 0}, tip = "Bounce up to the top deck.", rooms = [
			func(b): b.flat(280).bounce(130, 432).flat(150).step(102).flat(480).curve(306, -102).flat(390).ramp(175, 64).gap(250, -64).land(670),  # 1: bounce up + jump
			func(b): b.flat(280).bounce(130, 434).flat(150).step(104).flat(480).curve(312, -104).flat(400).ramp(165, 52).gap(200, -52).flat(580).ramp(165, 52).gap(200, -52).land(700),  # 2: bounce up + hops
			func(b): b.flat(280).crumble(10, 58).gap(580, 0).flat(260).flat(300).bounce(120, 370).gap(330, 0).flat(720).flat(100).bumps(3, 210, 54).flat(200),  # 3: crumble + pool bounce + bumps
			func(b): b.flat(80).step(16).flat(140).step(16).flat(130).step(16).flat(160).step(16).flat(120).flat(60).curve(272, -64).flat(440).ramp(175, 68).gap(270, -68).land(720),  # 4: stairs + jump
			func(b): b.flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114).flat(100).bumps(4, 180, 48).flat(200).flat(300).bounce(120, 370).gap(335, 0).flat(720),  # 5: bounce up + bumps + pool bounce
			func(b): b.flat(280).crumble(8, 58).gap(464, 0).flat(340).flat(400).ramp(165, 54).gap(215, -54).flat(600).ramp(165, 54).gap(215, -54).land(700),  # 6: crumble + hops
			func(b): b.flat(80).step(16).flat(160).step(18).flat(150).step(16).flat(150).step(16).flat(150).step(16).flat(150).flat(60).curve(326, -82).flat(300).bounce(120, 370).gap(345, 0).flat(720),  # 7: stairs + pool bounce
			func(b): b.flat(80).step(16).flat(120).step(18).flat(150).step(16).flat(150).flat(60).curve(230, -50).flat(260).crumble(10, 58).gap(580, 0).flat(320),  # 8: stairs + crumble
			func(b): b.flat(400).ramp(175, 74).gap(285, -74).land(750).flat(100).bumps(3, 220, 65).flat(200).flat(280).bounce(130, 454).flat(150).step(124).flat(480).curve(372, -124),  # 9: jump + bumps + bounce up
			func(b): b.flat(400).ramp(165, 62).gap(230, -62).flat(570).ramp(165, 62).gap(230, -62).land(700).flat(80).step(18).flat(160).step(18).flat(120).step(18).flat(160).flat(60).curve(242, -54),  # 10: hops + stairs
		]},
		{name = "Splash Zone", theme = 3, par = 95, forks = {3: 1, 7: 2}, tip = "Do not get wet.", rooms = [
			func(b): b.flat(410).ramp(175, 64).gap(250, -64).land(700).flat(420).ramp(175, 66).gap(190, -36).flat(650).gap(130, -40).flat(560).curve(140, 10),  # 1: jump + tower
			func(b): b.flat(400).ramp(165, 54).gap(190, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(230, -66).land(700),  # 2: bridge hop + crumble jump
			func(b): b.flat(430).ramp(175, 66).gap(240, -66).land(700).flat(420).ramp(175, 64).gap(255, -64).land(690).flat(280).bounce(130, 436).flat(150).step(106).flat(480).curve(318, -106),  # 3: double + bounce up
			func(b): b.flat(300).bounce(120, 370).gap(330, 0).flat(720).flat(380).ramp(180, 74).gap(295, -118).land(700).curve(260, 44),  # 4: pool bounce + ledge
			func(b): b.flat(80).step(16).flat(120).step(16).flat(140).step(16).flat(150).step(16).flat(150).step(16).flat(140).flat(60).curve(320, -80).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 5: stairs + bounce2
			func(b): b.flat(400).ramp(165, 56).gap(225, -56).flat(600).ramp(165, 56).gap(225, -56).flat(700).flat(280).crumble(7, 58).gap(406, 0).flat(310),  # 6: hops + crumble
			func(b): b.flat(100).bumps(4, 210, 59).flat(200).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(340).gap(110, -12).flat(320).gap(110, -12).flat(320).gap(110, -12).flat(320).curve(144, 36),  # 7: bumps + seesaw + islands
			func(b): b.flat(400).ramp(165, 58).gap(225, -58).flat(610).ramp(165, 58).gap(225, -58).land(700).flat(380).ramp(180, 74).gap(305, -120).land(700).curve(260, 46),  # 8: hops + ledge
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(420).ramp(175, 72).gap(225, -36).flat(610).gap(155, -46).flat(560).curve(140, 10),  # 9: bridge hop + tower
			func(b): b.flat(100).bumps(4, 230, 68).flat(200).flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120),  # 10: bumps + bounce up
		]},
		{name = "School Run", theme = 3, par = 112, forks = {4: 0, 9: 1}, tip = "Pools ahead. Keep your speed up.", rooms = [
			func(b): b.flat(400).ramp(175, 68).gap(250, -68).flat(750).flat(320).crumble(8, 58).gap(464, 0).flat(310).flat(340).gap(96, -8).flat(260).gap(96, -16).flat(260).gap(96, -8).flat(250).curve(140, 32),  # 1: jump + crumble + islands
			func(b): b.flat(420).ramp(175, 68).gap(200, -34).flat(600).gap(140, -44).flat(560).curve(140, 10).flat(100).bumps(3, 200, 53).flat(200),  # 2: tower + bumps
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(560).ramp(165, 54).gap(210, -54).flat(700).flat(310).crumble(7, 58).gap(406, 0).flat(320),  # 3: hops + crumble
			func(b): b.flat(280).bounce(130, 442).flat(150).step(112).flat(480).curve(336, -112).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).land(700),  # 4: bounce up + crumble jump
			func(b): b.flat(300).bounce(120, 370).gap(330, 0).flat(720).flat(410).ramp(175, 68).gap(270, -68).land(690).flat(460).ramp(175, 68).gap(275, -68).land(670),  # 5: pool bounce + double
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(420).ramp(175, 72).gap(210, -34).flat(600).gap(160, -48).flat(560).curve(140, 10),  # 6: seesaw + tower
			func(b): b.flat(100).bumps(4, 230, 67).flat(200).flat(260).crumble(9, 58).gap(522, 0).flat(290).flat(410).ramp(175, 68).gap(280, -68).land(690).flat(430).ramp(175, 74).gap(270, -74).land(680),  # 7: bumps + crumble + double
			func(b): b.flat(300).bounce(120, 350).gap(350, 0).flat(720).flat(280).bounce(130, 448).flat(150).step(118).flat(480).curve(354, -118),  # 8: pool bounce + bounce up
			func(b): b.flat(400).ramp(165, 58).gap(235, -58).flat(600).ramp(165, 58).gap(235, -58).land(700).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 9: hops + seesaw
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(295, -66).land(700).flat(340).gap(116, -12).flat(320).gap(116, -12).flat(320).gap(116, -12).flat(300).curve(144, 36),  # 10: crumble jump + islands
			func(b): b.flat(300).crumble(9, 58).gap(522, 0).flat(250).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).land(700).flat(340).gap(116, -12).flat(330).gap(116, -12).flat(250).gap(116, -8).flat(290).curve(140, 32),  # 11: crumble + crumble jump + islands
			func(b): b.flat(340).gap(116, -8).flat(280).gap(116, -16).flat(270).gap(116, -8).flat(240).gap(116, -8).flat(320).curve(160, 40).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54),  # 12: islands + seesaw
			func(b): b.flat(400).ramp(165, 62).gap(245, -62).flat(610).ramp(165, 62).gap(245, -62).land(700).flat(100).bumps(4, 240, 76).flat(200),  # 13: hops + bumps
		]},
		{name = "Top Deck", theme = 3, par = 115, forks = {3: 2, 6: 0, 8: 1}, tip = "Up and over the decks.", rooms = [
			func(b): b.flat(420).ramp(175, 68).gap(200, -36).flat(610).gap(135, -42).flat(560).curve(140, 10).flat(80).step(16).flat(120).step(16).flat(160).step(14).flat(140).step(16).flat(130).flat(60).curve(266, -62),  # 1: tower + stairs
			func(b): b.flat(340).gap(98, -16).flat(250).gap(98, -8).flat(250).gap(98, -12).flat(260).gap(98, -8).flat(290).curve(176, 44).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 2: islands + bounce2
			func(b): b.flat(400).ramp(175, 64).gap(250, -64).land(730).flat(390).ramp(175, 68).gap(250, -68).land(710).flat(380).ramp(180, 74).gap(290, -110).land(700).curve(260, 36),  # 3: double + ledge
			func(b): b.flat(100).bumps(5, 240, 65).flat(200).flat(400).ramp(165, 56).gap(210, -56).flat(580).ramp(165, 56).gap(210, -56).land(700),  # 4: bumps + hops
			func(b): b.flat(300).bounce(120, 350).gap(345, 0).flat(720).flat(390).ramp(175, 68).gap(285, -68).land(690).flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 5: pool bounce + jump + bridge hop
			func(b): b.flat(300).bounce(120, 390).gap(345, 0).flat(720).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).land(700).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50),  # 6: pool bounce + crumble jump + seesaw
			func(b): b.flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114).flat(290).crumble(9, 58).gap(522, 0).flat(340).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 7: bounce up + crumble + bounce2
			func(b): b.flat(380).ramp(180, 74).gap(315, -130).land(700).curve(260, 56).flat(440).ramp(175, 70).gap(265, -70).land(690).flat(430).ramp(175, 76).gap(295, -76).land(680),  # 8: ledge + double
			func(b): b.flat(80).step(18).flat(160).step(18).flat(120).step(18).flat(140).flat(60).curve(242, -54).flat(340).gap(112, -8).flat(280).gap(112, -8).flat(300).gap(112, -12).flat(260).curve(140, 28),  # 9: stairs + islands
			func(b): b.flat(400).ramp(165, 58).gap(250, -58).flat(590).ramp(165, 58).gap(250, -58).flat(700).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).land(700),  # 10: hops + crumble jump
			func(b): b.flat(330).crumble(10, 58).gap(580, 0).flat(240).flat(300).bounce(120, 370).gap(370, 0).flat(720).flat(410).ramp(175, 76).gap(315, -76).land(720),  # 11: crumble + pool bounce + jump
		]},
		{name = "Belly Flop", theme = 3, par = 138, forks = {5: 1, 9: 2}, more_cans = [18], tip = "Long pools! Take a good run-up.", rooms = [
			func(b): b.flat(300).bounce(120, 390).gap(310, 0).flat(720).flat(460).ramp(175, 64).gap(250, -64).land(670),  # 1: pool bounce + jump
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(240, -66).land(700).flat(420).ramp(175, 68).gap(200, -34).flat(650).gap(145, -44).flat(560).curve(140, 10),  # 2: crumble jump + tower
			func(b): b.flat(300).bounce(120, 350).gap(340, 0).flat(720).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50),  # 3: pool bounce + seesaw
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(100).bumps(5, 240, 66).flat(200).flat(340).gap(104, -16).flat(320).gap(104, -16).flat(290).gap(104, -16).flat(320).curve(192, 48),  # 4: bridge hop + bumps + islands
			func(b): b.flat(410).ramp(175, 68).gap(260, -68).land(700).flat(390).ramp(175, 70).gap(280, -70).land(740).flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120),  # 5: double + bounce up
			func(b): b.flat(380).ramp(180, 74).gap(310, -118).land(700).curve(260, 44).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50),  # 6: ledge + seesaw
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(340).gap(104, -16).flat(310).gap(104, -12).flat(310).gap(104, -12).flat(290).curve(160, 40),  # 7: bridge hop + islands
			func(b): b.flat(280).bounce(130, 456).flat(150).step(126).flat(480).curve(378, -126).flat(100).bumps(4, 220, 66).flat(200).flat(400).ramp(175, 68).gap(260, -68).land(700).flat(420).ramp(175, 72).gap(280, -72).land(710),  # 8: bounce up + bumps + double
			func(b): b.flat(380).ramp(180, 74).gap(320, -128).land(700).curve(260, 54).flat(300).bounce(120, 370).gap(360, 0).flat(720),  # 9: ledge + pool bounce
			func(b): b.flat(420).ramp(175, 74).gap(225, -36).flat(620).gap(165, -48).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).land(700),  # 10: tower + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(320, -136).land(700).ramp(260, 62).flat(300).bounce(120, 390).gap(370, 0).flat(720),  # 11: ledge + pool bounce
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).land(700).flat(450).ramp(175, 74).gap(295, -74).land(740).flat(430).ramp(175, 74).gap(320, -74).land(700),  # 12: crumble jump + double
			func(b): b.flat(100).bumps(4, 200, 65).flat(200).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(280).bounce(130, 460).flat(150).step(130).flat(480).curve(390, -130),  # 13: bumps + seesaw + bounce up
			func(b): b.flat(340).gap(126, -16).flat(280).gap(126, -8).flat(320).gap(126, -16).flat(260).gap(126, -16).flat(330).curve(224, 56).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 14: islands + bridge hop
		]},
		{name = "Anchor Drop", theme = 3, par = 145, forks = {4: 0, 7: 1, 10: 2}, tip = "Planks that fall, pools below.", rooms = [
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(610).ramp(165, 54).gap(200, -54).land(700).flat(460).ramp(175, 66).gap(265, -66).land(690),  # 1: hops + jump
			func(b): b.flat(300).bounce(120, 350).gap(335, 0).flat(720).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 2: pool bounce + bridge hop
			func(b): b.flat(280).bounce(130, 440).flat(150).step(110).flat(480).curve(330, -110).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(245, -66).land(700),  # 3: bounce up + crumble jump
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(380).ramp(180, 74).gap(305, -122).land(700).curve(260, 48),  # 4: bounce2 + ledge
			func(b): b.flat(310).crumble(8, 58).gap(464, 0).flat(270).flat(340).gap(102, -8).flat(310).gap(102, -12).flat(240).gap(102, -16).flat(320).gap(102, -12).flat(260).curve(192, 48).flat(390).ramp(175, 68).gap(250, -68).land(680).flat(450).ramp(175, 72).gap(290, -72).land(680),  # 5: crumble + islands + double
			func(b): b.flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(100).bumps(4, 200, 58).flat(200).flat(80).step(18).flat(150).step(16).flat(150).step(16).flat(130).step(18).flat(150).step(18).flat(120).flat(60).curve(338, -86),  # 6: seesaw + bumps + stairs
			func(b): b.flat(420).ramp(175, 74).gap(215, -38).flat(610).gap(145, -46).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).land(700),  # 7: tower + crumble jump
			func(b): b.flat(430).ramp(175, 70).gap(270, -70).land(750).flat(410).ramp(175, 74).gap(295, -74).land(730).flat(380).ramp(180, 74).gap(310, -120).land(700).curve(260, 46),  # 8: double + ledge
			func(b): b.flat(340).gap(110, -12).flat(250).gap(110, -8).flat(260).gap(110, -16).flat(300).gap(110, -16).flat(270).curve(208, 52).flat(300).bounce(120, 390).gap(355, 0).flat(720).flat(310).crumble(8, 58).gap(464, 0).flat(300),  # 9: islands + pool bounce + crumble
			func(b): b.flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120).flat(400).ramp(165, 62).gap(245, -62).flat(600).ramp(165, 62).gap(245, -62).land(700),  # 10: seesaw + bounce up + hops
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(100).bumps(5, 190, 59).flat(200),  # 11: bounce2 + bumps
			func(b): b.flat(80).step(18).flat(150).step(20).flat(140).step(18).flat(160).flat(60).curve(248, -56).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 12: stairs + bridge hop
			func(b): b.flat(450).ramp(175, 80).gap(305, -80).land(710).flat(420).ramp(175, 78).gap(240, -38).flat(610).gap(165, -50).flat(560).curve(140, 10),  # 13: jump + tower
			func(b): b.flat(400).ramp(165, 62).gap(250, -62).flat(570).ramp(165, 62).gap(250, -62).land(700).flat(420).ramp(175, 78).gap(305, -78).land(740),  # 14: hops + jump
		]},
		{name = "Monster Stairs", theme = 3, par = 155, forks = {4: 2, 8: 0, 12: 1}, tip = "Climb the steps, then slow down for the bumps.", rooms = [
			func(b): b.flat(80).step(16).flat(150).step(16).flat(130).step(16).flat(140).step(16).flat(140).step(16).flat(160).flat(60).curve(320, -80).flat(280).bounce(130, 442).flat(150).step(112).flat(480).curve(336, -112).flat(90).block(70, 16).flat(140).block(90, 16).flat(180).block(70, 16).flat(130).block(110, 16).flat(150),  # 1: stairs + bounce up + blocks
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(255, -83).land(680).curve(180, -21).flat(400).ramp(165, 56).gap(225, -56).flat(590).ramp(165, 56).gap(225, -56).land(700),  # 2: stairs jump + hops
			func(b): b.flat(280).crumble(7, 58).gap(406, 0).flat(270).flat(420).ramp(175, 70).gap(215, -32).flat(560).gap(155, -48).flat(560).curve(140, 10),  # 3: crumble + tower
			func(b): b.flat(440).ramp(175, 70).gap(290, -70).land(700).flat(100).bumps(4, 220, 64).flat(200).flat(300).bounce(120, 350).gap(360, 0).flat(720),  # 4: jump + bumps + pool bounce
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).land(680).curve(180, -21).flat(80).step(18).flat(150).step(18).flat(150).step(18).flat(160).step(18).flat(140).flat(60).curve(296, -72),  # 5: stairs jump + stairs
			func(b): b.flat(270).crumble(8, 58).gap(464, 0).flat(250).flat(280).bounce(130, 446).flat(150).step(116).flat(480).curve(348, -116).flat(80).step(14).flat(140).step(14).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -84).land(680).curve(180, -22),  # 6: crumble + bounce up + stairs jump
			func(b): b.flat(430).ramp(175, 72).gap(310, -72).land(740).flat(400).ramp(165, 60).gap(230, -60).flat(580).ramp(165, 60).gap(230, -60).land(700),  # 7: jump + hops
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(275, -84).land(680).curve(180, -22).flat(420).ramp(175, 76).gap(220, -32).flat(590).gap(155, -54).flat(560).curve(140, 10),  # 8: stairs jump + tower
			func(b): b.flat(90).block(70, 18).flat(140).block(80, 18).flat(160).block(80, 18).flat(170).block(100, 18).flat(150).flat(300).bounce(120, 370).gap(385, 0).flat(720).flat(80).step(20).flat(120).step(20).flat(160).step(18).flat(140).flat(60).curve(254, -58),  # 9: blocks + pool bounce + stairs
			func(b): b.flat(100).bumps(4, 200, 64).flat(200).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(285, -86).land(680).curve(180, -24),  # 10: bumps + stairs jump
			func(b): b.flat(300).bounce(120, 390).gap(380, 0).flat(720).flat(80).step(20).flat(150).step(18).flat(130).step(20).flat(160).step(20).flat(140).step(20).flat(120).flat(60).curve(374, -98),  # 11: pool bounce + stairs
			func(b): b.flat(310).crumble(7, 58).gap(406, 0).flat(320).flat(400).ramp(165, 62).gap(250, -62).flat(590).ramp(165, 62).gap(250, -62).land(700),  # 12: crumble + hops
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(275, -86).land(680).curve(180, -24).flat(420).ramp(175, 76).gap(225, -32).flat(620).gap(190, -54).flat(560).curve(140, 10),  # 13: stairs jump + tower
			func(b): b.flat(100).bumps(4, 240, 80).flat(200).flat(280).bounce(130, 462).flat(150).step(132).flat(480).curve(396, -132).flat(90).block(110, 18).flat(150).block(120, 18).flat(180),  # 14: bumps + bounce up + blocks
			func(b): b.flat(450).ramp(175, 82).gap(325, -82).land(660).flat(100).bumps(5, 190, 65).flat(200).flat(310).crumble(10, 58).gap(580, 0).flat(240),  # 15: jump + bumps + crumble
			func(b): b.flat(420).ramp(175, 80).gap(235, -28).flat(650).gap(185, -62).flat(560).curve(140, 10).flat(300).bounce(120, 350).gap(415, 0).flat(720),  # 16: tower + pool bounce
		]},
		{name = "Rough Seas", theme = 3, par = 192, forks = {5: 0, 10: 1, 14: 2}, more_cans = [24], tip = "Bumps, bounces and pools. Keep the car level.", rooms = [
			func(b): b.flat(100).bumps(5, 220, 59).flat(200).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 1: bumps + bounce2
			func(b): b.flat(400).ramp(175, 66).gap(245, -66).land(750).flat(390).ramp(175, 66).gap(270, -66).land(760).flat(400).ramp(175, 66).gap(245, -66).flat(690).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 2: double + jump hammer
			func(b): b.flat(400).ramp(165, 56).gap(210, -56).flat(610).ramp(165, 56).gap(210, -56).land(700).flat(280).bounce(130, 446).flat(150).step(116).flat(480).curve(348, -116),  # 3: hops + bounce up
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(590, -74).flat(1150).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).land(700),  # 4: boost + crumble jump
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(300).crusher(0, 190, 100, 2.5, 0).flat(280).flat(300).bounce(120, 350).gap(350, 0).flat(720),  # 5: seesaw2 + crusher + pool bounce
			func(b): b.flat(420).ramp(175, 72).gap(220, -36).flat(630).gap(150, -46).flat(560).curve(140, 10).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 6: tower + bounce2
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(260, -83).land(680).curve(180, -21).flat(100).bumps(4, 210, 61).flat(200),  # 7: stairs jump + bumps
			func(b): b.flat(380).ramp(180, 74).gap(325, -120).land(700).curve(260, 46).flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120),  # 8: ledge + bounce up
			func(b): b.flat(100).bumps(5, 190, 58).flat(200).flat(300).crusher(0, 190, 120, 2.5, 0.25).flat(280).flat(300).bounce(120, 370).gap(360, 0).flat(720),  # 9: bumps + crusher + pool bounce
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(250, -85).land(680).curve(180, -23).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(280, -66).land(700),  # 10: stairs jump + crumble jump
			func(b): b.flat(390).ramp(175, 70).gap(295, -70).land(670).flat(380).ramp(175, 76).gap(290, -76).land(720).flat(380).ramp(180, 74).gap(315, -140).land(700).ramp(260, 66),  # 11: double + ledge
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(420).ramp(175, 76).gap(230, -30).flat(570).gap(165, -56).flat(560).curve(140, 10),  # 12: seesaw2 + tower
			func(b): b.flat(400).ramp(165, 60).gap(260, -60).flat(560).ramp(165, 60).gap(260, -60).land(700).flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150),  # 13: hops + boost
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(400).ramp(175, 70).gap(290, -70).flat(670).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 14: bounce2 + jump hammer
			func(b): b.flat(380).ramp(180, 74).gap(335, -136).land(700).ramp(260, 62).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 15: ledge + seesaw2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).land(700),  # 16: boost + crumble jump
			func(b): b.flat(100).bumps(5, 200, 67).flat(200).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 17: bumps + bounce2
			func(b): b.flat(420).ramp(175, 70).gap(285, -70).flat(660).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(300).bounce(120, 370).gap(405, 0).flat(720),  # 18: jump hammer + pool bounce
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0).flat(280).flat(80).step(16).flat(140).step(16).flat(140).step(18).flat(140).flat(300).ramp(170, 62).gap(290, -87).land(680).curve(180, -25),  # 19: crusher + stairs jump
		]},
		{name = "Big Wave", theme = 3, par = 210, forks = {5: 1, 10: 2, 15: 0}, tip = "Bounces and bumps. Stay level.", rooms = [
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(410).ramp(175, 66).gap(260, -66).land(730).flat(440).ramp(175, 70).gap(270, -70).land(710),  # 1: bridge hop + double
			func(b): b.flat(380).ramp(180, 74).gap(290, -124).land(700).curve(260, 50).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 2: ledge + bounce2
			func(b): b.flat(420).ramp(175, 70).gap(205, -32).flat(650).gap(155, -48).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(255, -66).land(700),  # 3: tower + crumble jump
			func(b): b.flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120).flat(400).ramp(165, 58).gap(220, -58).flat(580).ramp(165, 58).gap(220, -58).land(700),  # 4: bounce up + hops
			func(b): b.flat(420).ramp(175, 72).gap(210, -34).flat(620).gap(150, -48).flat(560).curve(140, 10).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(410).ramp(175, 70).gap(275, -70).land(690),  # 5: tower + seesaw + jump
			func(b): b.flat(340).gap(110, -8).flat(250).gap(110, -12).flat(270).gap(110, -16).flat(280).gap(110, -12).flat(310).curve(192, 48).flat(100).bumps(5, 250, 72).flat(200).flat(80).step(16).flat(130).step(16).flat(140).step(16).flat(160).step(18).flat(140).flat(60).curve(278, -66),  # 6: islands + bumps + stairs
			func(b): b.flat(300).bounce(120, 390).gap(365, 0).flat(720).flat(330).crumble(8, 58).gap(464, 0).flat(280).flat(420).ramp(175, 74).gap(220, -36).flat(590).gap(155, -48).flat(560).curve(140, 10),  # 7: pool bounce + crumble + tower
			func(b): b.flat(80).step(18).flat(120).step(18).flat(140).step(18).flat(160).step(18).flat(150).step(16).flat(130).flat(60).curve(344, -88).flat(410).ramp(175, 74).gap(275, -74).land(680),  # 8: stairs + jump
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(340).gap(106, -16).flat(320).gap(106, -8).flat(280).gap(106, -8).flat(290).curve(140, 32).flat(460).ramp(175, 70).gap(275, -70).land(720).flat(390).ramp(175, 74).gap(280, -74).land(690),  # 9: seesaw + islands + double
			func(b): b.flat(100).bumps(5, 200, 60).flat(200).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 10: bumps + bounce2
			func(b): b.flat(300).bounce(120, 390).gap(365, 0).flat(720).flat(280).crumble(8, 58).gap(464, 0).flat(310).flat(400).ramp(165, 60).gap(225, -60).flat(590).ramp(165, 60).gap(225, -60).land(700),  # 11: pool bounce + crumble + hops
			func(b): b.flat(380).ramp(180, 74).gap(315, -128).land(700).curve(260, 54).flat(280).bounce(130, 458).flat(150).step(128).flat(480).curve(384, -128),  # 12: ledge + bounce up
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).land(700),  # 13: bridge hop + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(315, -132).land(700).curve(260, 58).flat(300).bounce(120, 370).gap(405, 0).flat(720).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 14: ledge + pool bounce + bounce2
			func(b): b.flat(80).step(20).flat(150).step(20).flat(160).step(20).flat(150).step(18).flat(120).flat(60).curve(314, -78).flat(100).bumps(3, 210, 67).flat(200),  # 15: stairs + bumps
			func(b): b.flat(340).gap(124, -12).flat(250).gap(124, -8).flat(290).gap(124, -8).flat(250).curve(140, 28).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(275, -66).land(700),  # 16: islands + crumble jump
			func(b): b.flat(440).ramp(175, 76).gap(335, -76).land(720).flat(280).bounce(130, 458).flat(150).step(128).flat(480).curve(384, -128),  # 17: jump + bounce up
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(420).ramp(175, 76).gap(235, -32).flat(640).gap(165, -54).flat(560).curve(140, 10),  # 18: bridge hop + tower
			func(b): b.flat(400).ramp(175, 72).gap(310, -72).land(670).flat(400).ramp(175, 82).gap(335, -82).flat(670).flat(290).crumble(8, 58).gap(464, 0).flat(250),  # 19: double + crumble
			func(b): b.flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58).flat(400).ramp(165, 62).gap(265, -62).flat(570).ramp(165, 62).gap(265, -62).land(700),  # 20: seesaw + hops
		]},
		{name = "Captain's Run", theme = 3, par = 230, forks = {5: 2, 9: 0, 14: 1, 18: 2}, tip = "The last trip before the big one.", rooms = [
			func(b): b.flat(400).ramp(165, 54).gap(230, -54).flat(600).ramp(165, 54).gap(230, -54).land(700).flat(280).bounce(130, 440).flat(150).step(110).flat(480).curve(330, -110),  # 1: hops + bounce up
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(340).gap(106, -8).flat(320).gap(106, -12).flat(280).gap(106, -12).flat(270).gap(106, -12).flat(280).curve(176, 44),  # 2: bounce2 + islands
			func(b): b.flat(440).ramp(175, 68).gap(275, -68).land(740).flat(430).ramp(175, 70).gap(295, -70).land(740),  # 3: double
			func(b): b.flat(380).ramp(180, 74).gap(300, -124).land(700).curve(260, 50).flat(330).crumble(10, 58).gap(580, 0).flat(330).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 4: ledge + crumble + bridge hop
			func(b): b.flat(300).bounce(120, 390).gap(375, 0).flat(720).flat(420).ramp(175, 72).gap(220, -32).flat(640).gap(155, -50).flat(560).curve(140, 10),  # 5: pool bounce + tower
			func(b): b.flat(80).step(16).flat(140).step(18).flat(150).step(18).flat(130).step(16).flat(140).flat(60).curve(284, -68).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54),  # 6: stairs + seesaw
			func(b): b.flat(420).ramp(175, 76).gap(275, -76).land(680).flat(100).bumps(3, 200, 60).flat(200).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).land(700),  # 7: jump + bumps + crumble jump
			func(b): b.flat(100).bumps(4, 240, 72).flat(200).flat(300).bounce(120, 390).gap(385, 0).flat(720).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 8: bumps + pool bounce + seesaw
			func(b): b.flat(400).ramp(165, 58).gap(245, -58).flat(600).ramp(165, 58).gap(245, -58).land(700).flat(80).step(18).flat(140).step(18).flat(150).step(18).flat(130).flat(60).curve(242, -54),  # 9: hops + stairs
			func(b): b.flat(450).ramp(175, 78).gap(310, -78).land(690).flat(340).gap(116, -8).flat(300).gap(116, -8).flat(260).gap(116, -12).flat(280).gap(116, -16).flat(280).curve(176, 44).flat(100).bumps(3, 210, 65).flat(200),  # 10: jump + islands + bumps
			func(b): b.flat(280).bounce(130, 460).flat(150).step(130).flat(480).curve(390, -130).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(280, -66).land(700),  # 11: bounce up + crumble jump
			func(b): b.flat(460).ramp(175, 72).gap(290, -72).land(720).flat(430).ramp(175, 74).gap(295, -74).land(750),  # 12: double
			func(b): b.flat(380).ramp(180, 74).gap(330, -138).land(700).ramp(260, 64).flat(420).ramp(175, 76).gap(225, -32).flat(620).gap(175, -54).flat(560).curve(140, 10),  # 13: ledge + tower
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 14: bridge hop + bounce2
			func(b): b.flat(320).crumble(10, 58).gap(580, 0).flat(330).flat(420).ramp(175, 80).gap(230, -38).flat(610).gap(180, -52).flat(560).curve(140, 10).flat(380).ramp(180, 74).gap(345, -132).land(700).curve(260, 58),  # 15: crumble + tower + ledge
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).land(700).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 16: crumble jump + bounce2
			func(b): b.flat(400).ramp(165, 60).gap(260, -60).flat(590).ramp(165, 60).gap(260, -60).land(700).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56),  # 17: hops + seesaw
			func(b): b.flat(80).step(20).flat(150).step(18).flat(140).step(18).flat(130).flat(60).curve(248, -56).flat(400).ramp(175, 82).gap(345, -82).land(730),  # 18: stairs + jump
			func(b): b.flat(400).ramp(165, 54).gap(225, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(330).crumble(9, 58).gap(522, 0).flat(330).flat(390).ramp(175, 78).gap(310, -78).land(720).flat(420).ramp(175, 76).gap(320, -76).land(690),  # 19: bridge hop + crumble + double
			func(b): b.flat(100).bumps(5, 240, 80).flat(200).flat(280).bounce(130, 468).flat(150).step(138).flat(480).curve(414, -138).flat(300).bounce(120, 390).gap(410, 0).flat(720),  # 20: bumps + bounce up + pool bounce
			func(b): b.flat(340).gap(128, -8).flat(260).gap(128, -12).flat(270).gap(128, -12).flat(300).curve(140, 32).flat(400).ramp(165, 54).gap(230, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 21: islands + bridge hop
			func(b): b.flat(420).ramp(175, 80).gap(235, -36).flat(630).gap(190, -54).flat(560).curve(140, 10).flat(340).gap(120, -12).flat(320).gap(120, -8).flat(290).gap(120, -12).flat(260).gap(120, -12).flat(320).curve(176, 44),  # 22: tower + islands
			func(b): b.flat(400).ramp(175, 80).gap(315, -80).land(720).flat(440).ramp(175, 84).gap(325, -84).land(720),  # 23: double
		]},
		{name = "Total Wreck", theme = 3, par = 294, forks = {7: 1, 14: 2, 22: 0, 29: 1}, tip = "A long one! Everything at once. Good luck.", rooms = [
			func(b): b.flat(100).bumps(3, 230, 62).flat(200).flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150),  # 1: bumps + boost
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 6.0}).flat(260),  # 2: ferry
			func(b): b.flat(300).bounce(120, 390).gap(355, 0).flat(720).flat(440).ramp(175, 66).gap(255, -66).land(680).flat(400).ramp(175, 72).gap(260, -72).land(670),  # 3: pool bounce + double
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).land(700).flat(390).ramp(175, 66).gap(245, -66).flat(710).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 4: crumble jump + jump hammer
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(240, -83).land(680).curve(180, -21),  # 5: stairs jump
			func(b): b.flat(150).gap(230, 120).platform({x = -115, up = -60, w = 216, ay = 64, T = 5.5}).flat(240).curve(360, -120),  # 6: lift
			func(b): b.flat(400).ramp(165, 60).gap(220, -60).flat(590).ramp(165, 60).gap(220, -60).land(700).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 7: hops + bounce2
			func(b): b.flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(280).bounce(130, 454).flat(150).step(124).flat(480).curve(372, -124).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 8: seesaw + bounce up + bridge hop
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).curve(528, -220).flat(60).ramp(374, 110).flat(80).curve(352, -73).ramp(528, 183),  # 9: hammer2 + dipper
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(420).ramp(175, 76).gap(225, -36).flat(600).gap(155, -50).flat(560).curve(140, 10),  # 10: boost + tower
			func(b): b.flat(380).ramp(180, 74).gap(330, -128).land(700).curve(260, 54).flat(450).ramp(175, 70).gap(280, -70).flat(680).crusher(0, 190, 100, 2.5, 0).flat(280),  # 11: ledge + jump crusher
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(540, -70).flat(1050).boost(120).ramp(210, 76).gap(630, -76).flat(1150).flat(320).crusher(0, 190, 100, 2.5, 0.1).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 12: boost2 + crusher2
			func(b): b.flat(410).ramp(175, 70).gap(285, -70).land(720).flat(460).ramp(175, 78).gap(310, -78).land(680).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 13: double + bridge hop
			func(b): b.flat(450).ramp(175, 68).gap(255, -68).flat(670).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(420).ramp(175, 72).gap(215, -30).flat(570).gap(155, -52).flat(560).curve(140, 10),  # 14: jump hammer + tower
			func(b): b.flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280),  # 15: crusher2 + hammer2
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(580, -70).flat(1050).boost(120).ramp(210, 76).gap(620, -76).flat(1150),  # 16: boost2
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 17: ferry
			func(b): b.flat(300).bounce(120, 370).gap(390, 0).flat(720).curve(580, -242).flat(60).ramp(411, 121).flat(80).curve(387, -80).ramp(580, 201).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(275, -66).land(700),  # 18: pool bounce + dipper + crumble jump
			func(b): b.flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58).flat(420).ramp(175, 74).gap(290, -74).flat(670).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 19: seesaw + jump crusher
			func(b): b.flat(150).gap(230, 120).platform({x = -115, up = -60, w = 216, ay = 64, T = 5.5}).flat(240).curve(360, -120),  # 20: lift
			func(b): b.flat(280).bounce(130, 456).flat(150).step(126).flat(480).curve(378, -126).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(285, -86).land(680).curve(180, -24),  # 21: bounce up + stairs jump
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(380).ramp(180, 74).gap(340, -132).land(700).curve(260, 58),  # 22: bounce2 + ledge
			func(b): b.flat(400).ramp(165, 62).gap(270, -62).flat(610).ramp(165, 62).gap(270, -62).land(700).flat(140).boost(130).ramp(210, 74).gap(700, -74).flat(1150),  # 23: hops + boost
			func(b): b.flat(420).ramp(175, 78).gap(230, -32).flat(640).gap(175, -56).flat(560).curve(140, 10).flat(460).ramp(175, 72).gap(310, -72).flat(710).crusher(0, 190, 100, 2.5, 0.25).flat(280),  # 24: tower + jump crusher
			func(b): b.flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(280).bounce(130, 470).flat(150).step(140).flat(480).curve(420, -140).flat(140).boost(130).ramp(210, 70).gap(630, -70).flat(1050).boost(120).ramp(210, 76).gap(660, -76).flat(1150),  # 25: seesaw + bounce up + boost2
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(450).ramp(175, 72).gap(305, -72).flat(700).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 26: bridge hop + jump hammer
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 27: ferry
			func(b): b.flat(400).ramp(165, 64).gap(285, -64).flat(570).ramp(165, 64).gap(285, -64).flat(700).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(320, -66).land(700),  # 28: hops + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(345, -144).land(700).ramp(260, 70).flat(80).step(16).flat(140).step(18).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(300, -87).land(680).curve(180, -25),  # 29: ledge + stairs jump
			func(b): b.flat(300).bounce(120, 370).gap(400, 0).flat(720).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 30: pool bounce + crusher2
			func(b): b.flat(450).ramp(175, 78).gap(320, -78).land(710).flat(400).ramp(175, 88).gap(350, -88).land(690),  # 31: double
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 32: lift
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(140).boost(130).ramp(210, 74).gap(740, -74).flat(1150),  # 33: hammer2 + boost
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).curve(580, -242).flat(60).ramp(411, 121).flat(80).curve(387, -80).ramp(580, 201),  # 34: bounce2 + dipper
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(770, -74).flat(1150).flat(320).crusher(0, 190, 100, 2.5, 0.7).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 35: boost + crusher2
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(450).ramp(175, 74).gap(310, -74).flat(690).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 36: bounce2 + jump hammer
		]},
	]

## How long each of the fourteen levels of a map takes.
const LENGTHS := ["50 seconds", "1:30 minutes", "1:45 minutes", "2 minutes", "2:15 minutes", "2:30 minutes", "2:45 minutes", "3 minutes", "3:20 minutes", "3:45 minutes", "4 minutes", "4:30 minutes", "5 minutes", "6 minutes"]

## THE TUTORIAL: you play it once, before anything else. What it says is in coach.gd.
static func tutorial() -> Dictionary:
	return {name = "Tutorial", theme = 0, par = 40, tricks = false, cans_from = 2, tip = "", rooms = [
		func(b): b.flat(2600),                                        # gas and brake
		func(b): b.flat(460).ramp(175, 54).gap(170, -54).flat(760),   # a jump
		func(b): b.curve(220, 40).curve(240, -40).flat(1200),          # petrol
		func(b): b.flat(260).trick().flat(1500),                      # a flip
	]}
