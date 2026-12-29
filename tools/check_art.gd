extends SceneTree
func _init():
	for p in ["res://assets/cards/egida_di_atena.png", "res://assets/cards/scudo_di_atena.png", "res://assets/cards/lancia_di_atena.png"]:
		print(p, " exists=", ResourceLoader.exists(p))
	quit()
