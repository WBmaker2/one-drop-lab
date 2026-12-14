extends Control

signal level_cleared(index: int, stars: int, pours: int, attempts: int, perfect: bool)
signal bonus_cleared(key: String, stars: int, pours: int, attempts: int, perfect: bool)
signal challenge_cleared(key: String, stars: int, pours: int, attempts: int, perfect: bool)
signal exit_requested
signal pause_requested

var chapter := 1
var level_index := 0
var attempt_index := 0
var level: Dictionary = {}
var is_bonus := false
var bonus_key := ""
var challenge_key := ""
var relaxed_pour := false
var cups_data: Array = []
var bottles_data: Array = []
var cups: Array[BeakerView] = []
var cup_columns: Array[VBoxContainer] = []
var cup_labels: Array[Control] = []
var bottle_cards: Array[BottleCard] = []
var bottle_empty: Array[bool] = []
var selected_bottle := -1
var selected_cup := 0
var pours_used := 0
var hint_level := 0
var hint_used := false
var finished := false
var pouring := false
var reduced_motion := false
var challenge := false
var _generation := 0
var _level_started_ms := 0
var _first_decision_logged := false

var _pour_label: Label
var _pour_button: Button
var _hint_button: Button
var _pause_button: Button
var _hint_panel: PanelContainer
var _hint_label: Label
var _tutorial_panel: PanelContainer
var _tutorial_label: Label
var _tutorial_active := false
var _tutorial_stage := 0
var _idle_time := 0.0
var _auto_nudged := false
var _hint_pulse: Tween
var _notice_label: Label
var _fail_layer: Control
var _fail_title: Label
var _fail_cause: Label
var _bottles_box: HBoxContainer
var _cups_box: HBoxContainer
var _total_label: Label


func setup(index: int, attempt: int = 0, is_challenge: bool = false) -> void:
	chapter = 1
	level_index = index
	attempt_index = attempt
	challenge = is_challenge
	is_bonus = false
	bonus_key = ""
	challenge_key = ""
	reduced_motion = bool(GameState.setting("reduced_motion", false))


func setup_chapter(value: int, index: int, attempt: int = 0) -> void:
	chapter = value
	level_index = index
	attempt_index = attempt
	challenge = false
	is_bonus = false
	bonus_key = ""
	challenge_key = ""
	reduced_motion = bool(GameState.setting("reduced_motion", false))


func setup_bonus(key: String, attempt: int = 0) -> void:
	chapter = 1
	level_index = -1
	attempt_index = attempt
	challenge = false
	is_bonus = true
	bonus_key = key
	challenge_key = ""
	reduced_motion = bool(GameState.setting("reduced_motion", false))


func setup_challenge(key: String, attempt: int = 0) -> void:
	chapter = Levels.challenge_chapter(key)
	level_index = -1
	attempt_index = attempt
	challenge = true
	is_bonus = false
	bonus_key = ""
	challenge_key = key
	reduced_motion = bool(GameState.setting("reduced_motion", false))


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if is_bonus:
		level = Levels.bonus_level(bonus_key)
		if level.is_empty():
			push_error("Unknown bonus level: %s" % bonus_key)
			return
	elif not challenge_key.is_empty():
		level = Levels.challenge_level(challenge_key)
		if level.is_empty():
			push_error("Unknown challenge: %s" % challenge_key)
			return
	else:
		level = Levels.get_chapter_level(chapter, level_index)
		if challenge:
			# Legacy challenge setup; new challenges use setup_challenge().
			level.pour_limit = int(level.optimal)
			level.title = "도전: " + str(level.title)
			level.hints = ["도전 모드예요. 4번 안에 세 잔을 모두 맞춰 보세요."]
		elif bool(GameState.setting("relaxed", false)):
			level.pour_limit = int(level.pour_limit) + 1
			relaxed_pour = true
	cups_data = level.cups
	bottles_data = level.bottles
	reduced_motion = bool(GameState.setting("reduced_motion", false))
	if not is_bonus and not challenge:
		GameState.mark_seen_chapter(chapter, level_index)
	_level_started_ms = Time.get_ticks_msec()
	Log.event("level_ready", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"optimal": int(level.optimal),
		"limit": int(level.pour_limit),
		"challenge": challenge,
		"challenge_key": challenge_key,
		"bonus": is_bonus,
		"bonus_key": bonus_key,
		"relaxed": relaxed_pour,
		"cups": cups_data.size(),
		"bottles": bottles_data.size(),
	})
	_build()
	_setup_cups()
	_setup_bottles()
	selected_cup = 0 if cups.size() == 1 else -1
	_update_cup_selection()
	_update_all()
	_start_tutorial_if_needed()
	if relaxed_pour:
		_show_notice("손님이 조금 더 기다려 주기로 했어요. 붓기 1번이 늘었어요.")
		Log.event("lenient_pour_added", {
			"level": str(level.id),
			"limit": int(level.pour_limit),
		})
	AudioManager.play_sfx("pick", -8.0)


