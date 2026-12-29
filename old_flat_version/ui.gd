class_name UI
extends CanvasLayer
## Every screen: home, levels, driving display, pause, win. Built in code, no scene files.
const INK := Color("2b1b36"); const PAPER := Color("fff6e3"); const LIME := Color("c6e04a"); const BERRY := Color("e8436f")
const TITLE := ["HOT", "WRECK"]        ## change the name of the game here
const SUBTITLE := "Crazy Car Stunts"

signal play_pressed; signal level_picked(i: int); signal resume_pressed; signal restart_pressed
signal pause_pressed; signal next_pressed; signal goto(screen: String); signal sound_toggled; signal unlock_pressed

var fat := FontVariation.new()    ## heavy slanted headline font
var bold := FontVariation.new()
var screens := {}
var icons := {}
var press := {gas = 0.0, brake = 0.0}   ## 0 = pedal up, 1 = pedal pushed down
var _hud: Control; var _pedals: Control; var _bar: MarginContainer
var _time: Label; var _level: Label; var _tip: PanelContainer; var _tip_text: Label; var _shout: Label
var _grid: GridContainer; var _pause_info: Label
var _win_title: Label; var _win_info: Label; var _win_stars: Control; var _next: Button; var _stars := 0
var _sound_buttons: Array[Button] = []
var _tip_tween: Tween; var _shout_tween: Tween

func _ready() -> void:
	fat.base_font = ThemeDB.fallback_font; fat.variation_embolden = 1.3
	fat.variation_transform = Transform2D(Vector2(0.86, 0.2), Vector2(0, 1), Vector2.ZERO)
	bold.base_font = ThemeDB.fallback_font; bold.variation_embolden = 0.7
	_make_home(); _make_levels(); _make_hud(); _make_pause(); _make_win()
	get_viewport().size_changed.connect(_fit_safe_area); _fit_safe_area()

func box(color: Color, radius := 14, border := 4, drop := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = color; s.border_color = INK
	s.set_border_width_all(border); s.set_corner_radius_all(radius); s.corner_detail = 10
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
	var c := LIME if main else PAPER
	b.add_theme_stylebox_override("normal", box(c, 14, 4, 6)); b.add_theme_stylebox_override("hover", box(c.lightened(0.25), 14, 4, 6))
	var down := box(c.darkened(0.06)); down.content_margin_top = 16; down.content_margin_bottom = 4
	b.add_theme_stylebox_override("pressed", down); b.add_theme_stylebox_override("disabled", box(Color(PAPER, 0.45), 14, 3))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, INK)
	b.add_theme_font_override("font", bold); b.add_theme_font_size_override("font_size", 32 if main else 25)
	b.pressed.connect(action)
	return b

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

func _make_home() -> void:
	var c := _screen("home")
	var a := label(TITLE[0], 190, BERRY, fat, 26); a.position = Vector2(100, 40); a.rotation_degrees = -4; c.add_child(a)
	var b := label(TITLE[1], 190, PAPER, fat, 26); b.position = Vector2(180, 200); b.rotation_degrees = -4; c.add_child(b)
	var tag := PanelContainer.new(); tag.add_theme_stylebox_override("panel", box(INK, 8, 0)); tag.position = Vector2(110, 456)
	tag.add_child(label(SUBTITLE, 32, PAPER)); c.add_child(tag)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 18); row.position = Vector2(110, 556)
	row.add_child(button("Play", play_pressed.emit, true, Vector2(210, 88))); row.add_child(button("Levels", goto.emit.bind("levels"), false, Vector2(150, 88)))
	var s := _sound_button(); s.custom_minimum_size = Vector2(190, 88); row.add_child(s); c.add_child(row)

func _make_levels() -> void:
	var c := _screen("levels", Color("bfe6df"))
	var m := _full(MarginContainer.new())
	for side in ["left", "right"]: m.add_theme_constant_override("margin_" + side, 90)
	for side in ["top", "bottom"]: m.add_theme_constant_override("margin_" + side, 24)
	c.add_child(m)
	var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 18); m.add_child(col)
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 16); col.add_child(head)
	var t := label("Pick a level", 58, INK, fat); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(t)
	head.add_child(button("Unlock all (testing)", unlock_pressed.emit)); head.add_child(button("Home", goto.emit.bind("home")))
	_grid = GridContainer.new(); _grid.columns = 5; _grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 16); _grid.add_theme_constant_override("v_separation", 18); col.add_child(_grid)

