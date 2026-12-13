class_name UI
extends RefCounted

const TEAL := Color("#77B1B7")
const TEAL_DARK := Color("#5E969D")
const PANEL := Color("#8AB9D1")
const PANEL_DARK := Color("#5F8799")
const GOLD := Color("#F6C445")
const GOLD_LIGHT := Color("#FFD86B")
const GOLD_DARK := Color("#D99A22")
const PINK := Color("#E23C60")
const INK := Color("#23313F")
const CREAM := Color("#FFF4DC")
const MINT := Color("#7ED9A8")
const WHITE := Color("#FFFFFF")

static var _theme: Theme
static var _regular: Font
static var _bold: Font
static var text_scale := 1.0


static func s(size: int) -> int:
	return int(round(float(size) * text_scale))


static func regular() -> Font:
	if _regular == null:
		_regular = load("res://art/fonts/Pretendard-Regular.otf")
	return _regular


static func bold() -> Font:
	if _bold == null:
		_bold = load("res://art/fonts/Pretendard-Bold.otf")
	return _bold


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = regular()
	t.default_font_size = 24
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_font("font", "Label", regular())
	t.set_font("normal_font", "RichTextLabel", regular())
	t.set_font_size("normal_font_size", "RichTextLabel", 22)
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", INK)
	t.set_color("font_pressed_color", "Button", INK)
	t.set_color("font_focus_color", "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(INK, 0.4))
	t.set_font("font", "Button", bold())
	t.set_font_size("font_size", "Button", 24)
	t.set_stylebox("normal", "Button", _button_style(GOLD, GOLD_DARK, 5))
	t.set_stylebox("hover", "Button", _button_style(GOLD_LIGHT, GOLD_DARK, 6))
	t.set_stylebox("pressed", "Button", _button_style(GOLD_DARK, GOLD_DARK, 2))
	t.set_stylebox("disabled", "Button", _button_style(Color("#C9D3D8"), Color("#AAB7BD"), 0))
	t.set_stylebox("focus", "Button", _focus_style())
	t.set_stylebox("panel", "Panel", _panel_style(PANEL, PANEL_DARK, 3))
	t.set_stylebox("panel", "PanelContainer", _panel_style(PANEL, PANEL_DARK, 3))
	_theme = t
	return t


static func _button_style(bg: Color, shadow: Color, shadow_size: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.shadow_color = Color(shadow, 0.9)
	s.shadow_size = shadow_size
	s.shadow_offset = Vector2(0, shadow_size)
	s.border_width_left = 3
	s.border_width_top = 3
	s.border_width_right = 3
	s.border_width_bottom = 3
	s.border_color = Color(WHITE, 0.9)
	return s


static func _focus_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1, 1, 1, 0)
	s.corner_radius_top_left = 20
	s.corner_radius_top_right = 20
	s.corner_radius_bottom_left = 20
	s.corner_radius_bottom_right = 20
	s.border_width_left = 3
	s.border_width_top = 3
	s.border_width_right = 3
	s.border_width_bottom = 3
	s.border_color = Color(WHITE, 0.95)
	return s


static func _panel_style(bg: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = 22
	s.corner_radius_top_right = 22
	s.corner_radius_bottom_left = 22
	s.corner_radius_bottom_right = 22
	s.border_width_left = border_width
	s.border_width_top = border_width
	s.border_width_right = border_width
	s.border_width_bottom = border_width
	s.border_color = border
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 20
	s.content_margin_bottom = 20
	s.shadow_color = Color(0, 0, 0, 0.13)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 5)
	return s


static func panel(bg: Color = PANEL, border: Color = PANEL_DARK, border_width: int = 3) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style(bg, border, border_width))
	return p


static func label(text: String, size: int = 24, color: Color = INK, is_bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", bold() if is_bold else regular())
	l.add_theme_font_size_override("font_size", s(size))
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l


static func button(text: String, primary: bool = true) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 56)
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", s(24))
	if not primary:
		var normal := _button_style(Color(PANEL, 0.96), PANEL_DARK, 4)
		var hover := _button_style(Color(PANEL.lightened(0.12), 1.0), PANEL_DARK, 4)
		var pressed := _button_style(Color(PANEL.darkened(0.08), 1.0), PANEL_DARK, 2)
		normal.content_margin_left = 16
		normal.content_margin_right = 16
		hover.content_margin_left = 16
		hover.content_margin_right = 16
		pressed.content_margin_left = 16
		pressed.content_margin_right = 16
		b.add_theme_stylebox_override("normal", normal)
		b.add_theme_stylebox_override("hover", hover)
		b.add_theme_stylebox_override("pressed", pressed)
		b.add_theme_color_override("font_color", CREAM)
		b.add_theme_color_override("font_hover_color", WHITE)
		b.add_theme_color_override("font_pressed_color", CREAM)
		b.add_theme_font_size_override("font_size", s(21))
	return b


static func hsl_label(text: String, size: int = 18, color: Color = PANEL_DARK) -> Label:
	var l := label(text, size, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func spacer(min_height: float = 0, min_width: float = 0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(min_width, min_height)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func centered(control: Control) -> CenterContainer:
	var c := CenterContainer.new()
	c.add_child(control)
	return c


static func style_panel(p: PanelContainer, bg: Color, border: Color = PANEL_DARK, border_width: int = 3) -> void:
	p.add_theme_stylebox_override("panel", _panel_style(bg, border, border_width))
