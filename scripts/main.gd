extends Control

const FONT_CINZEL := preload("res://assets/fonts/Cinzel.ttf")
const SAVE_PATH := "user://mythos_save.cfg"
const TEX_MENU_BG := preload("res://assets/backgrounds/menu.svg")
const TEX_BACKGROUND := preload("res://assets/backgrounds/tempio_dimenticato.svg")
const TEX_ENEMY := preload("res://assets/enemies/guardiano_tempio.svg")
const TEX_SHIELD := preload("res://assets/icons/shield.svg")
const GOD_ART := {
	"Zeus": preload("res://assets/characters/zeus/zeus.svg"),
	"Poseidone": preload("res://assets/characters/poseidone/poseidone.svg"),
	"Atena": preload("res://assets/characters/atena/atena.svg"),
	"Ade": preload("res://assets/characters/ade/ade.svg")
}
const GOD_ART_FULL := {
	"Zeus": preload("res://assets/characters/zeus/zeus_full.png"),
	"Poseidone": preload("res://assets/characters/poseidone/poseidone_full.svg"),
	"Atena": preload("res://assets/characters/atena/atena_full.svg"),
	"Ade": preload("res://assets/characters/ade/ade_full.svg")
}
const CARD_KIND_ICONS := {
	"attack": preload("res://assets/icons/sword.svg"),
	"block": preload("res://assets/icons/shield.svg"),
	"heal": preload("res://assets/icons/heal.svg")
}
const CARD_ART_DIR := "res://assets/cards/"
const CARD_SIZE := Vector2(155, 235)
const CARD_ART_HEIGHT := 96.0
const CARD_ART_WIDTH := 143.0
const TEX_ENERGY_ICON := preload("res://assets/icons/energy.svg")
const TEX_MEANDER := preload("res://assets/icons/meander.svg")
const HAND_OVERLAP := 16
const HAND_RAISE := 125.0

const CARD_KIND_MAP := {"attack": "attack", "block": "skill", "heal": "power"}
const CARD_THEMES := {
	"attack": {"outer": Color("#7a271a"), "border": Color("#c2a878"), "banner": Color("#5e1d14"), "text_bg": Color("#f3ebd8"), "text": Color("#291e1a"), "badge_bg": Color("#7a271a"), "badge_text": Color("#fde68a"), "energy": Color("#b91c1c"), "ring": Color("#fcd34d"), "label": "ATTACCO"},
	"skill": {"outer": Color("#1d4e6e"), "border": Color("#b8c0c8"), "banner": Color("#153952"), "text_bg": Color("#eef3f7"), "text": Color("#132635"), "badge_bg": Color("#1d4e6e"), "badge_text": Color("#e0f2fe"), "energy": Color("#0369a1"), "ring": Color("#fcd34d"), "label": "ABILITÀ"},
	"power": {"outer": Color("#78500a"), "border": Color("#d4af37"), "banner": Color("#573905"), "text_bg": Color("#faf3e0"), "text": Color("#2e1f05"), "badge_bg": Color("#78500a"), "badge_text": Color("#fef08a"), "energy": Color("#b45309"), "ring": Color("#fef08a"), "label": "POTERE"}
}

const GODS := {
	"Zeus": {
		"subtitle": "Signore del fulmine",
		"color": Color("#e8b84d"),
		"hp":  70,
		"passive": "La prima carta d'attacco di ogni turno infligge 2 danni extra."
	},
	"Poseidone": {
		"subtitle": "Signore dei mari",
		"color": Color("#4aa9c8"),
		"hp":  70,
		"passive": "La prima carta difensiva di ogni turno dà 3 scudi extra."
	},
	"Atena": {
		"subtitle": "Dea della saggezza e della guerra strategica",
		"color": Color("#a7c58b"),
		"hp": 70,
		"passive": "La prima carta d'attacco di ogni turno fornisce anche 3 scudi."
	},
	"Ade": {
		"subtitle": "Re degli Inferi",
		"color": Color("#a77bd5"),
		"hp":  70,
		"passive": "La prima volta che giochi una carta per turno, recuperi 1 vita."
	}
}

