extends Control

signal closed


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.06, 0.08, 0.52)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.custom_minimum_size = Vector2(1060, 600)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)
	var title := UI.label("손님 카드", 30, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UI.label("지금까지 만난 손님과 조제법을 모아 두었어요.", 16, UI.PANEL_DARK))
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 10)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(cards)
	var levels := Levels.all()
	for i in levels.size():
		cards.add_child(_card(i, levels[i]))
	var close := UI.button("닫기", true)
	close.custom_minimum_size = Vector2(0, 56)
	close.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		closed.emit()
	)
	box.add_child(close)


func _card(index: int, level: Dictionary) -> PanelContainer:
	var unlocked := GameState.is_unlocked(index)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(190, 0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UI.CREAM, 0.97) if unlocked else Color("#D3DCDD")
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(UI.GOLD, 0.85) if GameState.is_cleared(index) else Color(UI.PANEL_DARK, 0.35)
	card.add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	card.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	var portrait := TextureRect.new()
	portrait.texture = load("res://combat/combatants/sprites/opponent_battle.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(110, 110)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait.material = GuestMaterial.for_hue(float(level.get("hue_shift", 0.0)))
	portrait.modulate = Color.WHITE if unlocked else Color(0.55, 0.6, 0.62, 0.8)
	box.add_child(portrait)
	var name_label := UI.label(level.guest if unlocked else "???", 24, UI.INK if unlocked else Color(UI.INK, 0.45), true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(name_label)
	var concept := UI.label(level.concept if unlocked else "아직 만나지 못했어요.", 14, UI.PANEL_DARK if unlocked else Color(UI.PANEL_DARK, 0.55))
	concept.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	concept.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(concept)
	var stars := "잠김"
	if unlocked:
		var s := GameState.stars_for(index)
		stars = "★".repeat(s) + "☆".repeat(3 - s)
	var sl := UI.label(stars, 18, UI.GOLD_DARK if unlocked else Color(UI.PANEL_DARK, 0.5), true)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sl)
	var recipe := UI.label(level.request if unlocked else "앞 손님을 먼저 만나 주세요.", 13, Color(UI.PANEL_DARK, 0.8))
	recipe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recipe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(recipe)
	return card


func _panel_style() -> StyleBoxFlat:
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
	s.shadow_color = Color(0, 0, 0, 0.18)
	s.shadow_size = 12
	s.shadow_offset = Vector2(0, 7)
	return s
