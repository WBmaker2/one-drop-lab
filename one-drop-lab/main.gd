extends Control

const TitleScreenScript = preload("res://scripts/screens/title_screen.gd")
const HubScreenScript = preload("res://scripts/screens/hub_screen.gd")
const BenchScreenScript = preload("res://scripts/bench/bench_screen.gd")
const ResultsPanelScript = preload("res://scripts/ui/results_panel.gd")
const PauseMenuScript = preload("res://scripts/ui/pause_menu.gd")
const SettingsPanelScript = preload("res://scripts/ui/settings_panel.gd")
const SimpleModalScript = preload("res://scripts/ui/simple_modal.gd")
const CardAlbumScript = preload("res://scripts/ui/card_album.gd")
const ConfirmModalScript = preload("res://scripts/ui/confirm_modal.gd")
const EndingPanelScript = preload("res://scripts/ui/ending_panel.gd")
const PlaytestPanelScript = preload("res://scripts/ui/playtest_panel.gd")

var screen_host: Control
var overlay_host: Control
var transition: ColorRect
var rotate_overlay: Control

var current_screen: Control
var current_kind := ""
var current_chapter := 1
var current_level := 0
var current_challenge := false
var current_challenge_key := ""
var current_bonus_key := ""
var pause_menu: Control
var settings_panel: Control
var results_panel: Control
var playtest_panel: Control


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_base()
	get_viewport().size_changed.connect(_update_orientation)
	_update_orientation()
	show_title()


func _build_base() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = _gradient(Color("#77B1B7"), Color("#5E969D"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	screen_host = Control.new()
	screen_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen_host)

	overlay_host = Control.new()
	overlay_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay_host)

	transition = ColorRect.new()
	transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition.color = Color(0.05, 0.06, 0.08, 0.0)
	transition.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(transition)

	rotate_overlay = Control.new()
	rotate_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rotate_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	rotate_overlay.visible = false
	add_child(rotate_overlay)
	var rot_bg := ColorRect.new()
	rot_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rot_bg.color = UI.TEAL_DARK
	rotate_overlay.add_child(rot_bg)
	var rot_center := CenterContainer.new()
	rot_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rotate_overlay.add_child(rot_center)
	var rot_box := VBoxContainer.new()
	rot_box.add_theme_constant_override("separation", 12)
	rot_center.add_child(rot_box)
	var icon := UI.label("↻", 72, UI.GOLD, true)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rot_box.add_child(icon)
	var msg := UI.label("가로로 돌려 주세요", 30, UI.CREAM, true)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rot_box.add_child(msg)
	var sub := UI.label("한 방울 연구소는 가로 화면에 맞춰져 있어요.", 18, Color(UI.CREAM, 0.85))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rot_box.add_child(sub)


func _update_orientation() -> void:
	if rotate_overlay == null:
		return
	var s := get_viewport().get_visible_rect().size
	var portrait := s.y > s.x * 1.05
	rotate_overlay.visible = portrait
	if portrait:
		rotate_overlay.move_to_front()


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


func _unlock_audio() -> void:
	AudioManager.play_music()


func _set_screen(new_screen: Control, kind: String) -> void:
	if current_kind == "bench" and kind != "bench":
		var id := ""
		if not current_challenge_key.is_empty():
			id = current_challenge_key
		elif not current_bonus_key.is_empty():
			id = current_bonus_key
		else:
			id = str(Levels.get_chapter_level(current_chapter, current_level).id)
		Log.event("level_abandon", {
			"level": id,
			"chapter": current_chapter,
			"challenge": not current_challenge_key.is_empty(),
			"bonus": not current_bonus_key.is_empty(),
		})
	if current_screen != null and is_instance_valid(current_screen):
		current_screen.queue_free()
	current_screen = new_screen
	current_kind = kind
	screen_host.add_child(new_screen)
	new_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _clear_overlays() -> void:
	get_tree().paused = false
	pause_menu = null
	settings_panel = null
	results_panel = null
	playtest_panel = null
	for child in overlay_host.get_children():
		child.queue_free()


func show_title() -> void:
	UI.text_scale = 1.0
	_clear_overlays()
	var title := TitleScreenScript.new()
	title.start_requested.connect(_on_start_requested)
	title.continue_requested.connect(_on_continue_requested)
	title.settings_requested.connect(_on_settings_requested)
	title.credits_requested.connect(_on_credits_requested)
	title.update_requested.connect(_on_update_requested)
	_set_screen(title, "title")
	current_chapter = 1
	current_challenge = false
	current_challenge_key = ""
	current_bonus_key = ""