var selected_god := ""
var player_hp := 70
var player_max_hp := 70
var player_block := 0
var energy := 3
var enemy_hp := 55
var enemy_max_hp := 55
var enemy_block := 0
var turn_number := 1
var hand: Array[Dictionary] = []
var log_lines: Array[String] = []
var god_passive_used := false
var battle_finished := false
var battle_busy := false
var battle_ui_ready := false
var root: VBoxContainer
var status_label: Label
var enemy_label: Label
var intent_label: Label
var player_hp_label: Label
var player_block_label: Label
var hand_container: Control
var end_turn_button: Button
var player_art_wrap: Control
var enemy_art_wrap: Control
var player_mover: Control
var enemy_mover: Control
var player_shield: TextureRect

const CARD_POOL := [
	{"id": "colpo_divino", "name": "Colpo divino", "cost": 1, "kind": "attack", "value": 8, "description": "Infligge 8 danni."},
	{"id": "fendente_celeste", "name": "Fendente celeste", "cost": 2, "kind": "attack", "value": 15, "description": "Infligge 15 danni."},
	{"id": "guardia", "name": "Guardia", "cost": 1, "kind": "block", "value": 7, "description": "Ottieni 7 scudi."},
	{"id": "muro_sacro", "name": "Muro sacro", "cost": 2, "kind": "block", "value": 14, "description": "Ottieni 14 scudi."},
	{"id": "ambrosia", "name": "Ambrosia", "cost": 1, "kind": "heal", "value": 6, "description": "Recuperi 6 vita."}
]

var discovered_cards := {}
var has_run_save := false

func _ready() -> void:
	_load_progress()
	_show_menu()

func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	for card_id in cfg.get_value("progress", "cards", []):
		discovered_cards[card_id] = true
	has_run_save = cfg.has_section("run")

func _clear_screen() -> void:
	for child in get_children():
		child.queue_free()

func _make_label(text_value: String, size: int = 20, color: Color = Color("#f4e9d2")) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_override("font", FONT_CINZEL)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

func _make_button(text_value: String, callback: Callable, min_size := Vector2(210, 62)) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = min_size
	button.add_theme_font_override("font", FONT_CINZEL)
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_stylebox_override("normal", _menu_button_stylebox(false))
	button.add_theme_stylebox_override("hover", _menu_button_stylebox(true))
	button.add_theme_stylebox_override("pressed", _menu_button_stylebox(true, true))
	button.add_theme_stylebox_override("disabled", _menu_button_stylebox(false, false, true))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.pressed.connect(callback)
	return button

