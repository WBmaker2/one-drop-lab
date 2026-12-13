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
	log_event("session_start", {"build": "v0.2"})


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
	var lines: Array[String] = []
	lines.append("세션: %s" % session_id)
	lines.append("기록 파일: %s" % PATH)
	lines.append("이벤트 수: %d" % recent.size())
	lines.append("")
	lines.append("이벤트 요약")
	var keys := counts.keys()
	keys.sort()
	for key in keys:
		lines.append("· %s: %d" % [str(key), int(counts[key])])
	return "\n".join(lines)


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
	log_event("session_start", {"build": "v0.2", "reset": true})
