class_name Levels
extends RefCounted

const MOON := "moon"
const GOLD := "gold"
const BLUE := "blue"

const COLOR_MOON := "#F6C445"
const COLOR_GOLD := "#F2B33D"
const COLOR_BLUE := "#5EC8E5"

const GUEST_COLORS := {
	"mongle": "#7EC8E3",
	"chagok": "#8ED081",
	"bupuli": "#F2A6C8",
	"noeul": "#B79CED",
	"byeori": "#F2B05E",
	"iseul": "#A8D8EA",
	"yeoul": "#7ED9C3",
	"gochi": "#C3B1E1",
	"dalrae": "#A8E6CF",
}


static func _b(amount: Array, color_id: String = MOON, color: String = COLOR_MOON, label: String = "") -> Dictionary:
	return {
		"amount": Fraction.make(int(amount[0]), int(amount[1])),
		"color_id": color_id,
		"color": Color(color),
		"label": label,
	}


static func _band(target: Array, color_id: String = MOON, color: String = COLOR_MOON, label: String = "", target_text: String = "", equivalent_text: String = "") -> Dictionary:
	return {
		"target": Fraction.make(int(target[0]), int(target[1])),
		"color_id": color_id,
		"color": Color(color),
		"label": label,
		"target_text": target_text,
		"equivalent_text": equivalent_text,
	}


static func _cup(bands: Array, label: String = "", capacity: Array = [1, 1], tick_den: int = 4) -> Dictionary:
	return {
		"bands": bands,
		"label": label,
		"capacity": Fraction.make(int(capacity[0]), int(capacity[1])),
		"tick_den": tick_den,
	}


