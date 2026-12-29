extends SceneTree

func _init() -> void:
	var p := "res://assets/characters/atena/atena_portrait.png"
	print("rl_exists=", ResourceLoader.exists(p))
	print("fa_exists=", FileAccess.file_exists(p))
	var t = load(p)
	print("load=", t, " size=", t.get_size() if t else Vector2.ZERO)
	quit()
