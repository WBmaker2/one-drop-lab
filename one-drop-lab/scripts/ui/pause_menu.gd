extends Control

signal resume_requested
signal restart_requested
signal hub_requested
signal settings_requested
signal title_requested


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
	panel.custom_minimum_size = Vector2(440, 0)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	margin.add_child(box)
	var title := UI.label("잠시 쉬어 가요", 30, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UI.spacer(6))
	var resume := UI.button("이어하기", true)
	resume.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		resume_requested.emit()
	)
	box.add_child(resume)
	var restart := UI.button("다시 시작", false)
	restart.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		restart_requested.emit()
	)
	box.add_child(restart)
	var hub := UI.button("연구소로", false)
	hub.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		hub_requested.emit()
	)
	box.add_child(hub)
	var settings := UI.button("설정", false)
	settings.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		settings_requested.emit()
	)
	box.add_child(settings)
	var title_btn := UI.button("타이틀로", false)
	title_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		title_requested.emit()
	)
	box.add_child(title_btn)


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
