class_name UI
extends CanvasLayer
## The flat menus on top of the 3D: levels, driving display, pause, win, and the steel doors.
## The home screen itself is 3D, see lab.gd.
const INK := Color("22182b"); const PAPER := Color("fbfbff"); const RED := Color("f0432f"); const AMBER := Color("ffd23f"); const STEEL := Color("d5daf0")

signal doors_shut; signal tutorial_pressed; signal level_picked(i: int); signal resume_pressed; signal restart_pressed; signal back_pressed
signal pause_pressed; signal next_pressed; signal goto(screen: String); signal sound_toggled; signal unlock_pressed; signal car_shown(id: String); signal car_equipped(id: String); signal garage_left; signal map_picked(map: int); signal car_loved(id: String); signal car_painted(id: String, color: Color, done: bool); signal full_screen_pressed; signal skin_picked(id: String, skin: String); signal crate_pressed; signal crate_left; signal prize_pressed; signal upgrade_pressed(id: String)

var bold := FontVariation.new()
var screens := {}
var icons := {}
var busy := false                       ## true while the doors are moving
var _hud: Control; var _bar: MarginContainer
var _time: Label; var _level: Label; var _tip: PanelContainer; var _tip_text: Label; var _shout: Pix
var _grid: GridContainer; var _pause_info: Label
var _win_title: Pix; var _win_info: Label; var _win_stars: Control; var _next: Button; var _stars := 0
var _sound_buttons: Array[Button] = []
var _doors: Array[Control] = []; var _blocker: Control; var _cards := {}; var _stamp := 9.0
var _tip_tween: Tween; var _shout_tween: Tween

func _ready() -> void:
	bold.base_font = ThemeDB.fallback_font; bold.variation_embolden = 0.7
	_make_home(); _make_maps(); _make_garage(); _make_levels(); _make_crate(); _make_hud(); _make_pause(); _make_win(); _make_empty(); _make_ready(); _make_help(); _make_doors()
	get_viewport().size_changed.connect(_fit_safe_area); _fit_safe_area()

## Bubbly headline lettering, the same letters as the 3D signs. cell is the size of one letter step.
class Pix extends Control:
	var text := ""; var cell := 6.0; var color := Color.WHITE; var edge := 4.0
	func set_text(t: String) -> void: text = t; custom_minimum_size = Vector2(Toon.text_width(t) * cell + edge * 2, cell * 8 + edge); queue_redraw()
	func _draw() -> void:
		var o := Vector2((size.x - Toon.text_width(text) * cell) / 2, (size.y - cell * 7) / 2); var fat := cell * 1.65; var drop := Vector2(0, cell * 0.5)
		for d in [Vector2.ZERO, drop]: _pen(o + d, fat + edge * 2, Color("22182b"))
		_pen(o + drop * 0.7, fat, color.darkened(0.3)); _pen(o, fat, color); _pen(o - Vector2(cell, cell) * 0.24, cell * 0.3, color.lightened(0.55))
	static var _shapes := {}  ## finished letter outlines, so each one is only worked out once
	func _pen(o: Vector2, w: float, c: Color) -> void:
		var key := "%s/%.2f/%.2f" % [text, cell, w]
		if not _shapes.has(key):
			_shapes[key] = []
			for line in Toon.strokes(text):
				var p := PackedVector2Array()
				for q in line: p.append(q * cell * 8)
				for s in Geometry2D.offset_polyline(p, w * 4, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
					if Geometry2D.is_polygon_clockwise(s): continue  # a hole, never seen with letters this fat
					var small := PackedVector2Array()
					for q in s: small.append(q / 8)
					_shapes[key].append(small)
		draw_set_transform(o)
		for s in _shapes[key]: draw_colored_polygon(s, c)
		draw_set_transform(Vector2.ZERO)
func pix(text: String, cell: float, color := INK, edge := 4.0) -> Pix:
	var p := Pix.new(); p.cell = cell; p.color = color; p.edge = edge; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.set_text(text); return p

func box(color: Color, radius := 20, border := 4, drop := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = color; s.border_color = INK
	s.set_border_width_all(border); s.set_corner_radius_all(radius); s.corner_detail = 10; s.anti_aliasing = true
	s.content_margin_left = 24; s.content_margin_right = 24; s.content_margin_top = 10; s.content_margin_bottom = 10
	if drop: s.shadow_color = INK; s.shadow_size = 1; s.shadow_offset = Vector2(0, drop)
	return s

func label(text: String, size: int, color := INK, font: Font = null, outline := 0) -> Label:
	var l := Label.new(); l.text = text; l.label_settings = LabelSettings.new()
	l.label_settings.font = font if font else bold; l.label_settings.font_size = size; l.label_settings.font_color = color
	l.label_settings.outline_size = outline; l.label_settings.outline_color = INK
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func button(text: String, action: Callable, main := false, min_size := Vector2(0, 72)) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size = min_size; b.focus_mode = Control.FOCUS_NONE
	var c := RED if main else PAPER; var ink := Color.WHITE if main else INK
	b.add_theme_stylebox_override("normal", box(c, 20, 4, 7)); b.add_theme_stylebox_override("hover", box(c.lightened(0.12), 20, 4, 7))
	var down := box(c.darkened(0.1)); down.content_margin_top = 17; down.content_margin_bottom = 3
	b.add_theme_stylebox_override("pressed", down); b.add_theme_stylebox_override("disabled", box(Color("6f75a6"), 20, 3))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, ink)
	b.draw.connect(_shine.bind(b))
	b.add_theme_font_override("font", bold); b.add_theme_font_size_override("font_size", 32 if main else 25)
	b.pressed.connect(action)
	return b

func _shine(b: Button) -> void:  # a glossy streak along the top
	if b.disabled: return
	var y := 13.0 + (7.0 if b.button_pressed else 0.0); b.draw_line(Vector2(20, y), Vector2(b.size.x - 34, y), Color(1, 1, 1, 0.5), 5, true); b.draw_circle(Vector2(b.size.x - 22, y), 2.5, Color(1, 1, 1, 0.5))
func _screws(c: Control, inset: float, r: float) -> void:
	for x in [inset, c.size.x - inset]:
		for y in [inset, c.size.y - inset]: c.draw_circle(Vector2(x, y), r, Color(INK, 0.45), true, -1, true)

func _full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c

func _screen(id: String, back := Color.TRANSPARENT) -> Control:
	var c := _full(ColorRect.new()); c.color = back
	if back.a > 0: c.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(c); screens[id] = c
	return c

func _sound_button() -> Button:
	var b := button("Sound: on", sound_toggled.emit); _sound_buttons.append(b); return b

func set_muted(m: bool) -> void:
	for b in _sound_buttons: b.text = "Sound: off" if m else "Sound: on"

## The top row of a menu: title on the left, buttons on the right.
func _head(col: Control, title: String, buttons: Array) -> Pix:
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 16); head.mouse_filter = Control.MOUSE_FILTER_IGNORE; col.add_child(head)
	var t := pix(title, 7, AMBER); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; head.add_child(t)
	var gap := Control.new(); gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL; gap.mouse_filter = Control.MOUSE_FILTER_IGNORE; head.add_child(gap)
	for b in buttons: head.add_child(b)
	return t
## Your coins, in the top row of every menu and while you drive.
var _purses: Array[Label] = []; var _purse: Control; var _gain: Pix; var _gain_tween: Tween
func _coin_icon(s: float) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(s, s); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): _coin(c, Vector2(s, s) / 2, s / 2))
	return c
func _coin(c: Control, o: Vector2, r: float) -> void:
	c.draw_circle(o, r, INK, true, -1, true); c.draw_circle(o, r * 0.84, Color("ffc52e"), true, -1, true); c.draw_circle(o, r * 0.6, Color("e08e00"), true, -1, true); c.draw_circle(o + Vector2(0, -r * 0.07), r * 0.52, Color("ffd95e"), true, -1, true)
	c.draw_arc(o, r * 0.7, PI * 1.05, PI * 1.45, 8, Color(1, 1, 1, 0.85), r * 0.13, true)
func _coin_pill(small := false) -> Control:
	var p := PanelContainer.new(); var sb := box(INK, 24, 0); sb.content_margin_left = 14; sb.content_margin_right = 20; sb.content_margin_top = 6; sb.content_margin_bottom = 6; p.add_theme_stylebox_override("panel", sb); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(row); row.add_child(_coin_icon(26 if small else 34))
	var l := label("0", 21 if small else 28, AMBER); row.add_child(l); _purses.append(l); return p
