extends Control

signal hub_requested
signal title_requested
signal challenge_requested(key: String)
signal bonus_challenge_requested(key: String)
signal chapter_requested(chapter: int)

var chapter := 1


func setup_chapter(value: int) -> void:
	chapter = value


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
	panel.custom_minimum_size = Vector2(960, 680)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)

	var title_text := "달빛 영약 축제" if chapter == 1 else "축제 이후의 연구소"
	var sub_text := "다섯 손님이 모두 모였어요. 오늘의 연구소는 활짝 열렸습니다." if chapter == 1 else "세 손님의 마무리 영약까지 완성했어요."
	var title := UI.label(title_text, 38, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var sub := UI.label(sub_text, 18, UI.PANEL_DARK)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	box.add_child(UI.spacer(4))

	var guests := HBoxContainer.new()
	guests.alignment = BoxContainer.ALIGNMENT_CENTER
	guests.add_theme_constant_override("separation", 12)
	box.add_child(guests)
	var levels := Levels.chapter_levels(chapter)
	for i in levels.size():
		guests.add_child(_guest_card(i, levels[i]))
	box.add_child(UI.spacer(4))

	var total := GameState.chapter_stars(chapter)
	var max_stars := Levels.chapter_max_stars(chapter)
	if chapter == 2:
		total = GameState.chapter_total_stars(2)
		max_stars += Levels.bonus_keys(2).size() * 3
	var total_text := "모은 별  %d / %d" % [total, max_stars]
	if chapter == 2:
		total_text = "2장 별  %d / %d" % [total, max_stars]
	var total_label := UI.label(total_text, 20, UI.GOLD_DARK, true)
	total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(total_label)

	var stamp_text := _stamp_text(total, max_stars)
	if stamp_text != "":
		var stamp := UI.label(stamp_text, 22, UI.CREAM, true)
		stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var stamp_panel := PanelContainer.new()
		stamp_panel.add_theme_stylebox_override("panel", _stamp_style())
		stamp_panel.custom_minimum_size = Vector2(300, 0)
		stamp_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		stamp_panel.add_child(stamp)
		box.add_child(stamp_panel)
	else:
		var more_text := "손님을 다시 만나 별을 더 모아 볼 수 있어요." if chapter == 1 else "2장 손님과 도전에서 별을 더 모아 볼 수 있어요."
		var more := UI.label(more_text, 16, UI.PANEL_DARK, false)
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(more)

	box.add_child(UI.spacer(2))
	var bonus_title := UI.label("보너스 도전", 15, UI.PANEL_DARK, true)
	bonus_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(bonus_title)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	var hub := UI.button("연구소로", true)
	hub.custom_minimum_size = Vector2(180, 0)
	hub.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		hub_requested.emit()
	)
	buttons.add_child(hub)
	for key in Levels.bonus_keys(chapter):
		var entry := _entry_for(key)
		var label := str(entry.get("short_title", entry.get("title", key)))
		buttons.add_child(_challenge_box(label, key, func() -> void:
			if key == "bonus_7_12":
				bonus_challenge_requested.emit(key)
			else:
				challenge_requested.emit(key)
		))
	var title_btn := UI.button("타이틀로", false)
	title_btn.custom_minimum_size = Vector2(150, 0)
	title_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		title_requested.emit()
	)
	buttons.add_child(title_btn)
	var note_text := "보너스 도전 기록은 캠페인 별과 따로 저장돼요." if chapter == 1 else "2장 도전 기록은 2장 캠페인 별과 따로 저장돼요."
	var note := UI.label(note_text, 13, Color(UI.PANEL_DARK, 0.8))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)

	var chapter_btn: Button
	if chapter == 1:
		chapter_btn = UI.button("2장: 축제 이후", true)
		chapter_btn.custom_minimum_size = Vector2(220, 52)
		chapter_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			chapter_requested.emit(2)
		)
	else:
		chapter_btn = UI.button("1장으로", false)
		chapter_btn.custom_minimum_size = Vector2(160, 48)
		chapter_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			chapter_requested.emit(1)
		)
	box.add_child(chapter_btn)
	if chapter == 1 and not bool(GameState.setting("reduced_motion", false)):
		var pulse := create_tween().set_loops()
		pulse.tween_property(chapter_btn, "modulate", Color(1.0, 0.96, 0.78), 0.8).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(chapter_btn, "modulate", Color.WHITE, 0.8).set_trans(Tween.TRANS_SINE)
	AudioManager.play_sfx("success", -5.0)


func _entry_for(key: String) -> Dictionary:
	if key == "bonus_7_12":
		return Levels.bonus_level(key)
	return Levels.challenge_level(key)


func _stamp_text(total: int, max_stars: int) -> String:
	if chapter == 1:
		return "한 방울 명인" if total >= max_stars else ""
	if total >= max_stars:
		return "한 방울 명인 · 2장"
	if total >= 9:
		return "축제 마무리꾼"
	if total >= 5:
		return "정리 손길"
	return ""


func _challenge_box(label: String, key: String, action: Callable) -> VBoxContainer:
	var wrap := VBoxContainer.new()
	wrap.add_theme_constant_override("separation", 2)
	var button := UI.button(label, false)
	button.custom_minimum_size = Vector2(180, 0)
	button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		action.call()
	)
	wrap.add_child(button)
	var earned := clampi(GameState.bonus_stars(key), 0, 3)
	var star_label := UI.label("★".repeat(earned) + "☆".repeat(3 - earned), 13, UI.GOLD_DARK, true)
	star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wrap.add_child(star_label)
	return wrap


func _guest_card(index: int, level: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(160, 230)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UI.CREAM, 0.96)
	style.corner_radius_top_left = 16
	style.corner_radius_top_right = 16
	style.corner_radius_bottom_left = 16
	style.corner_radius_bottom_right = 16
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(UI.GOLD, 0.8)
	card.add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	margin.add_child(box)
	var portrait := TextureRect.new()
	portrait.texture = load("res://combat/combatants/sprites/opponent_battle.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(100, 100)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait.material = GuestMaterial.for_hue(float(level.get("hue_shift", 0.0)))
	box.add_child(portrait)
	var name_label := UI.label(level.guest, 22, UI.INK, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(name_label)
	var concept := UI.label(level.concept, 12, UI.PANEL_DARK)
	concept.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	concept.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(concept)
	var stars := GameState.stars_for_chapter(chapter, index)
	var star_label := UI.label("★".repeat(stars) + "☆".repeat(3 - stars), 16, UI.GOLD_DARK, true)
	star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(star_label)
	return card


func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.CREAM, 0.99)
	s.corner_radius_top_left = 28
	s.corner_radius_top_right = 28
	s.corner_radius_bottom_left = 28
	s.corner_radius_bottom_right = 28
	s.border_width_left = 5
	s.border_width_top = 5
	s.border_width_right = 5
	s.border_width_bottom = 5
	s.border_color = Color(UI.GOLD, 0.95)
	s.shadow_color = Color(0, 0, 0, 0.2)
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
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s
