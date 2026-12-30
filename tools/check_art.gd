extends SceneTree
func _init():
	for p in ["res://assets/cards/egida_atena.png", "res://assets/cards/scudo_atena.png"]:
		print(p, " exists=", ResourceLoader.exists(p))
	quit()
