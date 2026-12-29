extends SceneTree
func _init():
	for p in ["res://assets/cards/egida_di_atena.png", "res://assets/cards/scudo_di_atena.png"]:
		var t = load(p)
		if t is Texture2D:
			print(p, " OK ", t.get_size())
		else:
			print(p, " FAIL ", t)
	quit()