## gain = coins you just got while driving: they pop up under the name of the flip.
func set_coins(have: int, gain := 0) -> void:
	for l in _purses: l.text = str(have)
	if gain <= 0: return
	_gain.set_text("+%d" % gain); _gain.modulate.a = 1; _purse.pivot_offset = _purse.size / 2; _purse.scale = Vector2.ONE * 1.25
	if _gain_tween: _gain_tween.kill()
	_gain_tween = create_tween(); _gain_tween.tween_property(_purse, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); _gain_tween.tween_interval(0.6); _gain_tween.tween_property(_gain, "modulate:a", 0.0, 0.3)
func _page(c: Control, wide: int) -> VBoxContainer:
	var m := _full(MarginContainer.new()); c.add_child(m)
	for side in ["left", "right"]: m.add_theme_constant_override("margin_" + side, wide)
	for side in ["top", "bottom"]: m.add_theme_constant_override("margin_" + side, 24)
	var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 18); col.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.add_child(col); return col
## A picture of a map, with rounded corners.
func _picture(map: int, corner: float) -> TextureRect:
	var p := TextureRect.new(); p.texture = load("res://pictures/map%d.png" % map); p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if corner:
		var s := Shader.new(); s.code = "shader_type canvas_item; uniform vec2 size; uniform float r; varying vec2 v; void vertex() { v = VERTEX; } void fragment() { vec2 q = abs(v - size * 0.5) - size * 0.5 + r; COLOR.a *= 1.0 - smoothstep(-1.0, 0.5, length(max(q, vec2(0.0))) - r); }"
		var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("r", corner); p.material = m; p.resized.connect(func(): m.set_shader_parameter("size", p.size))
	return p

# ---- step 1: pick a map ----
var _maps: GridContainer; var _crates_button: Button
func goto_crate() -> void: goto.emit("crate")
func _make_maps() -> void:
	var col := _page(_screen("maps", Color("3d438a")), 70); _crates_button = button("", goto_crate); _crates_button.add_theme_stylebox_override("normal", box(AMBER, 20, 4, 7)); _head(col, "PICK A MAP", [_coin_pill(), _crates_button, button("Tutorial", tutorial_pressed.emit), button("Back", goto.emit.bind("home"))])
	_maps = GridContainer.new(); _maps.columns = 2; _maps.size_flags_vertical = Control.SIZE_EXPAND_FILL; _maps.add_theme_constant_override("h_separation", 22); _maps.add_theme_constant_override("v_separation", 22); col.add_child(_maps)
func fill_maps(defs: Array, stars: Dictionary, open: Callable, crates: int) -> void:
	_crates_button.visible = crates > 0; _crates_button.text = "Open crate" if crates == 1 else "Open crates (%d)" % crates
	for old in _maps.get_children(): _maps.remove_child(old); old.queue_free()
	for map in Maps.NAMES.size():
		var got := 0; var first := -1; var last := 0
		for i in defs.size():
			if defs[i].theme == map: got += int(stars.get(i, 0)); last = i; first = i if first < 0 else first
		var b := button("", map_picked.emit.bind(map)); b.set_meta("map", map); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.size_flags_vertical = Control.SIZE_EXPAND_FILL; _maps.add_child(b)
		var p := _picture(map, 17); _full(p); p.offset_left = 4; p.offset_top = 4; p.offset_right = -4; p.offset_bottom = -4; b.add_child(p)
		var strip := PanelContainer.new(); var sb := box(PAPER, 17, 0); sb.corner_radius_top_left = 0; sb.corner_radius_top_right = 0; sb.content_margin_left = 16; sb.content_margin_right = 16; strip.add_theme_stylebox_override("panel", sb); strip.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(strip)
		strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); strip.offset_left = 4; strip.offset_right = -4; strip.offset_top = -72; strip.offset_bottom = -4
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); strip.add_child(row); row.add_child(pix(Maps.NAMES[map].to_upper(), 4.2, Maps.COLORS[map], 3))
		var l := label("Levels %d-%d" % [first + 1, last + 1], 20, Color("5b6088")); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(l)
		b.disabled = not open.call(map)
		if b.disabled:   # locked until the map before it is finished
			p.modulate = Color("4a4f86"); l.text = "Finish %s first" % Maps.NAMES[map - 1]; var lock := _lock(); lock.scale = Vector2(2.4, 2.4); var mid := _full(CenterContainer.new()); mid.offset_bottom = -72; b.add_child(mid); var hold := Control.new(); hold.custom_minimum_size = Vector2(30, 36) * 2.4; hold.add_child(lock); mid.add_child(hold); continue
		row.add_child(_one_star()); row.add_child(label("%d / %d" % [got, (last - first + 1) * 3], 23))
func _one_star() -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(26, 26); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var p := PackedVector2Array()
		for j in 10: p.append(c.size / 2 + Vector2.from_angle(-PI / 2 + j * PI / 5) * (14.0 if j % 2 == 0 else 7.8))
		c.draw_colored_polygon(p, Color("e89a00")))
	return c

# ---- step 3: pick one of the levels made for that map ----
var _levels_title: Pix; var _levels_back: TextureRect; var _driving: Label; var _change_car: Button
func _make_levels() -> void:
	var c := _screen("levels", Color("3d438a")); _levels_back = _picture(0, 0); _full(_levels_back); _levels_back.modulate = Color("6d72a8"); c.add_child(_levels_back)
	var col := _page(c, 90); _change_car = button("Car", goto.emit.bind("garage")); var tools: Array = [button("Unlock all (testing)", unlock_pressed.emit)] if OS.has_feature("editor") else []   # only when started from Godot, never on the website or phone
	_levels_title = _head(col, "", tools + [_coin_pill(), _change_car, button("Maps", goto.emit.bind("maps"))])
	var mid := CenterContainer.new(); mid.size_flags_vertical = Control.SIZE_EXPAND_FILL; col.add_child(mid)
	_grid = GridContainer.new(); _grid.columns = 4; _grid.add_theme_constant_override("h_separation", 20); _grid.add_theme_constant_override("v_separation", 18); mid.add_child(_grid)
	var pill := PanelContainer.new(); pill.add_theme_stylebox_override("panel", box(INK, 24, 0)); pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; _driving = label("", 25, PAPER); pill.add_child(_driving); col.add_child(pill)

func fill_levels(defs: Array, map: int, open: Callable, stars: Dictionary, car: String, early_left: bool) -> void:
	_levels_title.set_text(Maps.NAMES[map].to_upper()); _levels_back.texture = load("res://pictures/map%d.png" % map); _driving.text = "Win a crate: beat its time with %d flips. Last level: no crashes too!" % Prizes.FLIPS; _change_car.text = "Car: %s" % Level.CARS[car].name
	for old in _grid.get_children(): _grid.remove_child(old); old.queue_free()
	var mine: Array = range(defs.size()).filter(func(i): return defs[i].theme == map)
	for i: int in mine:
		var b := button("", level_picked.emit.bind(i), false, Vector2(262, 218)); b.disabled = not open.call(i); b.set_meta("level", i)
		var v := _full(VBoxContainer.new()); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 5); b.add_child(v)
		if b.disabled: v.add_child(_lock()); v.modulate.a = 0.9
		else: v.add_child(pix(str(i + 1), 6.5, Maps.COLORS[map]))
		_add(v, label(defs[i].name, 22, PAPER if b.disabled else INK))
		_add(v, label(Levels.LENGTHS[i - mine[0]], 20, PAPER if b.disabled else Color("5b6088")))
		if not b.disabled: v.add_child(_star_row(func(): return stars.get(i, 0), 15))
		if not b.disabled:
			var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 9); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(row); row.add_child(_crate_icon(30))
			row.add_child(label("Under " + clock(Prizes.limit(Level.par_of(defs[i], car))) if i >= Prizes.EARLY_LEVELS or early_left else "Both won", 21, Color("8a5a00")))
		_grid.add_child(b)

