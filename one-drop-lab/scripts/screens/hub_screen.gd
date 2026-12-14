extends Control

signal guest_requested(chapter: int, index: int)
signal chapter_requested(chapter: int)
signal settings_requested
signal album_requested
signal title_requested
signal ending_requested(chapter: int)

const CELL := HubLayout.CELL
const COLS := HubLayout.COLS
const ROWS := HubLayout.ROWS
const TEX_PLAYER := "res://grid_movement/pawns/player_exploration.png"
const TEX_GUEST := "res://combat/combatants/sprites/opponent_battle.png"
const TEX_GRASS := "res://grid_movement/grid/tiles/ground_grass.png"
const TEX_GRID := "res://grid_movement/grid/lines/grid_lines.png"
const TEX_BUSH := "res://decoration/bush.png"
const TEX_ROCK := "res://grid_movement/grid/tiles/rock.png"

var chapter := 1
var _next_index := -1
var _player_cell := HubLayout.START_CELL
var _player: TextureRect
var _garden: Control
var _moving := false
var _auto_walking := false
var _dialogue_open := false
var _dialogue_guest := -1
var _bubble_label: Label
var _meet_button: Button
var _next_button: Button
var _dpad_buttons: Array[Button] = []
var _blocked: Array = []
var _reduced_motion := false
var _pulse_tween: Tween

var _dialogue_layer: Control
var _dialogue_name: Label
var _dialogue_title: Label
var _dialogue_text: Label
var _dialogue_request: Label
var _dialogue_portrait: TextureRect
var _dialogue_enter: Button
var _dialogue_close: Button


func setup_chapter(value: int) -> void:
	chapter = value


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_reduced_motion = bool(GameState.setting("reduced_motion", false))
	_blocked = HubLayout.blocked_cells(chapter)
	_build()
	Log.event("hub_enter", {
		"chapter": chapter,
		"next": _next_index,
		"cleared": GameState.chapter_cleared_count(chapter),
		"all_cleared": GameState.is_chapter_cleared(chapter),
		"stars": GameState.chapter_stars(chapter),
	})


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
	top.add_theme_constant_override("separation", 10)
	root.add_child(top)
	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 0)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_box)
	title_box.add_child(UI.label("연구소 마당" if chapter == 1 else "축제 이후의 마당", 32, UI.INK, true))
	title_box.add_child(UI.label("마당을 걸어 다니며 손님을 만나 보세요." if chapter == 1 else "남은 재료로 마무리 영약을 만들어요.", 17, UI.PANEL_DARK))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	top.add_child(tabs)
	tabs.add_child(_chapter_tab(1, "1장"))
	tabs.add_child(_chapter_tab(2, "2장"))
	var star_total := GameState.chapter_stars(chapter)
	var max_stars := Levels.chapter_max_stars(chapter)
	if chapter == 2:
		# Chapter 2's ending total includes its two challenges.
		star_total = GameState.chapter_total_stars(2)
		max_stars += Levels.bonus_keys(2).size() * 3
	var star_text := "별 %d / %d" % [star_total, max_stars]
	if chapter == 2:
		star_text = "2장 별 %d / %d" % [star_total, max_stars]
	var star_label := UI.label(star_text, 20, UI.INK, true)
	star_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(star_label)
	if GameState.is_chapter_cleared(chapter):
		var festival_btn := UI.button("축제·도전" if chapter == 1 else "2장 엔딩", false)
		festival_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			ending_requested.emit(chapter)
		)
		top.add_child(festival_btn)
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
	_place_prop(Vector2i(4, 0), "res://decoration/grass.png", 0.8)
	_place_prop(Vector2i(9, 2), "res://decoration/flower_variant.png", 0.7)
	_place_prop(Vector2i(4, 5), "res://decoration/grass_variant.png", 0.8)
	_place_prop(Vector2i(11, 3), "res://decoration/pebble.png", 0.7)
	_place_prop(Vector2i(6, 5), "res://decoration/flower.png", 0.7)
	_place_obstacles()
	if chapter == 2:
		_place_chapter2_decor()

	# Determine the next guest in this chapter.
	for i in Levels.chapter_count(chapter):
		if not GameState.is_chapter_level_cleared(chapter, i):
			_next_index = i
			break
	var levels := Levels.chapter_levels(chapter)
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
	_meet_button = UI.button("말 걸기", true)
	_meet_button.custom_minimum_size = Vector2(160, 56)
	_meet_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_meet_button.pressed.connect(_on_meet_pressed)
	bottom.add_child(_meet_button)

	_build_dialogue()
	_update_bubble()
	_update_interactive()
	if _meet_button.visible:
		_pulse_control(_meet_button, UI.GOLD_LIGHT)