static func all() -> Array:
	return [
		{
			"id": "level_01",
			"guest": "몽글",
			"title": "졸린 손님, 몽글",
			"guest_color": Color(GUEST_COLORS["mongle"]),
			"hue_shift": 0.0,
			"request": "축제에서 깨어 있으려면 달빛 즙 3/4컵이 필요해요.",
			"greeting": "하아암... 오늘 밤 축제에 쓸 달빛 즙을 부탁해요.",
			"concept": "등치분수 · 1/2 = 2/4",
			"cups": [_cup([_band([3, 4])], "3/4컵")],
			"bottles": [_b([1, 2]), _b([1, 4]), _b([1, 4]), _b([1, 3])],
			"pour_limit": 3,
			"optimal": 2,
			"success": "딱 맞았어요! 몽글이 눈을 반짝여요.",
			"hints": [
				"병을 하나 골라 비커에 부어 보세요.",
				"1/2은 1/4 두 개와 같아요.",
				"1/2 + 1/4을 노려 보세요.",
			],
		},
		{
			"id": "level_02",
			"guest": "차곡",
			"title": "정리왕, 차곡",
			"guest_color": Color(GUEST_COLORS["chagok"]),
			"hue_shift": -0.22,
			"request": "5/6컵이에요. 1/2과 1/3은 다르게 생겼지만, 같이 부으면 딱 맞아요.",
			"greeting": "안녕! 오늘은 병을 가지런히 정리하고 싶어요.",
			"concept": "통분 · 1/2 + 1/3 = 5/6",
			"cups": [_cup([_band([5, 6])], "5/6컵", [1, 1], 6)],
			"bottles": [_b([1, 2]), _b([1, 3]), _b([1, 6]), _b([1, 4]), _b([1, 4])],
			"pour_limit": 3,
			"optimal": 2,
			"success": "5/6! 차곡이 병을 가지런히 정리했어요.",
			"hints": [
				"1/2과 1/3을 6칸으로 맞춰 볼까요?",
				"1/2은 3/6, 1/3은 2/6이에요.",
				"3/6 + 2/6 = 5/6이에요.",
			],
		},
		{
			"id": "level_03",
			"guest": "부풀이",
			"title": "부풀어 오른 부풀이",
			"guest_color": Color(GUEST_COLORS["bupuli"]),
			"hue_shift": 0.38,
			"request": "1과 1/4컵... 저, 큰 비커가 필요해요.",
			"greeting": "저, 저기... 큰 비커 하나만 빌려 주실 수 있나요?",
			"concept": "대분수 · 5/4 = 1과 1/4",
			"cups": [_cup([_band([5, 4])], "1과 1/4컵", [2, 1], 4)],
			"bottles": [_b([3, 4]), _b([1, 2]), _b([1, 4]), _b([1, 4]), _b([1, 3]), _b([1, 3])],
			"pour_limit": 3,
			"optimal": 2,
			"success": "1과 1/4! 부풀이가 하늘처럼 부풀었어요.",
			"hints": [
				"1과 1/4은 5/4예요.",
				"3/4에 1/2을 더하면 1과 1/4이에요.",
				"큰 병부터 붓고 남은 양을 확인해요.",
			],
		},
		{
			"id": "level_04",
			"guest": "노을",
			"title": "노을의 두 색 영약",
			"guest_color": Color(GUEST_COLORS["noeul"]),
			"hue_shift": 0.20,
			"request": "노을처럼, 3/4은 금빛, 1/4은 파란색이에요.",
			"greeting": "오늘 밤 노을처럼 예쁜 두 색 영약을 만들고 싶어요.",
			"concept": "부분-전체 · 3/4 + 1/4 = 1",
			"cups": [_cup([
				_band([3, 4], GOLD, COLOR_GOLD, "금빛"),
				_band([1, 4], BLUE, COLOR_BLUE, "파란색"),
			], "1컵", [1, 1], 8)],
			"bottles": [
				_b([1, 2], GOLD, COLOR_GOLD, "금빛"),
				_b([1, 4], GOLD, COLOR_GOLD, "금빛"),
				_b([1, 4], GOLD, COLOR_GOLD, "금빛"),
				_b([1, 4], BLUE, COLOR_BLUE, "파란색"),
				_b([1, 8], BLUE, COLOR_BLUE, "파란색"),
				_b([1, 8], BLUE, COLOR_BLUE, "파란색"),
			],
			"pour_limit": 4,
			"optimal": 3,
			"success": "노을빛이 완성됐어요. 노을이 감동했어요.",
			"hints": [
				"금빛 3/4을 먼저 채워 볼까요?",
				"파란 칸은 1/4만큼 비어 있어요.",
				"1/8 두 개면 1/4이에요.",
			],
		},
		{
			"id": "level_05",
			"guest": "별이",
			"title": "축제의 세 잔",
			"guest_color": Color(GUEST_COLORS["byeori"]),
			"hue_shift": -0.47,
			"request": "세 잔 부탁해요. 3/4, 1/2, 1컵. 재료는 한 번뿐이에요.",
			"greeting": "축제의 세 잔을 준비하러 왔어요. 재료는 한 번뿐이에요.",
			"concept": "배분 · 3/4, 1/2, 1컵",
			"cups": [
				_cup([_band([3, 4])], "3/4컵"),
				_cup([_band([1, 2])], "1/2컵"),
				_cup([_band([1, 1])], "1컵"),
			],
			"bottles": [
				_b([1, 1]), _b([1, 2]), _b([1, 2]), _b([1, 2]),
				_b([1, 4]), _b([1, 4]), _b([1, 4]), _b([1, 3]),
			],
			"pour_limit": 5,
			"optimal": 4,
			"success": "세 잔 모두 딱 맞았어요! 축제가 시작돼요.",
			"hints": [
				"가장 큰 잔부터 채우면 남는 병이 보여요.",
				"1잔에는 1컵 병을 쓸 수 있어요.",
				"3/4잔은 1/2 + 1/4로 채워요.",
			],
		},
	]


static func bonus_all() -> Array:
	return [
		{
			"id": "bonus_7_12",
			"guest": "이슬",
			"title": "도전: 이슬의 7/12",
			"short_title": "도전: 7/12",
			"guest_color": Color(GUEST_COLORS["iseul"]),
			"hue_shift": -0.08,
			"request": "7/12컵이 필요해요. 1/3과 1/4, 어떤 병을 고를까요?",
			"greeting": "조용히 문을 연 이슬이 7/12컵을 부탁해요.",
			"concept": "통분 · 1/3 + 1/4 = 7/12",
			"cups": [_cup([_band([7, 12])], "7/12컵", [1, 1], 12)],
			"bottles": [
				_b([1, 3]), _b([1, 4]), _b([1, 6]),
				_b([1, 12]), _b([1, 4]), _b([1, 2]),
			],
			"pour_limit": 3,
			"optimal": 2,
			"success": "7/12! 이슬이 반짝이며 웃었어요.",
			"hints": [
				"분모를 12로 맞춰 볼까요?",
				"1/3은 4/12, 1/4은 3/12예요.",
				"4/12 + 3/12 = 7/12이에요.",
			],
		},
	]