# ---- step 2: pick a car. The car itself is 3D, see lab.gd ----
var _car_row: HBoxContainer; var _car_name: Pix; var _car_speed: Label; var _car_about: Label; var _car_bar: Control; var _equip: Button; var _shown := ""; var _new_car: Button
func _make_garage() -> void:
	var c := _screen("garage"); var col := _page(c, 56); _head(col, "PICK YOUR CAR", [_coin_pill(), button("Back", garage_left.emit)])
	var mid := HBoxContainer.new(); mid.size_flags_vertical = Control.SIZE_EXPAND_FILL; mid.alignment = BoxContainer.ALIGNMENT_END; mid.mouse_filter = Control.MOUSE_FILTER_IGNORE; col.add_child(mid)
	var p := PanelContainer.new(); var plate := box(STEEL, 30, 5, 8); plate.content_margin_top = 16; plate.content_margin_bottom = 20; p.add_theme_stylebox_override("panel", plate); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; mid.add_child(p); _garage_panel = p
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 400; v.add_theme_constant_override("separation", 9); p.add_child(v); _car_info = v; _make_paint(p)
	_car_name = pix("", 4.6, RED, 3); v.add_child(_car_name); _car_about = _add(v, label("", 21)); _car_speed = _add(v, label("", 34))
	_car_bar = Control.new(); _car_bar.custom_minimum_size = Vector2(0, 26); v.add_child(_car_bar)
	_car_bar.draw.connect(func():
		var w := _car_bar.size.x; _car_bar.draw_style_box(box(INK, 13, 0), Rect2(0, 0, w, 26)); var k := Level.kmh(_shown, _up) / 190.0 if _shown else 0.0; _car_bar.draw_style_box(box(Color("4ccf7a").lerp(RED, clampf((k - 0.45) * 2, 0, 1)), 9, 0), Rect2(4, 4, maxf(18, (w - 8) * k), 18)))
	_faster = button("", func(): upgrade_pressed.emit(_shown), false, Vector2(0, 66)); v.add_child(_faster)
	_faster.draw.connect(func():   # a light for every upgrade, and the coin next to the price
		if _faster_locked: return
		for i in Level.UPGRADES: var o := Vector2(30 + i * 22, _faster.size.y / 2 + (3.5 if _faster.button_pressed else 0.0)); _faster.draw_circle(o, 9, INK, true, -1, true); _faster.draw_circle(o, 6, Color("4ccf7a") if i < _up else Color("c3c9e4"), true, -1, true)
		if _up < Level.UPGRADES: _coin(_faster, Vector2(_faster.size.x - 30, _faster.size.y / 2 + (3.5 if _faster.button_pressed else 0.0)), 15))
	var act := HBoxContainer.new(); act.add_theme_constant_override("separation", 12); v.add_child(act); _love = _heart(Vector2(84, 76), func(): car_loved.emit(_shown)); act.add_child(_love)
	_equip = button("", func(): car_equipped.emit(_shown), true, Vector2(0, 76)); _equip.size_flags_horizontal = Control.SIZE_EXPAND_FILL; act.add_child(_equip)
	_paint_button = button("Paint", open_paint.bind(true), false, Vector2(0, 62)); _skin_button = button("Skins", open_skins.bind(true), false, Vector2(0, 62)); _make_skins(p)
	var looks := HBoxContainer.new(); looks.add_theme_constant_override("separation", 12); v.add_child(looks)
	for b in [_paint_button, _skin_button]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; looks.add_child(b)
	_car_row = HBoxContainer.new(); _car_row.add_theme_constant_override("separation", 10); _car_row.mouse_filter = Control.MOUSE_FILTER_IGNORE; col.add_child(_car_row)
var _faster: Button; var _faster_locked := false; var _up := 0
# ---- the paint shop: a colour square, a rainbow bar and some ready-mixed paints ----
const MIXED := ["f7f7fc", "3d3742", "e0245e", "ff8a5c", "ffd23f", "3fb86f", "18b6c9", "7a5cff"]
var _garage_panel: Control; var _car_info: Control; var _paint_box: Control; var _paint_button: Button; var _paint_car := ""
var _shades: Control; var _rainbow: Control; var _hue := 0.0; var _sat := 1.0; var _val := 1.0
func _make_paint(p: Control) -> void:
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 400; v.add_theme_constant_override("separation", 12); v.visible = false; p.add_child(v); _paint_box = v
	var air := Control.new(); air.custom_minimum_size.y = 2; v.add_child(air); v.add_child(pix("PAINT", 4.6, RED, 3))
	_shades = _color_area(Vector2(0, 144), func(k: Vector2): _sat = k.x; _val = 1 - k.y); v.add_child(_shades)
	_shades.draw.connect(func():
		var s := _shades.size; var c := PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)]); var full := Color.from_hsv(_hue, 1, 1); var clear := Color(0, 0, 0, 0)
		_shades.draw_polygon(c, PackedColorArray([Color.WHITE, full, full, Color.WHITE])); _shades.draw_polygon(c, PackedColorArray([clear, clear, Color.BLACK, Color.BLACK])); _shades.draw_rect(Rect2(Vector2.ZERO, s), INK, false, 5)
		_knob(_shades, Vector2(_sat * s.x, (1 - _val) * s.y), Color.from_hsv(_hue, _sat, _val)))
	_rainbow = _color_area(Vector2(0, 44), func(k: Vector2): _hue = minf(k.x, 0.9999)); v.add_child(_rainbow)
	_rainbow.draw.connect(func():
		var s := _rainbow.size
		for i in 6: var a := Color.from_hsv(i / 6.0, 1, 1); var b := Color.from_hsv(fmod((i + 1) / 6.0, 1), 1, 1); _rainbow.draw_polygon(PackedVector2Array([Vector2(s.x * i / 6, 0), Vector2(s.x * (i + 1) / 6, 0), Vector2(s.x * (i + 1) / 6, s.y), Vector2(s.x * i / 6, s.y)]), PackedColorArray([a, b, b, a]))
		_rainbow.draw_rect(Rect2(Vector2.ZERO, s), INK, false, 5); _knob(_rainbow, Vector2(_hue * s.x, s.y / 2), Color.from_hsv(_hue, 1, 1)))
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 6); v.add_child(row)
	for hex in MIXED:
		var b := button("", func(): _load_color(Color(hex)); _painted(true), false, Vector2(0, 45)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.set_meta("paint", hex); row.add_child(b)
		for c in b.draw.get_connections(): b.draw.disconnect(c.callable)
		for k in ["normal", "hover", "pressed"]: var sb := box(Color(hex), 14, 4 if k != "pressed" else 7); sb.content_margin_left = 4; sb.content_margin_right = 4; b.add_theme_stylebox_override(k, sb)
	var last := HBoxContainer.new(); last.add_theme_constant_override("separation", 12); v.add_child(last)
	var back := button("Original", func(): _load_color(Toon.CAR_COLORS[_shown]); _painted(true), false, Vector2(0, 66)); var done := button("Done", open_paint.bind(false), true, Vector2(0, 66))
	for b in [back, done]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; last.add_child(b)
## Something you can slide a finger over. pick gets the place, from 0 to 1 each way.
func _color_area(size: Vector2, pick: Callable) -> Control:
	var c := Control.new(); c.custom_minimum_size = size; c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.gui_input.connect(func(e: InputEvent):
		var up: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed
		if up or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT): pick.call((e.position / c.size).clamp(Vector2.ZERO, Vector2.ONE)); _painted(up))
	return c
func _knob(c: Control, p: Vector2, color: Color) -> void: c.draw_circle(p, 17, INK, true, -1, true); c.draw_circle(p, 13, Color.WHITE, true, -1, true); c.draw_circle(p, 9, color, true, -1, true)
func _load_color(c: Color) -> void:
	if c.s > 0.001 and c.v > 0.001: _hue = c.h   # greys have no colour of their own, so keep the last one
	_sat = c.s; _val = c.v
func _painted(done: bool) -> void:
	var c := Color.from_hsv(_hue, _sat, _val); _shades.queue_redraw(); _rainbow.queue_redraw(); _color_button(_paint_button, c); car_painted.emit(_shown, c, done)
func open_paint(on: bool) -> void:
	_paint_car = _shown; _paint_box.visible = on; _skin_box.visible = false; _car_info.visible = not on
	if on: _load_color(Toon.paint_of(_shown)); _shades.queue_redraw(); _rainbow.queue_redraw()
