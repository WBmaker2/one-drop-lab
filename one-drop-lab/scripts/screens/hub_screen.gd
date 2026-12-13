extends Control

signal guest_requested(index: int)
signal settings_requested
signal album_requested
signal title_requested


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

	# A garden counter at the bottom.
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

	# Grass and flowers on the counter.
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
	title_box.add_child(UI.label("오늘의 손님을 만나 보세요.", 17, UI.PANEL_DARK))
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

	# Guest cards.
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 14)
	center.add_child(cards)
	var levels := Levels.all()
	var next_index := -1
	for i in levels.size():
		if not GameState.is_cleared(i):
			next_index = i
			break
	for i in levels.size():
		cards.add_child(_guest_card(i, levels[i], i == next_index))

	# Player slime and speech bubble.
	var bottom := HBoxContainer.new()
	bottom.custom_minimum_size = Vector2(0, 104)
	bottom.add_theme_constant_override("separation", 10)
	root.add_child(bottom)
	var player := TextureRect.new()
	player.texture = load("res://grid_movement/pawns/player_exploration.png")
	player.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	player.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	player.custom_minimum_size = Vector2(110, 100)
	player.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bottom.add_child(player)
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _bubble_style())
	bubble.custom_minimum_size = Vector2(420, 0)
	bubble.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(bubble)
	var bubble_margin := MarginContainer.new()
	bubble_margin.add_theme_constant_override("margin_left", 16)
	bubble_margin.add_theme_constant_override("margin_right", 16)
	bubble_margin.add_theme_constant_override("margin_top", 8)
	bubble_margin.add_theme_constant_override("margin_bottom", 8)
	bubble.add_child(bubble_margin)
	var bubble_text := "다음 손님을 만나 볼까요?"
	if next_index >= 0:
		bubble_text = "%s 님이 기다리고 있어요." % levels[next_index].guest
	elif GameState.total_stars() >= Levels.count() * 3:
		bubble_text = "모든 손님과 별을 모았어요! 축제를 즐겨요."
	else:
		bubble_text = "모든 손님을 만났어요! 별을 더 모아 볼까요?"
	bubble_margin.add_child(UI.label(bubble_text, 18, UI.INK, true))




func _guest_card(index: int, level: Dictionary, is_next: bool) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(196, 270)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.focus_mode = Control.FOCUS_ALL
	card.text = ""
	card.disabled = not GameState.is_unlocked(index)
	card.add_theme_stylebox_override("normal", _card_style(is_next, false, false))
	card.add_theme_stylebox_override("hover", _card_style(is_next, true, false))
	card.add_theme_stylebox_override("pressed", _card_style(is_next, true, true))
	card.add_theme_stylebox_override("focus", _card_style(is_next, true, false))
	card.add_theme_stylebox_override("disabled", _card_style(false, false, false, true))
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.pressed.connect(_on_guest_card_pressed.bind(index))

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)

	if is_next:
		var next_label := UI.label("다음 손님", 15, Color(UI.GOLD_DARK), true)
		next_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(next_label)
	else:
		box.add_child(UI.spacer(20))

	var portrait := TextureRect.new()
	portrait.texture = load("res://combat/combatants/sprites/opponent_battle.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(120, 120)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.material = GuestMaterial.for_hue(float(level.get("hue_shift", 0.0)))
	if GameState.is_unlocked(index):
		portrait.modulate = Color.WHITE
	else:
		portrait.modulate = Color(0.55, 0.6, 0.62, 0.8)
	box.add_child(portrait)
	var name_label := UI.label(level.guest, 25, UI.INK if GameState.is_unlocked(index) else Color(UI.INK, 0.45), true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(name_label)
	var concept := UI.label(level.concept, 14, UI.PANEL_DARK if GameState.is_unlocked(index) else Color(UI.PANEL_DARK, 0.5))
	concept.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	concept.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	concept.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(concept)
	var stars := ""
	if GameState.is_unlocked(index):
		var s := GameState.stars_for(index)
		stars = "★".repeat(s) + "☆".repeat(3 - s)
	else:
		stars = "잠김"
	var star_label := UI.label(stars, 18, Color(UI.GOLD_DARK) if GameState.is_unlocked(index) else Color(UI.PANEL_DARK, 0.5), true)
	star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	star_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(star_label)
	return card


func _on_guest_card_pressed(index: int) -> void:
	AudioManager.play_sfx("click")
	guest_requested.emit(index)


func _card_style(next: bool, hover: bool, pressed: bool, disabled: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	if disabled:
		s.bg_color = Color("#D5DDDE")
	else:
		s.bg_color = Color(UI.CREAM, 0.97)
		if hover:
			s.bg_color = Color(UI.GOLD_LIGHT, 0.98)
		if pressed:
			s.bg_color = Color(UI.GOLD, 0.98)
	s.corner_radius_top_left = 20
	s.corner_radius_top_right = 20
	s.corner_radius_bottom_left = 20
	s.corner_radius_bottom_right = 20
	s.border_width_left = 4 if next else 2
	s.border_width_top = 4 if next else 2
	s.border_width_right = 4 if next else 2
	s.border_width_bottom = 4 if next else 2
	s.border_color = Color(UI.GOLD_DARK) if next else Color(UI.PANEL_DARK, 0.5)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.shadow_color = Color(0, 0, 0, 0.12)
	s.shadow_size = 7
	s.shadow_offset = Vector2(0, 5)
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
