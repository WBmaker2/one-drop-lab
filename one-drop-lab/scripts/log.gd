class_name Log
extends RefCounted

## Small access layer for the Evidence autoload.
## Using this avoids a hard global-identifier dependency in scripts that may be
## parsed before the editor has refreshed the autoload list.


static func _evidence() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("Evidence")


static func event(event_name: String, data: Dictionary = {}) -> void:
	var e := _evidence()
	if e != null:
		e.log_event(event_name, data)


static func summary_text() -> String:
	var e := _evidence()
	return e.summary_text() if e != null else "기록을 불러오지 못했어요."


static func recent_text(limit: int = 200) -> String:
	var e := _evidence()
	return e.recent_text(limit) if e != null else ""


static func copy_to_clipboard() -> bool:
	var e := _evidence()
	return bool(e.copy_to_clipboard()) if e != null else false


static func export_to_file() -> Dictionary:
	var e := _evidence()
	if e == null:
		return {"ok": false, "message": "기록을 불러오지 못했어요.", "path": ""}
	return e.export_to_file()


static func copy_summary() -> bool:
	var e := _evidence()
	if e == null:
		return false
	DisplayServer.clipboard_set(e.summary_text())
	return true


static func clear() -> void:
	var e := _evidence()
	if e != null:
		e.clear()