# ---- skins: moving patterns you win in crates ----
var _skin_box: Control; var _skin_button: Button; var _skin_rows := {}; var _my_skins: Array = []
func _make_skins(p: Control) -> void:
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 400; v.add_theme_constant_override("separation", 12); v.visible = false; p.add_child(v); _skin_box = v
	var air := Control.new(); air.custom_minimum_size.y = 2; v.add_child(air); v.add_child(pix("SKINS", 4.6, RED, 3))
	for id: String in Prizes.SKINS:
		var b := button("", func(): skin_picked.emit(_shown, "" if Toon.skins.get(_shown, "") == id else id), false, Vector2(0, 80)); b.set_meta("skin", id); v.add_child(b)
		var row := _full(HBoxContainer.new()); row.offset_left = 14; row.offset_right = -18; row.add_theme_constant_override("separation", 14); b.add_child(row); row.add_child(_swatch(id, Vector2(72, 54)))
		var words := VBoxContainer.new(); words.alignment = BoxContainer.ALIGNMENT_CENTER; words.add_theme_constant_override("separation", -3); words.size_flags_horizontal = Control.SIZE_EXPAND_FILL; words.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(words)
		words.add_child(label(Prizes.SKINS[id].name, 24)); words.add_child(label("%s, %d%% of crates" % [Prizes.SKINS[id].rarity, Prizes.SKINS[id].chance], 16, Color("4d5078")))
		var state := label("", 18, Color("2c7a45")); row.add_child(state); _skin_rows[id] = {button = b, state = state}
	v.add_child(button("Done", open_skins.bind(false), true, Vector2(0, 66)))
func open_skins(on: bool) -> void: _skin_box.visible = on; _paint_box.visible = false; _car_info.visible = not on; _paint_car = _shown; _fill_skins()
func _fill_skins() -> void:
	for id: String in _skin_rows:
		var has := id in _my_skins; var on: bool = Toon.skins.get(_shown, "") == id; var r: Dictionary = _skin_rows[id]; r.button.disabled = not has; r.state.text = "Take off" if on else "Put on" if has else "Locked"; r.state.label_settings.font_color = RED if on else Color("2c7a45") if has else INK
		var sb := box(AMBER if on else PAPER if has else Color("a4a9cb"), 20, 4, 7); for k in ["normal", "hover", "disabled"]: r.button.add_theme_stylebox_override(k, sb)
## A little sample of a skin.
func _swatch(id: String, size: Vector2) -> Control:
	var c := Control.new(); c.custom_minimum_size = size; c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.clip_contents = true
	c.draw.connect(func():
		var s := c.size; var line := func(pts: Array, color: Color, w: float) -> void: c.draw_polyline(PackedVector2Array(pts.map(func(q): return q * s)), color, w, true)
		var cracks := [[Vector2(0, 0.35), Vector2(0.24, 0.5), Vector2(0.4, 0.2), Vector2(0.46, 0)], [Vector2(0.24, 0.5), Vector2(0.3, 1)], [Vector2(0.4, 0.2), Vector2(0.68, 0.42), Vector2(1, 0.25)], [Vector2(0.68, 0.42), Vector2(0.62, 0.75), Vector2(0.3, 0.8)], [Vector2(0.62, 0.75), Vector2(0.85, 1)]]
		match id:
			"blaze": c.draw_rect(Rect2(Vector2.ZERO, s), Color("2f2530")); for l in cracks: line.call(l, Color("ef4a1c"), 8.0)
			"frozen": c.draw_rect(Rect2(Vector2.ZERO, s), Color("a9e0fb")); c.draw_colored_polygon(PackedVector2Array([Vector2(0.24, 0.5) * s, Vector2(0.4, 0.2) * s, Vector2(0.68, 0.42) * s, Vector2(0.62, 0.75) * s, Vector2(0.3, 0.8) * s]), Color("5fb9ec")); c.draw_colored_polygon(PackedVector2Array([Vector2(0.68, 0.42) * s, Vector2(1, 0.25) * s, s, Vector2(0.85, 1) * s, Vector2(0.62, 0.75) * s]), Color("d8f4ff"))
			"galaxy":
				c.draw_rect(Rect2(Vector2.ZERO, s), Color("21155c"))
				for q in [[0.3, 0.75, 0.42, "6a2bb8"], [0.72, 0.3, 0.4, "2f62d8"], [0.42, 0.6, 0.22, "e05ac8"]]: c.draw_circle(Vector2(q[0], q[1]) * s, q[2] * s.y, Color(Color(q[3]), 0.75), true, -1, true)
				for i in 12: c.draw_circle(Vector2(fposmod(i * 0.377 + 0.1, 1), fposmod(i * 0.619 + 0.13, 1)) * s, 1.4 + (i % 3) * 0.8, Color.WHITE, true, -1, true)
		if id == "blaze": for l in cracks: line.call(l, Color("ffc640"), 3.0)
		if id == "frozen": for l in cracks: line.call(l, Color.WHITE, 3.5)
		c.draw_rect(Rect2(Vector2.ZERO, s), INK, false, 6))
	return c
func _crate_icon(s: float) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(s, s); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_style_box(box(Color("e09a4f"), 5, 3), Rect2(0, 0, s, s))
		for y in [0.34, 0.66]: c.draw_line(Vector2(3, s * y), Vector2(s - 3, s * y), INK, 2)
		c.draw_rect(Rect2(s * 0.32, s * 0.32, s * 0.36, s * 0.36), RED))
	return c

# ---- opening a crate. The crate itself is 3D, see lab.gd ----
var _crate_box: VBoxContainer; var _crate_title: Pix; var _crate_exit: Button; var _use: Button
func _make_crate() -> void:
	var c := _screen("crate"); var col := _page(c, 56); _crate_exit = button("Back", crate_left.emit); _crate_title = _head(col, "PRIZE CRATE", [_coin_pill(), _crate_exit])
	var mid := HBoxContainer.new(); mid.size_flags_vertical = Control.SIZE_EXPAND_FILL; mid.alignment = BoxContainer.ALIGNMENT_END; mid.mouse_filter = Control.MOUSE_FILTER_IGNORE; col.add_child(mid)
	var p := PanelContainer.new(); var plate := box(STEEL, 30, 5, 8); plate.content_margin_top = 22; plate.content_margin_bottom = 24; p.add_theme_stylebox_override("panel", plate); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; mid.add_child(p); _crate_panel = p
	_crate_box = VBoxContainer.new(); _crate_box.custom_minimum_size.x = 400; _crate_box.add_theme_constant_override("separation", 14); p.add_child(_crate_box)
var _crate_panel: Control
func _empty_crate() -> void: for old in _crate_box.get_children(): _crate_box.remove_child(old); old.queue_free()
## Before opening: what could be inside.
func fill_crate(count: int, opening: bool) -> void:
	_empty_crate(); _crate_exit.disabled = opening; _crate_box.add_child(pix("INSIDE", 4.6, RED, 3)); var cars := 100
	for id: String in Prizes.SKINS: cars -= Prizes.SKINS[id].chance
	var more := HBoxContainer.new(); more.add_theme_constant_override("separation", 14); _crate_box.add_child(more); var hold := CenterContainer.new(); hold.custom_minimum_size = Vector2(60, 42); hold.add_child(_coin_icon(38)); more.add_child(hold)
	var cl := label("%d to %d coins" % Prizes.CRATE_COINS, 25); cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; more.add_child(cl); more.add_child(label("Always", 25, Color("5b6088"))); _crate_box.add_child(label("and one of these:", 19, Color("5b6088")))
	for d in [["", "A new car", cars]] + Prizes.SKINS.keys().map(func(id): return [id, Prizes.SKINS[id].name + " skin", Prizes.SKINS[id].chance]):
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 14); _crate_box.add_child(row); row.add_child(_swatch(d[0], Vector2(60, 42)) if d[0] else _car_icon())
		var l := label(d[1], 25); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(l); row.add_child(label("%d%%" % d[2], 25, Color("5b6088")))
	var b := button("Opening..." if opening else "Open it" if count == 1 else "Open it (%d left)" % count, crate_pressed.emit, true, Vector2(0, 80)); b.disabled = opening or count < 1; b.add_theme_color_override("font_disabled_color", PAPER); _crate_box.add_child(b)
func _car_icon() -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(60, 42); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): c.draw_style_box(box(RED, 9, 3), Rect2(12, 4, 32, 20)); c.draw_style_box(box(RED, 9, 3), Rect2(1, 16, 58, 18)); for x in [16, 44]: c.draw_circle(Vector2(x, 34), 8, INK, true, -1, true); c.draw_circle(Vector2(x, 34), 3, AMBER, true, -1, true))
	return c
