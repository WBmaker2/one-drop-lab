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
}


static func _b(amount: Array, color_id: String = MOON, color: String = COLOR_MOON, label: String = "") -> Dictionary:
	return {
		"amount": Fraction.make(int(amount[0]), int(amount[1])),
		"color_id": color_id,
		"color": Color(color),
		"label": label,
	}


static func _band(target: Array, color_id: String = MOON, color: String = COLOR_MOON, label: String = "") -> Dictionary:
	return {
		"target": Fraction.make(int(target[0]), int(target[1])),
		"color_id": color_id,
		"color": Color(color),
		"label": label,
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
