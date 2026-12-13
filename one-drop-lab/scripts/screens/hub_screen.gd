extends Control

signal guest_requested(index: int)
signal settings_requested
signal album_requested
signal title_requested

const CELL := 64
const COLS := 12
const ROWS := 6
const TEX_PLAYER := "res://grid_movement/pawns/player_exploration.png"
const TEX_GUEST := "res://combat/combatants/sprites/opponent_battle.png"
const TEX_GRASS := "res://grid_movement/grid/tiles/ground_grass.png"
const TEX_GRID := "res://grid_movement/grid/lines/grid_lines.png"

const GUEST_CELLS := [
	Vector2i(2, 1),
	Vector2i(5, 1),
	Vector2i(8, 1),
	Vector2i(4, 3),
	Vector2i(7, 3),
]

var _next_index := -1
var _player_cell := Vector2i(5, 4)
var _player: TextureRect
var _garden: Control
var _moving := false
var _bubble_label: Label
var _meet_button: Button
var _next_button: Button


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func _build() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = _gradient(Color("#B7DCA8"), Color("#77B1B7"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var decor := preload("res://scripts/ui/decor.gd").new()
	decor.variant = "hub"
	add_child(decor)

	var counter := Panel.new()
	counter.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	counter.offset_top = -142
	counter.offset_bottom = 0
	var counter_style := StyleBoxFlat.new()
	counter_style.bg_color = Color("#B98A5C")
	counter_style.corner_radius_top_left = 26
	counter_style.corner_radius_top_right = 26
	counter_style.border_width_top = 6
	counter_style.border_color = Color("#8C603C")
	counter_style.shadow_color = Color(0, 0, 0, 0.12)
	counter_style.shadow_size = 9
	counter_style.shadow_offset = Vector2(0, -4)
	counter.add_theme_stylebox_override("panel", counter_style)
	add_child(counter)

	_add_decoration(Vector2(0.08, 0.83), "res://decoration/flower.png", 0.8)
	_add_decoration(Vector2(0.23, 0.86), "res://decoration/grass.png", 0.9)
	_add_decoration(Vector2(0.36, 0.82), "res://decoration/flower_variant.png", 0.7)
	_add_decoration(Vector2(0.74, 0.84), "res://decoration/grass_variant.png", 0.9)
	_add_decoration(Vector2(0.88, 0.81), "res://decoration/flower.png", 0.8)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	# Top bar.
	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 76)
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)
	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 0)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_box)
	title_box.add_child(UI.label("연구소 마당", 32, UI.INK, true))
	title_box.add_child(UI.label("마당을 걸어 다니며 손님을 만나 보세요.", 17, UI.PANEL_DARK))
	var star_label := UI.label("별 %d / %d" % [GameState.total_stars(), Levels.count() * 3], 20, UI.INK, true)
	star_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(star_label)
	var album_btn := UI.button("손님 카드", false)
	album_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		album_requested.emit()
	)
	top.add_child(album_btn)
	var settings_btn := UI.button("설정", false)
	settings_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		settings_requested.emit()
	)
	top.add_child(settings_btn)
	var title_btn := UI.button("타이틀", false)
	title_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		title_requested.emit()
	)
	top.add_child(title_btn)

	# Garden.
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)
	_garden = Control.new()
	_garden.custom_minimum_size = Vector2(COLS * CELL, ROWS * CELL)
	_garden.clip_contents = true
	_garden.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_garden)

	var grass := TextureRect.new()
	grass.texture = load(TEX_GRASS)
	grass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grass.stretch_mode = TextureRect.STRETCH_TILE
	grass.size = Vector2(COLS * CELL, ROWS * CELL)
	grass.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(grass)

	var grid := TextureRect.new()
	grid.texture = load(TEX_GRID)
	grid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grid.stretch_mode = TextureRect.STRETCH_TILE
	grid.size = Vector2(COLS * CELL, ROWS * CELL)
	grid.modulate = Color(1, 1, 1, 0.18)
	grid.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(grid)

	var border := Panel.new()
	border.position = Vector2.ZERO
	border.size = Vector2(COLS * CELL, ROWS * CELL)
	var border_style := StyleBoxFlat.new()
	border_style.bg_color = Color(0, 0, 0, 0)
	border_style.corner_radius_top_left = 16
	border_style.corner_radius_top_right = 16
	border_style.corner_radius_bottom_left = 16
	border_style.corner_radius_bottom_right = 16
	border_style.border_width_left = 5
	border_style.border_width_top = 5
	border_style.border_width_right = 5
	border_style.border_width_bottom = 5
	border_style.border_color = Color("#8C603C")
	border.add_theme_stylebox_override("panel", border_style)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(border)

	# Garden props.
	_place_prop(Vector2i(1, 2), "res://decoration/flower.png", 0.8)
	_place_prop(Vector2i(4, 2), "res://decoration/grass.png", 0.8)
	_place_prop(Vector2i(9, 2), "res://decoration/flower_variant.png", 0.7)
	_place_prop(Vector2i(2, 5), "res://decoration/grass_variant.png", 0.8)
	_place_prop(Vector2i(10, 4), "res://decoration/pebble.png", 0.7)
	_place_prop(Vector2i(6, 5), "res://decoration/flower.png", 0.7)

	# Determine the next guest.
	for i in Levels.count():
		if not GameState.is_cleared(i):
			_next_index = i
			break
	var levels := Levels.all()
	for i in levels.size():
		_add_guest(i, levels[i], i == _next_index)

	_player = TextureRect.new()
	_player.texture = load(TEX_PLAYER)
	_player.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_player.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_player.size = Vector2(52, 52)
	_player.position = _cell_center(_player_cell) - Vector2(26, 26)
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(_player)

	# Touch D-pad inside the garden.
	var dpad_panel := PanelContainer.new()
	dpad_panel.position = Vector2(8, ROWS * CELL - 184)
	dpad_panel.custom_minimum_size = Vector2(176, 176)
	var dpad_style := StyleBoxFlat.new()
	dpad_style.bg_color = Color(UI.CREAM, 0.56)
	dpad_style.corner_radius_top_left = 18
	dpad_style.corner_radius_top_right = 18
	dpad_style.corner_radius_bottom_left = 18
	dpad_style.corner_radius_bottom_right = 18
	dpad_style.border_width_left = 2
	dpad_style.border_width_top = 2
	dpad_style.border_width_right = 2
	dpad_style.border_width_bottom = 2
	dpad_style.border_color = Color(UI.PANEL_DARK, 0.55)
	dpad_panel.add_theme_stylebox_override("panel", dpad_style)
	dpad_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(dpad_panel)
	var dpad_margin := MarginContainer.new()
	dpad_margin.add_theme_constant_override("margin_left", 6)
	dpad_margin.add_theme_constant_override("margin_right", 6)
	dpad_margin.add_theme_constant_override("margin_top", 6)
	dpad_margin.add_theme_constant_override("margin_bottom", 6)
	dpad_panel.add_child(dpad_margin)
	var dpad := GridContainer.new()
	dpad.columns = 3
	dpad.add_theme_constant_override("h_separation", 2)
	dpad.add_theme_constant_override("v_separation", 2)
	dpad_margin.add_child(dpad)
	_add_dpad_button(dpad, "", Vector2i.ZERO, false)
	_add_dpad_button(dpad, "↑", Vector2i(0, -1), true)
	_add_dpad_button(dpad, "", Vector2i.ZERO, false)
	_add_dpad_button(dpad, "←", Vector2i(-1, 0), true)
	_add_dpad_button(dpad, "", Vector2i.ZERO, false)
	_add_dpad_button(dpad, "→", Vector2i(1, 0), true)
	_add_dpad_button(dpad, "", Vector2i.ZERO, false)
	_add_dpad_button(dpad, "↓", Vector2i(0, 1), true)
	_add_dpad_button(dpad, "", Vector2i.ZERO, false)

	# Bottom speech and shortcut.
	var bottom := HBoxContainer.new()
	bottom.custom_minimum_size = Vector2(0, 104)
	bottom.add_theme_constant_override("separation", 10)
	root.add_child(bottom)
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _bubble_style())
	bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bubble.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(bubble)
	var bubble_margin := MarginContainer.new()
	bubble_margin.add_theme_constant_override("margin_left", 18)
	bubble_margin.add_theme_constant_override("margin_right", 18)
	bubble_margin.add_theme_constant_override("margin_top", 8)
	bubble_margin.add_theme_constant_override("margin_bottom", 8)
	bubble.add_child(bubble_margin)
	_bubble_label = UI.label("", 18, UI.INK, true)
	_bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_margin.add_child(_bubble_label)
	_meet_button = UI.button("만나기", true)
	_meet_button.custom_minimum_size = Vector2(160, 56)
	_meet_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_meet_button.pressed.connect(_on_meet_pressed)
	bottom.add_child(_meet_button)
	_update_bubble()

	if not bool(GameState.setting("reduced_motion", false)) and _next_button != null:
		var pulse := create_tween().set_loops()
		pulse.tween_property(_next_button, "modulate", Color(1.0, 0.95, 0.7), 0.8)
		pulse.tween_property(_next_button, "modulate", Color.WHITE, 0.8)