## After opening: what you got. got = a skin, a car, or "" when there was no car left to win.
func show_prize(got: String, is_new: bool, car: String, left: int, coins: int) -> void:
	_empty_crate(); _crate_exit.disabled = false; var skin := Prizes.SKINS.has(got); var car_name: String = Level.CARS[car].name
	var name: String = Prizes.SKINS[got].name if skin else Level.CARS[got].name if got else "Coins!"
	_crate_box.add_child(pix(name.to_upper(), 4.6 if name.length() < 12 else 4.0, Prizes.SKINS[got].color if skin else RED, 3))
	_add(_crate_box, label(("New skin! %s." % Prizes.SKINS[got].rarity if is_new else "You already have this skin,\nso you get extra coins.") if skin else "New car! %d km/h." % Level.kmh(got) if got else "You have every car from crates,\nso you get extra coins.", 24)); _crate_box.add_child(_coin_row("+%d coins" % coins))
	_use = button("Put it on the " + car_name if skin else "Drive this car", prize_pressed.emit, true, Vector2(0, 80)); _use.add_theme_font_size_override("font_size", 27); _use.visible = got != "" and is_new; _crate_box.add_child(_use)
	if left: _crate_box.add_child(button("Next crate (%d left)" % left, goto_crate))
	_crate_box.add_child(button("Done", crate_left.emit))
## A coin with some words, in the middle of a card.
func _coin_row(text: String) -> HBoxContainer:
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 10); row.add_child(_coin_icon(36)); row.add_child(label(text, 29, Color("8a5a00"))); return row
func prize_used() -> void: _use.disabled = true; _use.text = "Done!"; _use.add_theme_color_override("font_disabled_color", PAPER)

## Gives a button any colour, with dark or white letters, whichever is easier to read.
func _color_button(b: Button, c: Color) -> void:
	b.add_theme_stylebox_override("normal", box(c, 20, 4, 7)); b.add_theme_stylebox_override("hover", box(c.lightened(0.1), 20, 4, 7)); var down := box(c.darkened(0.1)); down.content_margin_top = 17; down.content_margin_bottom = 3; b.add_theme_stylebox_override("pressed", down)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, INK if c.get_luminance() > 0.42 else Color.WHITE)
## Is a flat button or panel in front of the 3D here?
func covers(p: Vector2) -> bool:
	if screens.help.visible: return true
	for c in [_garage_panel, _full_icon, _crate_panel]: if c.is_visible_in_tree() and c.get_global_rect().has_point(p): return true
	return false

## A heart you can press. It is red when "loved" is set.
var _love: Button
func _heart(size: Vector2, action: Callable, plain := false) -> Button:
	var b := button("", action, false, size); b.set_meta("loved", false)
	if plain:
		for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
		for c in b.draw.get_connections(): b.draw.disconnect(c.callable)
	b.draw.connect(func():
		var p := PackedVector2Array(); var k := b.size.y / (76.0 if not plain else 82.0) * (0.88 if b.button_pressed else 1.0); var o := b.size / 2 + Vector2(0, -1)
		for i in 32: var a := TAU * i / 32; p.append(o + Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * 1.45 * k)
		b.draw_colored_polygon(p, RED if b.get_meta("loved") else PAPER); p.append(p[0]); b.draw_polyline(p, INK, 4, true)
		if b.get_meta("loved"): b.draw_circle(o + Vector2(-11, -8) * k, 3.5 * k, Color(1, 1, 1, 0.8), true, -1, true))
	return b
func _set_heart(b: Button, on: bool) -> void: b.set_meta("loved", on); b.queue_redraw()

## Favourite cars come first in the row.
func fill_garage(owned: Callable, equipped: String, shown: String, loved: Array, my_skins: Array, ups: Callable, coins: int) -> void:
	_up = ups.call(shown); set_coins(coins); _shown = shown; _my_skins = my_skins; var c: Dictionary = Level.CARS[shown]; var mine: bool = owned.call(shown)
	_car_name.set_text(c.name); _car_about.text = c.about; _car_speed.text = "Top speed %d km/h" % Level.kmh(shown, _up); _car_bar.queue_redraw()
	_equip.disabled = not mine; _equip.text = "Drive this car" if mine else "Finish " + Maps.NAMES[c.map - 1] if c.map > 0 else "Found in crates"; _set_heart(_love, shown in loved)
	var full := _up >= Level.UPGRADES; var price: int = 0 if full else Prizes.PRICES[_up]; _faster_locked = not mine
	_faster.disabled = not mine or full or coins < price; _faster.text = "Upgrades: get this car first" if not mine else "      Fully upgraded!" if full else "     +%d km/h for %d" % [Level.FASTER, price] if coins >= price else "     Need %d more" % (price - coins)
	var fsb := box(Color("7be39c") if not _faster.disabled else Color("bfe9cb") if full and mine else Color("a4a9cb"), 20, 4, 7); for k in ["normal", "disabled"]: _faster.add_theme_stylebox_override(k, fsb)
	_faster.add_theme_color_override("font_disabled_color", INK); _faster.queue_redraw()
	if _paint_car != shown: open_paint(false)
	_paint_button.disabled = not mine; _skin_button.disabled = not mine; _skin_button.add_theme_color_override("font_disabled_color", PAPER); _fill_skins(); _paint_button.add_theme_color_override("font_disabled_color", PAPER); _color_button(_paint_button, Toon.paint_of(shown))
	_equip.add_theme_color_override("font_disabled_color", PAPER); _equip.add_theme_font_size_override("font_size", 29 if mine else 25)
	for old in _car_row.get_children(): _car_row.remove_child(old); old.queue_free()
	var order: Array = Level.CARS.keys().filter(func(id): return id in loved) + Level.CARS.keys().filter(func(id): return not id in loved)
	for id: String in order:
		var b := button("", car_shown.emit.bind(id), false, Vector2(0, 124)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.name = id; b.set_meta("car", id); _car_row.add_child(b); var has: bool = owned.call(id)
		var sb := box(AMBER if id == shown else PAPER if has else Color("8d93bf"), 20, 4, 7); for k in ["normal", "hover"]: b.add_theme_stylebox_override(k, sb)
		var v := _full(VBoxContainer.new()); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", -2); b.add_child(v)
		_add(v, label(Level.CARS[id].name, 19)); _add(v, label("%d km/h" % Level.kmh(id, ups.call(id)), 19, Color("4d5078"))); _add(v, label("In use" if id == equipped else "Yours" if has else Maps.NAMES[Level.CARS[id].map - 1] if Level.CARS[id].map > 0 else "In crates", 15, Color("c2321f") if id == equipped else Color("2c7a45") if has else INK))
		var room := Control.new(); room.custom_minimum_size.y = 34; room.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(room)
		var h := _heart(Vector2(72, 50), func(): car_loved.emit(id), true); b.add_child(h); h.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); h.offset_left = -36; h.offset_right = 36; h.offset_top = -50; h.offset_bottom = 0; _set_heart(h, id in loved); b.set_meta("heart", h)

func _lock() -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(30, 36); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var o := Vector2(c.size.x / 2, 0); c.draw_arc(o + Vector2(0, 13), 9, PI, TAU, 16, INK, 5, true); c.draw_line(o + Vector2(-9, 12), o + Vector2(-9, 18), INK, 5); c.draw_line(o + Vector2(9, 12), o + Vector2(9, 18), INK, 5); c.draw_style_box(box(INK, 7, 0), Rect2(o + Vector2(-15, 16), Vector2(30, 21))); c.draw_circle(o + Vector2(0, 26), 4, AMBER, true, -1, true))
	return c

func _star_row(count: Callable, r: float, big := false) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(r * 8, r * 2.4); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		for i in 3:
			var p := PackedVector2Array()
			for j in 10: p.append(Vector2(c.size.x / 2 + (i - 1) * r * 2.4, c.size.y / 2) + Vector2.from_angle(-PI / 2 + j * PI / 5) * (r if j % 2 == 0 else r * 0.56))
			if big: # win screen: each star is stamped on in turn
				var k := clampf(_stamp * 3 - i, 0, 1); var mid := Vector2(c.size.x / 2 + (i - 1) * r * 2.4, c.size.y / 2)
				c.draw_colored_polygon(p, Color("a5abc6"))
				if i < count.call() and k > 0:
					for j in 10: p[j] = mid + (p[j] - mid) * lerpf(2.6, 1.0, k * k)
					c.draw_colored_polygon(p, Color(Color("f0a800"), k)); p.append(p[0]); c.draw_polyline(p, Color(INK, k), 4)
			else: c.draw_colored_polygon(p, Color("e89a00") if i < count.call() else Color("a5abc6")))
	return c