func _menu_button_stylebox(hover := false, pressed := false, disabled := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if disabled:
		sb.bg_color = Color("#232030")
		sb.border_color = Color("#4a4458")
	else:
		sb.bg_color = Color("#3a3250") if (hover or pressed) else Color("#2a2438")
		sb.border_color = Color("#f0c66b") if (hover or pressed) else Color("#d4af37")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func _build_base(title_text: String, title_size := 42, margin := 28, bg_texture := TEX_BACKGROUND, bg_path := "") -> VBoxContainer:
	_clear_screen()
	var bg := TextureRect.new()
	if bg_path != "" and ResourceLoader.exists(bg_path):
		bg.texture = load(bg_path)
	else:
		bg.texture = bg_texture
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var margin_box := MarginContainer.new()
	margin_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin_box.add_theme_constant_override("margin_left", margin)
	margin_box.add_theme_constant_override("margin_right", margin)
	margin_box.add_theme_constant_override("margin_top", 16)
	margin_box.add_theme_constant_override("margin_bottom", 16)
	add_child(margin_box)
	root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	margin_box.add_child(root)
	if title_text != "":
		var title := _make_label(title_text, title_size, Color("#f0c66b"))
		root.add_child(title)
	return root

func _make_art(texture: Texture2D, size: Vector2) -> Array:
	var wrap := Control.new()
	wrap.custom_minimum_size = size
	wrap.size = size
	wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var mover := Control.new()
	mover.size = size
	var rect := TextureRect.new()
	rect.texture = texture
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mover.add_child(rect)
	wrap.add_child(mover)
	return [wrap, mover]

func _show_menu() -> void:
	var box := _build_base("M Y T H O S", 52, 28, TEX_MENU_BG)
	box.add_child(_make_label("Un viaggio tra gli dei e i mostri dell'antica Grecia.", 20, Color("#cbb9e8")))
	var ornament := TextureRect.new()
	ornament.texture = TEX_MEANDER
	ornament.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ornament.stretch_mode = TextureRect.STRETCH_TILE
	ornament.custom_minimum_size = Vector2(320, 12)
	ornament.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ornament.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(ornament)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)
	box.add_child(col)
	col.add_child(_make_button("Inizia partita", _show_god_selection, Vector2(340, 62)))
	var continue_button := _make_button("Continua partita", _continue_run, Vector2(340, 62))
	continue_button.disabled = not has_run_save
	col.add_child(continue_button)
	col.add_child(_make_button("Abbandona gioco", func(): get_tree().quit(), Vector2(340, 62)))
	box.add_child(_make_label("Carte scoperte", 20, Color("#f0c66b")))
	var card_scroll := ScrollContainer.new()
	card_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	box.add_child(card_scroll)
	var card_list := VBoxContainer.new()
	card_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_list.add_theme_constant_override("separation", 8)
	card_scroll.add_child(card_list)
	if discovered_cards.is_empty():
		card_list.add_child(_make_label("Nessuna carta scoperta — giocane una partita.", 16, Color("#b9adc9")))
	else:
		for card in CARD_POOL:
			if discovered_cards.has(card.id):
				_add_card_row(card_list, card)
	box.add_child(_make_label("Le carte si scoprono giocando.", 14, Color("#81758e")))

func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "cards", discovered_cards.keys())
	cfg.save(SAVE_PATH)

func _save_run() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var hand_data: Array = []
	for card in hand:
		hand_data.append(card)
	cfg.set_value("run", "god", selected_god)
	cfg.set_value("run", "player_hp", player_hp)
	cfg.set_value("run", "player_max_hp", player_max_hp)
	cfg.set_value("run", "player_block", player_block)
	cfg.set_value("run", "enemy_hp", enemy_hp)
	cfg.set_value("run", "enemy_block", enemy_block)
	cfg.set_value("run", "energy", energy)
	cfg.set_value("run", "turn", turn_number)
	cfg.set_value("run", "hand", hand_data)
	cfg.set_value("run", "passive_used", god_passive_used)
	cfg.save(SAVE_PATH)
	has_run_save = true

func _clear_run() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	if cfg.has_section("run"):
		cfg.erase_section("run")
		cfg.save(SAVE_PATH)
	has_run_save = false

func _continue_run() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK or not cfg.has_section("run"):
		return
	selected_god = cfg.get_value("run", "god", "")
	player_hp = cfg.get_value("run", "player_hp", 70)
	player_max_hp = cfg.get_value("run", "player_max_hp", 70)
	player_block = cfg.get_value("run", "player_block", 0)
	enemy_hp = cfg.get_value("run", "enemy_hp", 55)
	enemy_block = cfg.get_value("run", "enemy_block", 0)
	energy = cfg.get_value("run", "energy", 3)
	turn_number = cfg.get_value("run", "turn", 1)
	god_passive_used = cfg.get_value("run", "passive_used", false)
	hand.clear()
	for card in cfg.get_value("run", "hand", []):
		hand.append(card)
	log_lines.clear()
	battle_finished = false
	battle_busy = false
	battle_ui_ready = false
	_add_log("La battaglia riprende da dove l'avevi lasciata.")
	_show_battle()

func _show_card_list() -> void:
	var box := _build_base("ELENCO CARTE", 36)
	if discovered_cards.is_empty():
		box.add_child(_make_label("Nessuna carta scoperta. Inizia una partita per rivelarle.", 20, Color("#b9adc9")))
	else:
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		box.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 10)
		scroll.add_child(list)
		for card in CARD_POOL:
			if discovered_cards.has(card.id):
				_add_card_row(list, card)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(_make_button("Indietro", _show_menu, Vector2(240, 54)))