func _add_guest(index: int, level: Dictionary, is_next: bool) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(104, 124)
	button.size = Vector2(104, 124)
	button.position = _cell_center(GUEST_CELLS[index]) - Vector2(52, 62)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.text = ""
	button.disabled = not GameState.is_unlocked(index)
	button.add_theme_stylebox_override("normal", _guest_style(is_next, false, false))
	button.add_theme_stylebox_override("hover", _guest_style(is_next, true, false))
	button.add_theme_stylebox_override("pressed", _guest_style(is_next, true, true))
	button.add_theme_stylebox_override("focus", _guest_style(is_next, true, false))
	button.add_theme_stylebox_override("disabled", _guest_style(false, false, false, true))
	button.pressed.connect(_on_guest_pressed.bind(index))
	_garden.add_child(button)
	if is_next:
		_next_button = button

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_top", 3)
	margin.add_theme_constant_override("margin_bottom", 3)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)
	var portrait := TextureRect.new()
	portrait.texture = load(TEX_GUEST)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(72, 72)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait.material = GuestMaterial.for_hue(float(level.get("hue_shift", 0.0)))
	portrait.modulate = Color.WHITE if GameState.is_unlocked(index) else Color(0.55, 0.6, 0.62, 0.8)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(portrait)
	var name_label := UI.label(level.guest, 16, UI.INK if GameState.is_unlocked(index) else Color(UI.INK, 0.45), true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(name_label)
	var stars := "잠김"
	if GameState.is_unlocked(index):
		var s := GameState.stars_for(index)
		stars = "★".repeat(s) + "☆".repeat(3 - s)
	var star_label := UI.label(stars, 13, UI.GOLD_DARK if GameState.is_unlocked(index) else Color(UI.PANEL_DARK, 0.5), true)
	star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	star_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(star_label)


func _on_guest_pressed(index: int) -> void:
	if not GameState.is_unlocked(index):
		return
	AudioManager.play_sfx("click")
	guest_requested.emit(index)


func _on_meet_pressed() -> void:
	if _next_index < 0:
		return
	AudioManager.play_sfx("click")
	guest_requested.emit(_next_index)


func _update_bubble() -> void:
	if _bubble_label == null:
		return
	var levels := Levels.all()
	if _next_index >= 0:
		var guest_name := str(levels[_next_index].guest)
		_bubble_label.text = "%s 님이 기다리고 있어요. 손님을 눌러도 만날 수 있어요." % guest_name
		_meet_button.visible = true
		_meet_button.text = "만나기"
	elif GameState.total_stars() >= Levels.count() * 3:
		_bubble_label.text = "모든 손님과 별을 모았어요! 축제를 즐겨요."
		_meet_button.visible = false
	else:
		_bubble_label.text = "모든 손님을 만났어요! 별을 더 모아 볼까요?"
		_meet_button.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up"):
		_try_move(Vector2i(0, -1))
	elif event.is_action_pressed("move_down"):
		_try_move(Vector2i(0, 1))
	elif event.is_action_pressed("move_left"):
		_try_move(Vector2i(-1, 0))
	elif event.is_action_pressed("move_right"):
		_try_move(Vector2i(1, 0))


func _try_move(direction: Vector2i) -> void:
	if _moving or _player == null:
		return
	var target := _player_cell + direction
	if target.x < 0 or target.y < 0 or target.x >= COLS or target.y >= ROWS:
		return
	for cell in GUEST_CELLS:
		if cell == target:
			return
	_player_cell = target
	_moving = true
	var tween := create_tween()
	tween.tween_property(_player, "position", _cell_center(target) - Vector2(26, 26), 0.14).set_trans(Tween.TRANS_SINE)
	tween.finished.connect(func() -> void:
		_moving = false
		_update_bubble()
	)


func _add_dpad_button(parent: GridContainer, text: String, direction: Vector2i, active: bool) -> void:
	if not active:
		parent.add_child(UI.spacer(52, 52))
		return
	var btn := UI.button(text, false)
	btn.custom_minimum_size = Vector2(52, 52)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 22)
	btn.pressed.connect(_try_move.bind(direction))
	parent.add_child(btn)


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * CELL + CELL * 0.5, cell.y * CELL + CELL * 0.5)


