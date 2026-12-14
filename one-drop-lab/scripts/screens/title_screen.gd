extends Control

signal start_requested
signal continue_requested
signal settings_requested
signal credits_requested
signal update_requested

var _start_button: Button
var _continue_button: Button


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func _build() -> void:
	var decor := preload("res://scripts/ui/decor.gd").new()
	decor.variant = "title"
	add_child(decor)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 64)
	margin.add_theme_constant_override("margin_right", 64)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 24)
	margin.add_child(root)

	var left_panel := UI.panel(UI.CREAM, UI.GOLD, 5)
	left_panel.custom_minimum_size = Vector2(730, 0)
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(left_panel)
	var left_margin := MarginContainer.new()
	left_margin.add_theme_constant_override("margin_left", 36)
	left_margin.add_theme_constant_override("margin_right", 36)
	left_margin.add_theme_constant_override("margin_top", 22)
	left_margin.add_theme_constant_override("margin_bottom", 16)
	left_panel.add_child(left_margin)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 5)
	left_margin.add_child(left)

	left.add_child(UI.label("분수로 만드는 작은 연금술", 17, UI.TEAL_DARK, true))
	left.add_child(UI.spacer(0))
	left.add_child(UI.label("한 방울", 56, UI.INK, true))
	left.add_child(UI.label("연구소", 56, UI.INK, true))
	left.add_child(UI.spacer(4))
	var sub := UI.label("넘치지도, 모자라지도 않게.\n손님의 영약을 딱 맞춰 주세요.", 20, UI.PANEL_DARK)
	sub.add_theme_constant_override("line_spacing", 4)
	left.add_child(sub)
	left.add_child(UI.spacer(10))

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	buttons.custom_minimum_size = Vector2(360, 0)
	left.add_child(buttons)
	_start_button = UI.button("새로 시작", true)
	_start_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		start_requested.emit()
	)
	buttons.add_child(_start_button)
	_continue_button = UI.button("이어하기", false)
	_continue_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		continue_requested.emit()
	)
	_continue_button.disabled = not GameState.has_save()
	if _continue_button.disabled:
		_continue_button.tooltip_text = "아직 저장된 이야기가 없어요."
	buttons.add_child(_continue_button)
	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 8)
	buttons.add_child(bottom_row)
	var settings_btn := UI.button("설정", false)
	settings_btn.custom_minimum_size = Vector2(104, 0)
	settings_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		settings_requested.emit()
	)
	bottom_row.add_child(settings_btn)
	var credits_btn := UI.button("만든 사람", false)
	credits_btn.custom_minimum_size = Vector2(136, 0)
	credits_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		credits_requested.emit()
	)
	bottom_row.add_child(credits_btn)

	left.add_child(UI.spacer(2))
	var update_btn := UI.button("업데이트 내역", false)
	update_btn.add_theme_font_size_override("font_size", 17)
	update_btn.custom_minimum_size = Vector2(180, 40)
	update_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		update_requested.emit()
	)
	left.add_child(update_btn)
	var version := UI.label("v0.3 · 교육용 프로토타입", 14, Color(UI.PANEL_DARK, 0.75))
	left.add_child(version)

	# Right side: the apprentice slime.
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(right)
	var slime_panel := PanelContainer.new()
	slime_panel.add_theme_stylebox_override("panel", _bubble_style(Color(UI.CREAM, 0.9)))
	slime_panel.custom_minimum_size = Vector2(300, 0)
	right.add_child(slime_panel)
	var slime_margin := MarginContainer.new()
	slime_margin.add_theme_constant_override("margin_left", 16)
	slime_margin.add_theme_constant_override("margin_right", 16)
	slime_margin.add_theme_constant_override("margin_top", 14)
	slime_margin.add_theme_constant_override("margin_bottom", 14)
	slime_panel.add_child(slime_margin)
	var slime_text := UI.label("오늘도 손님이 찾아왔어요!", 19, UI.INK, true)
	slime_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slime_margin.add_child(slime_text)
	right.add_child(UI.spacer(8))
	var slime := TextureRect.new()
	slime.texture = load("res://combat/combatants/sprites/player_battle.png")
	slime.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slime.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slime.custom_minimum_size = Vector2(300, 300)
	slime.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(slime)
	var caption := UI.label("견습생 방울", 18, Color(UI.CREAM, 0.9), true)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(caption)

	if not bool(GameState.setting("reduced_motion", false)):
		var target := _start_button
		if not _continue_button.disabled:
			target = _continue_button
		var pulse := create_tween().set_loops()
		pulse.tween_property(target, "modulate", Color(1.0, 0.96, 0.78), 0.8).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(target, "modulate", Color.WHITE, 0.8).set_trans(Tween.TRANS_SINE)


func _bubble_style(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = Color(UI.GOLD, 0.9)
	s.shadow_color = Color(0, 0, 0, 0.12)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 4)
	return s