func _add_card_row(list: VBoxContainer, card: Dictionary) -> void:
	var theme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
	var panel := PanelContainer.new()
	var row_sb := StyleBoxFlat.new()
	row_sb.bg_color = Color("#241d38")
	row_sb.border_color = theme.border
	row_sb.set_border_width_all(1)
	row_sb.set_corner_radius_all(10)
	row_sb.content_margin_left = 14
	row_sb.content_margin_right = 14
	row_sb.content_margin_top = 10
	row_sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", row_sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)
	var kind_icon := TextureRect.new()
	kind_icon.texture = CARD_KIND_ICONS.get(card.kind)
	kind_icon.custom_minimum_size = Vector2(44, 44)
	kind_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kind_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kind_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(kind_icon)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	row.add_child(info)
	var card_name := _make_label(card.name, 19, Color("#fef3c7"))
	card_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.add_child(card_name)
	var desc_label := _make_label(card.description, 14, Color("#cfc4e4"))
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc_label)
	var meta := HBoxContainer.new()
	meta.add_theme_constant_override("separation", 16)
	info.add_child(meta)
	meta.add_child(_make_label(theme.label, 13, theme.badge_text))
	meta.add_child(_make_label("Costo: %d" % int(card.cost), 13, Color("#fcd34d")))
	list.add_child(panel)

func _show_god_selection() -> void:
	var box := _build_base("SCEGLI LA TUA DIVINITÀ", 40)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	box.add_child(row)
	for god_name in GODS.keys():
		var data: Dictionary = GODS[god_name]
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(250, 320)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#241d38")
		sb.border_color = data.color
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		panel.add_theme_stylebox_override("panel", sb)
		var content := VBoxContainer.new()
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 12)
		panel.add_child(content)
		var portrait := TextureRect.new()
		portrait.texture = GOD_ART[god_name]
		portrait.custom_minimum_size = Vector2(120, 120)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(portrait)
		content.add_child(_make_label(god_name, 30, data.color))
		content.add_child(_make_label(data.subtitle, 15, Color("#b9adc9")))
		content.add_child(_make_button("Vedi scheda", _show_god_detail.bind(god_name), Vector2(170, 48)))
		row.add_child(panel)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(_make_button("Indietro", _show_menu, Vector2(240, 50)))