func _start_tutorial_if_needed() -> void:
	if is_bonus or challenge or level_index != 0 or GameState.tutorial_done():
		return
	_tutorial_active = true
	_tutorial_stage = 0
	_tutorial_label.text = "병을 눌러 고르고, 잔을 눌러 부어 보세요."
	_tutorial_panel.visible = true
	Log.event("tutorial_start", {"level": str(level.id), "attempt": attempt_index})
	if not bottle_cards.is_empty():
		bottle_cards[0].set_highlight(true)


func _finish_tutorial() -> void:
	if not _tutorial_active:
		return
	_tutorial_active = false
	_tutorial_panel.visible = false
	for card in bottle_cards:
		card.set_highlight(false)
	GameState.set_tutorial_done()
	Log.event("tutorial_done", {"level": str(level.id), "attempt": attempt_index})


func _process(delta: float) -> void:
	if finished or pouring or _tutorial_active:
		return
	_idle_time += delta
	if _idle_time >= 9.0 and not _auto_nudged and hint_level == 0:
		_auto_nudged = true
		_show_notice("막혔다면 아래의 힌트 버튼을 눌러 볼까요?")
		_pulse_control(_hint_button, UI.GOLD_LIGHT)
		Log.event("hint_nudge", {
			"level": str(level.id),
			"attempt": attempt_index,
			"idle": snappedf(_idle_time, 0.1),
		})


func _pulse_control(control: Control, color: Color, loops: int = 3) -> void:
	if control == null or reduced_motion:
		return
	if _hint_pulse != null and _hint_pulse.is_valid():
		_hint_pulse.kill()
	_hint_pulse = create_tween().set_loops(loops)
	_hint_pulse.tween_property(control, "modulate", color, 0.28)
	_hint_pulse.tween_property(control, "modulate", Color.WHITE, 0.28)


