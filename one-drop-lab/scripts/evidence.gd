extends Node

const PATH := "user://evidence.jsonl"
const MAX_RECENT := 500

var session_id := ""
var recent: Array[String] = []
var counts: Dictionary = {}
var started_at := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	started_at = Time.get_unix_time_from_system()
	session_id = "%d-%d" % [int(started_at), OS.get_process_id()]
	log_event("session_start", {"build": "v0.4"})


func log_event(event: String, data: Dictionary = {}) -> void:
	var entry := {
		"t": snappedf(Time.get_unix_time_from_system(), 0.001),
		"session": session_id,
		"event": event,
	}
	for key in data:
		entry[key] = data[key]
	var line := JSON.stringify(entry)
	recent.append(line)
	if recent.size() > MAX_RECENT:
		recent.pop_front()
	counts[event] = int(counts.get(event, 0)) + 1
	_append_line(line)


func _append_line(line: String) -> void:
	var f := FileAccess.open(PATH, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(line)
	f.close()


func read_all() -> String:
	if not FileAccess.file_exists(PATH):
		return "\n".join(recent)
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return "\n".join(recent)
	var text := f.get_as_text()
	f.close()
	return text


func recent_text(limit: int = 200) -> String:
	var start := maxi(0, recent.size() - limit)
	var lines: Array[String] = []
	for i in range(start, recent.size()):
		lines.append(recent[i])
	return "\n".join(lines)


func summary_text() -> String:
	var events := _parsed_recent()
	var lines: Array[String] = []
	lines.append("세션: %s" % session_id)
	lines.append("기록 파일: %s" % PATH)
	lines.append("이벤트 수: %d" % recent.size())
	lines.append("")
	var level_stats := _level_stats(events)
	if level_stats.is_empty():
		lines.append("레벨 기록: 아직 없어요.")
	else:
		lines.append("레벨별 요약")
		for id in _ordered_level_ids(level_stats):
			lines.append(_format_level(id, level_stats[id]))
	var hub := _hub_stats(events)
	if int(hub.enters) > 0 or int(hub.taps) > 0:
		lines.append("")
		lines.append("마당")
		lines.append("· 입장 %d · 손님 탭 %d · 잠김 탭 %d · 자동 이동 %d · 대화 %d · 조제대 %d" % [
			int(hub.enters), int(hub.taps), int(hub.locked), int(hub.walks), int(hub.dialogues), int(hub.benches),
		])
	var nudges := _nudge_stats(events)
	if int(nudges.total) > 0:
		lines.append("")
		lines.append("안내")
		lines.append("· 온보딩 시작 %d · 완료 %d · 힌트 넛지 %d · 재시도 넛지 %d · 느긋한 실험 %d" % [
			int(nudges.tutorial_start), int(nudges.tutorial_done),
			int(nudges.hint_nudge), int(nudges.retry_nudge), int(nudges.lenient),
		])
	lines.append("")
	lines.append("이벤트 요약")
	var keys := counts.keys()
	keys.sort()
	for key in keys:
		lines.append("· %s: %d" % [str(key), int(counts[key])])
	return "\n".join(lines)


func _parsed_recent() -> Array:
	var out: Array = []
	for line in recent:
		var parsed = JSON.parse_string(line)
		if typeof(parsed) == TYPE_DICTIONARY:
			out.append(parsed)
	return out


func _level_stats(events: Array) -> Dictionary:
	var stats := {}
	for event in events:
		var id := str(event.get("level", ""))
		if id == "":
			continue
		if not stats.has(id):
			stats[id] = {
				"first_decision": -1.0,
				"first_pour": -1.0,
				"pours": 0,
				"hints": 0,
				"hint_depth": 0,
				"retries": 0,
				"fails": 0,
				"clears": 0,
				"stars": 0,
			}
		var s: Dictionary = stats[id]
		var kind := str(event.get("event", ""))
		if kind == "first_decision" or kind == "first_pour":
			var sec := float(event.get("seconds", -1.0))
			if sec >= 0.0:
				if kind == "first_decision":
					if float(s.first_decision) < 0.0:
						s.first_decision = sec
				elif float(s.first_pour) < 0.0:
					s.first_pour = sec
		elif kind == "pour":
			s.pours = int(s.pours) + 1
		elif kind == "hint":
			s.hints = int(s.hints) + 1
			s.hint_depth = maxi(int(s.hint_depth), int(event.get("depth", 0)))
		elif kind == "retry":
			s.retries = int(s.retries) + 1
		elif kind == "level_fail":
			s.fails = int(s.fails) + 1
		elif kind == "level_clear":
			s.clears = int(s.clears) + 1
			s.stars = maxi(int(s.stars), int(event.get("stars", 0)))
	return stats


func _ordered_level_ids(stats: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for level in Levels.all():
		var id := str(level.id)
		if stats.has(id):
			ids.append(id)
	for key in Levels.bonus_keys(1):
		var id := str(key)
		if stats.has(id):
			ids.append(id)
	for level in Levels.chapter_levels(2):
		var id := str(level.id)
		if stats.has(id):
			ids.append(id)
	for key in Levels.bonus_keys(2):
		var id := str(key)
		if stats.has(id):
			ids.append(id)
	for raw_id in stats.keys():
		var id := str(raw_id)
		if not id in ids:
			ids.append(id)
	return ids


func _format_level(id: String, s: Dictionary) -> String:
	var meta := _level_meta(id)
	var name := str(meta.guest)
	var prefix := ""
	if int(meta.get("chapter", 1)) == 2:
		prefix = "2장 "
	if bool(meta.bonus):
		prefix += "보너스 "
	name = prefix + name
	var first_decision := "-"
	if float(s.first_decision) >= 0.0:
		first_decision = "%.1f초" % float(s.first_decision)
	var first_pour := "-"
	if float(s.first_pour) >= 0.0:
		first_pour = "%.1f초" % float(s.first_pour)
	var clear := "미클리어"
	if int(s.clears) > 0:
		var stars := clampi(int(s.stars), 0, 3)
		clear = "클리어 " + "★".repeat(stars) + "☆".repeat(3 - stars)
	return "· %s: 첫 병 %s · 첫 붓기 %s · 붓기 %d · 힌트 %d(최대 %d단계) · 재시도 %d · 실패 %d · %s" % [
		name, first_decision, first_pour, int(s.pours), int(s.hints),
		int(s.hint_depth), int(s.retries), int(s.fails), clear,
	]


func _level_meta(id: String) -> Dictionary:
	return Levels.meta_for_id(id)


func _hub_stats(events: Array) -> Dictionary:
	var hub := {"enters": 0, "taps": 0, "locked": 0, "walks": 0, "dialogues": 0, "benches": 0}
	for event in events:
		var kind := str(event.get("event", ""))
		if kind == "hub_enter":
			hub.enters = int(hub.enters) + 1
		elif kind == "guest_tapped":
			hub.taps = int(hub.taps) + 1
			if bool(event.get("locked", false)):
				hub.locked = int(hub.locked) + 1
		elif kind == "guest_approach":
			if str(event.get("mode", "")) == "walk":
				hub.walks = int(hub.walks) + 1
		elif kind == "dialogue_open":
			hub.dialogues = int(hub.dialogues) + 1
		elif kind == "bench_enter":
			hub.benches = int(hub.benches) + 1
	return hub


func _nudge_stats(events: Array) -> Dictionary:
	var nudges := {
		"total": 0,
		"tutorial_start": 0,
		"tutorial_done": 0,
		"hint_nudge": 0,
		"retry_nudge": 0,
		"lenient": 0,
	}
	for event in events:
		var kind := str(event.get("event", ""))
		if kind == "tutorial_start" or kind == "tutorial_done" or kind == "hint_nudge" or kind == "retry_nudge" or kind == "lenient_pour_added":
			nudges.total = int(nudges.total) + 1
		if kind == "tutorial_start":
			nudges.tutorial_start = int(nudges.tutorial_start) + 1
		elif kind == "tutorial_done":
			nudges.tutorial_done = int(nudges.tutorial_done) + 1
		elif kind == "hint_nudge":
			nudges.hint_nudge = int(nudges.hint_nudge) + 1
		elif kind == "retry_nudge":
			nudges.retry_nudge = int(nudges.retry_nudge) + 1
		elif kind == "lenient_pour_added":
			nudges.lenient = int(nudges.lenient) + 1
	return nudges


func export_to_file() -> Dictionary:
	var text := read_all()
	if text.strip_edges().is_empty():
		text = "\n".join(recent)
	var stamp := Time.get_datetime_string_from_system()
	stamp = stamp.replace(":", "").replace("-", "").replace("T", "_").replace(" ", "_")
	var filename := "one_drop_lab_evidence_%s.jsonl" % stamp
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var js := "(function(){const text=%s;const blob=new Blob([text],{type:'application/jsonl'});const url=URL.createObjectURL(blob);const a=document.createElement('a');a.href=url;a.download=%s;document.body.appendChild(a);a.click();a.remove();setTimeout(function(){URL.revokeObjectURL(url);},1500);})();" % [
			JSON.stringify(text), JSON.stringify(filename),
		]
		var bridge := Engine.get_singleton("JavaScriptBridge")
		bridge.call("eval", js, true)
		return {"ok": true, "message": "기록 파일을 내려받았어요.", "path": filename}
	var path := "user://" + filename
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "message": "기록 파일을 저장하지 못했어요.", "path": ""}
	f.store_string(text)
	f.close()
	return {"ok": true, "message": "저장했어요: %s" % ProjectSettings.globalize_path(path), "path": path}


func copy_to_clipboard() -> bool:
	if DisplayServer.has_method("clipboard_set"):
		DisplayServer.clipboard_set(read_all())
		return true
	return false


func clear() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("")
		f.close()
	recent.clear()
	counts.clear()
	started_at = Time.get_unix_time_from_system()
	session_id = "%d-%d" % [int(started_at), OS.get_process_id()]
	log_event("session_start", {"build": "v0.4", "reset": true})