func _show_god_detail(god_name: String) -> void:
	var data: Dictionary = GODS[god_name]
	var god_dir := "res://assets/characters/%s/" % god_name.to_snake_case()
	var god_bg_path := ""
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var candidate: String = god_dir + god_name.to_snake_case() + "_bg." + ext
		if ResourceLoader.exists(candidate):
			god_bg_path = candidate
			break
	var box := _build_base("", 42, 28, TEX_BACKGROUND, god_bg_path)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(center)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 44)
	center.add_child(row)
	var sprite_panel := PanelContainer.new()
	sprite_panel.custom_minimum_size = Vector2(400, 540)
	var sprite_sb := StyleBoxFlat.new()
	sprite_sb.bg_color = Color("#171330")
	sprite_sb.border_color = data.color
	sprite_sb.set_border_width_all(3)
	sprite_sb.set_corner_radius_all(16)
	sprite_panel.add_theme_stylebox_override("panel", sprite_sb)
	var sprite_margin := MarginContainer.new()
	sprite_margin.add_theme_constant_override("margin_left", 24)
	sprite_margin.add_theme_constant_override("margin_right", 24)
	sprite_margin.add_theme_constant_override("margin_top", 24)
	sprite_margin.add_theme_constant_override("margin_bottom", 24)
	sprite_panel.add_child(sprite_margin)
	var sprite := TextureRect.new()
	sprite.texture = GOD_ART_FULL[god_name]
	sprite.custom_minimum_size = Vector2(0, 460)
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite_margin.add_child(sprite)
	row.add_child(sprite_panel)
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(460, 0)
	info.add_theme_constant_override("separation", 12)
	row.add_child(info)
	info.add_child(_make_label(god_name, 46, data.color))
	info.add_child(_make_label(data.subtitle, 20, Color("#cbb9e8")))
	var passive_panel := PanelContainer.new()
	var passive_sb := StyleBoxFlat.new()
	passive_sb.bg_color = Color("#241d38")
	passive_sb.border_color = data.color
	passive_sb.set_border_width_all(1)
	passive_sb.set_corner_radius_all(10)
	passive_sb.content_margin_left = 14
	passive_sb.content_margin_right = 14
	passive_sb.content_margin_top = 10
	passive_sb.content_margin_bottom = 10
	passive_panel.add_theme_stylebox_override("panel", passive_sb)
	var passive_label := _make_label("Passiva: " + data.passive, 16, Color("#f4e9d2"))
	passive_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	passive_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	passive_panel.add_child(passive_label)
	info.add_child(passive_panel)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 20)
	stats.add_child(_make_label("Vita: %d" % int(data.hp), 18, Color("#f87171")))
	stats.add_child(_make_label("Energia: 3", 18, Color("#fcd34d")))
	info.add_child(stats)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	info.add_child(buttons)
	buttons.add_child(_make_button("Inizia battaglia", _start_battle.bind(god_name), Vector2(280, 58)))
	buttons.add_child(_make_button("Indietro", _show_god_selection, Vector2(200, 54)))
	var deck_label := _make_label("Mazzo iniziale — 5 carte estratte dal pool", 17, Color("#f0c66b"))
	deck_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(deck_label)
	var deck_row := HBoxContainer.new()
	deck_row.alignment = BoxContainer.ALIGNMENT_CENTER
	deck_row.add_theme_constant_override("separation", 10)
	for card in CARD_POOL:
		deck_row.add_child(_make_static_card(card))
	box.add_child(deck_row)

func _make_static_card(card: Dictionary) -> Button:
	var theme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
	var card_button := Button.new()
	card_button.custom_minimum_size = CARD_SIZE
	card_button.size = CARD_SIZE
	card_button.text = ""
	card_button.disabled = true
	card_button.add_theme_stylebox_override("normal", _themed_card_stylebox(theme, "normal"))
	card_button.add_theme_stylebox_override("disabled", _themed_card_stylebox(theme, "normal"))
	_build_card_frame(card_button, card, theme)
	for child in card_button.get_children():
		_ignore_mouse_deep(child)
	return card_button

func _start_battle(god_name: String) -> void:
	selected_god = god_name
	player_hp = int(GODS[god_name].hp)
	player_max_hp = player_hp
	player_block = 0
	energy = 3
	enemy_hp = 55
	enemy_max_hp = 55
	enemy_block = 0
	turn_number = 1
	battle_finished = false
	battle_busy = false
	battle_ui_ready = false
	log_lines.clear()
	hand.clear()
	_draw_cards(5)
	_add_log("Il Guardiano del Tempio si erge davanti a te.")
	_show_battle()

func _draw_cards(amount: int) -> void:
	for i in range(amount):
		var card: Dictionary = CARD_POOL.pick_random().duplicate(true)
		hand.append(card)
		if not discovered_cards.has(card.id):
			discovered_cards[card.id] = true
			_save_progress()

func _add_log(message: String) -> void:
	log_lines.push_front(message)
	if log_lines.size() > 5:
		log_lines.pop_back()

func _show_battle() -> void:
	if battle_ui_ready:
		_update_battle_ui()
		return
	_build_battle_ui()
	battle_ui_ready = true
	_update_battle_ui()

