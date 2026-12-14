extends Control

signal next_requested
signal retry_requested
signal hub_requested

var chapter := 1
var level_index := 0
var stars := 0
var pours := 0
var attempts := 0
var perfect := false
var challenge := false
var is_bonus := false
var bonus_key := ""
var challenge_key := ""
var level: Dictionary = {}


func setup(index: int, star_count: int, pour_count: int, attempt_count: int, is_perfect: bool, is_challenge: bool = false) -> void:
	setup_chapter(1, index, star_count, pour_count, attempt_count, is_perfect)
	challenge = is_challenge


func setup_chapter(value: int, index: int, star_count: int, pour_count: int, attempt_count: int, is_perfect: bool) -> void:
	chapter = value
	level_index = index
	stars = star_count
	pours = pour_count
	attempts = attempt_count
	perfect = is_perfect
	challenge = false
	is_bonus = false
	bonus_key = ""
	challenge_key = ""
	level = Levels.get_chapter_level(value, index)


func setup_bonus(key: String, level_data: Dictionary, star_count: int, pour_count: int, attempt_count: int, is_perfect: bool) -> void:
	chapter = 1
	level_index = -1
	stars = star_count
	pours = pour_count
	attempts = attempt_count
	perfect = is_perfect
	challenge = true
	is_bonus = true
	bonus_key = key
	challenge_key = ""
	level = level_data


func setup_challenge(key: String, chapter_value: int, level_data: Dictionary, star_count: int, pour_count: int, attempt_count: int, is_perfect: bool) -> void:
	chapter = chapter_value
	level_index = -1
	stars = star_count
	pours = pour_count
	attempts = attempt_count
	perfect = is_perfect
	challenge = true
	is_bonus = false
	bonus_key = ""
	challenge_key = key
	level = level_data


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.06, 0.08, 0.48)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.custom_minimum_size = Vector2(620, 0)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)

	var title := UI.label("도전 성공!" if (challenge or is_bonus) else "딱 맞았어요!", 38, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var guest := UI.label("%s의 영약이 완성됐어요." % level.guest, 20, UI.PANEL_DARK, false)
	guest.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(guest)
	box.add_child(UI.spacer(4))

	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 8)
	box.add_child(stars_row)
	for i in 3:
		var earned := i < stars
		var star := UI.label("★" if earned else "☆", 54, UI.GOLD_DARK if earned else Color(UI.PANEL_DARK, 0.35), true)
		star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		star.modulate.a = 0.0
		stars_row.add_child(star)
		var t := create_tween()
		t.tween_interval(0.12 * i)
		t.tween_property(star, "modulate:a", 1.0, 0.18)
		if earned:
			t.tween_callback(_play_star_sound)
	if perfect:
		var stamp := UI.label("완벽한 한 방울", 17, UI.CREAM, true)
		stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var stamp_panel := PanelContainer.new()
		stamp_panel.add_theme_stylebox_override("panel", _stamp_style())
		stamp_panel.custom_minimum_size = Vector2(220, 0)
		stamp_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		stamp_panel.add_child(stamp)
		box.add_child(stamp_panel)
	var success := UI.label(str(level.success), 19, UI.PANEL_DARK, false)
	success.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	success.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(success)
	box.add_child(UI.spacer(4))

	var stats := UI.label("사용한 붓기: %d번 · 최소 붓기: %d번\n이번 시도: %d번째" % [pours, int(level.optimal), attempts + 1], 17, UI.PANEL_DARK, false)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(stats)
	box.add_child(UI.spacer(8))

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	var next_label := "다음 손님"
	if is_bonus or (not challenge and level_index >= Levels.chapter_count(chapter) - 1):
		next_label = "2장 엔딩" if chapter == 2 else "축제로"
	elif challenge:
		next_label = "2장 엔딩" if chapter == 2 else "축제로"
	var next_btn := UI.button(next_label, true)
	next_btn.custom_minimum_size = Vector2(170, 0)
	next_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		next_requested.emit()
	)
	buttons.add_child(next_btn)
	if not bool(GameState.setting("reduced_motion", false)):
		var pulse := create_tween().set_loops()
		pulse.tween_property(next_btn, "modulate", Color(1.0, 0.96, 0.78), 0.8).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(next_btn, "modulate", Color.WHITE, 0.8).set_trans(Tween.TRANS_SINE)
	var retry_btn := UI.button("다시 하기", false)
	retry_btn.custom_minimum_size = Vector2(140, 0)
	retry_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		retry_requested.emit()
	)
	buttons.add_child(retry_btn)
	var hub_btn := UI.button("연구소로", false)
	hub_btn.custom_minimum_size = Vector2(140, 0)
	hub_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		hub_requested.emit()
	)
	buttons.add_child(hub_btn)

	if not is_bonus and not challenge and level_index >= Levels.chapter_count(chapter) - 1:
		var total := GameState.chapter_stars(chapter)
		var max_stars := Levels.chapter_max_stars(chapter)
		if chapter == 2:
			total = GameState.chapter_total_stars(2)
			max_stars += Levels.bonus_keys(2).size() * 3
		var ending := "별 %d / %d" % [total, max_stars]
		if chapter == 2:
			ending = "2장 별 %d / %d" % [total, max_stars]
		if total >= max_stars:
			ending += " · 한 방울 명인!"
		else:
			ending += " · 별을 모두 모아 볼까요?"
		var end_label := UI.label(ending, 16, UI.GOLD_DARK, true)
		end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(end_label)




func _play_star_sound() -> void:
	AudioManager.play_sfx("star", -8.0)


func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.CREAM, 0.99)
	s.corner_radius_top_left = 26
	s.corner_radius_top_right = 26
	s.corner_radius_bottom_left = 26
	s.corner_radius_bottom_right = 26
	s.border_width_left = 5
	s.border_width_top = 5
	s.border_width_right = 5
	s.border_width_bottom = 5
	s.border_color = Color(UI.GOLD, 0.95)
	s.shadow_color = Color(0, 0, 0, 0.20)
	s.shadow_size = 14
	s.shadow_offset = Vector2(0, 8)
	return s


func _stamp_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.GOLD_DARK)
	s.corner_radius_top_left = 14
	s.corner_radius_top_right = 14
	s.corner_radius_bottom_left = 14
	s.corner_radius_bottom_right = 14
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s