static func bonus_level(key: String) -> Dictionary:
	for level in bonus_all():
		if str(level.id) == key:
			return level
	return {}


static func get_level(index: int) -> Dictionary:
	var levels := all()
	index = clampi(index, 0, levels.size() - 1)
	return levels[index]


static func count() -> int:
	return all().size()


# --- Chapter 2: festival aftermath -----------------------------------------


static func chapter2_all() -> Array:
	return [
		{
			"id": "level_06",
			"chapter": 2,
			"guest": "여울",
			"title": "여울의 6/8컵",
			"guest_color": Color(GUEST_COLORS["yeoul"]),
			"hue_shift": -0.38,
			"request": "6/8컵이에요. 3/4컵과 같은 양이에요.",
			"greeting": "축제가 끝나고 남은 재료로 6/8컵을 만들어 줄래요?",
			"concept": "약분 · 6/8 = 3/4",
			"cups": [
				_cup([_band([3, 4], MOON, COLOR_MOON, "", "6/8", "= 3/4")], "6/8컵", [1, 1], 8),
			],
			"bottles": [
				_b([1, 2]), _b([1, 4]), _b([1, 8]),
				_b([1, 8]), _b([3, 8]), _b([1, 3]),
			],
			"pour_limit": 3,
			"optimal": 2,
			"success": "6/8은 3/4이었네요. 여울이 잔잔하게 웃어요.",
			"hints": [
				"6/8은 3/4과 같은 양이에요.",
				"1/2은 4/8, 1/4은 2/8이에요.",
				"4/8 + 2/8 = 6/8이에요.",
			],
		},
		{
			"id": "level_07",
			"chapter": 2,
			"guest": "고치",
			"title": "고치의 0.6컵",
			"guest_color": Color(GUEST_COLORS["gochi"]),
			"hue_shift": 0.10,
			"request": "0.6컵이에요. 분수로는 3/5컵이에요.",
			"greeting": "축제 뒤 정리에 쓸 영약이 0.6컵 필요해요.",
			"concept": "분수와 소수 · 0.6 = 3/5",
			"cups": [
				_cup([_band([3, 5], MOON, COLOR_MOON, "", "0.6", "= 3/5")], "0.6컵", [1, 1], 10),
			],
			"bottles": [
				_b([1, 2]), _b([1, 10]), _b([1, 5]),
				_b([1, 5]), _b([1, 5]), _b([1, 4]), _b([1, 3]),
			],
			"pour_limit": 3,
			"optimal": 2,
			"success": "0.6은 3/5이었네요. 고치가 병을 가지런히 놓았어요.",
			"hints": [
				"0.6은 6/10, 즉 3/5이에요.",
				"1/2은 5/10이에요.",
				"5/10 + 1/10 = 6/10이에요.",
			],
		},
		{
			"id": "level_08",
			"chapter": 2,
			"guest": "달래",
			"title": "달래의 두 잔, 한 컵",
			"guest_color": Color(GUEST_COLORS["dalrae"]),
			"hue_shift": 0.28,
			"request": "5/8컵과 3/8컵이에요. 두 잔을 합치면 꼭 1컵이어야 해요.",
			"greeting": "축제 마지막 정리예요. 두 잔을 합쳐 1컵을 맞춰 주세요.",
			"concept": "복합 배분 · 5/8 + 3/8 = 1",
			"cups": [
				_cup([_band([5, 8])], "5/8컵", [1, 1], 8),
				_cup([_band([3, 8])], "3/8컵", [1, 1], 8),
			],
			"bottles": [
				_b([1, 2]), _b([1, 4]), _b([1, 8]),
				_b([1, 4]), _b([1, 8]), _b([1, 3]), _b([1, 6]),
			],
			"pour_limit": 5,
			"optimal": 4,
			"total_target": Fraction.make(1, 1),
			"success": "5/8 + 3/8 = 1! 달래가 빈 병을 정리했어요.",
			"hints": [
				"두 잔을 합치면 1컵이에요.",
				"5/8은 1/2 + 1/8로 채울 수 있어요.",
				"3/8은 1/4 + 1/8이에요.",
			],
		},
	]


static func chapter_levels(chapter: int) -> Array:
	if chapter == 2:
		return chapter2_all()
	return all()


static func chapter_count(chapter: int) -> int:
	return chapter_levels(chapter).size()


static func get_chapter_level(chapter: int, index: int) -> Dictionary:
	var levels := chapter_levels(chapter)
	index = clampi(index, 0, levels.size() - 1)
	return levels[index]