func show_hub(chapter: int = 1) -> void:
	if chapter == 2 and not GameState.is_chapter_unlocked(2):
		chapter = 1
	UI.text_scale = GameState.text_scale()
	_unlock_audio()
	_clear_overlays()
	var hub := HubScreenScript.new()
	hub.setup_chapter(chapter)
	hub.guest_requested.connect(_on_guest_requested)
	hub.chapter_requested.connect(show_hub)
	hub.settings_requested.connect(_on_settings_requested)
	hub.album_requested.connect(_on_album_requested)
	hub.title_requested.connect(show_title)
	hub.ending_requested.connect(func(c: int) -> void: show_ending(c))
	_set_screen(hub, "hub")
	current_chapter = chapter
	current_challenge = false
	current_challenge_key = ""
	current_bonus_key = ""


func start_chapter_level(chapter: int, index: int, attempt: int = 0) -> void:
	UI.text_scale = GameState.text_scale()
	current_chapter = chapter
	current_challenge = false
	current_challenge_key = ""
	current_bonus_key = ""
	_unlock_audio()
	_clear_overlays()
	current_level = clampi(index, 0, Levels.chapter_count(chapter) - 1)
	Log.event("level_start", {
		"level": str(Levels.get_chapter_level(chapter, current_level).id),
		"chapter": chapter,
		"attempt": attempt,
	})
	var bench := BenchScreenScript.new()
	bench.setup_chapter(chapter, current_level, attempt)
	bench.level_cleared.connect(_on_level_cleared)
	bench.exit_requested.connect(func() -> void: show_hub(chapter))
	bench.pause_requested.connect(_on_pause_requested)
	_set_screen(bench, "bench")


func start_level(index: int, attempt: int = 0, challenge: bool = false) -> void:
	if challenge:
		start_challenge("four_pours", attempt)
	else:
		start_chapter_level(1, index, attempt)


func start_challenge(key: String, attempt: int = 0) -> void:
	var level := Levels.challenge_level(key)
	if level.is_empty():
		show_ending(Levels.challenge_chapter(key))
		return
	var chapter := Levels.challenge_chapter(key)
	UI.text_scale = GameState.text_scale()
	current_chapter = chapter
	current_challenge = true
	current_challenge_key = key
	current_bonus_key = ""
	current_level = -1
	_unlock_audio()
	_clear_overlays()
	Log.event("challenge_start", {
		"level": str(level.id),
		"chapter": chapter,
		"challenge_key": key,
		"attempt": attempt,
	})
	var bench := BenchScreenScript.new()
	bench.setup_challenge(key, attempt)
	bench.challenge_cleared.connect(_on_challenge_cleared)
	bench.exit_requested.connect(func() -> void: show_hub(chapter))
	bench.pause_requested.connect(_on_pause_requested)
	_set_screen(bench, "bench")


func start_bonus(key: String, attempt: int = 0) -> void:
	UI.text_scale = GameState.text_scale()
	current_chapter = 1
	current_challenge = false
	current_challenge_key = ""
	current_level = -1
	current_bonus_key = key
	_unlock_audio()
	_clear_overlays()
	var level := Levels.bonus_level(key)
	if level.is_empty():
		show_ending(1)
		return
	Log.event("bonus_start", {"level": str(level.id), "attempt": attempt})
	var bench := BenchScreenScript.new()
	bench.setup_bonus(key, attempt)
	bench.bonus_cleared.connect(_on_bonus_cleared)
	bench.exit_requested.connect(func() -> void: show_hub(1))
	bench.pause_requested.connect(_on_pause_requested)
	_set_screen(bench, "bench")


func _on_start_requested() -> void:
	_unlock_audio()
	if GameState.has_save():
		var confirm := ConfirmModalScript.new()
		confirm.setup("새로 시작할까요?", "저장된 별과 손님 카드가 지워져요.\n설정은 그대로 남아요.", "새로 시작")
		confirm.confirmed.connect(func() -> void:
			GameState.reset_progress()
			show_hub(1)
		)
		confirm.cancelled.connect(func() -> void:
			confirm.queue_free()
		)
		overlay_host.add_child(confirm)
		confirm.move_to_front()
	else:
		GameState.reset_progress()
		show_hub(1)


func _on_continue_requested() -> void:
	_unlock_audio()
	show_hub(1)


func _on_guest_requested(chapter: int, index: int) -> void:
	if not GameState.is_chapter_unlocked(chapter):
		return
	if not GameState.is_chapter_level_unlocked(chapter, index):
		return
	start_chapter_level(chapter, index, 0)


func _on_level_cleared(index: int, stars: int, pours: int, attempts: int, perfect: bool) -> void:
	UI.text_scale = GameState.text_scale()
	current_kind = "bench_done"
	var chapter := current_chapter
	GameState.set_chapter_result(chapter, index, stars, pours)
	var results := ResultsPanelScript.new()
	results.setup_chapter(chapter, index, stars, pours, attempts, perfect)
	results.next_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		if index >= Levels.chapter_count(chapter) - 1:
			show_ending(chapter)
		else:
			start_chapter_level(chapter, index + 1, 0)
	)
	results.retry_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		start_chapter_level(chapter, index, 0)
	)
	results.hub_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		show_hub(chapter)
	)
	overlay_host.add_child(results)
	results.move_to_front()
	results_panel = results