func _chapter_tab(value: int, text: String) -> Button:
	var button := UI.button(text, chapter == value)
	button.custom_minimum_size = Vector2(82, 56)
	button.add_theme_font_size_override("font_size", UI.s(18))
	button.disabled = value == 2 and not GameState.is_chapter_unlocked(2)
	if button.disabled:
		button.tooltip_text = "1장을 먼저 클리어해 주세요."
	button.pressed.connect(func() -> void:
		if value != chapter:
			AudioManager.play_sfx("click")
			chapter_requested.emit(value)
	)
	return button


func _place_chapter2_decor() -> void:
	var lantern_cells: Array[Vector2i] = [Vector2i(1, 1), Vector2i(10, 1), Vector2i(6, 4)]
	for cell in lantern_cells:
		var lantern := Panel.new()
		lantern.position = _cell_center(cell) - Vector2(9, 16)
		lantern.size = Vector2(18, 28)
		var lantern_style := StyleBoxFlat.new()
		lantern_style.bg_color = Color(UI.GOLD, 0.9)
		lantern_style.corner_radius_top_left = 9
		lantern_style.corner_radius_top_right = 9
		lantern_style.corner_radius_bottom_left = 9
		lantern_style.corner_radius_bottom_right = 9
		lantern_style.border_width_left = 2
		lantern_style.border_width_top = 2
		lantern_style.border_width_right = 2
		lantern_style.border_width_bottom = 2
		lantern_style.border_color = Color(UI.GOLD_DARK, 0.9)
		lantern.add_theme_stylebox_override("panel", lantern_style)
		lantern.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_garden.add_child(lantern)

	var confetti_colors := [UI.PINK, UI.GOLD, UI.MINT, UI.TEAL_DARK]
	for i in 14:
		var rect := ColorRect.new()
		rect.color = Color(confetti_colors[i % confetti_colors.size()], 0.6)
		rect.size = Vector2(7, 3)
		rect.position = Vector2(30 + (i * 83) % 700, 18 + (i * 47) % 330)
		rect.rotation = float(i % 4) * 0.35
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_garden.add_child(rect)

	var bottle_box := Panel.new()
	bottle_box.position = Vector2(10 * CELL + 8, 2 * CELL + 18)
	bottle_box.size = Vector2(44, 40)
	var box_style := StyleBoxFlat.new()
	box_style.bg_color = Color("#9C6B45")
	box_style.corner_radius_top_left = 8
	box_style.corner_radius_top_right = 8
	box_style.corner_radius_bottom_left = 8
	box_style.corner_radius_bottom_right = 8
	box_style.border_width_left = 2
	box_style.border_width_top = 2
	box_style.border_width_right = 2
	box_style.border_width_bottom = 2
	box_style.border_color = Color("#6F472C")
	bottle_box.add_theme_stylebox_override("panel", box_style)
	bottle_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(bottle_box)
	var bottle_label := UI.label("빈 병", 10, UI.CREAM, true)
	bottle_label.position = bottle_box.position + Vector2(8, 8)
	bottle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(bottle_label)


func _place_obstacles() -> void:
	var bush_cells: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2)]
	for cell in bush_cells:
		_place_prop(cell, TEX_BUSH, 1.15)
	_place_prop(Vector2i(6, 2), TEX_ROCK, 0.9)

	var pond := Panel.new()
	pond.position = Vector2(HubLayout.POND_ORIGIN.x * CELL + 3, HubLayout.POND_ORIGIN.y * CELL + 3)
	pond.size = Vector2(HubLayout.POND_SIZE.x * CELL - 6, HubLayout.POND_SIZE.y * CELL - 6)
	var pond_style := StyleBoxFlat.new()
	pond_style.bg_color = Color("#5EC8E5", 0.55)
	pond_style.corner_radius_top_left = 18
	pond_style.corner_radius_top_right = 18
	pond_style.corner_radius_bottom_left = 18
	pond_style.corner_radius_bottom_right = 18
	pond_style.border_width_left = 3
	pond_style.border_width_top = 3
	pond_style.border_width_right = 3
	pond_style.border_width_bottom = 3
	pond_style.border_color = Color("#3E8EA8", 0.7)
	pond.add_theme_stylebox_override("panel", pond_style)
	pond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(pond)
	var pond_label := UI.label("연못", 14, Color("#2F6F82"), true)
	pond_label.position = pond.position + Vector2(12, 8)
	pond_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden.add_child(pond_label)


