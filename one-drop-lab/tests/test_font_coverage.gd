extends SceneTree

## Checks that the subset Pretendard fonts still cover every character used by
## the game's scripts and project strings. Run after tools/subset_fonts.sh.

func _collect_text(path: String, out: Array[String]) -> void:
	if FileAccess.file_exists(path):
		var text := FileAccess.get_file_as_string(path)
		if not text.is_empty():
			out.append(text)
		return
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file in dir.get_files():
		if file.get_extension() in ["gd", "tscn", "tres", "godot", "cfg"]:
			var text := FileAccess.get_file_as_string(path.path_join(file))
			if not text.is_empty():
				out.append(text)
	for child in dir.get_directories():
		_collect_text(path.path_join(child), out)


func _init() -> void:
	var texts: Array[String] = []
	_collect_text("res://scripts", texts)
	texts.append(FileAccess.get_file_as_string("res://main.gd"))
	texts.append(FileAccess.get_file_as_string("res://project.godot"))
	var fonts: Array[Font] = [
		load("res://art/fonts/Pretendard-Regular.otf") as Font,
		load("res://art/fonts/Pretendard-Bold.otf") as Font,
	]
	for font in fonts:
		assert(font != null, "font failed to load")
		var missing := {}
		for text in texts:
			for i in text.length():
				var code := text.unicode_at(i)
				if code < 0x20 or code == 0x7F:
					continue
				if not font.has_char(code):
					missing[code] = true
		if not missing.is_empty():
			var sample: Array[String] = []
			for code in missing.keys().slice(0, 20):
				sample.append("U+%04X %s" % [int(code), String.chr(int(code))])
			assert(false, "font is missing glyphs: " + ", ".join(sample))
	print("FONT_COVERAGE_OK")
	quit()
