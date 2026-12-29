extends SceneTree
func _init():
	var img := Image.load_from_file("res://assets/enemies/minotaur/minotauro.png")
	var rect := img.get_used_rect()
	print("size: %dx%d  used: %s" % [img.get_width(), img.get_height(), rect])
	quit()