func _build() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = _gradient(Color("#DDF1EA"), Color("#77B1B7"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	# Top bar.
	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 104)
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)
	var portrait_panel := PanelContainer.new()
	portrait_panel.add_theme_stylebox_override("panel", _round_style(Color(UI.CREAM, 0.82), 18, Color(UI.GOLD, 0.55), 3))
	portrait_panel.custom_minimum_size = Vector2(108, 108)
	top.add_child(portrait_panel)
	var portrait := TextureRect.new()
	portrait.texture = load("res://combat/combatants/sprites/opponent_battle.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.material = GuestMaterial.for_hue(float(level.get("hue_shift", 0.0)))
	portrait.modulate = Color.WHITE
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_panel.add_child(portrait)

	var name_box := VBoxContainer.new()
	name_box.custom_minimum_size = Vector2(180, 0)
	name_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(name_box)
	name_box.add_child(UI.label(str(level.title), 24, UI.INK, true))
	name_box.add_child(UI.label(str(level.concept), 16, UI.PANEL_DARK))
	var request_panel := PanelContainer.new()
	request_panel.add_theme_stylebox_override("panel", _round_style(Color(UI.CREAM, 0.96), 20, Color(UI.GOLD, 0.65), 3))
	request_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	request_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(request_panel)
	var request_margin := MarginContainer.new()
	request_margin.add_theme_constant_override("margin_left", 18)
	request_margin.add_theme_constant_override("margin_right", 18)
	request_margin.add_theme_constant_override("margin_top", 10)
	request_margin.add_theme_constant_override("margin_bottom", 10)
	request_panel.add_child(request_margin)
	var request_label := UI.label(str(level.request), 20, UI.INK, false)
	request_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	request_label.add_theme_constant_override("line_spacing", 3)
	request_margin.add_child(request_label)
	var pause_btn := UI.button("일시정지", false)
	pause_btn.custom_minimum_size = Vector2(112, 0)
	pause_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		pause_requested.emit()
	)
	top.add_child(pause_btn)
	_pause_button = pause_btn

	# Beakers.
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)
	_cups_box = HBoxContainer.new()
	_cups_box.add_theme_constant_override("separation", 18)
	center.add_child(_cups_box)

	# Notice line above the beakers.
	_notice_label = UI.label("", 18, UI.PINK, true)
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.visible = false
	root.add_child(_notice_label)

	# Shelf.
	var shelf := PanelContainer.new()
	shelf.custom_minimum_size = Vector2(0, 216)
	var shelf_style := StyleBoxFlat.new()
	shelf_style.bg_color = Color("#C79A6B")
	shelf_style.corner_radius_top_left = 22
	shelf_style.corner_radius_top_right = 22
	shelf_style.border_width_top = 6
	shelf_style.border_color = Color("#8C603C")
	shelf_style.shadow_color = Color(0, 0, 0, 0.12)
	shelf_style.shadow_size = 8
	shelf_style.shadow_offset = Vector2(0, -3)
	shelf.add_theme_stylebox_override("panel", shelf_style)
	root.add_child(shelf)
	var shelf_margin := MarginContainer.new()
	shelf_margin.add_theme_constant_override("margin_left", 12)
	shelf_margin.add_theme_constant_override("margin_right", 12)
	shelf_margin.add_theme_constant_override("margin_top", 8)
	shelf_margin.add_theme_constant_override("margin_bottom", 8)
	shelf.add_child(shelf_margin)
	var shelf_box := VBoxContainer.new()
	shelf_box.add_theme_constant_override("separation", 4)
	shelf_margin.add_child(shelf_box)
	var bottles_center := CenterContainer.new()
	shelf_box.add_child(bottles_center)
	_bottles_box = HBoxContainer.new()
	_bottles_box.add_theme_constant_override("separation", 8)
	bottles_center.add_child(_bottles_box)
	var hud := HBoxContainer.new()
	hud.custom_minimum_size = Vector2(0, 56)
	hud.add_theme_constant_override("separation", 10)
	shelf_box.add_child(hud)
	_pour_label = UI.label("", 20, UI.CREAM, true)
	_pour_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pour_label.custom_minimum_size = Vector2(190, 0)
	hud.add_child(_pour_label)
	hud.add_child(UI.spacer(0, 12))
	_pour_button = UI.button("붓기", true)
	_pour_button.custom_minimum_size = Vector2(150, 56)
	_pour_button.pressed.connect(_on_pour_pressed)
	hud.add_child(_pour_button)
	_hint_button = UI.button("힌트", false)
	_hint_button.custom_minimum_size = Vector2(110, 56)
	_hint_button.pressed.connect(_on_hint_pressed)
	hud.add_child(_hint_button)
	_total_label = UI.label("", 16, UI.CREAM, true)
	_total_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_total_label.custom_minimum_size = Vector2(230, 0)
	_total_label.visible = false
	hud.add_child(_total_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer)
	var retry_btn := UI.button("다시 시작", false)
	retry_btn.custom_minimum_size = Vector2(132, 56)
	retry_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		restart()
	)
	hud.add_child(retry_btn)

	# Hint bubble (overlay above the shelf).
	var hint_holder := CenterContainer.new()
	hint_holder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_holder.offset_top = -278
	hint_holder.offset_bottom = -216
	hint_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint_holder)
	_hint_panel = PanelContainer.new()
	_hint_panel.add_theme_stylebox_override("panel", _round_style(Color(UI.CREAM, 0.98), 16, Color(UI.GOLD, 0.8), 3))
	_hint_panel.custom_minimum_size = Vector2(780, 0)
	_hint_panel.visible = false
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_holder.add_child(_hint_panel)
	var hint_margin := MarginContainer.new()
	hint_margin.add_theme_constant_override("margin_left", 16)
	hint_margin.add_theme_constant_override("margin_right", 16)
	hint_margin.add_theme_constant_override("margin_top", 8)
	hint_margin.add_theme_constant_override("margin_bottom", 8)
	_hint_panel.add_child(hint_margin)
	_hint_label = UI.label("", 18, UI.INK, true)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_margin.add_child(_hint_label)

	# First-time tutorial bubble.
	var tutorial_holder := CenterContainer.new()
	tutorial_holder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	tutorial_holder.offset_top = -360
	tutorial_holder.offset_bottom = -294
	tutorial_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tutorial_holder)
	_tutorial_panel = PanelContainer.new()
	_tutorial_panel.add_theme_stylebox_override("panel", _round_style(Color(UI.CREAM, 0.99), 18, Color(UI.GOLD_DARK, 0.9), 4))
	_tutorial_panel.custom_minimum_size = Vector2(880, 0)
	_tutorial_panel.visible = false
	_tutorial_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_holder.add_child(_tutorial_panel)
	var tutorial_margin := MarginContainer.new()
	tutorial_margin.add_theme_constant_override("margin_left", 18)
	tutorial_margin.add_theme_constant_override("margin_right", 18)
	tutorial_margin.add_theme_constant_override("margin_top", 10)
	tutorial_margin.add_theme_constant_override("margin_bottom", 10)
	_tutorial_panel.add_child(tutorial_margin)
	_tutorial_label = UI.label("", 19, UI.INK, true)
	_tutorial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_margin.add_child(_tutorial_label)

	# Failure overlay.
	_fail_layer = Control.new()
	_fail_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fail_layer.visible = false
	add_child(_fail_layer)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.06, 0.08, 0.42)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_fail_layer.add_child(dim)
	var fail_center := CenterContainer.new()
	fail_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fail_layer.add_child(fail_center)
	var fail_panel := PanelContainer.new()
	fail_panel.add_theme_stylebox_override("panel", _round_style(Color(UI.CREAM, 0.99), 24, Color(UI.PINK, 0.8), 4))
	fail_panel.custom_minimum_size = Vector2(560, 0)
	fail_center.add_child(fail_panel)
	var fail_margin := MarginContainer.new()
	fail_margin.add_theme_constant_override("margin_left", 30)
	fail_margin.add_theme_constant_override("margin_right", 30)
	fail_margin.add_theme_constant_override("margin_top", 22)
	fail_margin.add_theme_constant_override("margin_bottom", 22)
	fail_panel.add_child(fail_margin)
	var fail_box := VBoxContainer.new()
	fail_box.add_theme_constant_override("separation", 10)
	fail_margin.add_child(fail_box)
	_fail_title = UI.label("", 30, UI.INK, true)
	_fail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fail_box.add_child(_fail_title)
	_fail_cause = UI.label("", 20, UI.PANEL_DARK)
	_fail_cause.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fail_cause.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fail_box.add_child(_fail_cause)
	var fail_buttons := HBoxContainer.new()
	fail_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	fail_buttons.add_theme_constant_override("separation", 12)
	fail_box.add_child(fail_buttons)
	var retry := UI.button("다시 시도", true)
	retry.custom_minimum_size = Vector2(170, 0)
	retry.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_hide_fail()
		restart()
	)
	fail_buttons.add_child(retry)
	var hub_btn := UI.button("연구소로", false)
	hub_btn.custom_minimum_size = Vector2(150, 0)
	hub_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_hide_fail()
		exit_requested.emit()
	)
	fail_buttons.add_child(hub_btn)