func _on_challenge_cleared(key: String, stars: int, pours: int, attempts: int, perfect: bool) -> void:
	UI.text_scale = GameState.text_scale()
	current_kind = "bench_done"
	var chapter := Levels.challenge_chapter(key)
	GameState.set_bonus_result(key, stars, pours)
	var level := Levels.challenge_level(key)
	if level.is_empty():
		show_ending(chapter)
		return
	var results := ResultsPanelScript.new()
	results.setup_challenge(key, chapter, level, stars, pours, attempts, perfect)
	results.next_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		show_ending(chapter)
	)
	results.retry_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		start_challenge(key, 0)
	)
	results.hub_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		show_hub(chapter)
	)
	overlay_host.add_child(results)
	results.move_to_front()
	results_panel = results


func _on_bonus_cleared(key: String, stars: int, pours: int, attempts: int, perfect: bool) -> void:
	UI.text_scale = GameState.text_scale()
	current_kind = "bench_done"
	GameState.set_bonus_result(key, stars, pours)
	var level := Levels.bonus_level(key)
	if level.is_empty():
		show_ending(1)
		return
	var results := ResultsPanelScript.new()
	results.setup_bonus(key, level, stars, pours, attempts, perfect)
	results.next_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		show_ending(1)
	)
	results.retry_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		start_bonus(key, 0)
	)
	results.hub_requested.connect(func() -> void:
		results.queue_free()
		results_panel = null
		show_hub(1)
	)
	overlay_host.add_child(results)
	results.move_to_front()
	results_panel = results


func show_ending(chapter: int = 1) -> void:
	UI.text_scale = GameState.text_scale()
	current_chapter = chapter
	current_challenge = false
	current_challenge_key = ""
	current_bonus_key = ""
	_clear_overlays()
	var ending := EndingPanelScript.new()
	ending.setup_chapter(chapter)
	ending.hub_requested.connect(func() -> void:
		ending.queue_free()
		show_hub(chapter)
	)
	ending.title_requested.connect(func() -> void:
		ending.queue_free()
		show_title()
	)
	ending.challenge_requested.connect(func(key: String) -> void:
		ending.queue_free()
		start_challenge(key)
	)
	ending.bonus_challenge_requested.connect(func(key: String) -> void:
		ending.queue_free()
		start_bonus(key)
	)
	ending.chapter_requested.connect(func(target: int) -> void:
		ending.queue_free()
		show_hub(target)
	)
	overlay_host.add_child(ending)
	ending.move_to_front()


func _on_pause_requested() -> void:
	if current_kind != "bench" or pause_menu != null:
		return
	get_tree().paused = true
	var menu := PauseMenuScript.new()
	menu.resume_requested.connect(func() -> void:
		menu.queue_free()
		pause_menu = null
		get_tree().paused = false
	)
	menu.restart_requested.connect(func() -> void:
		menu.queue_free()
		pause_menu = null
		get_tree().paused = false
		if current_screen != null and current_screen.has_method("restart"):
			current_screen.restart()
	)
	menu.hub_requested.connect(func() -> void:
		menu.queue_free()
		pause_menu = null
		get_tree().paused = false
		show_hub(current_chapter)
	)
	menu.settings_requested.connect(func() -> void:
		_on_settings_requested()
	)
	menu.title_requested.connect(func() -> void:
		menu.queue_free()
		pause_menu = null
		get_tree().paused = false
		show_title()
	)
	overlay_host.add_child(menu)
	menu.move_to_front()
	pause_menu = menu


func _on_settings_requested() -> void:
	if settings_panel != null:
		return
	var panel := SettingsPanelScript.new()
	panel.closed.connect(func() -> void:
		panel.queue_free()
		settings_panel = null
	)
	panel.reset_done.connect(func() -> void:
		show_title()
	)
	panel.playtest_requested.connect(show_playtest)
	panel.text_scale_changed.connect(_on_text_scale_changed)
	overlay_host.add_child(panel)
	panel.move_to_front()
	settings_panel = panel


func _on_text_scale_changed() -> void:
	var kind := current_kind
	var chapter := current_chapter
	var level := current_level
	var bonus := current_bonus_key
	var challenge_key := current_challenge_key
	UI.text_scale = GameState.text_scale()
	_clear_overlays()
	get_tree().paused = false
	if kind == "bench":
		if not bonus.is_empty():
			start_bonus(bonus)
		elif not challenge_key.is_empty():
			start_challenge(challenge_key)
		else:
			start_chapter_level(chapter, level, 0)
	elif kind == "hub":
		show_hub(chapter)
	else:
		show_title()


