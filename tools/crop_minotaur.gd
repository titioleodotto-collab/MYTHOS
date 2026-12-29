extends SceneTree
func _init():
	var path := "res://assets/enemies/minotaur/minotauro_attacco.png"
	var img := Image.load_from_file(path)
	var rect := img.get_used_rect()
	print("attack used: %s of %dx%d" % [rect, img.get_width(), img.get_height()])
	var cropped := img.get_region(rect)
	var err := cropped.save_png(path)
	print("cropped to %dx%d err=%d" % [cropped.get_width(), cropped.get_height(), err])
	quit()
