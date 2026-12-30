extends SceneTree
func _init():
	var t: Texture2D = load("res://assets/cards/scudo_di_atena.png")
	var img := t.get_image()
	print("size=", img.get_size(), " center=", img.get_pixel(768,512), " corner=", img.get_pixel(100,100))
	quit()