func _setup_cups() -> void:
	for i in cups_data.size():
		var cup_data: Dictionary = cups_data[i]
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		_cups_box.add_child(col)
		var label: Control
		if cups_data.size() > 1:
			var cup_button := UI.button(str(cup_data.get("label", "")), false)
			cup_button.toggle_mode = true
			cup_button.custom_minimum_size = Vector2(170, 56)
			cup_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			cup_button.add_theme_font_size_override("font_size", UI.s(16))
			cup_button.pressed.connect(_on_cup_select.bind(i))
			label = cup_button
		else:
			var cup_label := UI.label(str(cup_data.get("label", "")), 18, UI.PANEL_DARK, true)
			cup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label = cup_label
		col.add_child(label)
		var beaker := BeakerView.new()
		beaker.name = "Beaker%d" % i
		col.add_child(beaker)
		beaker.reduced_motion = reduced_motion
		beaker.setup(cup_data, i)
		if cups_data.size() > 1:
			beaker.custom_minimum_size = Vector2(280, 280)
		beaker.cup_pressed.connect(_on_cup_pressed)
		cups.append(beaker)
		cup_columns.append(col)
		cup_labels.append(label)


func _setup_bottles() -> void:
	for i in bottles_data.size():
		var card := BottleCard.new()
		_bottles_box.add_child(card)
		card.reduced_motion = reduced_motion
		card.setup(bottles_data[i], i, false)
		card.pressed.connect(_on_bottle_pressed.bind(i))
		bottle_cards.append(card)
		bottle_empty.append(false)


