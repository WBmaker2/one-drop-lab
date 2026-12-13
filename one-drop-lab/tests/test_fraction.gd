extends SceneTree

func _init() -> void:
	var half := Fraction.make(1, 2)
	var third := Fraction.make(1, 3)
	var fifth_sixth := Fraction.make(5, 6)
	assert(half.add(third).equals(fifth_sixth), "1/2 + 1/3 should be 5/6")
	assert(Fraction.make(3, 4).add(Fraction.make(1, 2)).equals(Fraction.make(5, 4)), "3/4 + 1/2 should be 5/4")
	assert(Fraction.make(1, 8).add(Fraction.make(1, 8)).equals(Fraction.make(1, 4)), "1/8 + 1/8 should be 1/4")
	assert(Fraction.make(4, 8).equals(Fraction.make(1, 2)), "4/8 should reduce to 1/2")
	assert(Fraction.make(5, 4).to_text() == "1과 1/4", "5/4 should read 1과 1/4")
	assert(Fraction.make(3, 4).compare(Fraction.make(5, 6)) < 0, "3/4 should be less than 5/6")
	print("FRACTION_TESTS_OK")
	quit()
