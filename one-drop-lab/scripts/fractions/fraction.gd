class_name Fraction
extends RefCounted

var num: int
var den: int


func _init(numerator: int, denominator: int = 1) -> void:
	assert(denominator != 0)
	num = numerator
	den = denominator
	_reduce()


func _reduce() -> void:
	if den < 0:
		num = -num
		den = -den
	var g := _gcd(absi(num), den)
	num /= g
	den /= g


static func _gcd(a: int, b: int) -> int:
	while b != 0:
		var t := b
		b = a % b
		a = t
	return maxi(a, 1)


static func make(numerator: int, denominator: int = 1) -> Fraction:
	return Fraction.new(numerator, denominator)


func clone() -> Fraction:
	return Fraction.new(num, den)


func add(other: Fraction) -> Fraction:
	return Fraction.new(num * other.den + other.num * den, den * other.den)


func sub(other: Fraction) -> Fraction:
	return Fraction.new(num * other.den - other.num * den, den * other.den)


func compare(other: Fraction) -> int:
	return signi(num * other.den - other.num * den)


func equals(other: Fraction) -> bool:
	return num == other.num and den == other.den


func is_zero() -> bool:
	return num == 0


func to_float() -> float:
	return float(num) / float(den)


func to_text() -> String:
	if den == 1:
		return str(num)
	if absi(num) > den:
		@warning_ignore("integer_division")
		var whole := int(num / den)
		var rem := absi(num % den)
		return "%d%s %d/%d" % [whole, _gwa(whole), rem, den]
	return "%d/%d" % [num, den]


func _gwa(whole: int) -> String:
	# 1과 1/4, 2와 1/2처럼 읽기 위한 조사.
	var last := absi(whole) % 10
	if last in [0, 1, 3, 6, 7, 8]:
		return "과"
	return "와"


func to_dict() -> Dictionary:
	return {"num": num, "den": den}


static func from_dict(data: Dictionary) -> Fraction:
	return Fraction.new(int(data.get("num", 0)), int(data.get("den", 1)))
