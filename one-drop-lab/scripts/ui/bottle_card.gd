class_name BottleCard
extends Button

var bottle: Dictionary = {}
var bottle_index := 0
var selected := false
var empty := false
var highlighted := false
var reduced_motion := false
var _highlight_tween: Tween

var _fraction_label: Label
var _color_label: Label
var _card_style: StyleBoxFlat
var _selected_style: StyleBoxFlat
var _hover := false


func _ready() -> void:
	custom_minimum_size = Vector2(106, 138)
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	text = ""
	# Remove the default button visual; the card draws itself.
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color(UI.CREAM, 0.92)
	_card_style.corner_radius_top_left = 16
	_card_style.corner_radius_top_right = 16
	_card_style.corner_radius_bottom_left = 16
	_card_style.corner_radius_bottom_right = 16
	_card_style.border_width_left = 2
	_card_style.border_width_top = 2
	_card_style.border_width_right = 2
	_card_style.border_width_bottom = 2
	_card_style.border_color = Color(UI.PANEL_DARK, 0.55)
	_card_style.shadow_color = Color(0, 0, 0, 0.10)
	_card_style.shadow_size = 4
	_card_style.shadow_offset = Vector2(0, 3)
	_selected_style = _card_style.duplicate()
	_selected_style.bg_color = Color(UI.GOLD_LIGHT, 0.98)
	_selected_style.border_width_left = 4
	_selected_style.border_width_top = 4
	_selected_style.border_width_right = 4
	_selected_style.border_width_bottom = 4
	_selected_style.border_color = Color(UI.GOLD_DARK, 1.0)
	_fraction_label = UI.label("", 22, UI.INK, true)
	_fraction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fraction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fraction_label.position = Vector2(0, 86)
	_fraction_label.size = Vector2(custom_minimum_size.x, 26)
	add_child(_fraction_label)
	_color_label = UI.label("", 14, UI.PANEL_DARK, false)
	_color_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_color_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_color_label.position = Vector2(0, 110)
	_color_label.size = Vector2(custom_minimum_size.x, 20)
	add_child(_color_label)
	mouse_entered.connect(func() -> void:
		_hover = true
		queue_redraw()
	)
	mouse_exited.connect(func() -> void:
		_hover = false
		queue_redraw()
	)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	queue_redraw()


func setup(data: Dictionary, index: int, is_empty: bool = false) -> void:
	bottle = data
	bottle_index = index
	empty = is_empty
	disabled = is_empty
	if _fraction_label == null:
		_ready()
	_fraction_label.visible = not is_empty
	_color_label.visible = not is_empty
	var amount: Fraction = data.get("amount", Fraction.new(1, 1))
	_fraction_label.text = amount.to_text()
	var color_name := str(data.get("label", ""))
	_color_label.text = color_name if color_name != "" else "달빛"
	if empty:
		_fraction_label.add_theme_color_override("font_color", Color(UI.INK, 0.35))
		_color_label.add_theme_color_override("font_color", Color(UI.PANEL_DARK, 0.35))
	else:
		_fraction_label.add_theme_color_override("font_color", UI.INK)
		_color_label.add_theme_color_override("font_color", UI.PANEL_DARK)
	queue_redraw()


func set_selected(value: bool) -> void:
	selected = value
	queue_redraw()


func set_highlight(value: bool) -> void:
	highlighted = value
	if _highlight_tween != null and _highlight_tween.is_valid():
		_highlight_tween.kill()
	if value and not reduced_motion:
		_highlight_tween = create_tween().set_loops()
		_highlight_tween.tween_property(self, "modulate", Color(1.0, 0.96, 0.72), 0.6)
		_highlight_tween.tween_property(self, "modulate", Color.WHITE, 0.6)
	else:
		modulate = Color.WHITE
	queue_redraw()


func _draw() -> void:
	var card_rect := Rect2(Vector2.ZERO, size)
	draw_style_box(_selected_style if selected else _card_style, card_rect)
	if empty:
		draw_style_box(_card_style, card_rect)
		var x := size.x * 0.5
		draw_line(Vector2(x - 24, size.y * 0.5), Vector2(x + 24, size.y * 0.5), Color(UI.PINK, 0.45), 3.0)
		draw_string(UI.bold(), Vector2(10, size.y * 0.5 + 28), "사용함", HORIZONTAL_ALIGNMENT_CENTER, size.x - 20, 14, Color(UI.PANEL_DARK, 0.6))
		return

	var color: Color = bottle.get("color", UI.GOLD)
	var cx := size.x * 0.5
	var body := Rect2(cx - 23, 22, 46, 58)
	var neck := Rect2(cx - 9, 10, 18, 16)
	# Bottle body and neck.
	draw_style_box_rounded(body, color.darkened(0.18), 12)
	draw_rect(neck, color.darkened(0.18))
	draw_rect(Rect2(neck.position.x + 2, neck.position.y, neck.size.x - 4, 4), Color(UI.CREAM, 0.85))
	# Liquid fill.
	draw_style_box_rounded(Rect2(body.position.x + 4, body.position.y + 12, body.size.x - 8, body.size.y - 16), color, 9)
	# Highlight.
	draw_line(Vector2(body.position.x + 8, body.position.y + 20), Vector2(body.position.x + 8, body.position.y + body.size.y - 16), Color(1, 1, 1, 0.45), 3.0)
	draw_circle(Vector2(body.position.x + 16, body.position.y + 26), 3.0, Color(1, 1, 1, 0.55))
	# Cork / label band.
	draw_rect(Rect2(body.position.x + 4, body.position.y + body.size.y - 15, body.size.x - 8, 10), Color(UI.CREAM, 0.9))
	if selected:
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(UI.GOLD_DARK, 0.8), false, 3.0)
	elif highlighted:
		draw_rect(Rect2(Vector2(0, 0), size), Color(UI.GOLD_LIGHT, 0.95), false, 3.0)
	if has_focus():
		draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(UI.WHITE, 0.9), false, 3.0)
	if _hover and not selected:
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(UI.WHITE, 0.55), false, 2.0)

	# The labels are positioned at the bottom; this draw is behind them.
	var bottom_pill := Rect2(Vector2(8, 84), Vector2(size.x - 16, 46))
	draw_style_box_rounded(bottom_pill, Color(UI.CREAM, 0.95), 10)


func draw_style_box_rounded(rect: Rect2, color: Color, radius: int) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	draw_style_box(s, rect)