func _icon(kind: String, action: Callable) -> Button:
	var b := button("", action, false, Vector2(80, 76))
	b.draw.connect(func():
		var o := b.size / 2
		if kind == "full":  # four corners: pointing out, or in when it is already on
			for x in [-1, 1]:
				for y in [-1, 1]:
					var far := Vector2(x * 17, y * 15); var near := Vector2(x * 7, y * 6); var tip := near if _full_on else far; var arm := (far - near) * (1.0 if _full_on else -1.0)
					b.draw_polyline(PackedVector2Array([o + tip + Vector2(arm.x, 0), o + tip, o + tip + Vector2(0, arm.y)]), INK, 6)
		elif kind == "pause":
			for d in [-9, 9]: b.draw_line(o + Vector2(d, -14), o + Vector2(d, 14), INK, 8)
		else:
			b.draw_arc(o, 15, -PI * 0.75, PI * 0.85, 28, INK, 6, true)
			var e := o + Vector2.from_angle(-PI * 0.75) * 15
			b.draw_colored_polygon(PackedVector2Array([e + Vector2(-10, -10), e + Vector2(8, 4), e + Vector2(-11, 9)]), INK))
	return b

# ---- full screen ----
var _full_icon: Button; var _full_button: Button; var _full_on := false; var _full_mode := ""
func _make_home() -> void:
	var c := _screen("home"); _full_icon = _icon("full", _full_pressed); c.add_child(_full_icon); _full_icon.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _full_icon.offset_left = -102; _full_icon.offset_right = -22; _full_icon.offset_top = 18; _full_icon.offset_bottom = 94
func _full_pressed() -> void:
	if _full_mode == "help": screens.help.visible = true; _drop("help")
	else: full_screen_pressed.emit()
func set_full_screen(mode: String) -> void:
	if mode == _full_mode: return
	_full_mode = mode; _full_on = mode == "on"; _full_icon.visible = mode != "app"; _full_icon.queue_redraw(); _full_button.visible = mode != "app"; _full_button.text = "Full screen: on" if _full_on else "Full screen: off" if mode == "off" else "Full screen"
## iPhones do not let a website hide the address bar, but a home screen icon opens without one.
func _make_help() -> void:
	var v := _card("help"); v.add_child(pix("FULL SCREEN", 6, RED)); _add(v, label("On iPhone, add the game to your Home Screen:", 24))
	for t in ["1. Tap the Share button in your browser", "2. Tap Add to Home Screen", "3. Open Hot Wreck from its new icon"]: v.add_child(label(t, 26))
	_add(v, label("Stars and cars start fresh in the new icon.", 21, Color("5b6088")))
	v.add_child(button("Got it", func(): screens.help.visible = false, true, Vector2(0, 76)))

func _make_hud() -> void:
	_hud = _full(Control.new()); add_child(_hud); screens.hud = _hud
	_bar = MarginContainer.new(); _bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); _bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; _hud.add_child(_bar)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 14); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; _bar.add_child(row)
	var tag := PanelContainer.new(); tag.add_theme_stylebox_override("panel", box(INK, 24, 0)); tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := VBoxContainer.new(); left.add_theme_constant_override("separation", 8); left.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(left); left.add_child(tag); tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_dare = PanelContainer.new(); var dare_box := box(INK, 20, 0); dare_box.content_margin_left = 14; dare_box.content_margin_right = 18; dare_box.content_margin_top = 6; dare_box.content_margin_bottom = 6; _dare.add_theme_stylebox_override("panel", dare_box); _dare.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; _dare.mouse_filter = Control.MOUSE_FILTER_IGNORE; left.add_child(_dare)
	var dare_row := HBoxContainer.new(); dare_row.add_theme_constant_override("separation", 10); _dare.add_child(dare_row); dare_row.add_child(_crate_icon(26)); _dare_text = label("", 21, PAPER); dare_row.add_child(_dare_text)
	_purse = _coin_pill(true); _purse.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; left.add_child(_purse)
	var r2 := HBoxContainer.new(); r2.add_theme_constant_override("separation", 16); tag.add_child(r2)
	_level = label("", 25, PAPER); _time = label("0:00", 25, AMBER); _time.custom_minimum_size.x = 72; r2.add_child(_level); r2.add_child(_make_road()); r2.add_child(_time)
	var space := Control.new(); space.size_flags_horizontal = Control.SIZE_EXPAND_FILL; space.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(space)
	# normal buttons only follow the first finger, so game.gd checks these two itself (see icon_at)
	for d in [["restart", back_pressed], ["pause", pause_pressed]]:
		var b := _icon(d[0], func(): pass); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(b); icons[d[0]] = {button = b, action = d[1]}
	_tip = PanelContainer.new(); _tip.add_theme_stylebox_override("panel", box(PAPER, 22)); _tip_text = label("", 25); _tip.add_child(_tip_text); _tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tip_row := CenterContainer.new(); tip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE; tip_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); tip_row.offset_top = 112; tip_row.add_child(_tip); _hud.add_child(tip_row)
	_make_dial(); _make_tank(); _make_nitro(); _make_arrow(); _shout = pix("", 12, Color("ffd23f"), 6); _shout.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_shout.offset_top = 175; _shout.offset_bottom = 300; _shout.modulate.a = 0; _hud.add_child(_shout)
	_gain = pix("", 8, AMBER, 5); _gain.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); _gain.offset_top = 300; _gain.offset_bottom = 380; _gain.modulate.a = 0; _hud.add_child(_gain)

## A little road that shows how far you are, with a dot for every checkpoint.
var _road: Control; var _road_k := 0.0; var _road_stops := PackedFloat32Array(); var _road_stop := 0; var _road_ends := Vector2(0, 1)
func _make_road() -> Control:
	_road = Control.new(); _road.custom_minimum_size = Vector2(250, 30); _road.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_road.draw.connect(func():
		var y := _road.size.y / 2; var w := _road.size.x - 20; _road.draw_style_box(box(Color("5a5f8f"), 5, 0), Rect2(10, y - 5, w, 10)); _road.draw_style_box(box(Color("4ccf7a"), 5, 0), Rect2(10, y - 5, maxf(10, w * _road_k), 10))
		for i in range(1, _road_stops.size()): _road.draw_circle(Vector2(10 + w * _road_stops[i], y), 3, INK if i <= _road_stop else PAPER, true, -1, true)
		for i in 4: _road.draw_rect(Rect2(10 + w - 4 + (i % 2) * 6, y - 12 + i * 6, 6, 6), PAPER)
		_road.draw_circle(Vector2(10 + w * _road_k, y), 10, AMBER, true, -1, true); _road.draw_circle(Vector2(10 + w * _road_k, y), 5, RED, true, -1, true))
	return _road
func set_progress(L: Level, stop: int) -> void:
	_road_ends = Vector2(L.stops[0].x, L.finish_x); _road_stop = stop; _road_stops.clear()
	for s in L.stops: _road_stops.append(inverse_lerp(_road_ends.x, _road_ends.y, s.x))
	_road.custom_minimum_size.x = clampf(_road_stops.size() * 17.0, 200, 480); _road.queue_redraw()
var _dare: Control; var _dare_text: Label
## The crate challenge. good = it can still be won.
func set_challenge(text: String, good: bool) -> void:
	if _dare_text.text == text and _dare.visible == (text != ""): return
	_dare.visible = text != ""; _dare_text.text = text; _dare.modulate.a = 1.0 if good else 0.65
static func clock(t: float) -> String: return "%d:%02d" % [int(t) / 60, int(t) % 60]

## The speedometer: a dial from 0 to 200 km/h. The red mark is this car's top speed.
var _dial: Control; var _dial_text: Label; var _kmh := 0.0; var _top := 110.0
func _make_dial() -> void:
	_dial = Control.new(); _dial.mouse_filter = Control.MOUSE_FILTER_IGNORE; _dial.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _dial.offset_left = -84; _dial.offset_right = 84; _dial.offset_top = -138; _dial.offset_bottom = -10; _hud.add_child(_dial)
	var face := box(PAPER, 84, 5); face.corner_radius_bottom_left = 30; face.corner_radius_bottom_right = 30; var angle := func(v: float) -> float: return PI + clampf(v / 200, 0, 1.04) * PI
	_dial.draw.connect(func():
		var o := Vector2(84, 84); _dial.draw_style_box(face, Rect2(0, 0, 168, 128)); _dial.draw_arc(o, 64, PI, TAU, 24, Color("c3c9e4"), 9); _dial.draw_arc(o, 64, PI, angle.call(_kmh), 24, Color("4ccf7a").lerp(RED, clampf(_kmh / maxf(_top, 1) * 2 - 1, 0, 1)), 9)
		for i in 11: var d := Vector2.from_angle(PI + i * PI / 10); _dial.draw_line(o + d * 56, o + d * (46 if i % 5 == 0 else 51), INK, 3)
		var r := Vector2.from_angle(angle.call(_top)); _dial.draw_line(o + r * 50, o + r * 72, RED, 6)
		var n := Vector2.from_angle(angle.call(_kmh)); _dial.draw_line(o, o + n * 50, INK, 7); _dial.draw_circle(o, 9, RED))
	_dial_text = label("0 km/h", 21); _dial_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _dial_text.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _dial_text.offset_top = -34; _dial_text.offset_bottom = -5; _dial.add_child(_dial_text)
