extends SceneTree

func _init() -> void:
	var dir := DirAccess.open("res://assets/icons")
	if dir == null:
		quit(1)
		return
	for f in dir.get_files():
		if not f.begins_with("node_"):
			continue
		var ext := f.get_extension().to_lower()
		if not ["png", "jpg", "jpeg"].has(ext):
			continue
		var path := "res://assets/icons/" + f
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img == null:
			print("ERR load ", f)
			continue
		var w := img.get_width()
		var h := img.get_height()
		var min_x := w
		var min_y := h
		var max_x := -1
		var max_y := -1
		for y in h:
			for x in w:
				var p := img.get_pixel(x, y)
				var is_bg := p.a < 0.05 or (p.r > 0.93 and p.g > 0.93 and p.b > 0.93) or (p.r < 0.08 and p.g < 0.08 and p.b < 0.08)
				if not is_bg:
					if x < min_x: min_x = x
					if x > max_x: max_x = x
					if y < min_y: min_y = y
					if y > max_y: max_y = y
		if max_x < 0:
			print("EMPTY ", f)
			continue
		var cropped := img.get_region(Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1))
		var out_path := ProjectSettings.globalize_path(path)
		if ext == "png":
			cropped.save_png(out_path)
		else:
			cropped.save_jpg(out_path)
		print("%s: %dx%d -> %dx%d" % [f, w, h, cropped.get_width(), cropped.get_height()])
	quit()
