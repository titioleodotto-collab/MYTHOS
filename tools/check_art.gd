extends SceneTree
func _init():
	var t = load("res://assets/cards/egida_di_atena.png")
	print("load result: ", t)
	var t2 = ResourceLoader.load("res://assets/cards/egida_di_atena.png", "Texture2D")
	print("typed load: ", t2)
	quit()
