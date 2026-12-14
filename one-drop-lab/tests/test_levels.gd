extends SceneTree

func _sum(level: Dictionary, indices: Array, color_id: String) -> Fraction:
	var total := Fraction.make(0, 1)
	for index in indices:
		var bottle: Dictionary = level.bottles[int(index)]
		assert(str(bottle.color_id) == color_id, "bottle color mismatch in %s" % level.id)
		total = total.add(bottle.amount)
	return total


func _init() -> void:
	var levels := Levels.all()
	assert(levels.size() == 5, "campaign should have five levels")
	var ids := {}
	for level in levels:
		assert(not ids.has(level.id), "duplicate level id")
		ids[level.id] = true
		assert(int(level.pour_limit) >= int(level.optimal), "pour limit below optimal in %s" % level.id)
		for cup in level.cups:
			assert(cup.bands.size() >= 1, "cup without bands in %s" % level.id)
			for band in cup.bands:
				assert((band.target as Fraction).to_float() > 0.0, "non-positive target in %s" % level.id)
				var has_bottle := false
				for bottle in level.bottles:
					if str(bottle.color_id) == str(band.color_id):
						has_bottle = true
						break
				assert(has_bottle, "no bottle matches band color in %s" % level.id)

	# Level 1: 1/2 + 1/4 = 3/4
	assert(_sum(levels[0], [0, 1], Levels.MOON).equals(levels[0].cups[0].bands[0].target))
	assert(2 == int(levels[0].optimal))
	# Level 2: 1/2 + 1/3 = 5/6
	assert(_sum(levels[1], [0, 1], Levels.MOON).equals(levels[1].cups[0].bands[0].target))
	assert(2 == int(levels[1].optimal))
	# Level 3: 3/4 + 1/2 = 1 1/4
	assert(_sum(levels[2], [0, 1], Levels.MOON).equals(levels[2].cups[0].bands[0].target))
	assert(2 == int(levels[2].optimal))
	# Level 4: gold 1/2 + 1/4, blue 1/4
	assert(_sum(levels[3], [0, 1], Levels.GOLD).equals(levels[3].cups[0].bands[0].target))
	assert(_sum(levels[3], [3], Levels.BLUE).equals(levels[3].cups[0].bands[1].target))
	assert(3 == int(levels[3].optimal))
	# Level 5: cup 0 = 1/2 + 1/4, cup 1 = 1/2, cup 2 = 1
	assert(_sum(levels[4], [2, 4], Levels.MOON).equals(levels[4].cups[0].bands[0].target))
	assert(_sum(levels[4], [1], Levels.MOON).equals(levels[4].cups[1].bands[0].target))
	assert(_sum(levels[4], [0], Levels.MOON).equals(levels[4].cups[2].bands[0].target))
	assert(4 == int(levels[4].optimal))

	# Bonus transfer level: 7/12 = 1/3 + 1/4, with a 3-pour alternative.
	var bonuses := Levels.bonus_all()
	assert(bonuses.size() == 1, "bonus should have one level")
	var bonus: Dictionary = bonuses[0]
	assert(int(bonus.pour_limit) >= int(bonus.optimal), "bonus pour limit below optimal")
	assert(2 == int(bonus.optimal))
	assert(_sum(bonus, [0, 1], Levels.MOON).equals(bonus.cups[0].bands[0].target), "1/3 + 1/4 should equal 7/12")
	assert(_sum(bonus, [0, 2, 3], Levels.MOON).equals(bonus.cups[0].bands[0].target), "1/3 + 1/6 + 1/12 should equal 7/12")
	assert(not Levels.bonus_level(str(bonus.id)).is_empty(), "bonus lookup should find the level")
	assert(Levels.bonus_level("missing").is_empty(), "unknown bonus lookup should be empty")
	print("LEVEL_TESTS_OK")
	quit()
