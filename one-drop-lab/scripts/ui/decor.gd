extends Control

var variant := "title"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	var s := size
	if variant == "title":
		# Moon.
		draw_circle(Vector2(s.x * 0.82, s.y * 0.20), minf(s.x, s.y) * 0.115, Color(UI.GOLD, 0.95))
		draw_circle(Vector2(s.x * 0.79, s.y * 0.17), minf(s.x, s.y) * 0.035, Color(1, 1, 1, 0.22))
		# Stars.
		var stars := [
			Vector2(0.12, 0.18), Vector2(0.22, 0.10), Vector2(0.38, 0.20),
			Vector2(0.55, 0.09), Vector2(0.70, 0.28), Vector2(0.90, 0.42),
			Vector2(0.08, 0.55), Vector2(0.94, 0.68), Vector2(0.30, 0.72),
		]
		for i in stars.size():
			var p: Vector2 = stars[i] * s
			var r := 2.0 + float(i % 3)
			draw_circle(p, r, Color(UI.CREAM, 0.7))
			if i % 4 == 0:
				draw_line(p - Vector2(7, 0), p + Vector2(7, 0), Color(UI.CREAM, 0.7), 1.5)
				draw_line(p - Vector2(0, 7), p + Vector2(0, 7), Color(UI.CREAM, 0.7), 1.5)
		# Bubbles.
		draw_circle(Vector2(s.x * 0.08, s.y * 0.80), 34, Color(UI.CREAM, 0.10))
		draw_circle(Vector2(s.x * 0.13, s.y * 0.72), 14, Color(UI.CREAM, 0.13))
		draw_circle(Vector2(s.x * 0.88, s.y * 0.82), 48, Color(UI.CREAM, 0.08))
	elif variant == "hub":
		# Soft clouds / distant bubbles.
		draw_circle(Vector2(s.x * 0.10, s.y * 0.16), 46, Color(UI.CREAM, 0.10))
		draw_circle(Vector2(s.x * 0.17, s.y * 0.13), 30, Color(UI.CREAM, 0.10))
		draw_circle(Vector2(s.x * 0.82, s.y * 0.13), 38, Color(UI.CREAM, 0.09))
		draw_circle(Vector2(s.x * 0.90, s.y * 0.18), 52, Color(UI.CREAM, 0.07))
