class_name Levels
## THE 32 LEVELS, eight for each map: about 0:50, 1:30, 2:00, 2:30, 3:00, 3:45, 4:00 and 6 minutes long.
## A level is a list of stretches with a checkpoint flag between them. Each stretch is a chain of road pieces, read left to right.
## flat(length)  curve(length, up)  ramp(length, up) launches the car  gap(width, up)  See level.gd for all the pieces.
## theme picks the map: 0 earth, 1 snow, 2 lava falls, 3 cruise ship. par is a good time in seconds, without the trick pads that level.gd adds at the end.
## forks = {3: 0} puts a choice after stretch 3: over the top or through a cave. The second number, 0 to 2, picks the shape (see fork_spot in level.gd).
## more_cans = [4, 40] puts an extra petrol can at the flags where stretches 4 and 40 start (forks and trick pads count as stretches too).
## Change a number, press F5 in Godot, and see what happens. Then run tests/find_win.gd to check it can still be won.

static func all() -> Array:
	return [
		{name = "Warm Up", theme = 0, par = 21, forks = {1: 0, 2: 1}, tip = "Right side is gas, left side is brake.", rooms = [  # the 30 second starter
			func(b): b.curve(260, 70).flat(160).curve(300, -70).flat(420).ramp(175, 54).gap(180, -54).flat(700),
			func(b): b.flat(100).bumps(3, 220, 36).flat(200).curve(260, 70).flat(240).gap(100, -35).flat(480).curve(240, -35),
			func(b): b.flat(420).ramp(175, 56).gap(190, -56).flat(700).curve(300, -80).flat(90).curve(330, 80),
		]},
		{name = "First Gear", theme = 0, par = 56, forks = {2: 1, 5: 2}, tip = "Let go of the gas in the air, or you will flip over!", rooms = [
			func(b): b.curve(240, 80).flat(170).curve(280, -80).flat(450).ramp(175, 58).gap(210, -58).flat(740).curve(310, -90).flat(90).curve(340, 90),  # 1: hill + jump + valley
			func(b): b.flat(100).bumps(4, 220, 41).flat(200).flat(400).ramp(175, 60).gap(220, -60).flat(670).curve(310, 90).flat(240).gap(120, -45).flat(480).curve(240, -45),  # 2: bumps + jump + table
			func(b): b.flat(440).ramp(175, 62).gap(230, -62).flat(700).curve(240, 90).flat(120).curve(280, -90).curve(352, -104).flat(100).curve(382, 104),  # 3: jump + hill + valley
			func(b): b.curve(320, 94).flat(150).curve(360, -94).flat(400).ramp(175, 64).gap(240, -64).flat(740).flat(100).bumps(3, 240, 49).flat(200),  # 4: hill + jump + bumps
			func(b): b.curve(340, 100).flat(240).gap(140, -50).flat(480).curve(240, -50).flat(430).ramp(175, 66).gap(260, -66).flat(760),  # 5: table + jump
			func(b): b.curve(260, 104).flat(80).curve(300, -104).curve(436, -132).flat(90).curve(466, 132).flat(100).bumps(3, 180, 39).flat(200),  # 6: hill + valley + bumps
			func(b): b.curve(376, 112).flat(240).gap(150, -56).flat(480).curve(240, -56).flat(440).ramp(175, 70).gap(280, -70).flat(740).flat(430).ramp(175, 68).gap(280, -68).flat(720),  # 7: table + jump + jump
		]},
		{name = "Hop Along", theme = 0, par = 84, forks = {3: 2, 5: 0}, tip = "Two small jumps in a row. Land, then go again.", rooms = [
			func(b): b.flat(400).ramp(165, 50).gap(190, -50).flat(610).ramp(165, 50).gap(190, -50).flat(700).curve(290, 86).flat(150).curve(330, -86),  # 1: hops + hill
			func(b): b.flat(380).ramp(175, 62).gap(240, -62).flat(710).curve(328, 96).flat(240).gap(135, -48).flat(480).curve(240, -48).flat(410).ramp(175, 62).gap(235, -62).flat(710).flat(100).bumps(4, 180, 36).flat(200),  # 2: jump + table + jump + bumps
			func(b): b.flat(100).bumps(5, 220, 46).flat(200).curve(364, -108).flat(110).curve(394, 108).flat(340).gap(94, -8).flat(320).gap(94, -8).flat(290).gap(94, -8).flat(290).gap(94, -8).flat(260).curve(140, 32),  # 3: bumps + valley + islands
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(570).ramp(165, 54).gap(205, -54).flat(700),  # 4: hops
			func(b): b.flat(430).ramp(175, 66).gap(270, -66).flat(670).flat(340).gap(102, -16).flat(290).gap(102, -16).flat(320).gap(102, -16).flat(310).curve(192, 48).flat(400).ramp(165, 54).gap(215, -54).flat(570).ramp(165, 54).gap(215, -54).flat(700),  # 5: jump + islands + hops
			func(b): b.curve(352, 104).flat(240).gap(150, -52).flat(480).curve(240, -52).curve(290, 112).flat(90).curve(330, -112).flat(420).ramp(175, 68).gap(270, -68).flat(680).flat(400).ramp(165, 56).gap(215, -56).flat(610).ramp(165, 56).gap(215, -56).flat(700),  # 6: table + hill + jump + hops
			func(b): b.curve(448, -136).flat(70).curve(478, 136).flat(100).bumps(4, 200, 48).flat(200).flat(400).ramp(165, 58).gap(225, -58).flat(570).ramp(165, 58).gap(225, -58).flat(700),  # 7: valley + bumps + hops
			func(b): b.curve(478, -146).flat(130).curve(508, 146).flat(400).ramp(165, 56).gap(240, -56).flat(580).ramp(165, 56).gap(240, -56).flat(700).curve(394, 118).flat(240).gap(160, -59).flat(480).curve(240, -59).flat(380).ramp(175, 70).gap(275, -70).flat(680),  # 8: valley + hops + table + jump
		]},
		{name = "Mind the Gap", theme = 0, par = 110, forks = {4: 0, 7: 1}, tip = "Take a run-up. In the air, gas lifts the nose and brake drops it.", rooms = [
			func(b): b.flat(380).ramp(175, 64).gap(240, -64).flat(730).flat(340).gap(96, -16).flat(320).gap(96, -16).flat(300).gap(96, -16).flat(250).curve(192, 48).flat(100).bumps(3, 210, 43).flat(200),  # 1: jump + islands + bumps
			func(b): b.flat(440).ramp(175, 64).gap(240, -64).flat(720).flat(430).ramp(175, 66).gap(255, -66).flat(660).flat(90).block(120, 14).flat(130).block(90, 14).flat(140).block(90, 16).flat(160),  # 2: double + blocks
			func(b): b.curve(334, 98).flat(240).gap(145, -49).flat(480).curve(240, -49).flat(380).ramp(180, 74).gap(280, -114).flat(700).curve(260, 40),  # 3: table + ledge
			func(b): b.flat(400).ramp(175, 68).gap(270, -68).flat(700).flat(400).ramp(165, 54).gap(215, -54).flat(600).ramp(165, 54).gap(215, -54).flat(700),  # 4: jump + hops
			func(b): b.flat(340).gap(102, -12).flat(260).gap(102, -16).flat(280).gap(102, -8).flat(280).curve(144, 36).curve(290, 116).flat(190).curve(330, -116).flat(420).ramp(175, 68).gap(215, -36).flat(560).gap(145, -42).flat(560).curve(140, 10),  # 5: islands + hill + tower
			func(b): b.curve(290, 116).flat(190).curve(330, -116).flat(340).gap(102, -16).flat(260).gap(102, -12).flat(270).gap(102, -8).flat(290).curve(144, 36).flat(380).ramp(180, 74).gap(295, -124).flat(700).curve(260, 50),  # 6: hill + islands + ledge
			func(b): b.flat(450).ramp(175, 70).gap(290, -70).flat(750).flat(400).ramp(165, 58).gap(230, -58).flat(600).ramp(165, 58).gap(230, -58).flat(700),  # 7: jump + hops
			func(b): b.flat(100).bumps(5, 240, 59).flat(200).flat(420).ramp(175, 76).gap(225, -40).flat(600).gap(155, -46).flat(560).curve(140, 10),  # 8: bumps + tower
			func(b): b.curve(388, 116).flat(240).gap(170, -58).flat(480).curve(240, -58).flat(410).ramp(175, 72).gap(290, -72).flat(730).flat(430).ramp(175, 74).gap(310, -74).flat(680),  # 9: table + double
			func(b): b.flat(90).block(110, 18).flat(160).block(90, 20).flat(190).curve(360, 144).flat(140).curve(400, -144).flat(420).ramp(175, 70).gap(295, -70).flat(750).flat(400).ramp(175, 72).gap(310, -72).flat(680),  # 10: blocks + hill + double
			func(b): b.flat(340).gap(116, -12).flat(260).gap(116, -8).flat(300).gap(116, -8).flat(270).curve(140, 28).curve(400, 120).flat(240).gap(165, -60).flat(480).curve(240, -60).flat(410).ramp(175, 74).gap(290, -74).flat(750),  # 11: islands + table + jump
		]},
		{name = "Rooftops", theme = 0, par = 138, forks = {5: 1, 9: 2}, tip = "Jump up, drive across, drop down.", rooms = [
			func(b): b.flat(420).ramp(175, 68).gap(195, -40).flat(630).gap(140, -38).flat(560).curve(140, 10).flat(430).ramp(175, 64).gap(245, -64).flat(710).flat(420).ramp(175, 66).gap(250, -66).flat(700),  # 1: tower + double
			func(b): b.flat(100).bumps(3, 220, 47).flat(200).curve(260, 98).flat(120).curve(300, -98).flat(420).ramp(175, 68).gap(195, -38).flat(640).gap(145, -40).flat(560).curve(140, 10),  # 2: bumps + hill + tower
			func(b): b.curve(352, 104).flat(240).gap(140, -52).flat(480).curve(240, -52).flat(340).gap(98, -12).flat(300).gap(98, -8).flat(330).gap(98, -8).flat(310).gap(98, -16).flat(260).curve(176, 44),  # 3: table + islands
			func(b): b.flat(380).ramp(180, 74).gap(285, -118).flat(700).curve(260, 44).flat(80).step(16).flat(150).step(16).flat(150).step(16).flat(150).step(16).flat(140).flat(60).curve(272, -64),  # 4: ledge + stairs
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(400).ramp(175, 70).gap(275, -70).flat(680).flat(340).gap(104, -8).flat(290).gap(104, -8).flat(240).gap(104, -16).flat(250).curve(140, 32),  # 5: seesaw + jump + islands
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(100).bumps(3, 210, 49).flat(200).flat(420).ramp(175, 72).gap(210, -34).flat(580).gap(155, -48).flat(560).curve(140, 10),  # 6: seesaw + bumps + tower
			func(b): b.flat(450).ramp(175, 66).gap(270, -66).flat(670).flat(440).ramp(175, 72).gap(280, -72).flat(750),  # 7: double
			func(b): b.curve(370, 110).flat(240).gap(155, -55).flat(480).curve(240, -55).flat(380).ramp(180, 74).gap(305, -126).flat(700).curve(260, 52).curve(300, 120).flat(140).curve(340, -120),  # 8: table + ledge + hill
			func(b): b.flat(80).step(18).flat(140).step(16).flat(140).step(16).flat(160).step(18).flat(120).step(18).flat(150).flat(60).curve(338, -86).flat(460).ramp(175, 72).gap(310, -72).flat(700),  # 9: stairs + jump
			func(b): b.flat(420).ramp(175, 74).gap(230, -34).flat(590).gap(160, -50).flat(560).curve(140, 10).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 10: tower + seesaw
			func(b): b.curve(345, 138).flat(130).curve(385, -138).flat(380).ramp(180, 74).gap(330, -128).flat(700).curve(260, 54).flat(420).ramp(175, 74).gap(320, -74).flat(690),  # 11: hill + ledge + jump
			func(b): b.flat(340).gap(112, -16).flat(240).gap(112, -8).flat(280).gap(112, -16).flat(320).gap(112, -16).flat(320).curve(224, 56).flat(410).ramp(175, 70).gap(275, -70).flat(710).flat(440).ramp(175, 76).gap(305, -76).flat(740),  # 12: islands + double
			func(b): b.curve(400, 120).flat(240).gap(180, -60).flat(480).curve(240, -60).flat(100).bumps(3, 240, 64).flat(200).flat(80).step(18).flat(140).step(18).flat(140).step(18).flat(160).step(20).flat(120).flat(60).curve(302, -74),  # 13: table + bumps + stairs
			func(b): b.flat(100).bumps(4, 200, 54).flat(200).flat(420).ramp(175, 72).gap(310, -72).flat(690).flat(430).ramp(175, 80).gap(320, -80).flat(750),  # 14: bumps + double
		]},
		{name = "Washboard", theme = 0, par = 163, forks = {4: 2, 8: 0, 13: 1}, tip = "Too fast and you will land on your roof.", rooms = [
			func(b): b.flat(100).bumps(4, 200, 43).flat(200).flat(460).ramp(175, 64).gap(260, -64).flat(700).flat(80).step(16).flat(130).step(16).flat(150).step(16).flat(160).step(16).flat(150).flat(60).curve(272, -64),  # 1: bumps + jump + stairs
			func(b): b.flat(410).ramp(175, 66).gap(265, -66).flat(670).flat(90).block(110, 16).flat(120).block(70, 16).flat(160).block(110, 16).flat(170).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48),  # 2: jump + blocks + seesaw
			func(b): b.flat(420).ramp(175, 70).gap(205, -36).flat(620).gap(150, -44).flat(560).curve(140, 10).flat(400).ramp(165, 56).gap(205, -56).flat(620).ramp(165, 56).gap(205, -56).flat(700),  # 3: tower + hops
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(250, -83).flat(680).curve(180, -21).flat(380).ramp(180, 74).gap(300, -120).flat(700).curve(260, 46),  # 4: stairs jump + ledge
			func(b): b.curve(310, 118).flat(120).curve(350, -118).flat(100).bumps(3, 200, 46).flat(200).flat(100).bumps(3, 240, 55).flat(200),  # 5: hill + bumps + bumps
			func(b): b.flat(440).ramp(175, 72).gap(285, -72).flat(750).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(100).bumps(3, 220, 52).flat(200),  # 6: jump + seesaw + bumps
			func(b): b.flat(380).ramp(180, 74).gap(300, -124).flat(700).curve(260, 50).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).flat(680).curve(180, -21),  # 7: ledge + stairs jump
			func(b): b.flat(400).ramp(165, 56).gap(215, -56).flat(590).ramp(165, 56).gap(215, -56).flat(700).flat(90).block(100, 16).flat(130).block(120, 16).flat(130),  # 8: hops + blocks
			func(b): b.flat(100).bumps(4, 210, 52).flat(200).flat(80).step(18).flat(160).step(18).flat(130).step(18).flat(130).step(18).flat(150).step(18).flat(120).flat(60).curve(350, -90),  # 9: bumps + stairs
			func(b): b.curve(325, 130).flat(170).curve(365, -130).flat(100).bumps(5, 210, 52).flat(200).flat(420).ramp(175, 74).gap(220, -38).flat(640).gap(170, -46).flat(560).curve(140, 10),  # 10: hill + bumps + tower
			func(b): b.flat(420).ramp(175, 72).gap(305, -72).flat(750).flat(420).ramp(175, 78).gap(215, -38).flat(600).gap(170, -50).flat(560).curve(140, 10),  # 11: jump + tower
			func(b): b.flat(80).step(14).flat(140).step(16).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(270, -84).flat(680).curve(180, -22).flat(80).step(18).flat(160).step(18).flat(160).step(18).flat(150).flat(60).curve(242, -54),  # 12: stairs jump + stairs
			func(b): b.flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).curve(355, 142).flat(190).curve(395, -142).flat(100).bumps(3, 180, 47).flat(200),  # 13: seesaw + hill + bumps
			func(b): b.flat(90).block(100, 18).flat(180).block(90, 20).flat(150).flat(100).bumps(3, 210, 56).flat(200).flat(400).ramp(165, 64).gap(235, -64).flat(580).ramp(165, 64).gap(235, -64).flat(700),  # 14: blocks + bumps + hops
			func(b): b.flat(380).ramp(180, 74).gap(340, -140).flat(700).curve(260, 66).flat(80).step(18).flat(140).step(20).flat(140).step(20).flat(140).step(20).flat(140).flat(60).curve(314, -78),  # 15: ledge + stairs
			func(b): b.flat(380).ramp(180, 74).gap(330, -142).flat(700).curve(260, 68).flat(80).step(14).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(280, -85).flat(680).curve(180, -23),  # 16: ledge + stairs jump
			func(b): b.flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58).curve(330, 132).flat(170).curve(370, -132).flat(90).block(100, 20).flat(160).block(110, 20).flat(190).block(110, 20).flat(140).block(80, 20).flat(150),  # 17: seesaw + hill + blocks
		]},
		{name = "Rough Road", theme = 0, par = 192, forks = {5: 0, 10: 1, 14: 2}, tip = "Take the bumps slowly and the jumps fast.", rooms = [
			func(b): b.flat(90).block(90, 16).flat(170).block(110, 14).flat(140).flat(440).ramp(175, 68).gap(250, -68).flat(760).flat(120).boost(130).curve(494, 190).flat(260).curve(570, -190),  # 1: blocks + jump + boost hill
			func(b): b.curve(364, 108).flat(240).gap(140, -54).flat(480).curve(240, -54).flat(80).step(14).flat(140).step(14).flat(140).step(12).flat(140).flat(300).ramp(170, 62).gap(240, -82).flat(680).curve(180, -20),  # 2: table + stairs jump
			func(b): b.flat(100).bumps(3, 180, 40).flat(200).flat(420).ramp(175, 70).gap(200, -38).flat(650).gap(140, -42).flat(560).curve(140, 10),  # 3: bumps + tower
			func(b): b.flat(330).crumble(9, 58).gap(522, 0).flat(260).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(380).ramp(180, 74).gap(295, -120).flat(700).curve(260, 46),  # 4: crumble + seesaw + ledge
			func(b): b.curve(470, -196).flat(60).curve(333, 98).flat(80).curve(313, -65).curve(470, 163).flat(90).block(80, 16).flat(160).block(120, 16).flat(130),  # 5: dipper + blocks
			func(b): b.flat(430).ramp(175, 66).gap(270, -66).flat(750).flat(400).ramp(175, 68).gap(285, -68).flat(740),  # 6: double
			func(b): b.flat(400).ramp(165, 56).gap(235, -56).flat(590).ramp(165, 56).gap(235, -56).flat(700).flat(450).ramp(175, 70).gap(280, -70).flat(720),  # 7: hops + jump
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(260, -83).flat(680).curve(180, -21).flat(390).ramp(175, 74).gap(295, -74).flat(750),  # 8: stairs jump + jump
			func(b): b.flat(420).ramp(175, 76).gap(225, -36).flat(660).gap(150, -50).flat(560).curve(140, 10).flat(280).crumble(6, 58).gap(348, 0).flat(260),  # 9: tower + crumble
			func(b): b.curve(394, 118).flat(240).gap(155, -59).flat(480).curve(240, -59).flat(100).bumps(4, 230, 57).flat(200).flat(380).ramp(180, 74).gap(325, -126).flat(700).curve(260, 52),  # 10: table + bumps + ledge
			func(b): b.flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(400).ramp(165, 58).gap(235, -58).flat(580).ramp(165, 58).gap(235, -58).flat(700),  # 11: seesaw + hops
			func(b): b.curve(552, -230).flat(60).curve(391, 115).flat(80).curve(368, -76).curve(552, 191).flat(90).block(90, 18).flat(130).block(90, 20).flat(150).flat(430).ramp(175, 70).gap(280, -70).flat(750).flat(440).ramp(175, 72).gap(315, -72).flat(670),  # 12: dipper + blocks + double
			func(b): b.flat(120).boost(130).curve(572, 220).flat(260).curve(660, -220).flat(90).block(110, 18).flat(160).block(120, 18).flat(180).curve(513, -214).flat(60).curve(363, 107).flat(80).curve(342, -71).curve(513, 178),  # 13: boost hill + blocks + dipper
			func(b): b.flat(380).ramp(180, 74).gap(315, -132).flat(700).curve(260, 58).flat(420).ramp(175, 76).gap(230, -38).flat(570).gap(165, -48).flat(560).curve(140, 10),  # 14: ledge + tower
			func(b): b.curve(424, 128).flat(240).gap(170, -64).flat(480).curve(240, -64).flat(100).bumps(4, 200, 53).flat(200).flat(440).ramp(175, 78).gap(315, -78).flat(670),  # 15: table + bumps + jump
			func(b): b.flat(120).boost(130).curve(613, 236).flat(260).curve(708, -236).flat(400).ramp(165, 62).gap(260, -62).flat(580).ramp(165, 62).gap(260, -62).flat(700),  # 16: boost hill + hops
			func(b): b.flat(270).crumble(9, 58).gap(522, 0).flat(260).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(400).ramp(175, 72).gap(295, -72).flat(730).flat(410).ramp(175, 80).gap(325, -80).flat(720),  # 17: crumble + seesaw + double
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).flat(680).curve(180, -24).flat(390).ramp(175, 82).gap(325, -82).flat(710),  # 18: stairs jump + jump
			func(b): b.curve(595, -248).flat(60).curve(421, 124).flat(80).curve(396, -82).curve(595, 206).flat(380).ramp(175, 76).gap(300, -76).flat(700).flat(400).ramp(175, 82).gap(310, -82).flat(750),  # 19: dipper + double
		]},
		{name = "The Big Dipper", theme = 0, par = 313, forks = {7: 1, 13: 2, 20: 0, 26: 1}, tip = "A long one! Use each drop to get up the other side.", rooms = [
			func(b): b.curve(446, -186).flat(60).curve(316, 93).flat(80).curve(297, -62).curve(446, 155).flat(80).step(12).flat(140).step(12).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(235, -81).flat(680).curve(180, -19).curve(352, 104).flat(240).gap(145, -52).flat(480).curve(240, -52),  # 1: dipper + stairs jump + table
			func(b): b.flat(420).ramp(175, 70).gap(205, -38).flat(640).gap(135, -42).flat(560).curve(140, 10).curve(300, 108).flat(90).curve(340, -108).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48),  # 2: tower + hill + seesaw
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(230, -83).flat(680).curve(180, -21).flat(440).ramp(175, 64).gap(250, -64).flat(720).flat(440).ramp(175, 66).gap(255, -66).flat(740),  # 3: stairs jump + double
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(100).bumps(5, 200, 45).flat(200),  # 4: bridge hop + bumps
			func(b): b.flat(340).gap(106, -16).flat(290).gap(106, -16).flat(250).gap(106, -8).flat(270).curve(160, 40).flat(310).crumble(10, 58).gap(580, 0).flat(260).curve(465, -194).flat(60).curve(329, 97).flat(80).curve(310, -64).curve(465, 161),  # 5: islands + crumble + dipper
			func(b): b.flat(400).ramp(165, 56).gap(225, -56).flat(580).ramp(165, 56).gap(225, -56).flat(700).flat(380).ramp(180, 74).gap(290, -114).flat(700).curve(260, 40),  # 6: hops + ledge
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(580).ramp(165, 54).gap(215, -54).flat(700).flat(430).ramp(175, 68).gap(285, -68).flat(720).curve(499, -208).flat(60).curve(353, 104).flat(80).curve(332, -69).curve(499, 173),  # 7: hops + jump + dipper
			func(b): b.flat(120).boost(130).curve(540, 208).flat(260).curve(624, -208).flat(420).ramp(175, 72).gap(205, -38).flat(610).gap(155, -44).flat(560).curve(140, 10),  # 8: boost hill + tower
			func(b): b.flat(380).ramp(180, 74).gap(295, -122).flat(700).curve(260, 48).curve(310, 116).flat(180).curve(350, -116).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 9: ledge + hill + seesaw
			func(b): b.flat(120).boost(130).curve(561, 216).flat(260).curve(648, -216).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(255, -83).flat(680).curve(180, -21),  # 10: boost hill + stairs jump
			func(b): b.flat(400).ramp(175, 68).gap(275, -68).flat(710).flat(450).ramp(175, 70).gap(300, -70).flat(750),  # 11: double
			func(b): b.flat(100).bumps(5, 230, 57).flat(200).curve(532, -222).flat(60).curve(377, 111).flat(80).curve(355, -74).curve(532, 185),  # 12: bumps + dipper
			func(b): b.curve(406, 122).flat(240).gap(165, -61).flat(480).curve(240, -61).flat(340).gap(112, -12).flat(330).gap(112, -12).flat(270).gap(112, -16).flat(300).gap(112, -16).flat(310).curve(224, 56).flat(290).crumble(7, 58).gap(406, 0).flat(310),  # 13: table + islands + crumble
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(400).ramp(165, 58).gap(245, -58).flat(610).ramp(165, 58).gap(245, -58).flat(700),  # 14: bridge hop + hops
			func(b): b.curve(528, -220).flat(60).curve(374, 110).flat(80).curve(352, -73).curve(528, 183).flat(390).ramp(175, 74).gap(285, -74).flat(700).flat(340).gap(108, -16).flat(270).gap(108, -16).flat(270).gap(108, -8).flat(260).curve(160, 40),  # 15: dipper + jump + islands
			func(b): b.flat(340).gap(110, -16).flat(260).gap(110, -12).flat(310).gap(110, -8).flat(240).curve(144, 36).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).curve(504, -210).flat(60).curve(357, 105).flat(80).curve(336, -70).curve(504, 175),  # 16: islands + seesaw + dipper
			func(b): b.flat(400).ramp(165, 62).gap(250, -62).flat(610).ramp(165, 62).gap(250, -62).flat(700).flat(100).bumps(3, 230, 60).flat(200),  # 17: hops + bumps
			func(b): b.flat(340).gap(114, -16).flat(290).gap(114, -8).flat(290).gap(114, -16).flat(290).gap(114, -8).flat(240).curve(192, 48).curve(552, -230).flat(60).curve(391, 115).flat(80).curve(368, -76).curve(552, 191).flat(420).ramp(175, 74).gap(230, -30).flat(620).gap(160, -54).flat(560).curve(140, 10),  # 18: islands + dipper + tower
			func(b): b.flat(120).boost(130).curve(582, 224).flat(260).curve(672, -224).curve(424, 128).flat(240).gap(170, -64).flat(480).curve(240, -64).flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 19: boost hill + table + bridge hop
			func(b): b.flat(440).ramp(175, 72).gap(285, -72).flat(690).flat(420).ramp(175, 82).gap(315, -82).flat(670).curve(340, 136).flat(190).curve(380, -136),  # 20: double + hill
			func(b): b.flat(380).ramp(180, 74).gap(355, -148).flat(700).curve(260, 74).flat(320).crumble(8, 58).gap(464, 0).flat(240).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).flat(680).curve(180, -24),  # 21: ledge + crumble + stairs jump
			func(b): b.flat(400).ramp(175, 78).gap(315, -78).flat(760).flat(420).ramp(175, 76).gap(315, -76).flat(680).flat(420).ramp(175, 76).gap(310, -76).flat(670),  # 22: jump + double
			func(b): b.flat(420).ramp(175, 78).gap(230, -32).flat(570).gap(180, -56).flat(560).curve(140, 10).curve(561, -234).flat(60).curve(397, 117).flat(80).curve(374, -78).curve(561, 195),  # 23: tower + dipper
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).curve(532, -222).flat(60).curve(377, 111).flat(80).curve(355, -74).curve(532, 185),  # 24: bridge hop + dipper
			func(b): b.flat(420).ramp(175, 78).gap(340, -78).flat(750).flat(340).gap(122, -16).flat(330).gap(122, -12).flat(260).gap(122, -8).flat(280).curve(144, 36),  # 25: jump + islands
			func(b): b.flat(400).ramp(165, 68).gap(275, -68).flat(580).ramp(165, 68).gap(275, -68).flat(700).curve(466, 142).flat(240).gap(175, -71).flat(480).curve(240, -71),  # 26: hops + table
			func(b): b.curve(350, 140).flat(150).curve(390, -140).flat(100).bumps(4, 190, 55).flat(200).flat(270).crumble(7, 58).gap(406, 0).flat(280),  # 27: hill + bumps + crumble
			func(b): b.flat(80).step(18).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(300, -87).flat(680).curve(180, -25).flat(120).curve(190, 60).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -60),  # 28: stairs jump + seesaw
			func(b): b.flat(120).boost(130).curve(681, 262).flat(260).curve(786, -262).flat(380).ramp(180, 74).gap(365, -150).flat(700).curve(260, 76),  # 29: boost hill + ledge
			func(b): b.flat(120).boost(130).curve(691, 266).flat(260).curve(798, -266).flat(400).ramp(165, 66).gap(280, -66).flat(610).ramp(165, 66).gap(280, -66).flat(700),  # 30: boost hill + hops
			func(b): b.curve(638, -266).flat(60).curve(452, 133).flat(80).curve(425, -88).curve(638, 221).flat(400).ramp(165, 54).gap(240, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 31: dipper + bridge hop
			func(b): b.curve(496, 152).flat(240).gap(195, -76).flat(480).curve(240, -76).flat(340).gap(132, -8).flat(320).gap(132, -8).flat(240).gap(132, -16).flat(260).gap(132, -16).flat(320).curve(192, 48),  # 32: table + islands
			func(b): b.flat(80).step(18).flat(140).step(16).flat(140).step(18).flat(140).flat(300).ramp(170, 62).gap(285, -88).flat(680).curve(180, -26).flat(420).ramp(175, 86).gap(245, -34).flat(660).gap(190, -62).flat(560).curve(140, 10),  # 33: stairs jump + tower
		]},
		{name = "First Frost", theme = 1, par = 21, forks = {1: 2, 2: 0}, tip = "Ice has no grip, so get your speed up first.", rooms = [  # the 30 second starter
			func(b): b.flat(340).ice_start().curve(320, 45).flat(140).curve(300, -45).ice_end().flat(540).ramp(175, 56).gap(200, -56).flat(700),
			func(b): b.flat(120).curve(190, 42).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -42).flat(280).crumble(6, 58).gap(348, 0).flat(300),
			func(b): b.flat(420).ramp(175, 60).gap(220, -60).flat(800).bumps(3, 220, 38).flat(200),
		]},
		{name = "Seesaw", theme = 1, par = 52, forks = {2: 0, 3: 1}, tip = "Roll past the middle and let it tip.", rooms = [
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(380).ramp(180, 74).gap(275, -108).flat(700).curve(260, 34).flat(390).ramp(175, 64).gap(235, -64).flat(720),  # 1: seesaw + ledge + jump
			func(b): b.flat(380).ramp(180, 74).gap(280, -112).flat(700).curve(260, 38).flat(120).ice_start().curve(240, -80).flat(120).ice_end().block(80, 14).flat(140).block(120, 12).flat(130).curve(240, 80),  # 2: ledge + ice blocks
			func(b): b.flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(110, 14).flat(140).block(110, 14).flat(150).curve(234, 78).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(220, -62).flat(480).ice_start().flat(240).ice_end().flat(80),  # 3: ice blocks + seesaw + ice jump
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(100).bumps(4, 200, 46).flat(200).flat(380).ramp(180, 74).gap(300, -118).flat(700).curve(260, 44),  # 4: seesaw2 + bumps + ledge
			func(b): b.flat(120).ice_start().curve(252, -84).flat(120).ice_end().block(80, 14).flat(140).block(90, 14).flat(160).curve(252, 84).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(100).bumps(3, 220, 53).flat(200),  # 5: ice blocks + seesaw + bumps
		]},
		{name = "Cold Start", theme = 1, par = 84, forks = {2: 1, 5: 2}, tip = "Roll over the ice. Turning the wheels does not help much.", rooms = [
			func(b): b.flat(340).ice_start().curve(320, 52).flat(110).curve(300, -52).ice_end().flat(140).flat(320).ice_start().bumps(3, 230, 26).ice_end().flat(120).flat(400).ramp(165, 52).gap(200, -52).flat(580).ramp(165, 52).gap(200, -52).flat(700),  # 1: ice hill + ice bumps + hops
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 60).gap(220, -60).flat(480).ice_start().flat(240).ice_end().flat(80).flat(430).ramp(175, 66).gap(240, -66).flat(700).flat(100).bumps(4, 210, 44).flat(200).flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46),  # 2: ice jump + jump + bumps + seesaw
			func(b): b.flat(260).crumble(8, 58).gap(464, 0).flat(250).flat(100).bumps(4, 210, 46).flat(200).flat(340).ice_start().curve(320, 58).flat(180).curve(300, -58).ice_end().flat(140),  # 3: crumble + bumps + ice hill
			func(b): b.flat(400).ramp(165, 54).gap(215, -54).flat(610).ramp(165, 54).gap(215, -54).flat(700).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).flat(450).ramp(175, 68).gap(275, -68).flat(760),  # 4: hops + seesaw + jump
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(235, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 56).gap(220, -56).flat(590).ramp(165, 56).gap(220, -56).flat(700),  # 5: ice jump + hops
			func(b): b.flat(340).ice_start().curve(320, 60).flat(110).curve(300, -60).ice_end().flat(140).flat(320).ice_start().bumps(3, 230, 30).ice_end().flat(120).flat(100).bumps(3, 190, 46).flat(200),  # 6: ice hill + ice bumps + bumps
			func(b): b.flat(400).ramp(165, 58).gap(225, -58).flat(560).ramp(165, 58).gap(225, -58).flat(700).flat(310).crumble(9, 58).gap(522, 0).flat(300).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(240, -64).flat(480).ice_start().flat(240).ice_end().flat(80),  # 7: hops + crumble + seesaw + ice jump
		]},
		{name = "Crumble Bridge", theme = 1, par = 116, forks = {4: 2, 8: 0}, tip = "The planks fall. Do not stop.", rooms = [
			func(b): b.flat(320).crumble(8, 58).gap(464, 0).flat(330).flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300).flat(120).ice_start().curve(228, -76).flat(120).ice_end().block(110, 14).flat(150).block(120, 12).flat(140).curve(228, 76).flat(290).crumble(7, 58).gap(406, 0).flat(280),  # 1: crumble + crumble2 + ice blocks + crumble
			func(b): b.flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48).flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(110, 14).flat(120).block(110, 14).flat(160).curve(234, 78).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).flat(700),  # 2: seesaw + ice blocks + crumble jump
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(235, -64).flat(480).ice_start().flat(240).ice_end().flat(80).flat(100).bumps(4, 230, 52).flat(200).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 3: ice jump + bumps + bridge hop
			func(b): b.flat(380).ramp(180, 74).gap(295, -118).flat(700).curve(260, 44).flat(420).ramp(175, 72).gap(215, -38).flat(590).gap(145, -44).flat(560).curve(140, 10),  # 4: ledge + tower
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 64).gap(245, -64).flat(480).ice_start().flat(240).ice_end().flat(80),  # 5: bridge hop + ice jump
			func(b): b.flat(380).ramp(180, 74).gap(305, -118).flat(700).curve(260, 44).flat(120).ice_start().curve(246, -82).flat(120).ice_end().block(110, 14).flat(150).block(100, 14).flat(120).curve(246, 82),  # 6: ledge + ice blocks
			func(b): b.flat(420).ramp(175, 72).gap(215, -30).flat(620).gap(155, -52).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(270, -66).flat(700),  # 7: tower + crumble jump
			func(b): b.flat(300).crumble(7, 58).gap(406, 0).flat(270).flat(120).ice_start().curve(276, -92).flat(120).ice_end().block(90, 16).flat(170).block(110, 16).flat(160).curve(276, 92).flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 8: crumble + ice blocks + crumble2 + seesaw
			func(b): b.flat(100).bumps(5, 220, 56).flat(200).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).flat(700),  # 9: bumps + crumble jump
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(250, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(380).ramp(180, 74).gap(315, -126).flat(700).curve(260, 52),  # 10: ice jump + ledge
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(290).crumble(9, 58).gap(522, 0).flat(320).flat(120).ice_start().curve(300, -100).flat(120).ice_end().block(110, 14).flat(160).block(100, 16).flat(150).curve(300, 100),  # 11: bridge hop + crumble + ice blocks
			func(b): b.flat(100).bumps(5, 240, 63).flat(200).flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(280).crumble(6, 60).gap(360, 0).flat(150).crumble(5, 60).gap(300, 0).flat(300),  # 12: bumps + seesaw + crumble2
		]},
		{name = "Frozen Steps", theme = 1, par = 138, forks = {5: 0, 9: 1}, tip = "Climb gently, then use the ice to speed up.", rooms = [
			func(b): b.flat(80).step(14).flat(130).step(16).flat(140).step(16).flat(150).flat(60).curve(218, -46).flat(100).bumps(4, 190, 41).flat(200).flat(400).ramp(165, 54).gap(210, -54).flat(580).ramp(165, 54).gap(210, -54).flat(700),  # 1: stairs + bumps + hops
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(160).step(16).flat(150).flat(60).curve(272, -64).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(230, -62).flat(480).ice_start().flat(240).ice_end().flat(80),  # 2: stairs + ice jump
			func(b): b.flat(380).ramp(180, 74).gap(285, -118).flat(700).curve(260, 44).flat(120).curve(190, 48).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -48),  # 3: ledge + seesaw
			func(b): b.flat(80).ice_start().curve(456, -152).flat(160).ice_end().curve(456, 152).flat(120).ice_start().curve(252, -84).flat(120).ice_end().block(90, 14).flat(170).block(80, 14).flat(120).curve(252, 84).flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).flat(680).curve(180, -21),  # 4: ice slide + ice blocks + stairs jump
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(80).step(16).flat(140).step(18).flat(140).step(16).flat(120).step(16).flat(150).flat(60).curve(278, -66),  # 5: bridge hop + stairs
			func(b): b.flat(80).ice_start().curve(462, -154).flat(160).ice_end().curve(462, 154).flat(400).ramp(165, 56).gap(230, -56).flat(590).ramp(165, 56).gap(230, -56).flat(700),  # 6: ice slide + hops
			func(b): b.flat(380).ramp(180, 74).gap(315, -128).flat(700).curve(260, 54).flat(100).bumps(5, 210, 51).flat(200),  # 7: ledge + bumps
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(245, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 8: ice jump + bridge hop
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(120).ice_start().curve(294, -98).flat(120).ice_end().block(90, 16).flat(160).block(80, 14).flat(140).curve(294, 98),  # 9: seesaw + ice blocks
			func(b): b.flat(80).step(16).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(270, -84).flat(680).curve(180, -22).flat(380).ramp(180, 74).gap(315, -126).flat(700).curve(260, 52),  # 10: stairs jump + ledge
			func(b): b.flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(400).ramp(165, 58).gap(235, -58).flat(620).ramp(165, 58).gap(235, -58).flat(700),  # 11: seesaw + hops
			func(b): b.flat(80).step(20).flat(120).step(18).flat(130).step(20).flat(130).step(18).flat(120).flat(60).curve(308, -76).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -86).flat(680).curve(180, -24),  # 12: stairs + stairs jump
			func(b): b.flat(120).ice_start().curve(294, -98).flat(120).ice_end().block(110, 16).flat(160).block(120, 16).flat(140).curve(294, 98).flat(400).ramp(165, 54).gap(225, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 13: ice blocks + bridge hop
			func(b): b.flat(80).ice_start().curve(552, -184).flat(160).ice_end().curve(552, 184).flat(100).bumps(3, 230, 63).flat(200).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 70).gap(275, -70).flat(480).ice_start().flat(240).ice_end().flat(80),  # 14: ice slide + bumps + ice jump
		]},
		{name = "Moon Buggy", theme = 1, par = 167, forks = {5: 1, 10: 2, 14: 0}, g = 300, tip = "Even less gravity here. Land on your wheels.", rooms = [
			func(b): b.flat(380).ramp(185, 66).gap(345, -66).flat(860).curve(270, 96).flat(160).curve(310, -96),  # 1: moon jump + hill
			func(b): b.flat(330).crumble(10, 58).gap(580, 0).flat(240).flat(200).bumps(2, 270, 44).flat(260).curve(388, -116).flat(140).curve(418, 116),  # 2: crumble + moon bumps + valley
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(620).ramp(165, 54).gap(200, -54).flat(700),  # 3: hops
			func(b): b.curve(340, 100).flat(240).gap(135, -50).flat(480).curve(240, -50).flat(380).ramp(185, 70).gap(360, -70).flat(860),  # 4: table + moon jump
			func(b): b.flat(380).ramp(185, 70).gap(365, -70).flat(860).curve(346, 102).flat(240).gap(145, -51).flat(480).curve(240, -51),  # 5: moon jump + table
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(560).ramp(165, 54).gap(210, -54).flat(700).flat(380).ramp(185, 72).gap(395, -72).flat(860),  # 6: hops + moon jump
			func(b): b.flat(300).crumble(10, 58).gap(580, 0).flat(270).curve(305, 122).flat(150).curve(345, -122).flat(200).bumps(2, 270, 50).flat(260).curve(442, -134).flat(100).curve(472, 134),  # 7: crumble + hill + moon bumps + valley
			func(b): b.flat(380).ramp(185, 74).gap(400, -74).flat(860).curve(484, -148).flat(80).curve(514, 148).flat(400).ramp(165, 56).gap(215, -56).flat(620).ramp(165, 56).gap(215, -56).flat(700),  # 8: moon jump + valley + hops
			func(b): b.curve(310, 118).flat(130).curve(350, -118).flat(200).bumps(2, 270, 52).flat(260).flat(330).crumble(10, 58).gap(580, 0).flat(270).flat(380).ramp(185, 74).gap(405, -74).flat(860),  # 9: hill + moon bumps + crumble + moon jump
			func(b): b.curve(412, 124).flat(240).gap(150, -62).flat(480).curve(240, -62).flat(380).ramp(185, 78).gap(400, -78).flat(860),  # 10: table + moon jump
			func(b): b.flat(200).bumps(2, 270, 54).flat(260).curve(394, 118).flat(240).gap(165, -59).flat(480).curve(240, -59),  # 11: moon bumps + table
			func(b): b.flat(380).ramp(185, 76).gap(440, -76).flat(860).curve(544, -168).flat(110).curve(574, 168),  # 12: moon jump + valley
			func(b): b.flat(380).ramp(185, 80).gap(405, -80).flat(860).curve(365, 146).flat(100).curve(405, -146),  # 13: moon jump + hill
			func(b): b.flat(400).ramp(165, 58).gap(240, -58).flat(600).ramp(165, 58).gap(240, -58).flat(700).flat(310).crumble(10, 58).gap(580, 0).flat(250),  # 14: hops + crumble
			func(b): b.curve(412, 124).flat(240).gap(180, -62).flat(480).curve(240, -62).curve(365, 146).flat(150).curve(405, -146).flat(400).ramp(165, 60).gap(265, -60).flat(580).ramp(165, 60).gap(265, -60).flat(700),  # 15: table + hill + hops
			func(b): b.flat(200).bumps(2, 270, 54).flat(260).curve(520, -160).flat(100).curve(550, 160).flat(380).ramp(185, 82).gap(435, -82).flat(860),  # 16: moon bumps + valley + moon jump
			func(b): b.flat(270).crumble(9, 58).gap(522, 0).flat(320).flat(380).ramp(185, 82).gap(455, -82).flat(860),  # 17: crumble + moon jump
			func(b): b.curve(370, 148).flat(150).curve(410, -148).flat(200).bumps(2, 270, 54).flat(260).flat(380).ramp(185, 86).gap(475, -86).flat(860),  # 18: hill + moon bumps + moon jump
			func(b): b.curve(628, -196).flat(80).curve(658, 196).curve(472, 144).flat(240).gap(180, -72).flat(480).curve(240, -72).flat(400).ramp(165, 62).gap(270, -62).flat(580).ramp(165, 62).gap(270, -62).flat(700),  # 19: valley + table + hops
		]},
		{name = "Avalanche", theme = 1, par = 192, forks = {5: 2, 10: 0, 14: 1}, tip = "Down the ice, and straight up the other side.", rooms = [
			func(b): b.flat(80).ice_start().curve(438, -146).flat(160).ice_end().curve(438, 146).flat(400).ramp(175, 66).gap(265, -66).flat(730).flat(340).ice_start().curve(320, 56).flat(140).curve(300, -56).ice_end().flat(140).flat(120).boost(130).curve(509, 196).flat(260).curve(588, -196),  # 1: ice slide + jump + ice hill + boost hill
			func(b): b.flat(390).ramp(175, 64).gap(250, -64).flat(730).flat(400).ramp(175, 70).gap(270, -70).flat(670).flat(340).gap(96, -16).flat(290).gap(96, -8).flat(260).gap(96, -8).flat(310).gap(96, -8).flat(250).curve(160, 40),  # 2: double + islands
			func(b): b.flat(380).ramp(180, 74).gap(290, -112).flat(700).curve(260, 38).flat(420).ramp(175, 68).gap(205, -34).flat(630).gap(140, -44).flat(560).curve(140, 10),  # 3: ledge + tower
			func(b): b.flat(120).ice_start().curve(240, -80).flat(120).ice_end().block(90, 14).flat(130).block(110, 14).flat(130).curve(240, 80).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 4: ice blocks + seesaw2
			func(b): b.flat(100).bumps(4, 210, 49).flat(200).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(235, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).flat(700),  # 5: bumps + ice jump + crumble jump
			func(b): b.flat(120).boost(130).curve(514, 198).flat(260).curve(594, -198).flat(400).ramp(165, 56).gap(230, -56).flat(610).ramp(165, 56).gap(230, -56).flat(700),  # 6: boost hill + hops
			func(b): b.flat(80).ice_start().curve(480, -160).flat(160).ice_end().curve(480, 160).flat(420).ramp(175, 70).gap(210, -30).flat(650).gap(155, -50).flat(560).curve(140, 10),  # 7: ice slide + tower
			func(b): b.flat(420).ramp(175, 72).gap(280, -72).flat(740).flat(460).ramp(175, 70).gap(295, -70).flat(700),  # 8: double
			func(b): b.flat(80).ice_start().curve(498, -166).flat(160).ice_end().curve(498, 166).flat(120).boost(130).curve(535, 206).flat(260).curve(618, -206).flat(380).ramp(180, 74).gap(300, -132).flat(700).curve(260, 58),  # 9: ice slide + boost hill + ledge
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(100).bumps(4, 210, 53).flat(200),  # 10: seesaw2 + bumps
			func(b): b.flat(420).ramp(175, 76).gap(220, -36).flat(660).gap(160, -50).flat(560).curve(140, 10).flat(340).ice_start().curve(320, 64).flat(120).curve(300, -64).ice_end().flat(140).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).flat(700),  # 11: tower + ice hill + crumble jump
			func(b): b.flat(340).gap(120, -16).flat(330).gap(120, -12).flat(300).gap(120, -16).flat(290).curve(176, 44).flat(400).ramp(165, 60).gap(245, -60).flat(560).ramp(165, 60).gap(245, -60).flat(700),  # 12: islands + hops
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 68).gap(260, -68).flat(480).ice_start().flat(240).ice_end().flat(80).flat(120).ice_start().curve(300, -100).flat(120).ice_end().block(110, 14).flat(130).block(100, 16).flat(130).curve(300, 100),  # 13: ice jump + ice blocks
			func(b): b.flat(80).ice_start().curve(546, -182).flat(160).ice_end().curve(546, 182).flat(390).ramp(175, 74).gap(285, -74).flat(680).flat(430).ramp(175, 80).gap(330, -80).flat(680),  # 14: ice slide + double
			func(b): b.flat(100).bumps(4, 220, 60).flat(200).flat(400).ramp(165, 62).gap(235, -62).flat(590).ramp(165, 62).gap(235, -62).flat(700),  # 15: bumps + hops
			func(b): b.flat(120).ice_start().curve(294, -98).flat(120).ice_end().block(120, 16).flat(160).block(110, 16).flat(160).curve(294, 98).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 16: ice blocks + seesaw2
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).flat(700).flat(420).ramp(175, 80).gap(230, -30).flat(610).gap(175, -60).flat(560).curve(140, 10),  # 17: crumble jump + tower
			func(b): b.flat(340).ice_start().curve(320, 74).flat(130).curve(300, -74).ice_end().flat(140).flat(340).gap(128, -8).flat(250).gap(128, -16).flat(290).gap(128, -8).flat(240).curve(140, 32).flat(120).boost(130).curve(618, 238).flat(260).curve(714, -238),  # 18: ice hill + islands + boost hill
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 72).gap(300, -72).flat(480).ice_start().flat(240).ice_end().flat(80).flat(380).ramp(180, 74).gap(360, -146).flat(700).curve(260, 72),  # 19: ice jump + ledge
		]},
		{name = "Black Ice", theme = 1, more_cans = [4, 40], par = 309, forks = {7: 0, 14: 1, 21: 2, 28: 0}, tip = "A long one! No grip on the ice, so bring speed with you.", rooms = [
			func(b): b.flat(340).ice_start().curve(320, 56).flat(170).curve(300, -56).ice_end().flat(140).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 62).gap(215, -62).flat(480).ice_start().flat(240).ice_end().flat(80).flat(340).gap(98, -12).flat(300).gap(98, -16).flat(310).gap(98, -12).flat(240).gap(98, -8).flat(310).curve(192, 48),  # 1: ice hill + ice jump + islands
			func(b): b.flat(80).ice_start().curve(444, -148).flat(160).ice_end().curve(444, 148).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 60).gap(225, -60).flat(480).ice_start().flat(240).ice_end().flat(80).flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 2: ice slide + ice jump + bridge hop
			func(b): b.flat(340).ice_start().curve(320, 56).flat(140).curve(300, -56).ice_end().flat(140).flat(120).ice_start().curve(234, -78).flat(120).ice_end().block(120, 14).flat(130).block(100, 14).flat(140).curve(234, 78),  # 3: ice hill + ice blocks
			func(b): b.flat(320).ice_start().bumps(3, 230, 28).ice_end().flat(120).flat(400).ramp(165, 54).gap(215, -54).flat(600).ramp(165, 54).gap(215, -54).flat(700),  # 4: ice bumps + hops
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).flat(680).curve(180, -21).flat(120).boost(130).curve(509, 196).flat(260).curve(588, -196),  # 5: stairs jump + boost hill
			func(b): b.flat(380).ramp(180, 74).gap(285, -116).flat(700).curve(260, 42).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).flat(700),  # 6: ledge + crumble jump
			func(b): b.flat(390).ramp(175, 70).gap(285, -70).flat(700).flat(420).ramp(175, 72).gap(205, -38).flat(560).gap(150, -44).flat(560).curve(140, 10),  # 7: jump + tower
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 8: ferry
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 9: lift
			func(b): b.flat(100).bumps(3, 200, 48).flat(200).flat(120).ice_start().curve(270, -90).flat(120).ice_end().block(90, 14).flat(120).block(100, 14).flat(150).curve(270, 90),  # 10: bumps + ice blocks
			func(b): b.flat(380).ramp(180, 74).gap(295, -124).flat(700).curve(260, 50).flat(400).ramp(165, 56).gap(220, -56).flat(620).ramp(165, 56).gap(220, -56).flat(700),  # 11: ledge + hops
			func(b): b.flat(120).ice_start().curve(258, -86).flat(120).ice_end().block(110, 14).flat(150).block(120, 14).flat(160).curve(258, 86).flat(420).ramp(175, 72).gap(225, -36).flat(620).gap(150, -46).flat(560).curve(140, 10),  # 12: ice blocks + tower
			func(b): b.flat(120).boost(130).curve(540, 208).flat(260).curve(624, -208).flat(340).ice_start().curve(320, 66).flat(160).curve(300, -66).ice_end().flat(140),  # 13: boost hill + ice hill
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 6.0}).flat(260),  # 14: ferry
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(265, -66).flat(700).flat(420).ramp(175, 76).gap(230, -36).flat(580).gap(160, -50).flat(560).curve(140, 10),  # 15: crumble jump + tower
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 16: lift
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(340).gap(112, -16).flat(290).gap(112, -8).flat(270).gap(112, -8).flat(250).curve(140, 32).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(270, -86).flat(680).curve(180, -24),  # 17: bridge hop + islands + stairs jump
			func(b): b.flat(390).ramp(175, 74).gap(295, -74).flat(730).flat(80).ice_start().curve(504, -168).flat(160).ice_end().curve(504, 168).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(320).ice_start().bumps(3, 230, 30).ice_end().flat(120),  # 18: jump + ice slide + bridge hop + ice bumps
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 66).gap(275, -66).flat(480).ice_start().flat(240).ice_end().flat(80).flat(100).bumps(3, 230, 61).flat(200).flat(120).ice_start().curve(282, -94).flat(120).ice_end().block(100, 16).flat(130).block(110, 16).flat(130).curve(282, 94),  # 19: ice jump + bumps + ice blocks
			func(b): b.flat(420).ramp(175, 80).gap(225, -40).flat(590).gap(170, -50).flat(560).curve(140, 10).flat(120).ice_start().curve(312, -104).flat(120).ice_end().block(90, 16).flat(160).block(100, 16).flat(170).curve(312, 104),  # 20: tower + ice blocks
			func(b): b.flat(100).bumps(5, 210, 57).flat(200).flat(340).ice_start().curve(320, 68).flat(130).curve(300, -68).ice_end().flat(140).flat(80).ice_start().curve(546, -182).flat(160).ice_end().curve(546, 182),  # 21: bumps + ice hill + ice slide
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(275, -86).flat(680).curve(180, -24).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).flat(700),  # 22: stairs jump + crumble jump
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 23: ferry
			func(b): b.flat(410).ramp(175, 84).gap(340, -84).flat(740).flat(340).gap(114, -16).flat(250).gap(114, -16).flat(270).gap(114, -8).flat(280).curve(160, 40),  # 24: jump + islands
			func(b): b.flat(150).gap(230, 100).platform({x = -115, up = -50, w = 216, ay = 54, T = 5.5}).flat(240).curve(300, -100),  # 25: lift
			func(b): b.flat(400).ramp(165, 62).gap(250, -62).flat(560).ramp(165, 62).gap(250, -62).flat(700).flat(400).ramp(165, 54).gap(230, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 26: hops + bridge hop
			func(b): b.flat(120).ice_start().curve(330, -110).flat(120).ice_end().block(110, 16).flat(160).block(110, 18).flat(150).curve(330, 110).flat(320).ice_start().bumps(3, 230, 30).ice_end().flat(120).flat(120).boost(130).curve(629, 242).flat(260).curve(726, -242),  # 27: ice blocks + ice bumps + boost hill
			func(b): b.flat(380).ramp(180, 74).gap(350, -150).flat(700).curve(260, 76).flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 70).gap(275, -70).flat(480).ice_start().flat(240).ice_end().flat(80),  # 28: ledge + ice jump
			func(b): b.flat(420).ramp(175, 84).gap(235, -30).flat(570).gap(185, -64).flat(560).curve(140, 10),  # 29: tower
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 30: lift
			func(b): b.flat(120).ice_start().curve(348, -116).flat(120).ice_end().block(100, 16).flat(150).block(120, 18).flat(130).curve(348, 116).flat(100).bumps(5, 230, 68).flat(200).flat(340).ice_start().curve(320, 72).flat(120).curve(300, -72).ice_end().flat(140),  # 31: ice blocks + bumps + ice hill
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).flat(700).flat(400).ramp(165, 66).gap(270, -66).flat(600).ramp(165, 66).gap(270, -66).flat(700),  # 32: crumble jump + hops
			func(b): b.flat(120).ice_start().curve(336, -112).flat(120).ice_end().block(100, 18).flat(160).block(100, 18).flat(160).curve(336, 112),  # 33: ice blocks
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 6.0}).flat(260),  # 34: ferry
			func(b): b.flat(420).ice_start().flat(180).ice_end().flat(80).ramp(170, 72).gap(275, -72).flat(480).ice_start().flat(240).ice_end().flat(80).flat(390).ramp(175, 84).gap(350, -84).flat(700).flat(120).boost(130).curve(670, 258).flat(260).curve(774, -258).flat(80).ice_start().curve(534, -178).flat(160).ice_end().curve(534, 178),  # 35: ice jump + jump + boost hill + ice slide
		]},
		{name = "Small Spark", theme = 2, par = 21, forks = {1: 1, 2: 2}, tip = "Wait for the fire to go down, then drive.", rooms = [  # the 30 second starter
			func(b): b.flat(300).geyser(0, 60, 2.7, 0.3).flat(680).ramp(175, 58).gap(210, -58).flat(700),
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(480, -74).flat(1150),
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 0.8).flat(700).ramp(175, 60).gap(220, -60).flat(700),
		]},
		{name = "Hot Rocks", theme = 2, par = 52, forks = {2: 2, 5: 0}, tip = "The ground bubbles before the fire comes up.", rooms = [
			func(b): b.flat(300).geyser(0, 60, 2.7, 0).flat(280).flat(430).ramp(175, 64).gap(245, -64).flat(710).flat(140).boost(130).ramp(210, 74).gap(560, -74).flat(1150),  # 1: geyser + jump + boost
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330).flat(410).ramp(175, 66).gap(250, -66).flat(730),  # 2: geyser3 + jump
			func(b): b.flat(300).geyser(0, 80, 2.4, 0).flat(280).flat(430).ramp(175, 64).gap(240, -64).flat(750).geyser(0, 70, 2.6, 0.6).flat(280).flat(450).ramp(175, 66).gap(255, -66).flat(710),  # 3: geyser + jump geyser + jump
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(300).geyser(0, 70, 2.4, 0.3).flat(280).flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330),  # 4: boost + geyser + geyser3
			func(b): b.flat(400).ramp(175, 66).gap(260, -66).flat(710).geyser(0, 70, 2.6, 0).flat(280).flat(460).ramp(175, 70).gap(260, -70).flat(750),  # 5: jump geyser + jump
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(410).ramp(175, 66).gap(265, -66).flat(740).geyser(0, 70, 2.6, 0.3).flat(280),  # 6: geyser3 + jump geyser
			func(b): b.flat(300).geyser(0, 70, 2.4, 0).flat(280).flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150).flat(410).ramp(175, 66).gap(255, -66).flat(760).geyser(0, 70, 2.6, 0.6).flat(280),  # 7: geyser + boost + jump geyser
		]},
		{name = "Steam Jump", theme = 2, par = 84, forks = {3: 0, 6: 1}, tip = "Jump first, then watch for the fire.", rooms = [
			func(b): b.flat(460).ramp(175, 60).gap(230, -60).flat(680).geyser(0, 70, 2.6, 0.6).flat(280).flat(430).ramp(175, 62).gap(235, -62).flat(680),  # 1: jump geyser + jump
			func(b): b.flat(420).ramp(175, 64).gap(230, -64).flat(720).geyser(0, 70, 2.6, 0).flat(280).flat(100).bumps(5, 190, 40).flat(200),  # 2: jump geyser + bumps
			func(b): b.flat(400).ramp(165, 54).gap(205, -54).flat(580).ramp(165, 54).gap(205, -54).flat(700).flat(140).boost(130).ramp(210, 74).gap(560, -74).flat(1150),  # 3: hops + boost
			func(b): b.flat(300).geyser(0, 70, 2.7, 0).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.7, 0).flat(280).flat(300).geyser(0, 80, 2.7, 0.3).flat(280).flat(300).hammer(0, 275, 215, 1.2, 2.9, 0.8).flat(280).flat(100).bumps(3, 190, 42).flat(200),  # 4: geyser + hammer + geyser + hammer + bumps
			func(b): b.flat(390).ramp(175, 68).gap(275, -68).flat(700).flat(400).ramp(175, 66).gap(250, -66).flat(750).geyser(0, 70, 2.6, 0.6).flat(280),  # 5: jump + jump geyser
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150).flat(400).ramp(165, 58).gap(230, -58).flat(600).ramp(165, 58).gap(230, -58).flat(700),  # 6: boost + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(400).ramp(165, 56).gap(225, -56).flat(600).ramp(165, 56).gap(225, -56).flat(700),  # 7: boost + hops
			func(b): b.flat(400).ramp(175, 76).gap(305, -76).flat(710).flat(100).bumps(5, 210, 52).flat(200),  # 8: jump + bumps
			func(b): b.flat(300).geyser(0, 80, 2.4, 0.6).flat(280).flat(450).ramp(175, 70).gap(275, -70).flat(750).geyser(0, 70, 2.6, 0.3).flat(280),  # 9: geyser + jump geyser
		]},
		{name = "Hammer Time", theme = 2, par = 107, forks = {4: 1, 8: 2}, tip = "Stop, watch the swing, then go.", rooms = [
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.7, 0).flat(280).flat(430).ramp(175, 68).gap(250, -68).flat(720).flat(280).crumble(10, 58).gap(580, 0).flat(250),  # 1: hammer + jump + crumble
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.7, 0.8).flat(280).flat(400).ramp(165, 52).gap(205, -52).flat(620).ramp(165, 52).gap(205, -52).flat(700),  # 2: hammer + hops
			func(b): b.flat(390).ramp(175, 66).gap(235, -66).flat(700).geyser(0, 70, 2.6, 0.3).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 3: jump geyser + hammer2
			func(b): b.flat(100).bumps(5, 220, 50).flat(200).flat(450).ramp(175, 66).gap(240, -66).flat(710).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(440).ramp(175, 66).gap(250, -66).flat(680).geyser(0, 70, 2.6, 0).flat(280),  # 4: bumps + jump hammer + jump geyser
			func(b): b.flat(300).hammer(0, 275, 215, 1.2, 2.9, 2.4).flat(280).flat(100).bumps(4, 190, 44).flat(200).flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 5: hammer + bumps + hammer2
			func(b): b.flat(440).ramp(175, 66).gap(250, -66).flat(760).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(400).ramp(165, 56).gap(220, -56).flat(580).ramp(165, 56).gap(220, -56).flat(700),  # 6: jump hammer + hops
			func(b): b.flat(420).ramp(175, 70).gap(280, -70).flat(690).flat(300).crumble(8, 58).gap(464, 0).flat(260).flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280),  # 7: jump + crumble + hammer2
			func(b): b.flat(420).ramp(175, 70).gap(290, -70).flat(690).flat(300).hammer(0, 275, 215, 1.2, 2.9, 0).flat(280).flat(100).bumps(5, 220, 54).flat(200),  # 8: jump + hammer + bumps
			func(b): b.flat(400).ramp(165, 58).gap(230, -58).flat(570).ramp(165, 58).gap(230, -58).flat(700),  # 9: hops
			func(b): b.flat(410).ramp(175, 70).gap(265, -70).flat(700).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(440).ramp(175, 72).gap(275, -72).flat(670).geyser(0, 70, 2.6, 0.3).flat(280),  # 10: jump hammer + jump geyser
			func(b): b.flat(300).crumble(7, 58).gap(406, 0).flat(270).flat(100).bumps(4, 230, 60).flat(200).flat(440).ramp(175, 74).gap(295, -74).flat(700),  # 11: crumble + bumps + jump
			func(b): b.flat(400).ramp(165, 60).gap(250, -60).flat(610).ramp(165, 60).gap(250, -60).flat(700).flat(300).hammer(0, 275, 215, 1.2, 2.9, 0).flat(280),  # 12: hops + hammer
		]},
		{name = "Fire Walk", theme = 2, par = 138, forks = {5: 2, 10: 0}, tip = "Three fires in a row. Stop between them if you need to.", rooms = [
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(400).ramp(165, 54).gap(190, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 1: geyser3 + bridge hop
			func(b): b.flat(450).ramp(175, 66).gap(265, -66).flat(740).flat(410).ramp(175, 62).gap(235, -62).flat(700).geyser(0, 70, 2.6, 0.6).flat(280),  # 2: jump + jump geyser
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330).flat(310).crumble(10, 58).gap(580, 0).flat(290),  # 3: geyser3 + crumble
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(620, -74).flat(1150).flat(100).bumps(3, 220, 50).flat(200),  # 4: boost + bumps
			func(b): b.flat(450).ramp(175, 66).gap(255, -66).flat(740).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280).flat(300).crusher(0, 190, 110, 2.5, 0.25).flat(280),  # 5: jump hammer + crusher
			func(b): b.flat(420).ramp(175, 74).gap(205, -38).flat(590).gap(150, -46).flat(560).curve(140, 10).flat(300).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 6: tower + crusher
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(450).ramp(175, 68).gap(265, -68).flat(710).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280),  # 7: bridge hop + jump hammer
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(610, -74).flat(1150).flat(100).bumps(4, 210, 52).flat(200),  # 8: boost + bumps
			func(b): b.flat(310).crumble(9, 58).gap(522, 0).flat(340).flat(390).ramp(175, 74).gap(280, -74).flat(670).flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280),  # 9: crumble + jump + crusher
			func(b): b.flat(420).ramp(175, 72).gap(230, -32).flat(610).gap(170, -50).flat(560).curve(140, 10).flat(420).ramp(175, 70).gap(265, -70).flat(690).geyser(0, 70, 2.6, 0).flat(280),  # 10: tower + jump geyser
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(400).ramp(175, 78).gap(315, -78).flat(720).flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150),  # 11: geyser3 + jump + boost
			func(b): b.flat(100).bumps(5, 190, 50).flat(200).flat(320).crumble(8, 58).gap(464, 0).flat(250).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 12: bumps + crumble + bridge hop
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330).flat(450).ramp(175, 74).gap(285, -74).flat(690).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 13: geyser3 + jump hammer
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280).flat(420).ramp(175, 78).gap(230, -32).flat(570).gap(185, -56).flat(560).curve(140, 10).flat(450).ramp(175, 72).gap(270, -72).flat(710).geyser(0, 70, 2.6, 0.6).flat(280),  # 14: crusher + tower + jump geyser
			func(b): b.flat(420).ramp(175, 80).gap(225, -40).flat(630).gap(180, -50).flat(560).curve(140, 10).flat(100).bumps(5, 250, 69).flat(200),  # 15: tower + bumps
		]},
		{name = "Launch Pad", theme = 2, par = 166, forks = {5: 0, 10: 1, 15: 2}, tip = "Stay on the gas over the green pads.", rooms = [
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(570, -74).flat(1150).flat(140).boost(130).ramp(210, 70).gap(500, -70).flat(1050).boost(120).ramp(210, 76).gap(560, -76).flat(1150),  # 1: boost + boost2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150).flat(430).ramp(175, 64).gap(240, -64).flat(690).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 2: boost + jump hammer
			func(b): b.flat(120).boost(130).curve(535, 206).flat(260).curve(618, -206).flat(460).ramp(175, 66).gap(240, -66).flat(680).geyser(0, 70, 2.6, 0.6).flat(280),  # 3: boost hill + jump geyser
			func(b): b.flat(400).ramp(165, 56).gap(210, -56).flat(600).ramp(165, 56).gap(210, -56).flat(700).flat(340).gap(98, -16).flat(280).gap(98, -12).flat(250).gap(98, -16).flat(270).curve(176, 44),  # 4: hops + islands
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(380).ramp(180, 74).gap(295, -120).flat(700).curve(260, 46),  # 5: bridge hop + ledge
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(580, -74).flat(1150).flat(420).ramp(175, 64).gap(250, -64).flat(750).geyser(0, 70, 2.6, 0.6).flat(280),  # 6: boost + jump geyser
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(610, -74).flat(1150).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 7: boost + bridge hop
			func(b): b.flat(440).ramp(175, 66).gap(250, -66).flat(660).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280).flat(380).ramp(180, 74).gap(300, -126).flat(700).curve(260, 52),  # 8: jump hammer + ledge
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(530, -70).flat(1050).boost(120).ramp(210, 76).gap(590, -76).flat(1150),  # 9: boost2
			func(b): b.flat(120).boost(130).curve(561, 216).flat(260).curve(648, -216).flat(340).gap(114, -12).flat(260).gap(114, -12).flat(250).gap(114, -16).flat(300).curve(160, 40).flat(400).ramp(165, 58).gap(225, -58).flat(590).ramp(165, 58).gap(225, -58).flat(700),  # 10: boost hill + islands + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(430).ramp(175, 68).gap(260, -68).flat(720).geyser(0, 70, 2.6, 0.6).flat(280),  # 11: boost + jump geyser
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(680, -74).flat(1150).flat(400).ramp(165, 62).gap(225, -62).flat(590).ramp(165, 62).gap(225, -62).flat(700),  # 12: boost + hops
			func(b): b.flat(340).gap(120, -8).flat(310).gap(120, -8).flat(330).gap(120, -12).flat(270).gap(120, -12).flat(290).curve(160, 40).flat(120).boost(130).curve(592, 228).flat(260).curve(684, -228).flat(390).ramp(175, 72).gap(280, -72).flat(670).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 13: islands + boost hill + jump hammer
			func(b): b.flat(380).ramp(180, 74).gap(325, -130).flat(700).curve(260, 56).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 14: ledge + bridge hop
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(570, -70).flat(1050).boost(120).ramp(210, 76).gap(660, -76).flat(1150),  # 15: boost2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(730, -74).flat(1150).flat(380).ramp(180, 74).gap(335, -138).flat(700).curve(260, 64),  # 16: boost + ledge
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(590, -70).flat(1050).boost(120).ramp(210, 76).gap(640, -76).flat(1150),  # 17: boost2
			func(b): b.flat(400).ramp(165, 54).gap(230, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(450).ramp(175, 76).gap(295, -76).flat(680).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 18: bridge hop + jump hammer
			func(b): b.flat(400).ramp(165, 60).gap(250, -60).flat(610).ramp(165, 60).gap(250, -60).flat(700).flat(140).boost(130).ramp(210, 74).gap(720, -74).flat(1150),  # 19: hops + boost
			func(b): b.flat(120).boost(130).curve(644, 248).flat(260).curve(744, -248).flat(340).gap(118, -12).flat(320).gap(118, -12).flat(250).gap(118, -12).flat(280).curve(144, 36).flat(380).ramp(175, 76).gap(290, -76).flat(740).geyser(0, 70, 2.6, 0).flat(280),  # 20: boost hill + islands + jump geyser
		]},
		{name = "Pressure Cooker", theme = 2, par = 192, forks = {4: 1, 9: 2, 14: 0}, tip = "Wait until it goes up, then drive under it.", rooms = [
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.75).flat(280).flat(410).ramp(175, 64).gap(255, -64).flat(670).flat(390).ramp(175, 62).gap(235, -62).flat(680).crusher(0, 190, 100, 2.5, 0.25).flat(280),  # 1: crusher + jump + jump crusher
			func(b): b.flat(120).curve(190, 46).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -46).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 2: seesaw + crusher2
			func(b): b.flat(420).ramp(175, 68).gap(200, -38).flat(650).gap(150, -40).flat(560).curve(140, 10).flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150),  # 3: tower + boost
			func(b): b.flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330).flat(380).ramp(180, 74).gap(290, -122).flat(700).curve(260, 48),  # 4: geyser3 + ledge
			func(b): b.flat(400).ramp(175, 66).gap(250, -66).flat(690).flat(410).ramp(175, 70).gap(265, -70).flat(660),  # 5: double
			func(b): b.flat(120).boost(130).curve(546, 210).flat(260).curve(630, -210).flat(320).hammer(0, 275, 215, 1.2, 2.6, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(400).ramp(165, 56).gap(220, -56).flat(610).ramp(165, 56).gap(220, -56).flat(700),  # 6: boost hill + hammer2 + hops
			func(b): b.flat(440).ramp(175, 68).gap(260, -68).flat(740).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(255, -66).flat(700),  # 7: jump hammer + crumble jump
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 8: hammer2 + geyser3
			func(b): b.flat(420).ramp(175, 70).gap(260, -70).flat(700).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(400).ramp(165, 58).gap(245, -58).flat(600).ramp(165, 58).gap(245, -58).flat(700),  # 9: jump hammer + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(400).ramp(175, 72).gap(270, -72).flat(730).flat(430).ramp(175, 72).gap(290, -72).flat(740),  # 10: boost + seesaw + double
			func(b): b.flat(380).ramp(180, 74).gap(320, -136).flat(700).curve(260, 62).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).flat(700),  # 11: ledge + crumble jump
			func(b): b.flat(120).boost(130).curve(577, 222).flat(260).curve(666, -222).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280),  # 12: boost hill + crusher2
			func(b): b.flat(450).ramp(175, 68).gap(270, -68).flat(760).crusher(0, 190, 100, 2.5, 0.75).flat(280).flat(420).ramp(175, 78).gap(220, -38).flat(580).gap(170, -50).flat(560).curve(140, 10),  # 13: jump crusher + tower
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(300, -66).flat(700).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 14: crumble jump + geyser3
			func(b): b.flat(120).boost(130).curve(624, 240).flat(260).curve(720, -240).flat(400).ramp(165, 60).gap(235, -60).flat(570).ramp(165, 60).gap(235, -60).flat(700),  # 15: boost hill + hops
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(710, -74).flat(1150).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280),  # 16: boost + hammer2
			func(b): b.flat(390).ramp(175, 74).gap(290, -74).flat(680).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(380).ramp(175, 72).gap(300, -72).flat(660).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 17: jump hammer + jump crusher
			func(b): b.flat(420).ramp(175, 84).gap(255, -34).flat(590).gap(180, -60).flat(560).curve(140, 10).flat(450).ramp(175, 76).gap(300, -76).flat(680).flat(420).ramp(175, 86).gap(350, -86).flat(760),  # 18: tower + double
		]},
		{name = "Crush Hour", theme = 2, par = 309, forks = {8: 2, 16: 0, 24: 1, 32: 2}, tip = "A long one! Go under the crushers as they rise.", rooms = [
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.25).flat(280).flat(380).ramp(180, 74).gap(275, -114).flat(700).curve(260, 40),  # 1: crusher + ledge
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(570, -74).flat(1150).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 2: boost + geyser3
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 0).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(450).ramp(175, 62).gap(245, -62).flat(700).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 3: hammer2 + jump crusher
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(590).ramp(165, 54).gap(210, -54).flat(700).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280),  # 4: hops + crusher2
			func(b): b.flat(420).ramp(175, 68).gap(200, -36).flat(600).gap(150, -42).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(255, -66).flat(700),  # 5: tower + crumble jump
			func(b): b.flat(410).ramp(175, 66).gap(260, -66).flat(670).geyser(0, 70, 2.6, 0).flat(280).flat(120).boost(130).curve(535, 206).flat(260).curve(618, -206),  # 6: jump geyser + boost hill
			func(b): b.flat(400).ramp(175, 66).gap(245, -66).flat(740).hammer(0, 275, 215, 1.2, 2.8, 0).flat(280).flat(420).ramp(175, 72).gap(275, -72).flat(680),  # 7: jump hammer + jump
			func(b): b.flat(300).crusher(0, 190, 100, 2.5, 0.5).flat(280).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(320).crusher(0, 190, 100, 2.5, 0.1).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 8: crusher + seesaw + crusher2
			func(b): b.flat(120).boost(130).curve(551, 212).flat(260).curve(636, -212).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 9: boost hill + crusher2
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(320).crusher(0, 190, 100, 2.5, 0.7).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 10: hammer2 + crusher2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(650, -74).flat(1150).flat(380).ramp(180, 74).gap(315, -130).flat(700).curve(260, 56),  # 11: boost + ledge
			func(b): b.flat(460).ramp(175, 70).gap(275, -70).flat(750).geyser(0, 70, 2.6, 0.3).flat(280).flat(420).ramp(175, 72).gap(210, -36).flat(630).gap(155, -46).flat(560).curve(140, 10),  # 12: jump geyser + tower
			func(b): b.flat(400).ramp(165, 58).gap(240, -58).flat(590).ramp(165, 58).gap(240, -58).flat(700).flat(450).ramp(175, 68).gap(255, -68).flat(680).crusher(0, 190, 100, 2.5, 0).flat(280),  # 13: hops + jump crusher
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).flat(700).flat(320).geyser(0, 60, 2.7, 0.5).flat(330).geyser(0, 60, 2.7, 0.25).flat(330).geyser(0, 60, 2.7, 0).flat(330),  # 14: crumble jump + geyser3
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.25).flat(280).flat(460).ramp(175, 70).gap(265, -70).flat(690).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 15: crusher + jump hammer
			func(b): b.flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(410).ramp(175, 72).gap(300, -72).flat(750).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280),  # 16: seesaw + jump + crusher2
			func(b): b.flat(410).ramp(175, 68).gap(275, -68).flat(700).crusher(0, 190, 100, 2.5, 0).flat(280).flat(120).boost(130).curve(603, 232).flat(260).curve(696, -232),  # 17: jump crusher + boost hill
			func(b): b.flat(420).ramp(175, 76).gap(235, -32).flat(590).gap(170, -54).flat(560).curve(140, 10).flat(300).crusher(0, 190, 100, 2.5, 0.75).flat(280),  # 18: tower + crusher
			func(b): b.flat(410).ramp(175, 76).gap(310, -76).flat(740).flat(440).ramp(175, 72).gap(275, -72).flat(750).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 19: jump + jump hammer
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(700, -74).flat(1150).flat(320).crusher(0, 190, 100, 2.5, 0.7).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 20: boost + crusher2
			func(b): b.flat(380).ramp(175, 70).gap(295, -70).flat(740).geyser(0, 70, 2.6, 0).flat(280).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).flat(700),  # 21: jump geyser + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(330, -144).flat(700).curve(260, 70).flat(400).ramp(165, 62).gap(255, -62).flat(560).ramp(165, 62).gap(255, -62).flat(700),  # 22: ledge + hops
			func(b): b.flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54),  # 23: geyser3 + seesaw
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 24: hammer2 + crusher2
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0.25).flat(280).flat(120).boost(130).curve(613, 236).flat(260).curve(708, -236).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(295, -66).flat(700),  # 25: crusher + boost hill + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(335, -146).flat(700).curve(260, 72).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 26: ledge + geyser3
			func(b): b.flat(400).ramp(175, 72).gap(290, -72).flat(690).crusher(0, 190, 100, 2.5, 0.75).flat(280).flat(120).curve(190, 62).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -62),  # 27: jump crusher + seesaw
			func(b): b.flat(450).ramp(175, 76).gap(295, -76).flat(670).geyser(0, 70, 2.6, 0).flat(280).flat(410).ramp(175, 76).gap(280, -76).flat(730).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 28: jump geyser + jump hammer
			func(b): b.flat(400).ramp(165, 62).gap(265, -62).flat(600).ramp(165, 62).gap(265, -62).flat(700).flat(420).ramp(175, 82).gap(255, -34).flat(570).gap(200, -58).flat(560).curve(140, 10),  # 29: hops + tower
			func(b): b.flat(320).crusher(0, 190, 100, 2.5, 0.1).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280).flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150),  # 30: crusher2 + boost
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).flat(390).ramp(175, 80).gap(360, -80).flat(730),  # 31: hammer2 + jump
			func(b): b.flat(390).ramp(175, 76).gap(315, -76).flat(690).crusher(0, 190, 100, 2.5, 0.5).flat(280).flat(120).curve(190, 62).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -62),  # 32: jump crusher + seesaw
			func(b): b.flat(420).ramp(175, 86).gap(255, -30).flat(560).gap(205, -66).flat(560).curve(140, 10).flat(140).boost(130).ramp(210, 74).gap(740, -74).flat(1150),  # 33: tower + boost
			func(b): b.flat(120).boost(130).curve(618, 238).flat(260).curve(714, -238).flat(430).ramp(175, 80).gap(370, -80).flat(710).flat(390).ramp(175, 78).gap(310, -78).flat(760).geyser(0, 70, 2.6, 0.6).flat(280),  # 34: boost hill + jump + jump geyser
			func(b): b.flat(410).ramp(175, 78).gap(305, -78).flat(720).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 35: jump hammer + crusher2
			func(b): b.flat(380).ramp(180, 74).gap(365, -142).flat(700).curve(260, 68).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280),  # 36: ledge + hammer2
			func(b): b.flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.3).flat(280).flat(320).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.75).flat(330).geyser(0, 60, 2.7, 0.5).flat(330),  # 37: crusher2 + geyser3
			func(b): b.flat(400).ramp(165, 64).gap(275, -64).flat(560).ramp(165, 64).gap(275, -64).flat(700).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).flat(700),  # 38: hops + crumble jump
			func(b): b.flat(300).crusher(0, 190, 110, 2.5, 0.75).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 1).flat(280).flat(460).ramp(175, 82).gap(380, -82).flat(660),  # 39: crusher + hammer2 + jump
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(315, -66).flat(700).flat(320).geyser(0, 60, 2.7, 0.2).flat(330).geyser(0, 60, 2.7, 0).flat(330).geyser(0, 60, 2.7, 0.8).flat(330),  # 40: crumble jump + geyser3
		]},
		{name = "All Aboard", theme = 3, par = 21, forks = {1: 0, 2: 1}, tip = "The bouncy pads throw you over the pools.", rooms = [  # the 30 second starter
			func(b): b.flat(300).bounce(120, 350).gap(260, 0).flat(820).bumps(3, 220, 38).flat(200),
			func(b): b.flat(400).ramp(165, 50).gap(190, -50).flat(600).ramp(165, 50).gap(190, -50).flat(700),
			func(b): b.flat(280).bounce(130, 425).flat(150).step(95).flat(480).curve(285, -95),
		]},
		{name = "Pool Party", theme = 3, par = 55, forks = {2: 1, 5: 2}, tip = "Bouncy pads throw you over the pools.", rooms = [
			func(b): b.flat(300).bounce(120, 390).gap(315, 0).flat(720).flat(390).ramp(175, 62).gap(240, -62).flat(750),  # 1: pool bounce + jump
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(280).bounce(130, 434).flat(150).step(104).flat(480).curve(312, -104),  # 2: bridge hop + bounce up
			func(b): b.flat(100).bumps(5, 250, 54).flat(200).flat(400).ramp(165, 54).gap(210, -54).flat(620).ramp(165, 54).gap(210, -54).flat(700),  # 3: bumps + hops
			func(b): b.flat(300).bounce(120, 370).gap(340, 0).flat(720).flat(440).ramp(175, 70).gap(265, -70).flat(690),  # 4: pool bounce + jump
			func(b): b.flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114).flat(100).bumps(3, 200, 46).flat(200).flat(400).ramp(165, 56).gap(215, -56).flat(570).ramp(165, 56).gap(215, -56).flat(700),  # 5: bounce up + bumps + hops
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(300).bounce(120, 390).gap(360, 0).flat(720),  # 6: bridge hop + pool bounce
			func(b): b.flat(410).ramp(175, 70).gap(270, -70).flat(710).flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114),  # 7: jump + bounce up
		]},
		{name = "Sun Deck", theme = 3, more_cans = [14], par = 84, forks = {3: 2, 7: 0}, tip = "Bounce up to the top deck.", rooms = [
			func(b): b.flat(280).bounce(130, 432).flat(150).step(102).flat(480).curve(306, -102).flat(390).ramp(175, 64).gap(250, -64).flat(670),  # 1: bounce up + jump
			func(b): b.flat(280).bounce(130, 434).flat(150).step(104).flat(480).curve(312, -104).flat(400).ramp(165, 52).gap(200, -52).flat(580).ramp(165, 52).gap(200, -52).flat(700),  # 2: bounce up + hops
			func(b): b.flat(280).crumble(10, 58).gap(580, 0).flat(260).flat(300).bounce(120, 370).gap(330, 0).flat(720).flat(100).bumps(3, 210, 45).flat(200),  # 3: crumble + pool bounce + bumps
			func(b): b.flat(80).step(16).flat(140).step(16).flat(130).step(16).flat(160).step(16).flat(120).flat(60).curve(272, -64).flat(440).ramp(175, 68).gap(270, -68).flat(720),  # 4: stairs + jump
			func(b): b.flat(280).bounce(130, 444).flat(150).step(114).flat(480).curve(342, -114).flat(100).bumps(4, 180, 40).flat(200).flat(300).bounce(120, 370).gap(335, 0).flat(720),  # 5: bounce up + bumps + pool bounce
			func(b): b.flat(280).crumble(8, 58).gap(464, 0).flat(340).flat(400).ramp(165, 54).gap(215, -54).flat(600).ramp(165, 54).gap(215, -54).flat(700),  # 6: crumble + hops
			func(b): b.flat(80).step(16).flat(160).step(18).flat(150).step(16).flat(150).step(16).flat(150).step(16).flat(150).flat(60).curve(326, -82).flat(300).bounce(120, 370).gap(345, 0).flat(720),  # 7: stairs + pool bounce
			func(b): b.flat(80).step(16).flat(120).step(18).flat(150).step(16).flat(150).flat(60).curve(230, -50).flat(260).crumble(10, 58).gap(580, 0).flat(320),  # 8: stairs + crumble
			func(b): b.flat(400).ramp(175, 74).gap(285, -74).flat(750).flat(100).bumps(3, 220, 54).flat(200).flat(280).bounce(130, 454).flat(150).step(124).flat(480).curve(372, -124),  # 9: jump + bumps + bounce up
			func(b): b.flat(400).ramp(165, 62).gap(230, -62).flat(570).ramp(165, 62).gap(230, -62).flat(700).flat(80).step(18).flat(160).step(18).flat(120).step(18).flat(160).flat(60).curve(242, -54),  # 10: hops + stairs
		]},
		{name = "School Run", theme = 3, par = 112, forks = {4: 0, 9: 1}, tip = "Pools ahead. Keep your speed up.", rooms = [
			func(b): b.flat(400).ramp(175, 68).gap(250, -68).flat(750).flat(320).crumble(8, 58).gap(464, 0).flat(310).flat(340).gap(96, -8).flat(260).gap(96, -16).flat(260).gap(96, -8).flat(250).curve(140, 32),  # 1: jump + crumble + islands
			func(b): b.flat(420).ramp(175, 68).gap(200, -34).flat(600).gap(140, -44).flat(560).curve(140, 10).flat(100).bumps(3, 200, 44).flat(200),  # 2: tower + bumps
			func(b): b.flat(400).ramp(165, 54).gap(210, -54).flat(560).ramp(165, 54).gap(210, -54).flat(700).flat(310).crumble(7, 58).gap(406, 0).flat(320),  # 3: hops + crumble
			func(b): b.flat(280).bounce(130, 442).flat(150).step(112).flat(480).curve(336, -112).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).flat(700),  # 4: bounce up + crumble jump
			func(b): b.flat(300).bounce(120, 370).gap(330, 0).flat(720).flat(410).ramp(175, 68).gap(270, -68).flat(690).flat(460).ramp(175, 68).gap(275, -68).flat(670),  # 5: pool bounce + double
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50).flat(420).ramp(175, 72).gap(210, -34).flat(600).gap(160, -48).flat(560).curve(140, 10),  # 6: seesaw + tower
			func(b): b.flat(100).bumps(4, 230, 56).flat(200).flat(260).crumble(9, 58).gap(522, 0).flat(290).flat(410).ramp(175, 68).gap(280, -68).flat(690).flat(430).ramp(175, 74).gap(270, -74).flat(680),  # 7: bumps + crumble + double
			func(b): b.flat(300).bounce(120, 350).gap(350, 0).flat(720).flat(280).bounce(130, 448).flat(150).step(118).flat(480).curve(354, -118),  # 8: pool bounce + bounce up
			func(b): b.flat(400).ramp(165, 58).gap(235, -58).flat(600).ramp(165, 58).gap(235, -58).flat(700).flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52),  # 9: hops + seesaw
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(295, -66).flat(700).flat(340).gap(116, -12).flat(320).gap(116, -12).flat(320).gap(116, -12).flat(300).curve(144, 36),  # 10: crumble jump + islands
			func(b): b.flat(300).crumble(9, 58).gap(522, 0).flat(250).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).flat(700).flat(340).gap(116, -12).flat(330).gap(116, -12).flat(250).gap(116, -8).flat(290).curve(140, 32),  # 11: crumble + crumble jump + islands
			func(b): b.flat(340).gap(116, -8).flat(280).gap(116, -16).flat(270).gap(116, -8).flat(240).gap(116, -8).flat(320).curve(160, 40).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54),  # 12: islands + seesaw
			func(b): b.flat(400).ramp(165, 62).gap(245, -62).flat(610).ramp(165, 62).gap(245, -62).flat(700).flat(100).bumps(4, 240, 63).flat(200),  # 13: hops + bumps
		]},
		{name = "Belly Flop", theme = 3, par = 138, forks = {5: 1, 9: 2}, tip = "Long pools! Take a good run-up.", rooms = [
			func(b): b.flat(300).bounce(120, 390).gap(310, 0).flat(720).flat(460).ramp(175, 64).gap(250, -64).flat(670),  # 1: pool bounce + jump
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(240, -66).flat(700).flat(420).ramp(175, 68).gap(200, -34).flat(650).gap(145, -44).flat(560).curve(140, 10),  # 2: crumble jump + tower
			func(b): b.flat(300).bounce(120, 350).gap(340, 0).flat(720).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50),  # 3: pool bounce + seesaw
			func(b): b.flat(400).ramp(165, 54).gap(195, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(100).bumps(5, 240, 55).flat(200).flat(340).gap(104, -16).flat(320).gap(104, -16).flat(290).gap(104, -16).flat(320).curve(192, 48),  # 4: bridge hop + bumps + islands
			func(b): b.flat(410).ramp(175, 68).gap(260, -68).flat(700).flat(390).ramp(175, 70).gap(280, -70).flat(740).flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120),  # 5: double + bounce up
			func(b): b.flat(380).ramp(180, 74).gap(310, -118).flat(700).curve(260, 44).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -50),  # 6: ledge + seesaw
			func(b): b.flat(400).ramp(165, 54).gap(200, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(340).gap(104, -16).flat(310).gap(104, -12).flat(310).gap(104, -12).flat(290).curve(160, 40),  # 7: bridge hop + islands
			func(b): b.flat(280).bounce(130, 456).flat(150).step(126).flat(480).curve(378, -126).flat(100).bumps(4, 220, 55).flat(200).flat(400).ramp(175, 68).gap(260, -68).flat(700).flat(420).ramp(175, 72).gap(280, -72).flat(710),  # 8: bounce up + bumps + double
			func(b): b.flat(380).ramp(180, 74).gap(320, -128).flat(700).curve(260, 54).flat(300).bounce(120, 370).gap(360, 0).flat(720),  # 9: ledge + pool bounce
			func(b): b.flat(420).ramp(175, 74).gap(225, -36).flat(620).gap(165, -48).flat(560).curve(140, 10).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(290, -66).flat(700),  # 10: tower + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(320, -136).flat(700).curve(260, 62).flat(300).bounce(120, 390).gap(370, 0).flat(720),  # 11: ledge + pool bounce
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(285, -66).flat(700).flat(450).ramp(175, 74).gap(295, -74).flat(740).flat(430).ramp(175, 74).gap(320, -74).flat(700),  # 12: crumble jump + double
			func(b): b.flat(100).bumps(4, 200, 54).flat(200).flat(120).curve(190, 54).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -54).flat(280).bounce(130, 460).flat(150).step(130).flat(480).curve(390, -130),  # 13: bumps + seesaw + bounce up
			func(b): b.flat(340).gap(126, -16).flat(280).gap(126, -8).flat(320).gap(126, -16).flat(260).gap(126, -16).flat(330).curve(224, 56).flat(400).ramp(165, 54).gap(210, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 14: islands + bridge hop
		]},
		{name = "Monster Stairs", theme = 3, par = 155, forks = {4: 2, 8: 0, 12: 1}, tip = "Climb the steps, then slow down for the bumps.", rooms = [
			func(b): b.flat(80).step(16).flat(150).step(16).flat(130).step(16).flat(140).step(16).flat(140).step(16).flat(160).flat(60).curve(320, -80).flat(280).bounce(130, 442).flat(150).step(112).flat(480).curve(336, -112).flat(90).block(70, 16).flat(140).block(90, 16).flat(180).block(70, 16).flat(130).block(110, 16).flat(150),  # 1: stairs + bounce up + blocks
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(255, -83).flat(680).curve(180, -21).flat(400).ramp(165, 56).gap(225, -56).flat(590).ramp(165, 56).gap(225, -56).flat(700),  # 2: stairs jump + hops
			func(b): b.flat(280).crumble(7, 58).gap(406, 0).flat(270).flat(420).ramp(175, 70).gap(215, -32).flat(560).gap(155, -48).flat(560).curve(140, 10),  # 3: crumble + tower
			func(b): b.flat(440).ramp(175, 70).gap(290, -70).flat(700).flat(100).bumps(4, 220, 53).flat(200).flat(300).bounce(120, 350).gap(360, 0).flat(720),  # 4: jump + bumps + pool bounce
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(245, -83).flat(680).curve(180, -21).flat(80).step(18).flat(150).step(18).flat(150).step(18).flat(160).step(18).flat(140).flat(60).curve(296, -72),  # 5: stairs jump + stairs
			func(b): b.flat(270).crumble(8, 58).gap(464, 0).flat(250).flat(280).bounce(130, 446).flat(150).step(116).flat(480).curve(348, -116).flat(80).step(14).flat(140).step(14).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(265, -84).flat(680).curve(180, -22),  # 6: crumble + bounce up + stairs jump
			func(b): b.flat(430).ramp(175, 72).gap(310, -72).flat(740).flat(400).ramp(165, 60).gap(230, -60).flat(580).ramp(165, 60).gap(230, -60).flat(700),  # 7: jump + hops
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(275, -84).flat(680).curve(180, -22).flat(420).ramp(175, 76).gap(220, -32).flat(590).gap(155, -54).flat(560).curve(140, 10),  # 8: stairs jump + tower
			func(b): b.flat(90).block(70, 18).flat(140).block(80, 18).flat(160).block(80, 18).flat(170).block(100, 18).flat(150).flat(300).bounce(120, 370).gap(385, 0).flat(720).flat(80).step(20).flat(120).step(20).flat(160).step(18).flat(140).flat(60).curve(254, -58),  # 9: blocks + pool bounce + stairs
			func(b): b.flat(100).bumps(4, 200, 53).flat(200).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(285, -86).flat(680).curve(180, -24),  # 10: bumps + stairs jump
			func(b): b.flat(300).bounce(120, 390).gap(380, 0).flat(720).flat(80).step(20).flat(150).step(18).flat(130).step(20).flat(160).step(20).flat(140).step(20).flat(120).flat(60).curve(374, -98),  # 11: pool bounce + stairs
			func(b): b.flat(310).crumble(7, 58).gap(406, 0).flat(320).flat(400).ramp(165, 62).gap(250, -62).flat(590).ramp(165, 62).gap(250, -62).flat(700),  # 12: crumble + hops
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(275, -86).flat(680).curve(180, -24).flat(420).ramp(175, 76).gap(225, -32).flat(620).gap(190, -54).flat(560).curve(140, 10),  # 13: stairs jump + tower
			func(b): b.flat(100).bumps(4, 240, 67).flat(200).flat(280).bounce(130, 462).flat(150).step(132).flat(480).curve(396, -132).flat(90).block(110, 18).flat(150).block(120, 18).flat(180),  # 14: bumps + bounce up + blocks
			func(b): b.flat(450).ramp(175, 82).gap(325, -82).flat(660).flat(100).bumps(5, 190, 54).flat(200).flat(310).crumble(10, 58).gap(580, 0).flat(240),  # 15: jump + bumps + crumble
			func(b): b.flat(420).ramp(175, 80).gap(235, -28).flat(650).gap(185, -62).flat(560).curve(140, 10).flat(300).bounce(120, 350).gap(415, 0).flat(720),  # 16: tower + pool bounce
		]},
		{name = "Rough Seas", theme = 3, par = 192, forks = {5: 0, 10: 1, 14: 2}, tip = "Bumps, bounces and pools. Keep the car level.", rooms = [
			func(b): b.flat(100).bumps(5, 220, 49).flat(200).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 1: bumps + bounce2
			func(b): b.flat(400).ramp(175, 66).gap(245, -66).flat(750).flat(390).ramp(175, 66).gap(270, -66).flat(760).flat(400).ramp(175, 66).gap(245, -66).flat(690).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 2: double + jump hammer
			func(b): b.flat(400).ramp(165, 56).gap(210, -56).flat(610).ramp(165, 56).gap(210, -56).flat(700).flat(280).bounce(130, 446).flat(150).step(116).flat(480).curve(348, -116),  # 3: hops + bounce up
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(590, -74).flat(1150).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(260, -66).flat(700),  # 4: boost + crumble jump
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(300).crusher(0, 190, 100, 2.5, 0).flat(280).flat(300).bounce(120, 350).gap(350, 0).flat(720),  # 5: seesaw2 + crusher + pool bounce
			func(b): b.flat(420).ramp(175, 72).gap(220, -36).flat(630).gap(150, -46).flat(560).curve(140, 10).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 6: tower + bounce2
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(260, -83).flat(680).curve(180, -21).flat(100).bumps(4, 210, 51).flat(200),  # 7: stairs jump + bumps
			func(b): b.flat(380).ramp(180, 74).gap(325, -120).flat(700).curve(260, 46).flat(280).bounce(130, 450).flat(150).step(120).flat(480).curve(360, -120),  # 8: ledge + bounce up
			func(b): b.flat(100).bumps(5, 190, 48).flat(200).flat(300).crusher(0, 190, 120, 2.5, 0.25).flat(280).flat(300).bounce(120, 370).gap(360, 0).flat(720),  # 9: bumps + crusher + pool bounce
			func(b): b.flat(80).step(16).flat(140).step(16).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(250, -85).flat(680).curve(180, -23).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(280, -66).flat(700),  # 10: stairs jump + crumble jump
			func(b): b.flat(390).ramp(175, 70).gap(295, -70).flat(670).flat(380).ramp(175, 76).gap(290, -76).flat(720).flat(380).ramp(180, 74).gap(315, -140).flat(700).curve(260, 66),  # 11: double + ledge
			func(b): b.flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50).flat(420).ramp(175, 76).gap(230, -30).flat(570).gap(165, -56).flat(560).curve(140, 10),  # 12: seesaw2 + tower
			func(b): b.flat(400).ramp(165, 60).gap(260, -60).flat(560).ramp(165, 60).gap(260, -60).flat(700).flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150),  # 13: hops + boost
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(400).ramp(175, 70).gap(290, -70).flat(670).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 14: bounce2 + jump hammer
			func(b): b.flat(380).ramp(180, 74).gap(335, -136).flat(700).curve(260, 62).flat(120).curve(190, 50).gap(300, 0).seesaw(-150, 6, 280).flat(260).gap(310, 0).seesaw(-155, 4, 290).flat(260).curve(200, -50),  # 15: ledge + seesaw2
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(690, -74).flat(1150).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(305, -66).flat(700),  # 16: boost + crumble jump
			func(b): b.flat(100).bumps(5, 200, 56).flat(200).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 17: bumps + bounce2
			func(b): b.flat(420).ramp(175, 70).gap(285, -70).flat(660).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280).flat(300).bounce(120, 370).gap(405, 0).flat(720),  # 18: jump hammer + pool bounce
			func(b): b.flat(300).crusher(0, 190, 120, 2.5, 0).flat(280).flat(80).step(16).flat(140).step(16).flat(140).step(18).flat(140).flat(300).ramp(170, 62).gap(290, -87).flat(680).curve(180, -25),  # 19: crusher + stairs jump
		]},
		{name = "Total Wreck", theme = 3, par = 294, forks = {7: 1, 14: 2, 22: 0, 29: 1}, tip = "A long one! Everything at once. Good luck.", rooms = [
			func(b): b.flat(100).bumps(3, 230, 52).flat(200).flat(140).boost(130).ramp(210, 74).gap(600, -74).flat(1150),  # 1: bumps + boost
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 6.0}).flat(260),  # 2: ferry
			func(b): b.flat(300).bounce(120, 390).gap(355, 0).flat(720).flat(440).ramp(175, 66).gap(255, -66).flat(680).flat(400).ramp(175, 72).gap(260, -72).flat(670),  # 3: pool bounce + double
			func(b): b.flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(250, -66).flat(700).flat(390).ramp(175, 66).gap(245, -66).flat(710).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280),  # 4: crumble jump + jump hammer
			func(b): b.flat(80).step(14).flat(140).step(14).flat(140).step(14).flat(140).flat(300).ramp(170, 62).gap(240, -83).flat(680).curve(180, -21),  # 5: stairs jump
			func(b): b.flat(150).gap(230, 120).platform({x = -115, up = -60, w = 216, ay = 64, T = 5.5}).flat(240).curve(360, -120),  # 6: lift
			func(b): b.flat(400).ramp(165, 60).gap(220, -60).flat(590).ramp(165, 60).gap(220, -60).flat(700).flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720),  # 7: hops + bounce2
			func(b): b.flat(120).curve(190, 52).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -52).flat(280).bounce(130, 454).flat(150).step(124).flat(480).curve(372, -124).flat(400).ramp(165, 54).gap(205, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 8: seesaw + bounce up + bridge hop
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.9, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 3).flat(280).curve(528, -220).flat(60).curve(374, 110).flat(80).curve(352, -73).curve(528, 183),  # 9: hammer2 + dipper
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(640, -74).flat(1150).flat(420).ramp(175, 76).gap(225, -36).flat(600).gap(155, -50).flat(560).curve(140, 10),  # 10: boost + tower
			func(b): b.flat(380).ramp(180, 74).gap(330, -128).flat(700).curve(260, 54).flat(450).ramp(175, 70).gap(280, -70).flat(680).crusher(0, 190, 100, 2.5, 0).flat(280),  # 11: ledge + jump crusher
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(540, -70).flat(1050).boost(120).ramp(210, 76).gap(630, -76).flat(1150).flat(320).crusher(0, 190, 100, 2.5, 0.1).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 12: boost2 + crusher2
			func(b): b.flat(410).ramp(175, 70).gap(285, -70).flat(720).flat(460).ramp(175, 78).gap(310, -78).flat(680).flat(400).ramp(165, 54).gap(215, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320),  # 13: double + bridge hop
			func(b): b.flat(450).ramp(175, 68).gap(255, -68).flat(670).hammer(0, 275, 215, 1.2, 2.8, 2.4).flat(280).flat(420).ramp(175, 72).gap(215, -30).flat(570).gap(155, -52).flat(560).curve(140, 10),  # 14: jump hammer + tower
			func(b): b.flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280).flat(320).hammer(0, 275, 215, 1.2, 2.9, 0.6).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280),  # 15: crusher2 + hammer2
			func(b): b.flat(140).boost(130).ramp(210, 70).gap(580, -70).flat(1050).boost(120).ramp(210, 76).gap(620, -76).flat(1150),  # 16: boost2
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 17: ferry
			func(b): b.flat(300).bounce(120, 370).gap(390, 0).flat(720).curve(580, -242).flat(60).curve(411, 121).flat(80).curve(387, -80).curve(580, 201).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(275, -66).flat(700),  # 18: pool bounce + dipper + crumble jump
			func(b): b.flat(120).curve(190, 58).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -58).flat(420).ramp(175, 74).gap(290, -74).flat(670).crusher(0, 190, 100, 2.5, 0.5).flat(280),  # 19: seesaw + jump crusher
			func(b): b.flat(150).gap(230, 120).platform({x = -115, up = -60, w = 216, ay = 64, T = 5.5}).flat(240).curve(360, -120),  # 20: lift
			func(b): b.flat(280).bounce(130, 456).flat(150).step(126).flat(480).curve(378, -126).flat(80).step(16).flat(140).step(16).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(285, -86).flat(680).curve(180, -24),  # 21: bounce up + stairs jump
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(380).ramp(180, 74).gap(340, -132).flat(700).curve(260, 58),  # 22: bounce2 + ledge
			func(b): b.flat(400).ramp(165, 62).gap(270, -62).flat(610).ramp(165, 62).gap(270, -62).flat(700).flat(140).boost(130).ramp(210, 74).gap(700, -74).flat(1150),  # 23: hops + boost
			func(b): b.flat(420).ramp(175, 78).gap(230, -32).flat(640).gap(175, -56).flat(560).curve(140, 10).flat(460).ramp(175, 72).gap(310, -72).flat(710).crusher(0, 190, 100, 2.5, 0.25).flat(280),  # 24: tower + jump crusher
			func(b): b.flat(120).curve(190, 56).gap(300, 0).seesaw(-150, 6, 280).flat(280).curve(200, -56).flat(280).bounce(130, 470).flat(150).step(140).flat(480).curve(420, -140).flat(140).boost(130).ramp(210, 70).gap(630, -70).flat(1050).boost(120).ramp(210, 76).gap(660, -76).flat(1150),  # 25: seesaw + bounce up + boost2
			func(b): b.flat(400).ramp(165, 54).gap(220, -54).flat(420).crumble(6, 58).gap(348, 0).flat(320).flat(450).ramp(175, 72).gap(305, -72).flat(700).hammer(0, 275, 215, 1.2, 2.8, 0.8).flat(280),  # 26: bridge hop + jump hammer
			func(b): b.flat(150).gap(400, 0).platform({x = -200, w = 240, ax = 84, T = 5.5}).flat(260),  # 27: ferry
			func(b): b.flat(400).ramp(165, 64).gap(285, -64).flat(570).ramp(165, 64).gap(285, -64).flat(700).flat(260).crumble(5, 60).gap(300, 0).flat(320).ramp(175, 66).gap(320, -66).flat(700),  # 28: hops + crumble jump
			func(b): b.flat(380).ramp(180, 74).gap(345, -144).flat(700).curve(260, 70).flat(80).step(16).flat(140).step(18).flat(140).step(16).flat(140).flat(300).ramp(170, 62).gap(300, -87).flat(680).curve(180, -25),  # 29: ledge + stairs jump
			func(b): b.flat(300).bounce(120, 370).gap(400, 0).flat(720).flat(320).crusher(0, 190, 100, 2.5, 0.4).flat(380).crusher(0, 190, 100, 2.5, 0).flat(280),  # 30: pool bounce + crusher2
			func(b): b.flat(450).ramp(175, 78).gap(320, -78).flat(710).flat(400).ramp(175, 88).gap(350, -88).flat(690),  # 31: double
			func(b): b.flat(150).gap(230, 110).platform({x = -115, up = -55, w = 216, ay = 59, T = 5.5}).flat(240).curve(330, -110),  # 32: lift
			func(b): b.flat(320).hammer(0, 275, 215, 1.2, 2.6, 1.2).flat(430).hammer(0, 275, 215, 1.2, 2.7, 2).flat(280).flat(140).boost(130).ramp(210, 74).gap(740, -74).flat(1150),  # 33: hammer2 + boost
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).curve(580, -242).flat(60).curve(411, 121).flat(80).curve(387, -80).curve(580, 201),  # 34: bounce2 + dipper
			func(b): b.flat(140).boost(130).ramp(210, 74).gap(770, -74).flat(1150).flat(320).crusher(0, 190, 100, 2.5, 0.7).flat(380).crusher(0, 190, 100, 2.5, 0.6).flat(280),  # 35: boost + crusher2
			func(b): b.flat(300).bounce(120, 320).flat(860).bounce(120, 380).gap(300, 0).flat(720).flat(450).ramp(175, 74).gap(310, -74).flat(690).hammer(0, 275, 215, 1.2, 2.8, 1.6).flat(280),  # 36: bounce2 + jump hammer
		]},
	]

## How long each of the eight levels of a map takes.
const LENGTHS := ["50 seconds", "1:30 minutes", "2 minutes", "2:30 minutes", "3 minutes", "3:45 minutes", "4 minutes", "6 minutes"]

## THE TUTORIAL: you play it once, before anything else. What it says is in coach.gd.
static func tutorial() -> Dictionary:
	return {name = "Tutorial", theme = 0, par = 40, tricks = false, cans_from = 2, tip = "", rooms = [
		func(b): b.flat(2600),                                        # gas and brake
		func(b): b.flat(460).ramp(175, 54).gap(170, -54).flat(760),   # a jump
		func(b): b.curve(220, 40).curve(240, -40).flat(1200),          # petrol
		func(b): b.flat(260).trick().flat(1500),                      # a flip
	]}
