extends Control

signal closed

var _log_edit: TextEdit
var _summary_label: Label
var _status_label: Label
var _clear_armed := false
var _clear_button: Button


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_refresh()


func _build() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.06, 0.08, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.custom_minimum_size = Vector2(1000, 690)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	var title := UI.label("플레이 기록", 30, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var summary_scroll := ScrollContainer.new()
	summary_scroll.custom_minimum_size = Vector2(0, 190)
	summary_scroll.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	summary_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(summary_scroll)
	_summary_label = UI.label("", 14, UI.PANEL_DARK, false)
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_scroll.add_child(_summary_label)
	var log_scroll := ScrollContainer.new()
	log_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(log_scroll)
	_log_edit = TextEdit.new()
	_log_edit.editable = false
	_log_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_log_edit.custom_minimum_size = Vector2(940, 240)
	_log_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_edit.add_theme_font_override("font", UI.regular())
	_log_edit.add_theme_font_size_override("font_size", UI.s(13))
	_log_edit.add_theme_color_override("font_color", UI.INK)
	_log_edit.add_theme_color_override("font_readonly_color", UI.INK)
	_log_edit.add_theme_color_override("font_selected_color", Color(UI.CREAM))
	_log_edit.add_theme_color_override("selection_color", Color(UI.TEAL_DARK, 0.6))
	_log_edit.add_theme_color_override("background_color", Color(UI.WHITE, 0.65))
	log_scroll.add_child(_log_edit)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	var export_btn := UI.button("기록 파일 저장", true)
	export_btn.custom_minimum_size = Vector2(190, 56)
	export_btn.pressed.connect(_on_export)
	buttons.add_child(export_btn)
	var copy_btn := UI.button("전체 복사", false)
	copy_btn.custom_minimum_size = Vector2(140, 56)
	copy_btn.pressed.connect(_on_copy)
	buttons.add_child(copy_btn)
	var summary_btn := UI.button("요약 복사", false)
	summary_btn.custom_minimum_size = Vector2(140, 56)
	summary_btn.pressed.connect(_on_copy_summary)
	buttons.add_child(summary_btn)
	_clear_button = UI.button("기록 지우기", false)
	_clear_button.custom_minimum_size = Vector2(140, 56)
	_clear_button.pressed.connect(_on_clear)
	buttons.add_child(_clear_button)
	var close_btn := UI.button("닫기", false)
	close_btn.custom_minimum_size = Vector2(110, 56)
	close_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		closed.emit()
	)
	buttons.add_child(close_btn)
	_status_label = UI.label("기록은 이 기기에만 저장됩니다. 서버로 보내지 않아요.", 14, Color(UI.PANEL_DARK, 0.8))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_status_label)


func _refresh() -> void:
	_summary_label.text = Log.summary_text()
	_log_edit.text = Log.recent_text(200)
	_log_edit.set_caret_line(0)
	_log_edit.scroll_vertical = 0


func _on_export() -> void:
	var result := Log.export_to_file()
	_status_label.text = str(result.get("message", "기록을 내보냈어요."))
	AudioManager.play_sfx("click" if bool(result.get("ok", false)) else "fail")


func _on_copy() -> void:
	if Log.copy_to_clipboard():
		_status_label.text = "전체 기록을 클립보드에 복사했어요. 메모장에 붙여 넣어 주세요."
	else:
		_status_label.text = "자동 복사가 안 돼요. 위 기록을 직접 선택해 복사해 주세요."
	AudioManager.play_sfx("click")


func _on_copy_summary() -> void:
	if Log.copy_summary():
		_status_label.text = "요약을 클립보드에 복사했어요."
	else:
		_status_label.text = "요약을 복사하지 못했어요."
	AudioManager.play_sfx("click")


func _on_clear() -> void:
	AudioManager.play_sfx("click")
	if not _clear_armed:
		_clear_armed = true
		_clear_button.text = "정말 지울까요? 한 번 더"
		return
	Log.clear()
	_clear_armed = false
	_clear_button.text = "기록 지우기"
	_status_label.text = "기록을 새로 시작했어요."
	_refresh()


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
	s.shadow_color = Color(0, 0, 0, 0.2)
	s.shadow_size = 14
	s.shadow_offset = Vector2(0, 8)
	return s
