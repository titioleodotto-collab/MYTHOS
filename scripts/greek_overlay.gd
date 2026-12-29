extends Control

var frame_color := Color("#d4af37"):
	set(value):
		frame_color = value
		queue_redraw()
var frame_width := 2.5

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	var col := frame_color
	var w := frame_width
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r.grow(-2.0), col, false, w)
	var inset := clampf(minf(size.x, size.y) * 0.16, 7.0, 16.0)
	draw_rect(Rect2(Vector2(inset, inset), size - Vector2(inset, inset) * 2.0), col, false, w * 0.6)
	var s := inset * 0.8
	var o := inset * 0.1
	var unit := [
		Vector2(0.95, 0.05), Vector2(0.05, 0.05), Vector2(0.05, 0.95),
		Vector2(0.5, 0.95), Vector2(0.5, 0.4), Vector2(0.22, 0.4),
		Vector2(0.22, 0.72), Vector2(0.85, 0.72)
	]
	for c in 4:
		var pts := PackedVector2Array()
		for u in unit:
			var p := Vector2(o + u.x * s, o + u.y * s)
			match c:
				1: p.x = size.x - p.x
				2: p = Vector2(size.x - p.x, size.y - p.y)
				3: p.y = size.y - p.y
			pts.append(p)
		draw_polyline(pts, col, w, true)