func set_speed(v: float, top: float) -> void:
	if absf(v - _kmh) < 0.05 and top == _top: return
	_kmh = v; _top = top; _dial_text.text = "%d km/h" % roundi(v); _dial.queue_redraw()

## The rocket button above the gas pedal. It fills up with blue while you fly.
signal nitro_pressed
var _rocket: Control; var _charge := 0.0; var _burning := false
func _make_nitro() -> void:
	_rocket = Control.new(); _rocket.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rocket.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); _rocket.offset_left = -150; _rocket.offset_right = -22; _rocket.offset_top = -408; _rocket.offset_bottom = -280; _rocket.pivot_offset = Vector2(64, 64); _hud.add_child(_rocket)
	_rocket.draw.connect(func():
		var o := Vector2(64, 64); var ready := _charge >= Sim.CHARGE_MIN
		_rocket.draw_circle(o, 62, INK, true, -1, true); _rocket.draw_circle(o, 55, Color("c3c9e4") if not ready else PAPER, true, -1, true)
		if _charge > 0.01:   # filled from the bottom up
			var from := acos(clampf(_charge * 2 - 1, -1, 1)); var pts := PackedVector2Array()
			for i in 25: pts.append(o + Vector2.from_angle(PI / 2 - from + i * from / 12) * 55)
			_rocket.draw_colored_polygon(pts, Color("4f8dfd") if ready else Color("9db8f0"))
		_rocket.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -38), o + Vector2(13, -20), o + Vector2(13, 6), o + Vector2(25, 18), o + Vector2(-25, 18), o + Vector2(-13, 6), o + Vector2(-13, -20)]), RED if ready else Color("8a8fb5"))
		_rocket.draw_circle(o + Vector2(0, -14), 6, PAPER, true, -1, true)
		var f := _rocket.get_theme_default_font(); _rocket.draw_string_outline(f, Vector2(0, 107), "NITRO", HORIZONTAL_ALIGNMENT_CENTER, 128, 24, 8, INK); _rocket.draw_string(f, Vector2(0, 107), "NITRO", HORIZONTAL_ALIGNMENT_CENTER, 128, 24, Color.WHITE))
	icons.nitro = {button = _rocket, action = nitro_pressed}
func set_nitro(charge: float, burning: bool) -> void:
	var ready := charge >= Sim.CHARGE_MIN
	_rocket.scale = Vector2.ONE * (1.0 + 0.06 * absf(sin(Time.get_ticks_msec() / 160.0)) if ready else 1.0)
	if absf(charge - _charge) < 0.005 and burning == _burning: return
	_charge = charge; _burning = burning; _rocket.queue_redraw()

## The fuel meter, next to the speedometer: E is empty, F is full.
var _tank: Control; var _fuel := 100.0; var _pop := 0.0
func _make_tank() -> void:
	_tank = Control.new(); _tank.mouse_filter = Control.MOUSE_FILTER_IGNORE; _tank.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _tank.offset_left = 96; _tank.offset_right = 226; _tank.offset_top = -112; _tank.offset_bottom = -10; _tank.pivot_offset = Vector2(65, 102); _hud.add_child(_tank)
	var face := box(PAPER, 65, 5); face.corner_radius_bottom_left = 26; face.corner_radius_bottom_right = 26; var alarm := box(Color("ffb3a8"), 65, 5); alarm.corner_radius_bottom_left = 26; alarm.corner_radius_bottom_right = 26
	_tank.draw.connect(func():
		var o := Vector2(65, 68); var low := _fuel < Fuel.LOW; _tank.draw_style_box(alarm if low and int(Time.get_ticks_msec() / 250) % 2 else face, Rect2(0, 0, 130, 102)); var end := PI + _fuel / Fuel.FULL * PI
		_tank.draw_arc(o, 48, PI, TAU, 24, Color("c3c9e4"), 9); if _fuel > 1: _tank.draw_arc(o, 48, PI, end, 24, RED if low else AMBER if _fuel < 50 else Color("4ccf7a"), 9)
		_tank.draw_line(o - Vector2(42, 0), o - Vector2(54, 0), RED, 5); _tank.draw_line(o, o + Vector2.from_angle(end) * 38, INK, 6); _tank.draw_circle(o, 8, RED)
		var f := _tank.get_theme_default_font(); _tank.draw_string(f, Vector2(13, 94), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, RED); _tank.draw_string(f, Vector2(103, 94), "F", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, INK)
		_tank.draw_style_box(box(RED, 4, 3), Rect2(54, 78, 20, 19)); _tank.draw_line(Vector2(57, 76), Vector2(66, 76), INK, 3); _tank.draw_line(Vector2(73, 80), Vector2(79, 73), INK, 4))
func set_fuel(v: float) -> void: _fuel = v; _tank.queue_redraw()
## A small jump of the meter when you pick up a can.
func fuel_pop() -> void: _tank.scale = Vector2.ONE * 1.3; create_tween().tween_property(_tank, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
var _empty_info: Label
func _make_empty() -> void:
	var v := _card("empty"); v.add_child(pix("OUT OF PETROL", 7, RED)); _empty_info = _add(v, label("", 24))
	v.add_child(button("Try again", restart_pressed.emit, true, Vector2(0, 80))); var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 15); v.add_child(row)
	for d in [["Levels", "levels"], ["Car", "garage"], ["Home", "home"]]: var b := button(d[0], goto.emit.bind(d[1])); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b)
func show_empty(t: float) -> void: _empty_info.text = "Your run ended after %s.\nPick up the red cans to keep going!" % clock(t)

## The end of the tutorial.
func _make_ready() -> void:
	var v := _card("ready"); v.add_child(pix("READY TO GO!", 7, RED)); _add(v, label("Finish levels to open new maps and win cars.\nBeat the crate time with 2 flips to win a crate!\nFlips and wins earn coins to make cars faster.", 24))
	v.add_child(button("Let's go!", goto.emit.bind("maps"), true, Vector2(0, 80)))
## The teacher's bubble, and an arrow that bounces above the thing it talks about.
var _arrow: Control; var _coach := ""
func set_coach(text: String, point: String) -> void:
	if text != _coach: _coach = text; _tip_text.text = text; _tip.visible = text != ""; _tip.modulate.a = 1
	_arrow.visible = point != ""; if point == "": return
	var v := get_viewport().get_visible_rect().size; var gap := margins()
	var at: Vector2 = {"gas": Vector2(v.x - gap.y - 90, v.y - 262), "brake": Vector2(gap.x + 105, v.y - 192), "fuel": Vector2(v.x / 2 + 161, v.y - 124)}[point]
	_arrow.position = at + Vector2(0, -absf(sin(Time.get_ticks_msec() / 190.0)) * 26)
func _make_arrow() -> void:
	_arrow = Control.new(); _arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE; _arrow.visible = false; _hud.add_child(_arrow)
	_arrow.draw.connect(func():
		var p := PackedVector2Array([Vector2(0, 0), Vector2(-40, -44), Vector2(-17, -44), Vector2(-17, -92), Vector2(17, -92), Vector2(17, -44), Vector2(40, -44)])
		_arrow.draw_colored_polygon(p, AMBER); p.append(p[0]); _arrow.draw_polyline(p, INK, 7, true))

## Which corner button is under this point? Returns its signal, or null.
func icon_at(p: Vector2) -> Variant:
	for k in icons:
		if icons[k].button.get_global_rect().grow(8).has_point(p): return icons[k].action
	return null

func _fit_safe_area() -> void:  # keeps buttons clear of camera cut-outs
	var gap := Vector4(22, 18, 22, 18)
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size()); var safe := Rect2(DisplayServer.get_display_safe_area()); var k := get_viewport().get_visible_rect().size.x / win.x
		gap.x = maxf(gap.x, safe.position.x * k + 8); gap.y = maxf(gap.y, safe.position.y * k + 8); gap.z = maxf(gap.z, (win.x - safe.end.x) * k + 8)
	_bar.add_theme_constant_override("margin_left", int(gap.x)); _bar.add_theme_constant_override("margin_top", int(gap.y)); _bar.add_theme_constant_override("margin_right", int(gap.z))