func _on_bottle_pressed(index: int) -> void:
	if finished or pouring or bottle_empty[index]:
		return
	AudioManager.play_sfx("pick", -6.0)
	if selected_bottle == index:
		selected_bottle = -1
	else:
		selected_bottle = index
	if selected_cup < 0 and cups.size() == 1:
		selected_cup = 0
	if selected_bottle >= 0 and not _first_decision_logged:
		_first_decision_logged = true
		var elapsed := float(Time.get_ticks_msec() - _level_started_ms) / 1000.0
		Log.event("first_decision", {
			"level": str(level.id),
			"chapter": chapter,
			"attempt": attempt_index,
			"bottle": (bottles_data[selected_bottle].amount as Fraction).to_text(),
			"seconds": snappedf(elapsed, 0.01),
		})
	if _tutorial_active and _tutorial_stage == 0 and selected_bottle >= 0:
		_tutorial_stage = 1
		_tutorial_label.text = "좋아요! 이제 잔을 누르거나 아래의 붓기 버튼을 누르세요."
		for card in bottle_cards:
			card.set_highlight(false)
		_pulse_control(_pour_button, UI.GOLD_LIGHT)
		Log.event("tutorial_step", {"level": str(level.id), "stage": 1})
	_idle_time = 0.0
	_update_cards()
	_update_cup_selection()
	_update_preview()
	_update_hud()
	_update_interactive()


func _on_cup_pressed(index: int) -> void:
	if finished or pouring:
		return
	_idle_time = 0.0
	if selected_bottle < 0:
		selected_cup = index
		_update_cup_selection()
		_update_preview()
		_update_hud()
		_update_interactive()
		return
	selected_cup = index
	_update_cup_selection()
	_pour()


func _on_pour_pressed() -> void:
	if finished or pouring:
		return
	if selected_bottle < 0:
		_show_notice("먼저 병을 골라 주세요.")
		return
	if selected_cup < 0:
		_show_notice("어느 잔에 부을지 골라 주세요.")
		return
	_pour()