func fill_levels(names: Array, open: int, stars: Dictionary) -> void:
	for old in _grid.get_children(): old.queue_free()
	for i in names.size():
		var b := button("", level_picked.emit.bind(i)); b.disabled = i >= open
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var v := _full(VBoxContainer.new()); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); b.add_child(v)
		if b.disabled: v.modulate.a = 0.6
		for l: Label in [label(str(i + 1), 44, INK, fat), label(names[i], 20)]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
		if b.disabled:
			var l := label("Locked", 18); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
		else: v.add_child(_star_row(func(): return stars.get(i, 0), 11))
		_grid.add_child(b)

func _star_row(count: Callable, r: float) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(r * 8, r * 2.4); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		for i in 3:
			var p := PackedVector2Array()
			for j in 10: p.append(Vector2(c.size.x / 2 + (i - 1) * r * 2.4, c.size.y / 2) + Vector2.from_angle(-PI / 2 + j * PI / 5) * (r if j % 2 == 0 else r * 0.45))
			c.draw_colored_polygon(p, BERRY if i < count.call() else Color("c9bda9")))
	return c

func _icon(kind: String, action: Callable) -> Button:
	var b := button("", action, false, Vector2(80, 76))
	b.draw.connect(func():
		var o := b.size / 2
		if kind == "pause":
			for d in [-9, 9]: b.draw_line(o + Vector2(d, -14), o + Vector2(d, 14), INK, 8)
		else:
			b.draw_arc(o, 15, -PI * 0.75, PI * 0.85, 28, INK, 6, true)
			var e := o + Vector2.from_angle(-PI * 0.75) * 15
			b.draw_colored_polygon(PackedVector2Array([e + Vector2(-10, -10), e + Vector2(8, 4), e + Vector2(-11, 9)]), INK))
	return b

func _make_hud() -> void:
	_hud = _full(Control.new()); add_child(_hud); screens.hud = _hud
	_pedals = _full(Control.new()); _pedals.draw.connect(_draw_pedals); _hud.add_child(_pedals)
	_bar = MarginContainer.new(); _bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); _bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; _hud.add_child(_bar)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 14); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; _bar.add_child(row)
	var tag := PanelContainer.new(); tag.add_theme_stylebox_override("panel", box(INK, 12, 0)); tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; tag.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(tag)
	var r2 := HBoxContainer.new(); r2.add_theme_constant_override("separation", 16); tag.add_child(r2)
	_level = label("", 25, PAPER); _time = label("0.0", 25, LIME); _time.custom_minimum_size.x = 60; r2.add_child(_level); r2.add_child(_time)
	var space := Control.new(); space.size_flags_horizontal = Control.SIZE_EXPAND_FILL; space.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(space)
	# normal buttons only follow the first finger, so game.gd checks these two itself (see icon_at)
	for d in [["restart", restart_pressed], ["pause", pause_pressed]]:
		var b := _icon(d[0], func(): pass); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(b); icons[d[0]] = {button = b, action = d[1]}
	_tip = PanelContainer.new(); _tip.add_theme_stylebox_override("panel", box(PAPER, 12)); _tip_text = label("", 25); _tip.add_child(_tip_text); _tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tip_row := CenterContainer.new(); tip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE; tip_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); tip_row.offset_top = 112; tip_row.add_child(_tip); _hud.add_child(tip_row)
	_shout = label("", 110, PAPER, fat, 26); _shout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _shout.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_shout.offset_top = 190; _shout.modulate.a = 0; _hud.add_child(_shout)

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
	_pedals.queue_redraw()

func _draw_pedals() -> void:
	var s := _pedals.size; var ml := float(_bar.get_theme_constant("margin_left")); var mr := float(_bar.get_theme_constant("margin_right"))
	_pedal(Rect2(ml + 8, s.y - 178, 190, 150), press.brake, "Brake", 2, Color("f58aa5"))
	_pedal(Rect2(s.x - mr - 146, s.y - 248, 138, 220), press.gas, "Gas", 4, LIME)