func margins() -> Vector2: return Vector2(_bar.get_theme_constant("margin_left"), _bar.get_theme_constant("margin_right"))

## A steel plate that drops in from above on two chains.
func _card(id: String) -> VBoxContainer:
	var c := _screen(id, Color("14142a", 0.62)); var mid := _full(CenterContainer.new()); c.add_child(mid); _cards[id] = mid
	var p := PanelContainer.new(); var sb := box(STEEL, 34, 5, 10); sb.content_margin_left = 44; sb.content_margin_right = 44; sb.content_margin_top = 24; sb.content_margin_bottom = 32
	p.add_theme_stylebox_override("panel", sb); mid.add_child(p)
	p.draw.connect(func():
		_screws(p, 30, 6)
		for x in [70.0, p.size.x - 70]:
			for i in 16: p.draw_circle(Vector2(x, -10 - i * 15), 9 if i % 2 else 6, INK, true, -1, true); p.draw_circle(Vector2(x, -10 - i * 15), 6 if i % 2 else 3, Color("c9cfe8"), true, -1, true))
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 430; v.add_theme_constant_override("separation", 15); p.add_child(v)
	return v
func _drop(id: String) -> void:
	var mid: Control = _cards[id]; mid.position.y = -720; var t := create_tween(); t.tween_property(mid, "position:y", 0.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if id == "won": _stamp = 0; t.tween_method(func(k): _stamp = k; _win_stars.queue_redraw(), 0.0, 1.0, 0.75)

# ---- steel doors that shut and open between screens ----
func _make_doors() -> void:
	_blocker = _full(Control.new()); _blocker.mouse_filter = Control.MOUSE_FILTER_STOP; _blocker.visible = false; add_child(_blocker)
	for side in 2:
		var d := Control.new(); d.mouse_filter = Control.MOUSE_FILTER_IGNORE; _blocker.add_child(d); _doors.append(d)
		d.draw.connect(func():
			d.draw_rect(Rect2(Vector2.ZERO, d.size), Color("4d539a")); var edge := d.size.x - 46 if side == 0 else 0.0
			for i in 5:
				for j in 4:
					var q := Rect2(Vector2(i * d.size.x / 5 + 6, j * d.size.y / 4 + 6), Vector2(d.size.x / 5 - 12, d.size.y / 4 - 12)); d.draw_style_box(box(Color("6a71bd") if (i + j) % 2 else Color("737ac8"), 24, 4), q)
					for c in [Vector2(10, 10), Vector2(q.size.x - 18, 10), Vector2(10, q.size.y - 18), q.size - Vector2(18, 18)]: d.draw_circle(q.position + c + Vector2(8, 8), 6, Color("a5abec"), true, -1, true)
			d.draw_rect(Rect2(edge, 0, 46, d.size.y), INK)
			for i in range(-1, int(d.size.y / 46) + 1, 2): var y := i * 46.0; d.draw_colored_polygon(PackedVector2Array([Vector2(edge, y + 46), Vector2(edge + 46, y), Vector2(edge + 46, y + 46), Vector2(edge, y + 92)]), AMBER))
func _place_doors(k: float) -> void:  # 0 = open, 1 = shut
	var v := get_viewport().get_visible_rect().size; var half := Vector2(v.x / 2, v.y)
	for i in 2: _doors[i].size = half
	_doors[0].position = Vector2(-half.x * (1 - k), 0); _doors[1].position = Vector2(half.x + half.x * (1 - k), 0)
## Shuts the doors, does the action behind them, then opens them again.
func doors(action: Callable, delay := 0.0) -> void:
	if busy: return
	busy = true; _place_doors(0); _blocker.visible = true; var t := create_tween()
	if delay: t.tween_interval(delay)
	t.tween_method(_place_doors, 0.0, 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	doors_shut.emit(); action.call(); await get_tree().process_frame; await get_tree().process_frame
	busy = false; t = create_tween(); t.tween_method(_place_doors, 1.0, 0.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func(): if not busy: _blocker.visible = false)

func _add(v: Control, l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); return l

var _skips: Array[Button] = []
func _make_pause() -> void:
	var v := _card("paused")
	v.add_child(pix("PAUSED", 9, RED)); _pause_info = _add(v, label("", 24))
	v.add_child(button("Resume", resume_pressed.emit, true, Vector2(0, 80))); var again := HBoxContainer.new(); again.add_theme_constant_override("separation", 15); v.add_child(again)
	for d in [["Last checkpoint", back_pressed], ["Restart level", restart_pressed]]: var b := button(d[0], d[1].emit); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; again.add_child(b)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 15); v.add_child(row)
	for d in [["Levels", "levels"], ["Car", "garage"], ["Home", "home"]]:
		var b := button(d[0], goto.emit.bind(d[1])); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b)
		if d[1] != "home": _skips.append(b)
	var set_row := HBoxContainer.new(); set_row.add_theme_constant_override("separation", 15); v.add_child(set_row); _full_button = button("Full screen: off", _full_pressed)
	for b in [_sound_button(), _full_button]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; set_row.add_child(b)

func _make_win() -> void:
	var v := _card("won")
	_win_title = pix("", 8, RED); v.add_child(_win_title); _win_stars = _star_row(func(): return _stars, 34, true); v.add_child(_win_stars); _win_info = _add(v, label("", 24)); var pay := _coin_row(""); v.add_child(pay); _win_coins = pay.get_child(1)
	_crate_button = button("Open your crate", goto_crate, false, Vector2(0, 72)); _crate_button.add_theme_stylebox_override("normal", box(AMBER, 20, 4, 7)); var prizes := HBoxContainer.new(); prizes.add_theme_constant_override("separation", 15); v.add_child(prizes); prizes.add_child(_crate_button)
	_new_car = button("See your new car", goto.emit.bind("garage"), false, Vector2(0, 72)); _new_car.add_theme_stylebox_override("normal", box(AMBER, 20, 4, 7)); prizes.add_child(_new_car)
	for b in [_crate_button, _new_car]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next = button("Next level", next_pressed.emit, true, Vector2(0, 80)); v.add_child(_next)
	var last := HBoxContainer.new(); last.add_theme_constant_override("separation", 15); v.add_child(last)
	for b in [button("Play again", restart_pressed.emit), button("Levels", goto.emit.bind("levels"))]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; last.add_child(b)
var _crate_button: Button; var _win_coins: Label
func set_won_prizes(crates: int, new_car: String) -> void: _crate_button.visible = crates > 0; _crate_button.text = "Open your crate!" if crates == 1 else "Open your crates (%d)" % crates; _new_car.visible = new_car != ""; _new_car.text = "New car: %s!" % new_car

func show_screen(id: String) -> void:
	for k in screens: screens[k].visible = k == id or (k == "hud" and id in ["play", "paused", "won", "empty", "ready"])
	if _cards.has(id): _drop(id)

func start_level(n: int, L: Level, seen := true) -> void:
	_level.text = "%d. %s" % [n + 1, L.title] if n >= 0 else L.title; _pause_info.text = "Level %d: %s" % [n + 1, L.title] if n >= 0 else L.title; _tip_text.text = L.tip
	_purse.visible = n >= 0; _gain.modulate.a = 0; _arrow.visible = false; _coach = ""; _tip.visible = true
	for b in _skips: b.visible = seen   # no way around the tutorial the first time
	_tip.modulate.a = 1
	if _tip_tween: _tip_tween.kill()
	if n < 0: return   # the teacher decides what the bubble says
	_tip_tween = create_tween(); _tip_tween.tween_interval(5); _tip_tween.tween_property(_tip, "modulate:a", 0.0, 0.4)

func set_time(t: float, x := 0.0) -> void:
	_time.text = clock(t); var k := clampf(inverse_lerp(_road_ends.x, _road_ends.y, x), 0, 1)
	if absf(k - _road_k) > 0.001: _road_k = k; _road.queue_redraw()

func shout(text: String) -> void:
	_shout.set_text(text); _shout.modulate.a = 1
	if _shout_tween: _shout_tween.kill()
	_shout_tween = create_tween(); _shout_tween.tween_interval(0.8); _shout_tween.tween_property(_shout, "modulate:a", 0.0, 0.3)

func show_win(title: String, stars: int, info: String, last: bool, coins: int) -> void:
	_win_coins.text = "+%d coins" % coins
	_win_title.set_text(title); _stars = stars; _win_stars.queue_redraw(); _win_info.text = info; _next.text = "Pick a new map" if last else "Next level"