func _on_album_requested() -> void:
	var album := CardAlbumScript.new()
	album.setup_chapter(current_chapter)
	album.closed.connect(func() -> void:
		album.queue_free()
	)
	overlay_host.add_child(album)
	album.move_to_front()


func show_playtest() -> void:
	if playtest_panel != null:
		return
	var panel := PlaytestPanelScript.new()
	panel.closed.connect(func() -> void:
		panel.queue_free()
		playtest_panel = null
	)
	overlay_host.add_child(panel)
	panel.move_to_front()
	playtest_panel = panel


func _on_credits_requested() -> void:
	var body := "기획과 개발: 한 방울 연구소 팀\n\n"
	body += "에셋: Godot RPG Demo (MIT)\n"
	body += "폰트: Pretendard (SIL OFL 1.1)\n"
	body += "음악과 효과음: 직접 만든 CC0 톤\n"
	body += "엔진: Godot 4.8\n\n"
	body += "이 게임은 분수를 붓고 계량하는 퍼즐입니다.\n"
	body += "학습 효과를 보장하지는 않아요. 즐겁게 플레이해 주세요!"
	var modal := SimpleModalScript.new()
	modal.setup("만든 사람", body, 620, 440)
	modal.closed.connect(func() -> void: modal.queue_free())
	overlay_host.add_child(modal)
	modal.move_to_front()


func _on_update_requested() -> void:
	var body := "2026-12-14 · v0.4 업데이트\n"
	body += "• 2장 '축제 이후'가 열렸어요. 새 손님 3명과 전이 레벨 3개.\n"
	body += "• 6/8, 0.6, 두 잔 합계 같은 새로운 분수 표시를 넣었어요.\n"
	body += "• 2장 도전 2개와 장별 별/기록 분리를 넣었어요.\n"
	body += "• 마당에서 1장과 2장을 오갈 수 있어요.\n\n"
	body += "2026-12-14 · v0.3 업데이트\n"
	body += "• 손님에게 걸어가 대화한 뒤 조제대로 들어가요.\n"
	body += "• 연못과 덤불이 있는 마당, 잠긴 손님 안내를 넣었어요.\n"
	body += "• 느긋한 실험(붓기 1번 추가)과 조작 안내 다시 보기를 넣었어요.\n"
	body += "• 플레이 기록 요약과 기록 파일 저장을 추가했어요.\n"
	body += "• 보너스 도전 '이슬의 7/12'를 추가했어요.\n"
	body += "• 웹 로딩 크기와 첫 화면 시간을 측정했어요.\n\n"
	body += "2026-12-14 · v0.2 업데이트\n"
	body += "• 플레이 기록과 F2 증거 패널을 추가했어요.\n"
	body += "• 첫 병/잔 안내와 8초 힌트 넛지를 넣었어요.\n"
	body += "• 마당을 격자형으로 바꿔 슬라임이 손님에게 걸어가요.\n"
	body += "• 글자 크기 3단계와 도전: 4붓기를 추가했어요.\n"
	body += "• 한국어 로딩 화면과 새 스플래시를 적용했어요.\n\n"
	body += "2026-12-13 · 설계 문서 공개\n"
	body += "• 한 방울 연구소의 세계관과 손님 5명을 설계했어요.\n"
	body += "• 레벨별 분수 수치와 힌트, 별 규칙을 정리했어요.\n"
	body += "• PC 웹과 태블릿 조작, 웹 배포 계획을 세웠어요.\n\n"
	body += "2026-12-13 · 첫 플레이 버전\n"
	body += "• 제목 화면과 연구소 마당을 만들었어요.\n"
	body += "• 5명의 손님과 조제대 퍼즐을 넣었어요.\n"
	body += "• 붓기, 넘침, 모자람, 힌트, 별, 저장을 구현했어요.\n"
	body += "• GitHub Pages에 배포했어요: wbmaker2.github.io/one-drop-lab\n"
	var modal := SimpleModalScript.new()
	modal.setup("업데이트 내역", body, 760, 540)
	modal.closed.connect(func() -> void: modal.queue_free())
	overlay_host.add_child(modal)
	modal.move_to_front()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Log.event("session_end", {})


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		show_playtest()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("ui_cancel"):
		return
	if settings_panel != null:
		settings_panel.queue_free()
		settings_panel = null
		get_viewport().set_input_as_handled()
		return
	if pause_menu != null:
		pause_menu.queue_free()
		pause_menu = null
		get_tree().paused = false
		get_viewport().set_input_as_handled()
		return
	if current_kind == "bench" and results_panel == null:
		_on_pause_requested()
		get_viewport().set_input_as_handled()