func _build_battle_ui() -> void:
	_clear_screen()
	var bg := TextureRect.new()
	bg.texture = TEX_BACKGROUND
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var box := Control.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(box)
	var god_color: Color = GODS[selected_god].color
	var subtitle := _make_label(selected_god + "  •  " + GODS[selected_god].subtitle, 18, god_color)
	subtitle.position = Vector2(490, 8)
	subtitle.size = Vector2(300, 26)
	box.add_child(subtitle)
	status_label = _make_label("", 20, Color("#f0c66b"))
	status_label.position = Vector2(490, 36)
	status_label.size = Vector2(300, 28)
	box.add_child(status_label)
	var player_art := _make_art(GOD_ART_FULL[selected_god], Vector2(290, 340))
	player_art_wrap = player_art[0]
	player_art_wrap.position = Vector2(60, 235)
	player_mover = player_art[1]
	box.add_child(player_art_wrap)
	player_shield = TextureRect.new()
	player_shield.texture = TEX_SHIELD
	player_shield.position = Vector2(236, 140)
	player_shield.size = Vector2(42, 42)
	player_shield.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	player_shield.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_shield.visible = false
	player_art_wrap.add_child(player_shield)
	player_hp_label = _make_label("", 22)
	player_hp_label.position = Vector2(60, 212)
	player_hp_label.size = Vector2(290, 28)
	box.add_child(player_hp_label)
	player_block_label = _make_label("", 14, Color("#82b9dc"))
	player_block_label.position = Vector2(318, 216)
	player_block_label.size = Vector2(60, 24)
	box.add_child(player_block_label)
	var enemy_art := _make_art(TEX_ENEMY, Vector2(270, 270))
	enemy_art_wrap = enemy_art[0]
	enemy_art_wrap.position = Vector2(1005, 330)
	enemy_mover = enemy_art[1]
	box.add_child(enemy_art_wrap)
	enemy_label = _make_label("", 21)
	enemy_label.position = Vector2(985, 255)
	enemy_label.size = Vector2(275, 46)
	box.add_child(enemy_label)
	intent_label = _make_label("", 13, Color("#e5a18b"))
	intent_label.position = Vector2(985, 303)
	intent_label.size = Vector2(275, 20)
	box.add_child(intent_label)
	hand_container = Control.new()
	hand_container.position = Vector2(284, 600)
	hand_container.size = Vector2(711, 235)
	box.add_child(hand_container)
	var actions := VBoxContainer.new()
	actions.position = Vector2(1088, 12)
	actions.add_theme_constant_override("separation", 8)
	box.add_child(actions)
	end_turn_button = _make_button("Termina turno", _end_turn, Vector2(176, 44))
	actions.add_child(end_turn_button)
	actions.add_child(_make_button("Abbandona", _abandon_run, Vector2(176, 44)))

func _update_battle_ui() -> void:
	player_hp_label.text = "❤  %d / %d" % [player_hp, player_max_hp]
	player_block_label.text = "Scudi: %d" % player_block
	enemy_label.text = "GUARDIANO DEL TEMPIO\n%d / %d HP" % [enemy_hp, enemy_max_hp]
	intent_label.text = "Intenzione: " + ("Attacco 8" if turn_number % 2 == 1 else "Attacco 12")
	status_label.text = "Turno %d     Energia: %d / 3" % [turn_number, energy]
	player_shield.visible = player_block > 0
	_render_hand()
	_save_run()

func _themed_card_stylebox(theme: Dictionary, state: String) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	var bg: Color = theme.outer
	var border_color: Color = theme.border
	var border_w := 2
	match state:
		"hover":
			bg = theme.outer.lightened(0.15)
			border_w = 3
		"pressed":
			bg = theme.outer.darkened(0.15)
			border_w = 3
		"disabled":
			bg = Color("#3a3f4a")
			border_color = Color("#565d6b")
			border_w = 1
		"focus":
			border_w = 3
	sb.bg_color = bg
	sb.border_color = border_color
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(9)
	return sb

func _panel_stylebox(bg: Color, border: Color, width: int, radius: int, margins := Vector4.ZERO) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	if margins != Vector4.ZERO:
		sb.content_margin_left = margins.x
		sb.content_margin_top = margins.y
		sb.content_margin_right = margins.z
		sb.content_margin_bottom = margins.w
	return sb