## A plate hinged at the floor. k = 0 standing up, k = 1 pushed flat.
func _pedal(r: Rect2, k: float, text: String, grips: int, lit: Color) -> void:
	var top := r.size.y * (0.04 + 0.5 * k); var inset := 5 + 24 * k; var h := r.size.y - top; var o := r.position
	var at := func(u: float, v: float) -> Vector2:  # u across, v down the plate
		return o + Vector2(lerpf(lerpf(inset, 0, v), r.size.x - lerpf(inset, 0, v), u), top + h * v)
	_pedals.draw_style_box(box(INK, 8, 0), Rect2(o.x - 6, r.end.y - 6, r.size.x + 12, 18))
	var plate := PackedVector2Array([at.call(0.05, 0), at.call(0.95, 0), at.call(1, 0.06), at.call(1, 1), at.call(0, 1), at.call(0, 0.06)])
	var side := PackedVector2Array(); for p in plate: side.append(p + Vector2(0, 13 * (1 - k)))
	_pedals.draw_colored_polygon(side, INK); _pedals.draw_colored_polygon(plate, Color("d9d3e3").lerp(lit, k))
	plate.append(plate[0]); _pedals.draw_polyline(plate, INK, 5, true)
	for i in grips:
		var v0 := 0.36 + i * (0.56 / grips); var v1 := v0 + 0.32 / grips
		_pedals.draw_colored_polygon(PackedVector2Array([at.call(0.13, v0), at.call(0.87, v0), at.call(0.87, v1), at.call(0.13, v1)]), INK)
	_pedals.draw_set_transform(at.call(0.5, 0.22), 0, Vector2(1, 1 - 0.45 * k))
	_pedals.draw_string(bold, Vector2(-r.size.x / 2, 8), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 26, INK); _pedals.draw_set_transform(Vector2.ZERO)

func move_pedals(gas: bool, brake: bool, delta: float) -> void:
	var g: float = move_toward(press.gas, 1.0 if gas else 0.0, delta * 11); var b: float = move_toward(press.brake, 1.0 if brake else 0.0, delta * 11)
	if g != press.gas or b != press.brake: press.gas = g; press.brake = b; _pedals.queue_redraw()

func _card(c: Control) -> VBoxContainer:
	var mid := _full(CenterContainer.new()); c.add_child(mid)
	var p := PanelContainer.new(); var sb := box(PAPER, 22, 5, 10); sb.content_margin_left = 40; sb.content_margin_right = 40; sb.content_margin_top = 22; sb.content_margin_bottom = 30
	p.add_theme_stylebox_override("panel", sb); mid.add_child(p)
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 420; v.add_theme_constant_override("separation", 15); p.add_child(v)
	return v

func _add(v: Control, l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); return l

func _make_pause() -> void:
	var v := _card(_screen("paused", Color(INK, 0.55)))
	_add(v, label("Paused", 64, INK, fat)); _pause_info = _add(v, label("", 24))
	v.add_child(button("Resume", resume_pressed.emit, true, Vector2(0, 80))); v.add_child(button("Restart level", restart_pressed.emit))
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 15); v.add_child(row)
	for d in [["Levels", "levels"], ["Home", "home"]]:
		var b := button(d[0], goto.emit.bind(d[1])); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b)
	v.add_child(_sound_button())

func _make_win() -> void:
	var v := _card(_screen("won", Color(INK, 0.55)))
	_win_title = _add(v, label("", 64, INK, fat)); _win_stars = _star_row(func(): return _stars, 34); v.add_child(_win_stars); _win_info = _add(v, label("", 24))
	_next = button("Next level", next_pressed.emit, true, Vector2(0, 80)); v.add_child(_next)
	v.add_child(button("Play again", restart_pressed.emit)); v.add_child(button("Levels", goto.emit.bind("levels")))

func show_screen(id: String) -> void:
	for k in screens: screens[k].visible = k == id or (k == "hud" and id in ["play", "paused", "won"])

func start_level(n: int, L: Level) -> void:
	_level.text = "%d. %s" % [n + 1, L.title]; _pause_info.text = "Level %d: %s" % [n + 1, L.title]; _tip_text.text = L.tip
	_tip.modulate.a = 1
	if _tip_tween: _tip_tween.kill()
	_tip_tween = create_tween(); _tip_tween.tween_interval(5); _tip_tween.tween_property(_tip, "modulate:a", 0.0, 0.4)

func set_time(t: float) -> void: _time.text = "%.1f" % t

func shout(text: String) -> void:
	_shout.text = text; _shout.modulate.a = 1
	if _shout_tween: _shout_tween.kill()
	_shout_tween = create_tween(); _shout_tween.tween_interval(0.8); _shout_tween.tween_property(_shout, "modulate:a", 0.0, 0.3)

func show_win(title: String, stars: int, info: String, last: bool) -> void:
	_win_title.text = title; _stars = stars; _win_stars.queue_redraw(); _win_info.text = info; _next.text = "Back to levels" if last else "Next level"
