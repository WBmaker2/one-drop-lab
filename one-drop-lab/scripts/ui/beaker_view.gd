class_name BeakerView
extends Control

signal cup_pressed(index: int)

var cup_index := 0
var capacity := Fraction.new(1, 1)
var tick_den := 4
var bands: Array[Dictionary] = []
var display: Array[float] = []
var cup_label := ""
var locked := false
var selected := false
var overflow := false
var overflow_text := ""
var reduced_motion := false
var preview_band := -1
var preview_amount := 0.0
var preview_color := Color.WHITE

var _from: Array[float] = []
var _to: Array[float] = []
var _anim_t := 1.0
var _tween: Tween
var _glass_style: StyleBoxFlat
var _hover := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(260, 300)
	_glass_style = StyleBoxFlat.new()
	_glass_style.bg_color = Color(UI.CREAM, 0.18)
	_glass_style.corner_radius_top_left = 20
	_glass_style.corner_radius_top_right = 20
	_glass_style.corner_radius_bottom_left = 24
	_glass_style.corner_radius_bottom_right = 24
	_glass_style.border_width_left = 4
	_glass_style.border_width_top = 4
	_glass_style.border_width_right = 4
	_glass_style.border_width_bottom = 4
	_glass_style.border_color = Color(UI.CREAM, 0.95)
	_glass_style.shadow_color = Color(0, 0, 0, 0.15)
	_glass_style.shadow_size = 8
	_glass_style.shadow_offset = Vector2(0, 6)
	mouse_entered.connect(func() -> void:
		_hover = true
		queue_redraw()
	)
	mouse_exited.connect(func() -> void:
		_hover = false
		queue_redraw()
	)


func setup(cup_data: Dictionary, index: int) -> void:
	cup_index = index
	capacity = cup_data.get("capacity", Fraction.new(1, 1))
	tick_den = int(cup_data.get("tick_den", 4))
	cup_label = str(cup_data.get("label", ""))
	locked = false
	selected = false
	overflow = false
	overflow_text = ""
	preview_band = -1
	preview_amount = 0.0
	bands.clear()
	display.clear()
	for band in cup_data.get("bands", []):
		var b := {
			"target": band.get("target", Fraction.new(1, 1)),
			"current": Fraction.new(0, 1),
			"color": band.get("color", UI.GOLD),
			"color_id": band.get("color_id", Levels.MOON),
			"label": str(band.get("label", "")),
			"target_text": str(band.get("target_text", "")),
			"equivalent_text": str(band.get("equivalent_text", "")),
		}
		bands.append(b)
		display.append(0.0)
	custom_minimum_size = Vector2(280, 320 if capacity.to_float() <= 1.0 else 340)
	set_currents_from_bands()
	queue_redraw()


func set_currents_from_bands() -> void:
	display.clear()
	for b in bands:
		display.append((b.current as Fraction).to_float())
	queue_redraw()


func get_currents() -> Array[Fraction]:
	var out: Array[Fraction] = []
	for b in bands:
		out.append((b.current as Fraction).clone())
	return out


func find_band_index(color_id: String) -> int:
	for i in bands.size():
		if str(bands[i].color_id) == color_id:
			return i
	return -1


func is_complete() -> bool:
	if bands.is_empty():
		return false
	for b in bands:
		if (b.current as Fraction).compare(b.target as Fraction) != 0:
			return false
	return true


func set_currents(amounts: Array) -> void:
	for i in bands.size():
		if i < amounts.size():
			bands[i].current = amounts[i]
	set_currents_from_bands()