func _add_guest(index: int, level: Dictionary, is_next: bool) -> void:
	var locked := not GameState.is_chapter_level_unlocked(chapter, index)
	var button := Button.new()
	button.custom_minimum_size = Vector2(104, 124)
	button.size = Vector2(104, 124)
	button.position = _cell_center(HubLayout.guest_cells(chapter)[index]) - Vector2(52, 62)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.text = ""
	button.add_theme_stylebox_override("normal", _guest_style(is_next, false, false, locked))
	button.add_theme_stylebox_override("hover", _guest_style(is_next, true, false, locked))
	button.add_theme_stylebox_override("pressed", _guest_style(is_next, true, true, locked))
	button.add_theme_stylebox_override("focus", _guest_style(is_next, true, false, locked))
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
	portrait.modulate = Color.WHITE if not locked else Color(0.55, 0.6, 0.62, 0.8)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(portrait)
	var name_label := UI.label(level.guest, 16, UI.INK if not locked else Color(UI.INK, 0.45), true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(name_label)
	var stars := "잠김"
	if not locked:
		var s := GameState.stars_for_chapter(chapter, index)
		stars = "★".repeat(s) + "☆".repeat(3 - s)
	var star_label := UI.label(stars, 14, UI.GOLD_DARK if not locked else Color(UI.PANEL_DARK, 0.5), true)
	star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	star_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(star_label)


func _on_guest_pressed(index: int) -> void:
	if _dialogue_open or _auto_walking:
		return
	var levels := Levels.chapter_levels(chapter)
	if index < 0 or index >= levels.size():
		return
	var level: Dictionary = levels[index]
	var locked := not GameState.is_chapter_level_unlocked(chapter, index)
	var guest_cell: Vector2i = HubLayout.guest_cells(chapter)[index]
	Log.event("guest_tapped", {
		"chapter": chapter,
		"index": index,
		"guest": str(level.guest),
		"locked": locked,
		"adjacent": HubLayout.is_adjacent(_player_cell, guest_cell),
		"player": [_player_cell.x, _player_cell.y],
	})
	if locked:
		AudioManager.play_sfx("fail", -10.0)
		Log.event("guest_locked_tapped", {"chapter": chapter, "index": index, "guest": str(level.guest)})
		var previous := str(levels[maxi(0, index - 1)].guest)
		_bubble_label.text = "아직 준비 중이에요. %s 님을 먼저 만나 주세요." % previous
		return
	_approach_guest(index)


func _approach_guest(index: int) -> void:
	if _dialogue_open or _auto_walking or _moving:
		return
	var levels := Levels.chapter_levels(chapter)
	if index < 0 or index >= levels.size():
		return
	var guest_cell: Vector2i = HubLayout.guest_cells(chapter)[index]
	if HubLayout.is_adjacent(_player_cell, guest_cell):
		Log.event("guest_approach", {"chapter": chapter, "index": index, "mode": "adjacent", "steps": 0})
		_open_dialogue(index)
		return
	var path := HubPath.find_path_to_adjacent(_player_cell, guest_cell, _blocked)
	if path.is_empty():
		AudioManager.play_sfx("fail", -12.0)
		_bubble_label.text = "지금은 그 손님에게 갈 수 없어요."
		return
	Log.event("guest_approach", {"chapter": chapter, "index": index, "mode": "walk", "steps": path.size()})
	_auto_walking = true
	_update_interactive()
	await _walk_path(path)
	if not is_inside_tree():
		return
	_auto_walking = false
	_update_interactive()
	if not _dialogue_open:
		_open_dialogue(index)


func _walk_path(path: Array[Vector2i]) -> void:
	for cell in path:
		if not is_inside_tree():
			return
		await _move_to(cell)


func _move_to(target: Vector2i) -> void:
	if _player == null or not is_inside_tree():
		return
	_moving = true
	_player_cell = target
	_update_interactive()
	var duration := 0.06 if _reduced_motion else 0.14
	var tween := create_tween()
	tween.tween_property(_player, "position", _cell_center(target) - Vector2(26, 26), duration).set_trans(Tween.TRANS_SINE)
	await tween.finished
	if not is_inside_tree():
		return
	_moving = false
	_update_bubble()
	_update_interactive()


func _on_meet_pressed() -> void:
	if _dialogue_open or _auto_walking or _moving:
		return
	Log.event("meet_pressed", {
		"chapter": chapter,
		"adjacent": _adjacent_guest(),
		"next": _next_index,
		"player": [_player_cell.x, _player_cell.y],
	})
	var adjacent := _adjacent_guest()
	if adjacent >= 0:
		_approach_guest(adjacent)
	elif _next_index >= 0:
		_approach_guest(_next_index)


func _adjacent_guest() -> int:
	var cells := HubLayout.guest_cells(chapter)
	for i in cells.size():
		if not GameState.is_chapter_level_unlocked(chapter, i):
			continue
		if HubLayout.is_adjacent(_player_cell, cells[i]):
			return i
	return -1


func _update_bubble() -> void:
	if _bubble_label == null or _dialogue_open:
		return
	var levels := Levels.chapter_levels(chapter)
	var adjacent := _adjacent_guest()
	if adjacent >= 0:
		_bubble_label.text = "%s 님이 이야기를 기다려요. '말 걸기'를 눌러 보세요." % str(levels[adjacent].guest)
		_meet_button.visible = true
		_meet_button.text = "말 걸기"
	elif _next_index >= 0:
		_bubble_label.text = "다음 손님은 %s 님이에요. 손님을 누르면 걸어가요." % str(levels[_next_index].guest)
		_meet_button.visible = true
		_meet_button.text = "다음 손님"
	elif GameState.is_chapter_cleared(chapter):
		if chapter == 1:
			_bubble_label.text = "축제가 열렸어요! 위의 '축제·도전'에서 보너스에 도전할 수 있어요."
		else:
			_bubble_label.text = "2장 손님을 모두 만났어요! 위의 '2장 엔딩'에서 도전을 확인해요."
		_meet_button.visible = false
	else:
		_bubble_label.text = "모든 손님을 만났어요! 별을 더 모아 볼까요?"
		_meet_button.visible = false


func _update_interactive() -> void:
	var can_move := not _moving and not _auto_walking and not _dialogue_open
	for button in _dpad_buttons:
		button.disabled = not can_move
	if _meet_button != null:
		var adjacent := _adjacent_guest()
		_meet_button.disabled = not can_move or (_next_index < 0 and adjacent < 0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and _dialogue_open:
			_close_dialogue()
			get_viewport().set_input_as_handled()
			return
		if _dialogue_open and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_E):
			_on_dialogue_enter()
			get_viewport().set_input_as_handled()
			return
		if not _dialogue_open and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_E):
			_on_meet_pressed()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("ui_cancel") and _dialogue_open:
		_close_dialogue()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("move_up"):
		_try_move(Vector2i(0, -1))
	elif event.is_action_pressed("move_down"):
		_try_move(Vector2i(0, 1))
	elif event.is_action_pressed("move_left"):
		_try_move(Vector2i(-1, 0))
	elif event.is_action_pressed("move_right"):
		_try_move(Vector2i(1, 0))