func _render_hand() -> void:
	for child in hand_container.get_children():
		child.queue_free()
	for index in range(hand.size()):
		var card: Dictionary = hand[index]
		var theme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
		var card_button := Button.new()
		card_button.custom_minimum_size = CARD_SIZE
		card_button.size = CARD_SIZE
		card_button.text = ""
		card_button.add_theme_stylebox_override("normal", _themed_card_stylebox(theme, "normal"))
		card_button.add_theme_stylebox_override("hover", _themed_card_stylebox(theme, "hover"))
		card_button.add_theme_stylebox_override("pressed", _themed_card_stylebox(theme, "pressed"))
		card_button.add_theme_stylebox_override("disabled", _themed_card_stylebox(theme, "disabled"))
		card_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		card_button.disabled = battle_finished or battle_busy or energy < int(card.cost)
		card_button.pressed.connect(_play_card.bind(index))
		_build_card_frame(card_button, card, theme)
		for child in card_button.get_children():
			_ignore_mouse_deep(child)
		card_button.position = Vector2(index * (CARD_SIZE.x - HAND_OVERLAP), 0)
		card_button.mouse_entered.connect(_on_card_hover.bind(card_button, true))
		card_button.mouse_exited.connect(_on_card_hover.bind(card_button, false))
		hand_container.add_child(card_button)

func _ignore_mouse_deep(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse_deep(child)

func _build_card_frame(card_button: Button, card: Dictionary, theme: Dictionary) -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 0)
	card_button.add_child(vbox)
	var art_margin := MarginContainer.new()
	art_margin.add_theme_constant_override("margin_top", 4)
	art_margin.add_theme_constant_override("margin_left", 6)
	art_margin.add_theme_constant_override("margin_right", 6)
	var art_panel := PanelContainer.new()
	art_panel.custom_minimum_size = Vector2(CARD_ART_WIDTH, CARD_ART_HEIGHT)
	art_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	art_panel.add_theme_stylebox_override("panel", _panel_stylebox(Color("#1a1a1a"), theme.border, 1, 4))
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art_path := CARD_ART_DIR + String(card.get("id", card.name)).to_snake_case() + ".png"
	if ResourceLoader.exists(art_path):
		art.texture = load(art_path)
	else:
		art.texture = CARD_KIND_ICONS.get(card.kind)
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.modulate = Color(0.35, 0.3, 0.5)
	art_panel.add_child(art)
	art_margin.add_child(art_panel)
	vbox.add_child(art_margin)
	var name_margin := MarginContainer.new()
	name_margin.add_theme_constant_override("margin_top", 4)
	name_margin.add_theme_constant_override("margin_left", 4)
	name_margin.add_theme_constant_override("margin_right", 4)
	var name_panel := PanelContainer.new()
	name_panel.add_theme_stylebox_override("panel", _panel_stylebox(theme.banner, theme.border, 1, 3, Vector4(3, 3, 3, 3)))
	var name_label := _make_label(card.name, 12, Color("#fef3c7"))
	name_panel.add_child(name_label)
	name_margin.add_child(name_panel)
	vbox.add_child(name_margin)
	var badge_margin := MarginContainer.new()
	badge_margin.add_theme_constant_override("margin_top", -4)
	var badge_wrap := CenterContainer.new()
	var badge_panel := PanelContainer.new()
	badge_panel.add_theme_stylebox_override("panel", _panel_stylebox(theme.badge_bg, theme.border, 1, 8, Vector4(6, 1, 6, 1)))
	var badge_label := _make_label(theme.label, 8, theme.badge_text)
	badge_panel.add_child(badge_label)
	badge_wrap.add_child(badge_panel)
	badge_margin.add_child(badge_wrap)
	vbox.add_child(badge_margin)
	var desc_margin := MarginContainer.new()
	desc_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_margin.add_theme_constant_override("margin_top", 2)
	desc_margin.add_theme_constant_override("margin_left", 6)
	desc_margin.add_theme_constant_override("margin_right", 6)
	desc_margin.add_theme_constant_override("margin_bottom", 2)
	var desc_panel := PanelContainer.new()
	desc_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_panel.add_theme_stylebox_override("panel", _panel_stylebox(theme.text_bg, theme.border, 1, 4, Vector4(6, 7, 6, 7)))
	var desc_label := _make_label(card.description, 11, theme.text)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_panel.add_child(desc_label)
	desc_margin.add_child(desc_panel)
	vbox.add_child(desc_margin)
	var meander_margin := MarginContainer.new()
	meander_margin.add_theme_constant_override("margin_left", 6)
	meander_margin.add_theme_constant_override("margin_right", 6)
	meander_margin.add_theme_constant_override("margin_bottom", 4)
	var meander := TextureRect.new()
	meander.texture = TEX_MEANDER
	meander.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	meander.stretch_mode = TextureRect.STRETCH_TILE
	meander.custom_minimum_size = Vector2(CARD_ART_WIDTH, 8)
	meander.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	meander.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meander_margin.add_child(meander)
	vbox.add_child(meander_margin)
	var cost_orb := PanelContainer.new()
	cost_orb.position = Vector2(-6, -6)
	cost_orb.size = Vector2(28, 28)
	cost_orb.add_theme_stylebox_override("panel", _panel_stylebox(theme.energy, theme.ring, 2, 14))
	var cost_center := CenterContainer.new()
	var cost_label := _make_label("%d" % int(card.cost), 14, Color.WHITE)
	cost_center.add_child(cost_label)
	cost_orb.add_child(cost_center)
	card_button.add_child(cost_orb)