static func chapter_max_stars(chapter: int) -> int:
	return chapter_count(chapter) * 3


static func bonus_keys(chapter: int) -> Array:
	if chapter == 1:
		return ["four_pours", "bonus_7_12"]
	if chapter == 2:
		return ["challenge_decimal_two_pours", "challenge_one_cup_three_pours"]
	return []


static func challenge_keys(chapter: int) -> Array:
	if chapter == 1:
		return ["four_pours"]
	if chapter == 2:
		return ["challenge_decimal_two_pours", "challenge_one_cup_three_pours"]
	return []


static func challenge_chapter(key: String) -> int:
	if key == "four_pours":
		return 1
	if key == "challenge_decimal_two_pours" or key == "challenge_one_cup_three_pours":
		return 2
	return 1


static func challenge_level(key: String) -> Dictionary:
	if key == "four_pours":
		var level := get_level(4).duplicate(true)
		level["id"] = key
		level["title"] = "도전: 축제의 세 잔"
		level["short_title"] = "도전: 4붓기"
		level["pour_limit"] = int(level.optimal)
		level["challenge_key"] = key
		level["challenge_chapter"] = 1
		level["hints"] = ["도전 모드예요. 4번 안에 세 잔을 모두 맞춰 보세요."]
		return level
	if key == "challenge_decimal_two_pours":
		var level := get_chapter_level(2, 1).duplicate(true)
		level["id"] = key
		level["title"] = "도전: 0.6 두 붓기"
		level["short_title"] = "도전: 0.6 두 붓기"
		level["concept"] = "도전 · 0.6 = 3/5"
		level["pour_limit"] = 2
		level["challenge_key"] = key
		level["challenge_chapter"] = 2
		level["hints"] = ["도전 모드예요. 0.6컵을 두 번에 맞춰 보세요."]
		return level
	if key == "challenge_one_cup_three_pours":
		return {
			"id": key,
			"chapter": 2,
			"challenge_key": key,
			"challenge_chapter": 2,
			"guest": "별이",
			"title": "도전: 세 번의 한 잔",
			"short_title": "도전: 세 번의 한 잔",
			"guest_color": Color(GUEST_COLORS["byeori"]),
			"hue_shift": -0.47,
			"request": "1컵을 딱 세 번에 나눠 담아 주세요.",
			"greeting": "축제의 마지막 한 잔이에요. 세 번 안에 맞춰 볼까요?",
			"concept": "보수·배분 · 1컵을 세 번에",
			"cups": [_cup([_band([1, 1])], "1컵", [1, 1], 12)],
			"bottles": [
				_b([1, 2]), _b([1, 3]), _b([1, 6]),
				_b([1, 4]), _b([1, 4]), _b([1, 12]),
			],
			"pour_limit": 3,
			"optimal": 3,
			"success": "세 번 만에 1컵! 별이가 박수를 쳐요.",
			"hints": [
				"1컵을 세 번에 나눠 담아요.",
				"1/2 + 1/3 + 1/6 = 1이에요.",
				"1/2 + 1/4 + 1/4도 1컵이에요.",
			],
		}
	return {}


static func level_for_id(id: String) -> Dictionary:
	for level in all():
		if str(level.id) == id:
			return level
	for level in chapter2_all():
		if str(level.id) == id:
			return level
	for level in bonus_all():
		if str(level.id) == id:
			return level
	for key in ["four_pours", "challenge_decimal_two_pours", "challenge_one_cup_three_pours"]:
		var level := challenge_level(key)
		if not level.is_empty() and str(level.id) == id:
			return level
	return {}


static func meta_for_id(id: String) -> Dictionary:
	for level in all():
		if str(level.id) == id:
			return {"guest": str(level.guest), "bonus": false, "chapter": 1}
	for level in chapter2_all():
		if str(level.id) == id:
			return {"guest": str(level.guest), "bonus": false, "chapter": 2}
	for level in bonus_all():
		if str(level.id) == id:
			return {"guest": str(level.guest), "bonus": true, "chapter": 1}
	for key in ["four_pours", "challenge_decimal_two_pours", "challenge_one_cup_three_pours"]:
		var level := challenge_level(key)
		if not level.is_empty() and str(level.id) == id:
			return {"guest": str(level.guest), "bonus": true, "chapter": int(level.get("challenge_chapter", 1))}
	return {"guest": id, "bonus": false, "chapter": 0}