func _pour() -> void:
	if finished or pouring:
		return
	if selected_bottle < 0 or selected_cup < 0:
		_show_notice("병과 잔을 골라 주세요.")
		return
	var bottle: Dictionary = bottles_data[selected_bottle]
	var cup: BeakerView = cups[selected_cup]
	if cup.locked:
		_show_notice("이 잔은 이미 완성됐어요.")
		return
	var band_index := cup.find_band_index(str(bottle.color_id))
	if band_index < 0:
		_show_notice("이 병은 이 잔에 맞지 않아요.")
		return
	pouring = true
	_idle_time = 0.0
	_finish_tutorial()
	_hide_hint()
	_update_interactive()
	var gen := _generation
	var old_amount: Fraction = cup.bands[band_index].current
	var added: Fraction = bottle.amount
	var new_amount := old_amount.add(added)
	if pours_used == 0:
		var elapsed := float(Time.get_ticks_msec() - _level_started_ms) / 1000.0
		Log.event("first_pour", {
			"level": str(level.id),
			"chapter": chapter,
			"attempt": attempt_index,
			"bottle": added.to_text(),
			"seconds": snappedf(elapsed, 0.01),
		})
	Log.event("pour", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"cup": selected_cup,
		"bottle": added.to_text(),
		"before": old_amount.to_text(),
		"after": new_amount.to_text(),
		"target": (cup.bands[band_index].target as Fraction).to_text(),
		"pours": pours_used + 1,
	})
	var new_amounts: Array = cup.get_currents()
	new_amounts[band_index] = new_amount
	pours_used += 1
	bottle_empty[selected_bottle] = true
	bottle_cards[selected_bottle].setup(bottles_data[selected_bottle], selected_bottle, true)
	selected_bottle = -1
	_update_cards()
	_update_hud()
	AudioManager.play_sfx("pour", -4.0)
	var duration := 0.08 if reduced_motion else 0.55
	cup.animate_to(new_amounts, duration)
	await get_tree().create_timer(duration + 0.08).timeout
	if gen != _generation:
		return
	cup.bands[band_index].current = new_amount
	cup.set_currents_from_bands()
	_update_hud()
	cup.clear_preview()
	if new_amount.compare(bands_target(cup, band_index)) > 0:
		var excess := new_amount.sub(bands_target(cup, band_index))
		cup.set_overflow(true, "넘침")
		_fail_overflow(cup, band_index, excess)
		return
	if cup.is_complete():
		cup.set_locked(true)
		AudioManager.play_sfx("star", -8.0)
	if _all_complete():
		_success()
		return
	if pours_used >= int(level.pour_limit):
		_fail_shortfall()
		return
	pouring = false
	selected_cup = selected_cup if cups.size() > 1 else 0
	_update_cup_selection()
	_update_all()
	AudioManager.play_sfx("pick", -10.0)


func bands_target(cup: BeakerView, band_index: int) -> Fraction:
	return cup.bands[band_index].target


func _all_complete() -> bool:
	for cup in cups:
		if not cup.is_complete():
			return false
	return true


func _success() -> void:
	finished = true
	pouring = false
	var gen := _generation
	AudioManager.play_sfx("success", -2.0)
	for cup in cups:
		cup.set_locked(true)
	var stars := _calculate_stars()
	var perfect := attempt_index == 0 and pours_used == int(level.optimal) and not hint_used
	Log.event("level_clear", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"stars": stars,
		"pours": pours_used,
		"optimal": int(level.optimal),
		"perfect": perfect,
		"hint_used": hint_used,
		"challenge": challenge,
		"challenge_key": challenge_key,
		"bonus": is_bonus,
		"bonus_key": bonus_key,
	})
	if not challenge_key.is_empty():
		Log.event("challenge_clear", {
			"level": str(level.id),
			"chapter": chapter,
			"challenge_key": challenge_key,
			"pours": pours_used,
			"stars": stars,
		})
		Log.event("transfer_success", {
			"level": str(level.id),
			"chapter": chapter,
			"challenge": true,
			"pours": pours_used,
			"stars": stars,
		})
	elif is_bonus:
		Log.event("bonus_clear", {
			"level": str(level.id),
			"bonus_key": bonus_key,
			"pours": pours_used,
			"stars": stars,
		})
		Log.event("transfer_success", {
			"level": str(level.id),
			"bonus": true,
			"pours": pours_used,
			"stars": stars,
		})
	elif chapter == 1 and level_index == Levels.count() - 1 and attempt_index == 0:
		Log.event("transfer_success", {
			"level": str(level.id),
			"pours": pours_used,
			"stars": stars,
		})
	elif chapter == 2 and level_index == Levels.chapter_count(2) - 1 and attempt_index == 0:
		Log.event("transfer_success", {
			"level": str(level.id),
			"chapter": 2,
			"pours": pours_used,
			"stars": stars,
		})
	_update_interactive()
	await get_tree().create_timer(0.8 if not reduced_motion else 0.2).timeout
	if gen != _generation:
		return
	if not challenge_key.is_empty():
		challenge_cleared.emit(challenge_key, stars, pours_used, attempt_index, perfect)
	elif is_bonus:
		bonus_cleared.emit(bonus_key, stars, pours_used, attempt_index, perfect)
	else:
		level_cleared.emit(level_index, stars, pours_used, attempt_index, perfect)