func _on_card_hover(card_button: Button, entered: bool) -> void:
	if entered:
		hand_container.move_child(card_button, hand_container.get_child_count() - 1)
	var tw := card_button.create_tween()
	tw.tween_property(card_button, "position:y", -HAND_RAISE if entered else 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _play_card(index: int) -> void:
	if battle_finished or battle_busy or index < 0 or index >= hand.size():
		return
	var card: Dictionary = hand[index]
	if energy < int(card.cost):
		return
	energy -= int(card.cost)
	var value := int(card.value)
	match card.kind:
		"attack":
			if selected_god == "Zeus" and not god_passive_used:
				value += 2
				god_passive_used = true
			var damage := maxi(0, value - enemy_block)
			enemy_block = maxi(0, enemy_block - value)
			enemy_hp -= damage
			_add_log("%s: %d danni al Guardiano." % [card.name, damage])
			if selected_god == "Atena" and not god_passive_used:
				player_block += 3
				god_passive_used = true
		"block":
			if selected_god == "Poseidone" and not god_passive_used:
				value += 3
				god_passive_used = true
			player_block += value
			_add_log("%s: ottieni %d scudi." % [card.name, value])
		"heal":
			player_hp = mini(player_max_hp, player_hp + value)
			_add_log("L'Ambrosia ti restituisce %d vita." % value)
	if selected_god == "Ade" and not god_passive_used:
		player_hp = mini(player_max_hp, player_hp + 1)
		god_passive_used = true
	hand.remove_at(index)
	if enemy_hp <= 0:
		_finish_battle(true)
	else:
		_update_battle_ui()

func _end_turn() -> void:
	if battle_finished or battle_busy:
		return
	battle_busy = true
	var incoming := 8 if turn_number % 2 == 1 else 12
	var absorbed := mini(player_block, incoming)
	var actual_damage := incoming - absorbed
	_add_log("Il Guardiano attacca: %d danni subiti." % actual_damage)
	player_block -= absorbed
	player_hp -= actual_damage
	if player_hp <= 0:
		battle_busy = false
		_finish_battle(false)
		return
	turn_number += 1
	energy = 3
	god_passive_used = false
	hand.clear()
	_draw_cards(5)
	battle_busy = false
	_update_battle_ui()

func _abandon_run() -> void:
	_clear_run()
	_show_menu()

func _finish_battle(victory: bool) -> void:
	battle_finished = true
	_clear_run()
	var box := _build_base("VITTORIA" if victory else "SCONFITTA")
	box.add_child(_make_label("Il Guardiano del Tempio è stato sconfitto." if victory else "Il tempio reclama un altro eroe.", 24))
	box.add_child(_make_label("Divinità: " + selected_god, 20, GODS[selected_god].color))
	box.add_child(_make_label("Vita rimasta: " + str(maxi(0, player_hp)), 18))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(_make_button("Torna al menu", _show_menu, Vector2(300, 60)))
