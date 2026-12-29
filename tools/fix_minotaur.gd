extends SceneTree

func _init() -> void:
	var src := "res://assets/enemies/minotauro.jpeg"
	var dst := "res://assets/enemies/minotauro.png"
	var img := Image.load_from_file(src)
	if img == null:
		printerr("FAILED to load ", src)
		quit()
		return
	img.convert(Image.FORMAT_RGBA8)
	img.rotate_90(0)
	var w := img.get_width()
	var h := img.get_height()
	var mask := Image.create(w, h, false, Image.FORMAT_L8)
	mask.fill(Color.BLACK)
	var queue: Array[Vector2i] = []
	var is_white := func(x: int, y: int) -> bool:
		var c := img.get_pixel(x, y)
		return c.r > 0.88 and c.g > 0.88 and c.b > 0.88
	for x in range(w):
		for y in [0, h - 1]:
			if mask.get_pixel(x, y).r < 0.5 and is_white.call(x, y):
				mask.set_pixel(x, y, Color.WHITE)
				queue.append(Vector2i(x, y))
	for y in range(h):
		for x in [0, w - 1]:
			if mask.get_pixel(x, y).r < 0.5 and is_white.call(x, y):
				mask.set_pixel(x, y, Color.WHITE)
				queue.append(Vector2i(x, y))
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: int = p.x + d.x
			var ny: int = p.y + d.y
			if nx < 0 or ny < 0 or nx >= w or ny >= h:
				continue
			if mask.get_pixel(nx, ny).r > 0.5:
				continue
			if not is_white.call(nx, ny):
				continue
			mask.set_pixel(nx, ny, Color.WHITE)
			queue.append(Vector2i(nx, ny))
	for y in range(h):
		for x in range(w):
			if mask.get_pixel(x, y).r > 0.5:
				var c := img.get_pixel(x, y)
				c.a = 0.0
				img.set_pixel(x, y, c)
	var err := img.save_png(dst)
	print("save_png -> ", err, " size ", w, "x", h)
	quit()