func _try_move(direction: Vector2i) -> void:
	if _moving or _auto_walking or _dialogue_open or _player == null:
		return
	var target := _player_cell + direction
	if not _is_walkable(target):
		return
	_move_to(target)


func _is_walkable(cell: Vector2i) -> bool:
	if not HubLayout.in_bounds(cell):
		return false
	return not _blocked.has(cell)


func _on_dialogue_enter() -> void:
	if not _dialogue_open or _dialogue_guest < 0:
		return
	var index := _dialogue_guest
	var levels := Levels.chapter_levels(chapter)
	var guest := str(levels[index].guest)
	_close_dialogue()
	Log.event("bench_enter", {"chapter": chapter, "index": index, "guest": guest, "via": "dialogue"})
	guest_requested.emit(chapter, index)


func _open_dialogue(index: int) -> void:
	var levels := Levels.chapter_levels(chapter)
	if index < 0 or index >= levels.size():
		return
	var level: Dictionary = levels[index]
	_dialogue_guest = index
	_dialogue_name.text = str(level.guest)
	_dialogue_title.text = str(level.title)
	_dialogue_text.text = str(level.get("greeting", level.request))
	_dialogue_request.text = "부탁: %s" % str(level.request)
	_dialogue_portrait.material = GuestMaterial.for_hue(float(level.get("hue_shift", 0.0)))
	_dialogue_layer.visible = true
	_dialogue_layer.move_to_front()
	_dialogue_open = true
	_update_interactive()
	_pulse_control(_dialogue_enter, UI.GOLD_LIGHT)
	AudioManager.play_sfx("page", -8.0)
	Log.event("dialogue_open", {"chapter": chapter, "index": index, "guest": str(level.guest)})


func _close_dialogue() -> void:
	if not _dialogue_open:
		return
	var index := _dialogue_guest
	_dialogue_layer.visible = false
	_dialogue_open = false
	_dialogue_guest = -1
	_update_bubble()
	_update_interactive()
	Log.event("dialogue_close", {"chapter": chapter, "index": index})


