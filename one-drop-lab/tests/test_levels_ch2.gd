extends SceneTree

func _sum(level: Dictionary, indices: Array, color_id: String = Levels.MOON) -> Fraction:
	var total := Fraction.make(0, 1)
	for index in indices:
		var bottle: Dictionary = level.bottles[int(index)]
		assert(str(bottle.color_id) == color_id, "bottle color mismatch in %s" % level.id)
		total = total.add(bottle.amount)
	return total


func _init() -> void:
	var levels := Levels.chapter_levels(2)
	assert(levels.size() == 3, "chapter 2 should have three levels")
	for level in levels:
		assert(int(level.chapter) == 2, "chapter 2 level missing chapter field")
		assert(int(level.pour_limit) >= int(level.optimal), "pour limit below optimal in %s" % level.id)

	# Level 6: 6/8 = 3/4.
	var l6: Dictionary = levels[0]
	assert((l6.cups[0].bands[0].target as Fraction).equals(Fraction.make(3, 4)))
	assert(_sum(l6, [0, 1]).equals(Fraction.make(3, 4)), "1/2 + 1/4 should equal 6/8")
	assert(_sum(l6, [4, 1, 2]).equals(Fraction.make(3, 4)), "3/8 + 1/4 + 1/8 should equal 6/8")
	assert(_sum(l6, [0, 2, 3]).equals(Fraction.make(3, 4)), "1/2 + 1/8 + 1/8 should equal 6/8")
	assert(2 == int(l6.optimal))

	# Level 7: 0.6 = 3/5.
	var l7: Dictionary = levels[1]
	assert((l7.cups[0].bands[0].target as Fraction).equals(Fraction.make(3, 5)))
	assert(_sum(l7, [0, 1]).equals(Fraction.make(3, 5)), "1/2 + 1/10 should equal 3/5")
	assert(_sum(l7, [2, 3, 4]).equals(Fraction.make(3, 5)), "three 1/5 bottles should equal 3/5")
	assert(2 == int(l7.optimal))

	# Level 8: 5/8 + 3/8 = 1.
	var l8: Dictionary = levels[2]
	assert((l8.cups[0].bands[0].target as Fraction).equals(Fraction.make(5, 8)))
	assert((l8.cups[1].bands[0].target as Fraction).equals(Fraction.make(3, 8)))
	assert(_sum(l8, [0, 2]).equals(Fraction.make(5, 8)), "1/2 + 1/8 should equal 5/8")
	assert(_sum(l8, [1, 4]).equals(Fraction.make(3, 8)), "1/4 + 1/8 should equal 3/8")
	assert(_sum(l8, [1, 3, 2]).equals(Fraction.make(5, 8)), "1/4 + 1/4 + 1/8 should equal 5/8")
	assert((l8.total_target as Fraction).equals(Fraction.make(1, 1)), "the two cups should total one cup")
	assert(4 == int(l8.optimal))

	# Challenge C1: level 7 with a two-pour limit.
	var c1 := Levels.challenge_level("challenge_decimal_two_pours")
	assert(str(c1.id) == "challenge_decimal_two_pours")
	assert(int(c1.pour_limit) == 2)
	assert(int(c1.optimal) == 2)
	assert(_sum(c1, [0, 1]).equals(Fraction.make(3, 5)), "C1 should be solved by 1/2 + 1/10")
	assert(str(c1.challenge_hint if c1.has("challenge_hint") else c1.hints[0]).length() > 0)

	# Challenge C2: one cup in three pours, two valid solutions.
	var c2 := Levels.challenge_level("challenge_one_cup_three_pours")
	assert(str(c2.id) == "challenge_one_cup_three_pours")
	assert(int(c2.pour_limit) == 3)
	assert(int(c2.optimal) == 3)
	assert(_sum(c2, [0, 1, 2]).equals(Fraction.make(1, 1)), "1/2 + 1/3 + 1/6 should equal 1")
	assert(_sum(c2, [0, 3, 4]).equals(Fraction.make(1, 1)), "1/2 + 1/4 + 1/4 should equal 1")
	assert(_sum(c2, [0, 3, 2, 5]).equals(Fraction.make(1, 1)), "the 4-pour solution should also equal 1")

	# The legacy 4-pour challenge now has its own level id and key.
	var c4 := Levels.challenge_level("four_pours")
	assert(str(c4.id) == "four_pours")
	assert(int(c4.pour_limit) == int(c4.optimal))

	assert(Levels.bonus_keys(2).size() == 2, "chapter 2 should have two bonus challenges")
	assert(Levels.challenge_keys(1) == ["four_pours"], "chapter 1 challenge key changed")
	assert(Levels.meta_for_id("level_06").chapter == 2)
	assert(Levels.meta_for_id("challenge_one_cup_three_pours").bonus, "challenge should be marked as bonus")
	print("LEVEL_TESTS_CH2_OK")
	quit()
