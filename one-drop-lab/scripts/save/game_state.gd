extends Node

signal state_changed

const SAVE_PATH := "user://one_drop_lab_save.json"
const SAVE_VERSION := 1

var data: Dictionary = {}
var current_level_index: int = 0
var current_attempt: int = 0


func _ready() -> void:
	load_game()


func _default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"stars": {},
		"best_pours": {},
		"cleared": [],
		"seen_guests": [],
		"tutorial_done": false,
		"settings": {
			"music": true,
			"sfx": true,
			"reduced_motion": false,
			"large_text": false,
			"text_scale": 0,
			"relaxed": false,
			"touch_controls": "auto",
		},
	}


func load_game() -> void:
	data = _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	# Merge known keys so old or partial saves still work.
	for key in data.keys():
		if parsed.has(key):
			if key == "settings" and typeof(parsed[key]) == TYPE_DICTIONARY:
				for skey in data.settings.keys():
					if parsed.settings.has(skey):
						data.settings[skey] = parsed.settings[skey]
			else:
				data[key] = parsed[key]


func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	state_changed.emit()


func has_save() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	return not data.get("cleared", []).is_empty()


func reset_progress() -> void:
	var settings: Dictionary = data.get("settings", _default_data().settings.duplicate(true))
	data = _default_data()
	data.settings = settings
	save_game()


func level_id(index: int) -> String:
	var level: Dictionary = Levels.get_level(index)
	return str(level.id)


func is_cleared(index: int) -> bool:
	return str(level_id(index)) in data.get("cleared", [])


func is_unlocked(index: int) -> bool:
	if index <= 0:
		return true
	return is_cleared(index - 1)


func stars_for(index: int) -> int:
	return int(data.get("stars", {}).get(level_id(index), 0))


func best_pours_for(index: int) -> int:
	return int(data.get("best_pours", {}).get(level_id(index), 0))


func tutorial_done() -> bool:
	return bool(data.get("tutorial_done", false))


func set_tutorial_done() -> void:
	data["tutorial_done"] = true
	save_game()


func total_stars() -> int:
	var total := 0
	for i in Levels.count():
		total += stars_for(i)
	return total


func mark_seen(index: int) -> void:
	var id := level_id(index)
	if not id in data.seen_guests:
		data.seen_guests.append(id)
		save_game()


func set_result(index: int, stars: int, pours: int) -> void:
	var id := level_id(index)
	var old_stars := int(data.stars.get(id, 0))
	if stars > old_stars:
		data.stars[id] = stars
	var old_pours := int(data.best_pours.get(id, 0))
	if old_pours == 0 or pours < old_pours:
		data.best_pours[id] = pours
	if not id in data.cleared:
		data.cleared.append(id)
	if not id in data.seen_guests:
		data.seen_guests.append(id)
	save_game()


func next_uncleared_index() -> int:
	for i in Levels.count():
		if not is_cleared(i):
			return i
	return Levels.count() - 1


func text_scale() -> float:
	match int(setting("text_scale", 0)):
		1:
			return 1.12
		2:
			return 1.24
		_:
			return 1.0


func setting(key: String, fallback: Variant = false) -> Variant:
	return data.get("settings", {}).get(key, fallback)


func set_setting(key: String, value: Variant) -> void:
	data.settings[key] = value
	save_game()