func animate_to(amounts: Array, duration: float = 0.55) -> void:
	_from.clear()
	_to.clear()
	for i in bands.size():
		_from.append(display[i] if i < display.size() else 0.0)
		_to.append(float(amounts[i].to_float()) if i < amounts.size() else 0.0)
	_anim_t = 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if reduced_motion or duration <= 0.0:
		_anim_t = 1.0
		for i in display.size():
			display[i] = _to[i] if i < _to.size() else display[i]
		queue_redraw()
		return
	_tween = create_tween()
	_tween.tween_method(_set_anim_t, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.finished.connect(func() -> void:
		_anim_t = 1.0
		for i in display.size():
			display[i] = _to[i] if i < _to.size() else display[i]
		queue_redraw()
	)


func _set_anim_t(value: float) -> void:
	_anim_t = value
	for i in display.size():
		var a := _from[i] if i < _from.size() else 0.0
		var b := _to[i] if i < _to.size() else a
		display[i] = lerpf(a, b, value)
	queue_redraw()


func set_preview(band_index: int, amount: float, color: Color = Color(UI.GOLD, 0.35)) -> void:
	preview_band = band_index
	preview_amount = amount
	preview_color = color
	queue_redraw()


func clear_preview() -> void:
	preview_band = -1
	preview_amount = 0.0
	queue_redraw()


func set_locked(value: bool) -> void:
	locked = value
	queue_redraw()


func set_selected(value: bool) -> void:
	selected = value
	queue_redraw()


func set_overflow(value: bool, text: String = "") -> void:
	overflow = value
	overflow_text = text
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not locked:
			cup_pressed.emit(cup_index)
			accept_event()


func _draw() -> void:
	var glass := Rect2(Vector2(24, 12), Vector2(size.x - 48, size.y - 36))
	if glass.size.x <= 0 or glass.size.y <= 0:
		return
	# A soft shadow / base.
	draw_rect(Rect2(glass.position + Vector2(0, 8), glass.size), Color(0, 0, 0, 0.08))
	draw_style_box(_glass_style, glass)
	if selected:
		draw_rect(Rect2(glass.position - Vector2(4, 4), glass.size + Vector2(8, 8)), Color(UI.GOLD, 0.9), false, 3.0)
	var inner := Rect2(glass.position + Vector2(10, 10), glass.size - Vector2(20, 20))
	if inner.size.x <= 0 or inner.size.y <= 0:
		return
	var cap := maxf(capacity.to_float(), 0.001)
	var total_h := inner.size.y
	var bottom := inner.position.y + inner.size.y

	# Target regions (faint bands).
	var band_bottoms: Array[float] = []
	var band_tops: Array[float] = []
	var cursor_bottom := bottom
	for b in bands:
		var target_f: float = (b.target as Fraction).to_float()
		var band_h := (target_f / cap) * total_h
		var band_top := cursor_bottom - band_h
		band_bottoms.append(cursor_bottom)
		band_tops.append(band_top)
		draw_rect(Rect2(inner.position.x, band_top, inner.size.x, band_h), Color(b.color, 0.10))
		cursor_bottom = band_top

	# Ticks.
	var tick_count := int(round(cap * float(tick_den)))
	var tick_labels: Array[Dictionary] = []
	for i in range(1, tick_count):
		var value := float(i) / float(tick_den)
		if value >= cap - 0.0001:
			break
		var y := bottom - (value / cap) * total_h
		var is_major := i % tick_den == 0
		draw_line(Vector2(inner.position.x, y), Vector2(inner.position.x + (10 if is_major else 6), y), Color(UI.INK, 0.55), 2.0 if is_major else 1.0)
		if tick_den <= 6 or i % 2 == 0:
			tick_labels.append({"y": y, "text": Fraction.make(i, tick_den).to_text()})

	# Liquid fills.
	for i in bands.size():
		var b: Dictionary = bands[i]
		var current_f: float = display[i] if i < display.size() else 0.0
		var target_f: float = (b.target as Fraction).to_float()
		var band_bottom: float = band_bottoms[i]
		var band_top: float = band_tops[i]
		var fill_h := (minf(current_f, target_f) / cap) * total_h
		if fill_h > 0.0:
			var r := Rect2(inner.position.x + 2, band_bottom - fill_h, inner.size.x - 4, fill_h)
			draw_rect(r, Color(b.color, 0.92))
			# highlight
			draw_rect(Rect2(r.position.x + 4, r.position.y + 4, maxf(4, r.size.x * 0.18), maxf(0, r.size.y - 8)), Color(1, 1, 1, 0.28))
			# a few bubbles
			var bubble_count := clampi(int(r.size.y / 34.0), 1, 4)
			for j in bubble_count:
				var bx := r.position.x + 18 + (j * 37) % maxi(1, int(r.size.x - 30))
				var by := r.position.y + 16 + (j * 29) % maxi(1, int(r.size.y - 22))
				draw_circle(Vector2(bx, by), 3.0 + float(j % 2), Color(1, 1, 1, 0.28))
		# target line
		var line_color := Color(b.color.lightened(0.25), 0.95)
		draw_dashed_line(Vector2(inner.position.x, band_top), Vector2(inner.position.x + inner.size.x, band_top), line_color, 2.0, 6.0)
		var color_label := str(b.get("label", ""))
		var target_text := str(b.get("target_text", ""))
		if target_text == "":
			target_text = (b.target as Fraction).to_text()
		var equivalent := str(b.get("equivalent_text", ""))
		var label := (color_label + " " if color_label != "" else "") + target_text
		if equivalent != "":
			label += " " + equivalent
		var label_size := UI.s(16)
		var tw := UI.bold().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size).x
		var label_x := inner.position.x + inner.size.x - tw - 6
		var label_y := band_top + label_size + 2
		draw_rect(Rect2(label_x - 5, label_y - label_size, tw + 10, label_size + 6), Color(UI.CREAM, 0.86))
		draw_string(UI.bold(), Vector2(label_x, label_y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, Color(b.color.darkened(0.35), 0.95))

	# Tick labels are drawn after the liquid so they stay readable.
	for data in tick_labels:
		var label_text := str(data.text)
		var label_size := UI.s(16)
		var tw := UI.regular().get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size).x
		var y: float = float(data.y)
		var label_h := label_size + 6
		draw_rect(Rect2(inner.position.x + 7, y - label_h * 0.5, tw + 12, label_h), Color(UI.CREAM, 0.82))
		draw_string(UI.regular(), Vector2(inner.position.x + 13, y + label_size * 0.35), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, Color(UI.INK, 0.75))

	# Preview ghost for the selected bottle.
	if preview_band >= 0 and preview_band < bands.size() and preview_amount > 0.0:
		var b: Dictionary = bands[preview_band]
		var current_f: float = display[preview_band] if preview_band < display.size() else 0.0
		var target_f: float = (b.target as Fraction).to_float()
		var start_h := (minf(current_f, target_f) / cap) * total_h
		var end_amount := minf(current_f + preview_amount, target_f)
		var end_h := (end_amount / cap) * total_h
		var band_bottom: float = band_bottoms[preview_band]
		var top_y := band_bottom - end_h
		var h := maxf(0.0, end_h - start_h)
		if h > 0.0:
			draw_rect(Rect2(inner.position.x + 2, band_bottom - end_h, inner.size.x - 4, h), Color(preview_color, 0.35))
			draw_dashed_line(Vector2(inner.position.x, top_y), Vector2(inner.position.x + inner.size.x, top_y), Color(UI.CREAM, 0.9), 2.0, 5.0)
		if current_f + preview_amount > target_f + 0.0001:
			draw_string(UI.bold(), Vector2(inner.position.x + 10, band_tops[preview_band] + 20), "넘침!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UI.PINK)

	# Glass shine.
	draw_line(Vector2(glass.position.x + 14, glass.position.y + 24), Vector2(glass.position.x + 14, glass.position.y + glass.size.y * 0.55), Color(1, 1, 1, 0.28), 3.0)
	draw_line(Vector2(glass.position.x + glass.size.x - 16, glass.position.y + 30), Vector2(glass.position.x + glass.size.x - 16, glass.position.y + glass.size.y * 0.38), Color(1, 1, 1, 0.12), 2.0)

	# Base shadow.
	_draw_ellipse_custom(Vector2(size.x * 0.5, size.y - 8), Vector2(glass.size.x * 0.42, 8), Color(0, 0, 0, 0.12))

	if overflow:
		draw_rect(Rect2(glass.position, glass.size), Color(UI.PINK, 0.18))
		var msg := overflow_text if overflow_text != "" else "넘침"
		var w := UI.bold().get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_string(UI.bold(), Vector2((size.x - w) * 0.5, glass.position.y + glass.size.y * 0.5), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UI.PINK)

	if locked:
		draw_string(UI.bold(), Vector2(inner.position.x + 8, glass.position.y + 24), "완성!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UI.MINT.darkened(0.2))

	if _hover and not locked:
		draw_rect(Rect2(glass.position - Vector2(3, 3), glass.size + Vector2(6, 6)), Color(UI.GOLD, 0.55), false, 2.0)


func _draw_ellipse_custom(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)
