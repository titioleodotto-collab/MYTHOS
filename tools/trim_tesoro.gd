extends SceneTree

func _init() -> void:
	var path := "res://assets/icons/tesoro.png"
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null:
		print("ERR load")
		quit(1)
		return
	var w := img.get_width()
	var h := img.get_height()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	for y in h:
		for x in w:
			var p := img.get_pixel(x, y)
			var is_bg := p.a < 0.05 or (p.r > 0.93 and p.g > 0.93 and p.b > 0.93)
			if not is_bg:
				if x < min_x: min_x = x
				if x > max_x: max_x = x
				if y < min_y: min_y = y
				if y > max_y: max_y = y
	print("bbox: %d,%d - %d,%d  (img %dx%d)" % [min_x, min_y, max_x, max_y, w, h])
	if max_x < 0:
		quit(1)
		return
	var cropped := img.get_region(Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1))
	cropped.save_png(ProjectSettings.globalize_path(path))
	print("saved %dx%d" % [cropped.get_width(), cropped.get_height()])
	quit()