func _build_dialogue() -> void:
	_dialogue_layer = Control.new()
	_dialogue_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dialogue_layer.visible = false
	_dialogue_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dialogue_layer)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.06, 0.08, 0.42)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dialogue_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dialogue_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _dialogue_style())
	panel.custom_minimum_size = Vector2(780, 0)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	box.add_child(header)
	var portrait_panel := PanelContainer.new()
	portrait_panel.add_theme_stylebox_override("panel", _portrait_style())
	portrait_panel.custom_minimum_size = Vector2(116, 116)
	header.add_child(portrait_panel)
	_dialogue_portrait = TextureRect.new()
	_dialogue_portrait.texture = load(TEX_GUEST)
	_dialogue_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dialogue_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dialogue_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_panel.add_child(_dialogue_portrait)
	var name_box := VBoxContainer.new()
	name_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_box.add_theme_constant_override("separation", 4)
	header.add_child(name_box)
	_dialogue_name = UI.label("", 28, UI.INK, true)
	name_box.add_child(_dialogue_name)
	_dialogue_title = UI.label("", 16, UI.PANEL_DARK, false)
	name_box.add_child(_dialogue_title)

	_dialogue_text = UI.label("", 20, UI.INK, false)
	_dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text.add_theme_constant_override("line_spacing", 3)
	box.add_child(_dialogue_text)

	var request_panel := PanelContainer.new()
	request_panel.add_theme_stylebox_override("panel", _request_style())
	box.add_child(request_panel)
	var request_margin := MarginContainer.new()
	request_margin.add_theme_constant_override("margin_left", 14)
	request_margin.add_theme_constant_override("margin_right", 14)
	request_margin.add_theme_constant_override("margin_top", 8)
	request_margin.add_theme_constant_override("margin_bottom", 8)
	request_panel.add_child(request_margin)
	_dialogue_request = UI.label("", 16, UI.PANEL_DARK, false)
	_dialogue_request.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	request_margin.add_child(_dialogue_request)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	_dialogue_enter = UI.button("조제대로", true)
	_dialogue_enter.custom_minimum_size = Vector2(210, 56)
	_dialogue_enter.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_on_dialogue_enter()
	)
	buttons.add_child(_dialogue_enter)
	_dialogue_close = UI.button("조금 더 둘러보기", false)
	_dialogue_close.custom_minimum_size = Vector2(180, 56)
	_dialogue_close.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_close_dialogue()
	)
	buttons.add_child(_dialogue_close)


func _pulse_control(control: Control, color: Color, loops: int = 3) -> void:
	if control == null or _reduced_motion:
		return
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = create_tween().set_loops(loops)
	_pulse_tween.tween_property(control, "modulate", color, 0.28)
	_pulse_tween.tween_property(control, "modulate", Color.WHITE, 0.28)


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
	_dpad_buttons.append(btn)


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


func _guest_style(next: bool, hover: bool, pressed: bool, locked: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	if locked:
		s.bg_color = Color(0.55, 0.6, 0.62, 0.34 if not hover else 0.46)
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
	var width := 3 if next and not locked else 1
	s.border_width_left = width
	s.border_width_top = width
	s.border_width_right = width
	s.border_width_bottom = width
	s.border_color = Color(UI.GOLD_DARK, 0.9) if next and not locked else Color(UI.CREAM, 0.45)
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


func _dialogue_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.CREAM, 0.99)
	s.corner_radius_top_left = 24
	s.corner_radius_top_right = 24
	s.corner_radius_bottom_left = 24
	s.corner_radius_bottom_right = 24
	s.border_width_left = 4
	s.border_width_top = 4
	s.border_width_right = 4
	s.border_width_bottom = 4
	s.border_color = Color(UI.GOLD, 0.95)
	s.shadow_color = Color(0, 0, 0, 0.2)
	s.shadow_size = 14
	s.shadow_offset = Vector2(0, 8)
	return s


func _portrait_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.CREAM, 0.9)
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.border_width_left = 3
	s.border_width_top = 3
	s.border_width_right = 3
	s.border_width_bottom = 3
	s.border_color = Color(UI.GOLD, 0.7)
	return s


func _request_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.GOLD_LIGHT, 0.22)
	s.corner_radius_top_left = 14
	s.corner_radius_top_right = 14
	s.corner_radius_bottom_left = 14
	s.corner_radius_bottom_right = 14
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = Color(UI.GOLD_DARK, 0.45)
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
