extends SceneTree

## Chapter unlock and star separation. Everything stays in memory; no save.
## Autoloads are not available in --script tests, so load the save script
## directly and keep it detached from the game's real save file.

func _init() -> void:
	var gs = load("res://scripts/save/game_state.gd").new()
	root.add_child(gs)
	gs.data = gs._default_data()
	assert(not gs.is_chapter_unlocked(2), "chapter 2 must start locked")

	var cleared: Array = []
	for i in Levels.count():
		cleared.append(str(Levels.get_level(i).id))
	gs.data["cleared"] = cleared
	assert(gs.is_chapter_cleared(1), "all chapter 1 levels should clear chapter 1")
	assert(gs.is_chapter_unlocked(2), "chapter 2 should unlock after chapter 1")

	var l6 := str(Levels.get_chapter_level(2, 0).id)
	var l7 := str(Levels.get_chapter_level(2, 1).id)
	var l8 := str(Levels.get_chapter_level(2, 2).id)
	assert(not gs.is_chapter_level_unlocked(2, 1), "level 7 must start locked")

	gs.data["cleared"].append(l6)
	assert(gs.is_chapter_level_unlocked(2, 1), "level 7 unlocks after level 6")
	assert(not gs.is_chapter_level_cleared(2, 2), "level 8 must still be locked")

	gs.data["stars"] = {
		"level_01": 3,
		l6: 3,
		l7: 2,
		l8: 1,
	}
	gs.data["bonus"] = {
		"challenge_decimal_two_pours": {"stars": 3, "cleared": true},
		"challenge_one_cup_three_pours": {"stars": 2, "cleared": true},
	}
	assert(gs.chapter_stars(1) == 3, "chapter 1 stars should stay separate")
	assert(gs.chapter_stars(2) == 6, "chapter 2 campaign stars should be 3 + 2 + 1")
	assert(gs.chapter_bonus_stars(2) == 5, "chapter 2 challenge stars should be 3 + 2")
	assert(gs.chapter_total_stars(2) == 11, "chapter 2 total should include challenges")
	assert(gs.chapter_total_stars(1) == 3, "chapter 1 total should not include chapter 2")
	gs.queue_free()
	print("CHAPTER_STATE_TESTS_OK")
	quit()
