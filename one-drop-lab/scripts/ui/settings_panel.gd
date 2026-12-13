extends Control

signal closed
signal reset_done
signal playtest_requested
signal text_scale_changed

var _text_btn: Button
var _music_btn: Button
var _sfx_btn: Button
var _motion_btn: Button
var _reset_btn: Button
var _reset_armed := false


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
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	var title := UI.label("설정", 32, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UI.spacer(4))

	_text_btn = UI.button("", false)
	_text_btn.pressed.connect(_cycle_text_scale)
	box.add_child(_text_btn)
	_music_btn = UI.button("", false)
	_music_btn.pressed.connect(func() -> void: _toggle("music"))
	box.add_child(_music_btn)
	_sfx_btn = UI.button("", false)
	_sfx_btn.pressed.connect(func() -> void: _toggle("sfx"))
	box.add_child(_sfx_btn)
	_motion_btn = UI.button("", false)
	_motion_btn.pressed.connect(func() -> void: _toggle("reduced_motion"))
	box.add_child(_motion_btn)
	_refresh_toggles()

	box.add_child(UI.spacer(6))
	var note := UI.label("설정은 바로 저장돼요.", 14, Color(UI.PANEL_DARK, 0.8))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)
	var note2 := UI.label("글자 크기를 바꾸면 현재 화면을 다시 시작해요.", 12, Color(UI.PANEL_DARK, 0.7))
	note2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note2)
	box.add_child(UI.spacer(4))
	var playtest_btn := UI.button("플레이 기록 보기", false)
	playtest_btn.add_theme_font_size_override("font_size", UI.s(17))
	playtest_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		playtest_requested.emit()
	)
	box.add_child(playtest_btn)
	_reset_btn = UI.button("기록 지우기", false)
	_reset_btn.add_theme_font_size_override("font_size", UI.s(17))
	_reset_btn.pressed.connect(_on_reset_pressed)
	box.add_child(_reset_btn)
	var close := UI.button("닫기", true)
	close.custom_minimum_size = Vector2(0, 48)
	close.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		closed.emit()
	)
	box.add_child(close)


func _cycle_text_scale() -> void:
	AudioManager.play_sfx("click")
	var current := int(GameState.setting("text_scale", 0))
	var next := (current + 1) % 3
	GameState.set_setting("text_scale", next)
	UI.text_scale = GameState.text_scale()
	_refresh_toggles()
	text_scale_changed.emit()


func _toggle(key: String) -> void:
	AudioManager.play_sfx("click")
	GameState.set_setting(key, not bool(GameState.setting(key, false)))
	_refresh_toggles()


func _refresh_toggles() -> void:
	if _text_btn != null:
		var labels := ["기본", "크게", "아주 크게"]
		_text_btn.text = "글자 크기: %s" % labels[clampi(int(GameState.setting("text_scale", 0)), 0, 2)]
	_set_toggle_text(_music_btn, "음악", bool(GameState.setting("music", true)))
	_set_toggle_text(_sfx_btn, "효과음", bool(GameState.setting("sfx", true)))
	_set_toggle_text(_motion_btn, "움직임 줄이기", bool(GameState.setting("reduced_motion", false)))


func _set_toggle_text(button: Button, label: String, value: bool) -> void:
	if button == null:
		return
	button.text = "%s: %s" % [label, "켜짐" if value else "꺼짐"]


func _on_reset_pressed() -> void:
	AudioManager.play_sfx("click")
	if not _reset_armed:
		_reset_armed = true
		_reset_btn.text = "정말 지울까요? 한 번 더 누르기"
		_reset_btn.add_theme_color_override("font_color", UI.PINK)
		return
	GameState.reset_progress()
	AudioManager.play_sfx("fail", -8.0)
	reset_done.emit()
	closed.emit()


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
