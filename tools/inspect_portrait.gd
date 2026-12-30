extends SceneTree

func _init() -> void:
	var path := "res://assets/characters/atena/atena_portrait.png"
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null:
		print("ERR load")
		quit(1)
		return
	var w := img.get_width()
	var h := img.get_height()
	for p in [Vector2i(10, 10), Vector2i(w - 11, 10), Vector2i(10, h - 11), Vector2i(w - 11, h - 11), Vector2i(w / 2, h / 2), Vector2i(w / 2, int(h * 0.25)), Vector2i(w / 2, int(h * 0.75))]:
		print("px %s = %s" % [p, img.get_pixel(p.x, p.y)])
	quit()