func _place_prop(cell: Vector2i, path: String, scale_factor: float) -> void:
	var tex := TextureRect.new()
	tex.texture = load(path)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.size = Vector2(48, 48) * scale_factor
	tex.position = _cell_center(cell) - tex.size * 0.5
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(tex)


func _guest_style(next: bool, hover: bool, pressed: bool, disabled: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	if disabled:
		s.bg_color = Color(0.55, 0.6, 0.62, 0.35)
	else:
		s.bg_color = Color(UI.CREAM, 0.30)
		if hover:
			s.bg_color = Color(UI.CREAM, 0.72)
		if pressed:
			s.bg_color = Color(UI.GOLD_LIGHT, 0.85)
	s.corner_radius_top_left = 16
	s.corner_radius_top_right = 16
	s.corner_radius_bottom_left = 16
	s.corner_radius_bottom_right = 16
	s.border_width_left = 3 if next else 1
	s.border_width_top = 3 if next else 1
	s.border_width_right = 3 if next else 1
	s.border_width_bottom = 3 if next else 1
	s.border_color = Color(UI.GOLD_DARK, 0.9) if next else Color(UI.CREAM, 0.45)
	s.shadow_color = Color(0, 0, 0, 0.12)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 3)
	return s


func _bubble_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.CREAM, 0.96)
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = Color(UI.PANEL_DARK, 0.7)
	return s


func _gradient(top: Color, bottom: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([top, bottom])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	t.width = 64
	t.height = 64
	return t


func _add_decoration(anchor: Vector2, path: String, scale_factor: float) -> void:
	var tex := TextureRect.new()
	tex.texture = load(path)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.size = Vector2(64, 64) * scale_factor
	tex.position = Vector2(get_viewport_rect().size.x * anchor.x, get_viewport_rect().size.y * anchor.y)
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tex)