func _calculate_stars() -> int:
	var optimal := int(level.optimal)
	if attempt_index == 0 and pours_used <= optimal:
		return 3
	if attempt_index == 0 and pours_used <= optimal + 1:
		return 2
	if attempt_index == 1 and pours_used <= optimal:
		return 2
	return 1


func _fail_overflow(cup: BeakerView, band_index: int, excess: Fraction) -> void:
	finished = true
	pouring = false
	AudioManager.play_sfx("fail", -3.0)
	var band: Dictionary = cup.bands[band_index]
	var label := str(band.get("label", ""))
	var prefix := "" if label == "" else label + "이 "
	var title := "앗, 넘쳤어요"
	var cause := "%s%s만큼 넘쳤어요. 목표는 %s예요." % [prefix, excess.to_text(), (band.target as Fraction).to_text()]
	Log.event("level_fail", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"reason": "overflow",
		"excess": excess.to_text(),
		"cup": cup.cup_index,
		"band": label,
		"pours": pours_used,
		"challenge_key": challenge_key,
		"bonus": is_bonus,
		"bonus_key": bonus_key,
	})
	_show_fail(title, cause)
	_update_interactive()


func _fail_shortfall() -> void:
	finished = true
	pouring = false
	AudioManager.play_sfx("fail", -3.0)
	var parts: Array[String] = []
	for i in cups.size():
		var cup: BeakerView = cups[i]
		for band in cup.bands:
			var current: Fraction = band.current
			var target: Fraction = band.target
			if current.compare(target) < 0:
				var gap := target.sub(current)
				var color_label := str(band.get("label", ""))
				var prefix := "" if color_label == "" else color_label + "이 "
				parts.append("%s%s만큼 모자라요" % [prefix, gap.to_text()])
	Log.event("level_fail", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"reason": "shortfall",
		"gaps": parts,
		"pours": pours_used,
		"challenge_key": challenge_key,
		"bonus": is_bonus,
		"bonus_key": bonus_key,
	})
	_show_fail("조금 모자라요", " · ".join(parts))
	_update_interactive()


func _show_fail(title: String, cause: String) -> void:
	_fail_title.text = title
	_fail_cause.text = cause
	_fail_layer.visible = true
	_fail_layer.move_to_front()
	AudioManager.play_sfx("page", -8.0)


func _hide_fail() -> void:
	_fail_layer.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		_on_hint_pressed()
		get_viewport().set_input_as_handled()


func _on_hint_pressed() -> void:
	if finished or pouring:
		return
	_idle_time = 0.0
	_finish_tutorial()
	var hints: Array = level.hints
	if hints.is_empty():
		return
	var text := str(hints[clampi(hint_level, 0, hints.size() - 1)])
	if not challenge and not is_bonus and hint_level == 0 and pours_used == 0:
		text = "병을 하나 골라 붓고, 남은 양을 확인해 보세요."
	hint_level += 1
	hint_used = true
	Log.event("hint", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"depth": hint_level,
		"text": text,
		"pours": pours_used,
	})
	_hint_label.text = text
	_hint_panel.visible = true
	AudioManager.play_sfx("page", -6.0)


func _hide_hint() -> void:
	_hint_panel.visible = false


func _show_notice(text: String) -> void:
	_notice_label.text = text
	_notice_label.visible = true
	var t := get_tree().create_timer(2.2)
	t.timeout.connect(func() -> void:
		if is_instance_valid(_notice_label):
			_notice_label.visible = false
	)


func _update_all() -> void:
	_update_cards()
	_update_cup_selection()
	_update_preview()
	_update_hud()
	_update_interactive()


func _update_cards() -> void:
	for i in bottle_cards.size():
		var card := bottle_cards[i]
		card.set_selected(i == selected_bottle)
		card.disabled = bottle_empty[i] or finished or pouring


func _on_cup_select(index: int) -> void:
	if finished or pouring:
		return
	selected_cup = index
	_update_cup_selection()
	_update_preview()
	_update_hud()
	_update_interactive()
	AudioManager.play_sfx("click", -10.0)


func _update_cup_selection() -> void:
	for i in cups.size():
		cups[i].set_selected(i == selected_cup)
		if i < cup_labels.size():
			var selector := cup_labels[i]
			if selector is Button:
				(selector as Button).button_pressed = (i == selected_cup)
			elif selector is Label:
				(selector as Label).add_theme_color_override("font_color", UI.GOLD_DARK if i == selected_cup else UI.PANEL_DARK)


func _update_preview() -> void:
	for cup in cups:
		cup.clear_preview()
	if selected_bottle < 0 or selected_cup < 0 or selected_cup >= cups.size():
		return
	var bottle: Dictionary = bottles_data[selected_bottle]
	var cup: BeakerView = cups[selected_cup]
	var band_index := cup.find_band_index(str(bottle.color_id))
	if band_index >= 0:
		cup.set_preview(band_index, (bottle.amount as Fraction).to_float(), Color(bottle.color, 0.38))


func _update_hud() -> void:
	if _pour_label == null:
		return
	var remaining := int(level.pour_limit) - pours_used
	var text := "붓기 %d번 남음" % remaining
	if remaining <= 0:
		text = "마지막 붓기"
	if relaxed_pour:
		text += "\n느긋한 실험"
	_pour_label.text = text
	if _total_label != null:
		if level.has("total_target"):
			var total := _current_total()
			var target: Fraction = level.total_target
			_total_label.visible = true
			_total_label.text = "두 잔 합계: %s / %s" % [total.to_text(), target.to_text()]
			_total_label.add_theme_color_override("font_color", UI.MINT if total.equals(target) else UI.CREAM)
		else:
			_total_label.visible = false


func _current_total() -> Fraction:
	var total := Fraction.make(0, 1)
	for cup in cups:
		for band in cup.bands:
			total = total.add(band.current)
	return total


func _update_interactive() -> void:
	var active := not finished and not pouring
	if _pour_button != null:
		_pour_button.disabled = not active or selected_bottle < 0 or selected_cup < 0
	if _hint_button != null:
		_hint_button.disabled = finished
	for card in bottle_cards:
		card.disabled = finished or pouring or bottle_empty[card.bottle_index]


func restart() -> void:
	_generation += 1
	attempt_index += 1
	_idle_time = 0.0
	_auto_nudged = false
	_finish_tutorial()
	Log.event("retry", {
		"level": str(level.id),
		"chapter": chapter,
		"attempt": attempt_index,
		"pours": pours_used,
		"hint_level": hint_level,
		"challenge_key": challenge_key,
		"bonus": is_bonus,
		"bonus_key": bonus_key,
	})
	finished = false
	pouring = false
	selected_bottle = -1
	selected_cup = 0 if cups.size() == 1 else -1
	pours_used = 0
	hint_level = 0
	hint_used = false
	_hide_fail()
	_hide_hint()
	_notice_label.visible = false
	for i in cups.size():
		cups[i].setup(cups_data[i], i)
		cups[i].reduced_motion = reduced_motion
	for i in bottle_cards.size():
		bottle_empty[i] = false
		bottle_cards[i].setup(bottles_data[i], i, false)
		bottle_cards[i].set_selected(false)
	_update_all()
	if attempt_index >= 2 and hint_level == 0:
		_show_notice("두 번째 시도예요. 막혔다면 힌트를 눌러 볼까요?")
		_pulse_control(_hint_button, UI.GOLD_LIGHT)
		Log.event("retry_nudge", {
			"level": str(level.id),
			"attempt": attempt_index,
		})
	AudioManager.play_sfx("pick", -8.0)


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


func _round_style(bg: Color, radius: int, border: Color, border_width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.border_width_left = border_width
	s.border_width_top = border_width
	s.border_width_right = border_width
	s.border_width_bottom = border_width
	s.border_color = border
	s.shadow_color = Color(0, 0, 0, 0.12)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 4)
	return s
