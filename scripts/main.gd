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
	"Poseidone": preload("res://assets/characters/poseidone/poseidone_full.png"),
	"Atena": preload("res://assets/characters/atena/atena_full.png"),
	"Ade": preload("res://assets/characters/ade/ade_full.png")
}
const CARD_KIND_ICONS := {
	"attack": preload("res://assets/icons/sword.svg"),
	"block": preload("res://assets/icons/shield.svg"),
	"heal": preload("res://assets/icons/heal.svg"),
	"curse": preload("res://assets/icons/sword.svg"),
	"power": preload("res://assets/icons/heal.svg"),
	"skill": preload("res://assets/icons/rays.svg")
}
const CARD_ART_DIR := "res://assets/cards/"
const CARD_SIZE := Vector2(155, 235)
const CARD_ART_HEIGHT := 96.0
const CARD_ART_WIDTH := 143.0
const TEX_ENERGY_ICON := preload("res://assets/icons/energy.svg")
const TEX_MEANDER := preload("res://assets/icons/meander.svg")
const FONT_SPARTACUS := preload("res://assets/fonts/spartacus.ttf")
const TEX_RAYS := preload("res://assets/icons/rays.svg")
const TEX_SPIKE_SHIELD := preload("res://assets/icons/spike_shield.svg")
const TEX_GOLD := preload("res://assets/icons/gold.svg")
const TEX_FATIGUE := preload("res://assets/icons/fatigue.svg")
const GREEK_PANEL := preload("res://scripts/greek_frame.gd")
const GREEK_OVERLAY := preload("res://scripts/greek_overlay.gd")
const HAND_OVERLAP := 16
const HAND_RAISE := 125.0

const CARD_KIND_MAP := {"attack": "attack", "block": "skill", "heal": "power", "power": "power", "curse": "curse", "skill": "skill"}
const CARD_THEMES := {
	"attack": {"outer": Color("#7a271a"), "border": Color("#c2a878"), "banner": Color("#5e1d14"), "text_bg": Color("#f3ebd8"), "text": Color("#291e1a"), "badge_bg": Color("#7a271a"), "badge_text": Color("#fde68a"), "energy": Color("#b91c1c"), "ring": Color("#fcd34d"), "label": "ATTACCO"},
	"skill": {"outer": Color("#1d4e6e"), "border": Color("#b8c0c8"), "banner": Color("#153952"), "text_bg": Color("#eef3f7"), "text": Color("#132635"), "badge_bg": Color("#1d4e6e"), "badge_text": Color("#e0f2fe"), "energy": Color("#0369a1"), "ring": Color("#fcd34d"), "label": "ABILITÀ"},
	"power": {"outer": Color("#78500a"), "border": Color("#d4af37"), "banner": Color("#573905"), "text_bg": Color("#faf3e0"), "text": Color("#2e1f05"), "badge_bg": Color("#78500a"), "badge_text": Color("#fef08a"), "energy": Color("#b45309"), "ring": Color("#fef08a"), "label": "POTERE"},
	"curse": {"outer": Color("#3b1d5e"), "border": Color("#8b7bb8"), "banner": Color("#2a1345"), "text_bg": Color("#efe9f7"), "text": Color("#241536"), "badge_bg": Color("#3b1d5e"), "badge_text": Color("#d8c8f5"), "energy": Color("#6d28d9"), "ring": Color("#a78bfa"), "label": "MALEDIZIONE"}
}

const KEYWORDS := {
	"Ritorsione": "Si attiva se alla fine del turno è ancora in mano.",
	"Unicità": "Dopo essere stata giocata, viene rimossa dallo scontro.",
	"Spike": "Quando il nemico attacca, subisce N danni (solo questo turno).",
	"Riflesso": "La prossima volta che il nemico ti attacca, subisce il danno al posto tuo."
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
		"color": Color("#d64545"),
		"hp": 70,
		"passive": "La prima carta d'attacco di ogni turno fornisce anche 3 scudi."
	},
	"Ade": {
		"subtitle": "Re degli Inferi",
		"color": Color("#4fae62"),
		"hp":  70,
		"passive": "La prima volta che giochi una carta per turno, recuperi 1 vita."
	}
}

var selected_god := ""
var player_hp := 70
var player_max_hp := 70
var player_block := 0
var player_buffs := {}
var player_relics: Array = []
var relic_turns := {}
var run_bonus_card_ids: Array = []
var relic_tip: Control = null
var energy := 3
var enemy_hp := 55
var enemy_max_hp := 55
var enemy_block := 0
var turn_number := 1
var hand: Array[Dictionary] = []
var draw_pile: Array = []
var discard_pile: Array = []
var log_lines: Array[String] = []
var god_passive_used := false
var battle_finished := false
var battle_busy := false
var battle_ui_ready := false
var hand_buttons: Array = []
var run_gold := 0
var map_seed := 0
var map_nodes: Array = []
var in_run := false
var current_node_idx := -1
var current_node_type := ""
var enemy_title := "GUARDIANO DEL TEMPIO"
var enemy_kind := "guardian"
var enemy_strength := 0
var enemy_fatigue := 0
var player_fatigue := 0
var enemy_counter := 0
var enemy_block_bonus := 0
var shield_cards_played := 0
var enemy_action_count := 0
var enemy_move_idx := 0
var map_scroll: ScrollContainer = null
var root: VBoxContainer
var status_label: Label
var pile_draw_button: Button = null
var pile_discard_button: Button = null
var enemy_label: Label
var intent_label: Label
var player_hp_bar: Dictionary = {}
var enemy_hp_bar: Dictionary = {}
var player_counter_badge: Control = null
var enemy_buff_badge: Control = null
var keyword_tooltip: Control = null
var buff_tip: Control = null
var battle_menu_panel: Control = null
var enemy_sprite_rect: TextureRect = null
var player_sprite_rect: TextureRect = null
var battle_box: Control = null
var hand_container: Control
var end_turn_button: Button
var player_art_wrap: Control
var enemy_art_wrap: Control
var player_mover: Control
var enemy_mover: Control

const CARD_POOL := [
	{"id": "fendente_rapido", "name": "Fendente rapido", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Zeus", "Ade"]},
	{"id": "fendente_rapido", "name": "Fendente rapido", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Zeus", "Ade"]},
	{"id": "fendente_rapido", "name": "Fendente rapido", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Zeus", "Ade"]},
	{"id": "lancia_di_atena", "name": "Lancia di Atena", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Atena"]},
	{"id": "lancia_di_atena", "name": "Lancia di Atena", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Atena"]},
	{"id": "lancia_di_atena", "name": "Lancia di Atena", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Atena"]},
	{"id": "catena_fulmini", "name": "Catena di fulmini", "cost": 1, "kind": "attack", "value": 3, "hits": 3, "description": "Infligge 3 danni 3 volte.", "gods": ["Zeus"]},
	{"id": "colpo_tridente", "name": "Colpo di tridente", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Poseidone"]},
	{"id": "ondata_fragorosa", "name": "Ondata fragorosa", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Poseidone"]},
	{"id": "lancia_degli_abissi", "name": "Lancia degli abissi", "cost": 1, "kind": "attack", "value": 7, "description": "Infligge 7 danni.", "gods": ["Poseidone"]},
	{"id": "guardia", "name": "Guardia", "cost": 1, "kind": "block", "value": 5, "description": "Ottieni 5 scudi."},
	{"id": "guardia", "name": "Guardia", "cost": 1, "kind": "block", "value": 5, "description": "Ottieni 5 scudi."},
	{"id": "guardia", "name": "Guardia", "cost": 1, "kind": "block", "value": 5, "description": "Ottieni 5 scudi."},
	{"id": "egida_atena", "name": "Egida di Atena", "cost": 1, "kind": "block", "value": 9, "counter": 3, "description": "Ottieni 9 scudi e 3 Spike solo per questo turno.", "gods": ["Atena"]}
]

const REWARD_POOL := [
	{"id": "luce_di_giustizia", "name": "Luce di Giustizia", "cost": 2, "kind": "power", "value": 3, "rarity": "common", "keyword": "Unicità", "exhaust": true, "description": "Unicità. \nTutte le carte che applicano scudi danno +3.", "gods": ["Atena"]},
	{"id": "legge_di_pallade", "name": "Egida Perenne", "cost": 2, "kind": "power", "rarity": "rare", "exhaust": true, "effect": "keep_block", "description": "I tuoi scudi non si azzerano alla fine del turno, per il resto della battaglia.", "gods": ["Atena"]},
	{"id": "previsione", "name": "Previsione", "cost": 2, "kind": "power", "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "free_draw", "description": "Unicità. \nLa prima carta pescata ogni turno costa 0.", "gods": ["Atena"]},
	{"id": "scudo_di_bronzo", "name": "Scudo di bronzo", "cost": 1, "kind": "block", "value": 8, "counter": 2, "rarity": "common", "description": "Ottieni 8 scudi e 2 Spike.", "gods": ["Atena"]},
	{"id": "riflesso", "name": "Riflesso", "cost": 2, "kind": "skill", "rarity": "legendary", "effect": "reflect", "description": "Riflesso: il nemico subisce tanto danno quanto ne infligge in questo turno.", "gods": ["Atena"]},
	{"id": "equilibrio", "name": "Equilibrio", "cost": 1, "kind": "skill", "rarity": "rare", "effect": "equilibrio", "description": "Scarti una carta a caso: la prossima carta che ti dà scudi li raddoppia.", "gods": ["Atena"]},
	{"id": "lancia_perforante", "name": "Lancia Perforante", "cost": 1, "kind": "attack", "value": 5, "spike_value": 9, "rarity": "rare", "description": "Infligge 9 danni se hai Spike attivo, altrimenti 5.", "gods": ["Atena"]},
	{"id": "scudo_spinato", "name": "Scudo Spinato", "cost": 1, "kind": "skill", "rarity": "rare", "effect": "spike_last", "description": "Il tuo Spike dura un turno in più.", "gods": ["Atena"]},
	{"id": "sfinimento", "name": "Sfinimento", "cost": 1, "kind": "skill", "rarity": "common", "effect": "fatigue_enemy", "value": 3, "description": "Applichi 3 Stanchezza a tutti.", "gods": ["Atena"]},
	{"id": "catarsi", "name": "Catarsi", "cost": 1, "kind": "skill", "rarity": "rare", "effect": "cleanse", "value": 4, "description": "Elimina un debuff a caso (fino a 4 Stanchezza).", "gods": ["Atena"]},
	{"id": "saetta_di_minerva", "name": "Frattura Mentale", "cost": 1, "kind": "attack", "value": 7, "fatigue": 2, "rarity": "rare", "description": "Infligge 7 danni e applica 2 Stanchezza.", "gods": ["Atena"]},
	{"id": "partizione_equa", "name": "Partizione Equa", "cost": 2, "kind": "skill", "rarity": "legendary", "effect": "partizione", "description": "Spezza equamente buff e debuff tra te e il nemico.", "gods": ["Atena"]},
	{"id": "malocchio", "name": "Difesa Pesante", "cost": 1, "kind": "power", "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "fatigue_on_hit", "description": "Unicità. \nQuando il nemico attacca, ottiene 1 Stanchezza.", "gods": ["Atena"]},
	{"id": "fendente", "name": "Fendente", "cost": 1, "kind": "attack", "value": 8, "rarity": "common", "description": "Infligge 8 danni.", "gods": []},
	{"id": "riparo_cuoio", "name": "Riparo di Cuoio", "cost": 1, "kind": "block", "value": 6, "rarity": "common", "description": "Ottieni 6 scudi.", "gods": []},
	{"id": "pugno_di_ferro", "name": "Pugno di Ferro", "cost": 2, "kind": "attack", "value": 12, "rarity": "rare", "description": "Infligge 12 danni.", "gods": []},
	{"id": "munificenza", "name": "Munificenza", "cost": 1, "kind": "power", "value": 2, "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "energy_gain", "description": "Unicità. \nOttieni 2 energia.", "gods": ["Atena"]},
	{"id": "oculatezza", "name": "Oculatezza", "cost": 2, "kind": "power", "value": 9, "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "block_per_energy", "description": "Unicità. \nAlla fine di ogni turno, ogni energia inutilizzata ti dà 9 scudi.", "gods": ["Atena"]},
	{"id": "lungimiranza", "name": "Lungimiranza", "cost": 2, "kind": "power", "value": 1, "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "draw_bonus", "description": "Unicità. \nPeschi 1 carta extra a inizio turno.", "gods": ["Atena"]},
	{"id": "inesaustibile", "name": "Inesaustibile", "cost": 2, "kind": "power", "value": 1, "rarity": "legendary", "keyword": "Unicità", "exhaust": true, "effect": "energy_bonus", "description": "Unicità. \nOttieni 1 energia extra a ogni turno.", "gods": ["Atena"]},
	{"id": "prevenzione", "name": "Prevenzione", "cost": 2, "kind": "power", "value": 2, "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "fatigue_block", "description": "Unicità. \nOgni volta che applichi Stanchezza a un nemico, ottieni 2 scudi.", "gods": ["Atena"]},
	{"id": "astuzia", "name": "Astuzia", "cost": 1, "kind": "power", "value": 1, "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "spike_on_block", "description": "Unicità. \nOgni volta che ottieni scudi, ottieni anche 1 Spike.", "gods": ["Atena"]},
	{"id": "fortezza_divina", "name": "Fortezza Divina", "cost": 2, "kind": "block", "value": 12, "bonus_block": 5, "bonus_block_req": 10, "rarity": "common", "description": "Ottieni 12 scudi. Se hai già almeno 10 scudi, ottieni altri 5 scudi.", "gods": ["Atena"]},
	{"id": "falsa_ritirata", "name": "Falsa Ritirata", "cost": 1, "kind": "skill", "rarity": "rare", "effect": "fatigue_cond", "value": 4, "bonus_fatigue": 2, "fatigue_req": 6, "description": "Applica 4 Stanchezza. Se il nemico ha almeno 6 Stanchezza, applicane altre 2.", "gods": ["Atena"]},
	{"id": "analisi", "name": "Analisi", "cost": 0, "kind": "skill", "rarity": "common", "effect": "analisi", "description": "Guarda le prime 3 carte del mazzo. Scegline una da mettere in cima al mazzo.", "gods": ["Atena"]},
	{"id": "pioggia_di_lance", "name": "Pioggia di Lance", "cost": 2, "kind": "attack", "value": 0, "shield_dmg": 3, "rarity": "legendary", "description": "Infligge 3 danni per ogni carta Scudo giocata durante questo combattimento.", "gods": ["Atena"]},
	{"id": "provocazione", "name": "Provocazione", "cost": 0, "kind": "skill", "rarity": "rare", "effect": "provocazione", "description": "Se non subisci danni in questo turno, il nemico ottiene 3 Stanchezza.", "gods": ["Atena"]},
	{"id": "punizione_divina", "name": "Punizione Divina", "cost": 2, "kind": "attack", "value": 14, "fatigue_dmg": 3, "fatigue_per": 3, "rarity": "rare", "description": "Infligge 14 danni. Infligge 3 danni aggiuntivi per ogni 3 Stanchezza del nemico.", "gods": ["Atena"]},
	{"id": "oltraggio", "name": "Oltraggio", "cost": 1, "kind": "attack", "value": 6, "self_block": 6, "self_fatigue": 6, "rarity": "rare", "description": "Infligge 6 danni, ottieni 6 scudi ma subisci 6 Stanchezza.", "gods": ["Atena"]},
	{"id": "moderazione", "name": "Moderazione", "cost": 1, "kind": "power", "rarity": "rare", "keyword": "Unicità", "exhaust": true, "effect": "half_damage_block", "description": "Unicità. I danni si dimezzano e diventano scudo.\nNon puoi giocare carte scudo.", "gods": ["Atena"]},
	{"id": "giudizio", "name": "Giudizio", "cost": 2, "kind": "attack", "value": 32, "req_no_block": true, "rarity": "legendary", "description": "Infligge 32 danni se non hai scudo applicato.", "gods": ["Atena"]}
]

const RELICS := {
	"egida_fato": {"name": "Egida", "icon": "res://assets/icons/shield.svg", "desc": "A un turno casuale ottieni 15 scudi."},
	"acqua_lete": {"name": "Lethe", "icon": "res://assets/icons/fatigue.svg", "desc": "Il nemico inizia ogni scontro con 3 Stanchezza."},
	"posizione_medea": {"name": "Posizione di Medea", "icon": "res://assets/icons/rays.svg", "desc": "A un turno casuale il nemico non agisce."},
	"cote": {"name": "Cote", "icon": "res://assets/icons/sword.svg", "desc": "Inizi ogni scontro con 3 Forza."},
	"ambrosia": {"name": "Ambrosia", "icon": "res://assets/icons/heal.svg", "desc": "Al termine di ogni scontro recuperi 3 vita."}
}

const EVENTS := [
	{"id": "fonte_sacra", "name": "La Fonte Sacra", "image": "res://assets/events/fonte_sacra.png",
		"desc": "Un'acqua cristallina sgorga tra le rovine. Il suo profumo promette miracoli — o inganni.",
		"choices": [
			{"label": "Bevi a piene mani", "result": "L'acqua è gelida e vitale.", "fx": {"heal": 12}},
			{"label": "Immergiti e medita", "result": "Il rito fortifica il corpo, il freddo ferisce.", "fx": {"max_hp": 8, "damage": 5}},
			{"label": "Lascia la fonte in pace", "result": "La prudenza è una virtù. Nulla accade.", "fx": {}}
		]},
	{"id": "altare_abbandonato", "name": "Altare Abbandonato", "image": "res://assets/events/altare_abbandonato.png",
		"desc": "Un altare coperto di polvere e vecchie offerte. Qualcosa di antico dorme ancora qui.",
		"choices": [
			{"label": "Prega in silenzio", "result": "Una voce interiore ti rinforza.", "fx": {"max_hp": 6}},
			{"label": "Offri il tuo sangue", "result": "Il prezzo è alto, ma l'altare esaudisce.", "fx": {"damage": 8, "relic": true}},
			{"label": "Rubare le offerte", "result": "Rischi o tenti? La fame vince.", "fx": {"gold": 20, "damage": 3}}
		]},
	{"id": "mercante_errante", "name": "Il Mercante Errante", "image": "res://assets/events/mercante_errante.png",
		"desc": "Un vecchio dal sorriso ironico offre i suoi servigi. I suoi prezzi sono... interessanti.",
		"choices": [
			{"label": "Compra una reliquia (40 oro)", "result": "Il mercante infila un oggetto freddo nelle tue mani.", "fx": {"relic": true}, "cost_gold": 40},
			{"label": "Vendi un ricordo", "result": "Qualcosa dentro di te si perde, ma la borsa si riempie.", "fx": {"gold": 25, "max_hp": -5}},
			{"label": "Andiamocene", "result": "Il suo odore di zolfo non ti convince.", "fx": {}}
		]},
	{"id": "specchio_nera", "name": "Specchio di Ossidiana", "image": "res://assets/events/specchio_nera.png",
		"desc": "Una lastra nera lucida riflette la tua immagine... quasi. Qualcosa non va.",
		"choices": [
			{"label": "Osserva a lungo", "result": "L'immagine ti guarda indietro. Imparare costa caro.", "fx": {"damage": 5, "card": true}},
			{"label": "Rompi lo specchio", "result": "Schegge affilate, ma un tesoro in agguato.", "fx": {"damage": 8, "gold": 30}},
			{"label": "Voltati e scappa", "result": "Il riflesso ti saluta con un cenno. Tu no.", "fx": {}}
		]}
]

const FAUNO_CURSE := {"id": "maledizione_fauno", "name": "Ombra del Fauno", "cost": 1, "kind": "curse", "value": 7, "keyword": "Ritorsione", "description": "Ritorsione: subisci 7 danni.", "curse": true}

var discovered_cards := {}
var has_run_save := false

func _ready() -> void:
	theme = _make_scroll_theme()
	_load_progress()
	_show_menu()

func _make_scroll_theme() -> Theme:
	var t := Theme.new()
	var grabber: Texture2D = load("res://assets/icons/scroll_grabber.svg")
	for sb_type in ["VScrollBar", "HScrollBar"]:
		t.set_icon("grabber", sb_type, grabber)
		t.set_icon("grabber_highlight", sb_type, grabber)
		t.set_icon("grabber_pressed", sb_type, grabber)
		t.set_icon("grabber_disabled", sb_type, grabber)
		var track := StyleBoxFlat.new()
		track.bg_color = Color("#171226")
		track.border_color = Color("#c4b07f")
		track.set_border_width_all(1)
		track.set_corner_radius_all(4)
		track.content_margin_left = 5
		track.content_margin_right = 5
		track.content_margin_top = 2
		track.content_margin_bottom = 2
		t.set_stylebox("scroll", sb_type, track)
		t.set_stylebox("scroll_focus", sb_type, StyleBoxEmpty.new())
	return t

func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	for card_id in cfg.get_value("progress", "cards", []):
		if card_id == "dardo_di_minerva":
			card_id = "lancia_perforante"
		discovered_cards[card_id] = true
	has_run_save = cfg.has_section("run")

func _clear_screen() -> void:
	map_scroll = null
	for child in get_children():
		child.queue_free()

var album_scroll: ScrollContainer = null

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var scroll: ScrollContainer = null
	if album_scroll != null and is_instance_valid(album_scroll):
		scroll = album_scroll
	elif map_scroll != null and is_instance_valid(map_scroll):
		scroll = map_scroll
	if scroll == null:
		return
	var dv := 0
	var dh := 0
	match event.keycode:
		KEY_UP: dv = -70
		KEY_DOWN: dv = 70
		KEY_LEFT: dh = -70
		KEY_RIGHT: dh = 70
		KEY_PAGEUP: dv = -320
		KEY_PAGEDOWN: dv = 320
		KEY_HOME: dv = -100000
		KEY_END: dv = 100000
		_: return
	scroll.scroll_vertical = clampi(scroll.scroll_vertical + dv, 0, 100000)
	scroll.scroll_horizontal = clampi(scroll.scroll_horizontal + dh, 0, 100000)
	get_viewport().set_input_as_handled()

func _make_label(text_value: String, size: int = 20, color: Color = Color("#f4e9d2")) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_override("font", FONT_SPARTACUS)
	label.add_theme_font_size_override("font_size", int(round(size * 1.18)))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	label.add_theme_constant_override("outline_size", 2)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

func _make_button(text_value: String, callback: Callable, min_size := Vector2(210, 62)) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = min_size
	button.add_theme_font_override("font", FONT_SPARTACUS)
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	button.add_theme_constant_override("outline_size", 2)
	button.add_theme_stylebox_override("normal", _menu_button_stylebox(false))
	button.add_theme_stylebox_override("hover", _menu_button_stylebox(true))
	button.add_theme_stylebox_override("pressed", _menu_button_stylebox(true, true))
	button.add_theme_stylebox_override("disabled", _menu_button_stylebox(false, false, true))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var frame := GREEK_OVERLAY.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.frame_color = Color("#d4af37")
	button.add_child(frame)
	button.mouse_entered.connect(func(): frame.frame_color = Color("#f0c66b"))
	button.mouse_exited.connect(func(): frame.frame_color = Color("#d4af37"))
	button.pressed.connect(callback)
	return button

func _menu_button_stylebox(hover := false, pressed := false, disabled := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if disabled:
		sb.bg_color = Color("#232030")
		sb.border_color = Color("#4a4458")
	else:
		sb.bg_color = Color("#3a3250") if (hover or pressed) else Color("#2a2438")
		sb.border_color = Color.TRANSPARENT
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func _build_base(title_text: String, title_size := 42, margin := 28, bg_texture := TEX_BACKGROUND, bg_path := "") -> VBoxContainer:
	_clear_screen()
	var bg := TextureRect.new()
	if bg_path != "" and (ResourceLoader.exists(bg_path) or FileAccess.file_exists(bg_path)):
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
	root.modulate.a = 0.0
	root.scale = Vector2(0.97, 0.97)
	root.pivot_offset = Vector2(640, 360)
	var intro_tween := root.create_tween()
	intro_tween.set_parallel(true)
	intro_tween.tween_property(root, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	intro_tween.tween_property(root, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if title_text != "":
		var title := _make_label(title_text, title_size, Color("#f0c66b"))
		title.add_theme_font_override("font", FONT_SPARTACUS)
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
	col.add_theme_constant_override("separation", 10)
	box.add_child(col)
	col.add_child(_make_button("Inizia partita", _show_god_selection, Vector2(340, 56)))
	var continue_button := _make_button("Continua partita", _continue_run, Vector2(340, 56))
	continue_button.disabled = not has_run_save
	col.add_child(continue_button)
	col.add_child(_make_button("Carte", _show_card_list, Vector2(340, 56)))
	col.add_child(_make_button("Abbandona gioco", func(): get_tree().quit(), Vector2(340, 56)))
	var bottom := Control.new()
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(bottom)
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
	cfg.set_value("run", "enemy_kind", enemy_kind)
	cfg.set_value("run", "enemy_strength", enemy_strength)
	cfg.set_value("run", "enemy_fatigue", enemy_fatigue)
	cfg.set_value("run", "player_fatigue", player_fatigue)
	cfg.set_value("run", "enemy_counter", enemy_counter)
	cfg.set_value("run", "enemy_block_bonus", enemy_block_bonus)
	cfg.set_value("run", "shield_cards_played", shield_cards_played)
	cfg.set_value("run", "enemy_action_count", enemy_action_count)
	cfg.set_value("run", "enemy_move_idx", enemy_move_idx)
	cfg.set_value("run", "energy", energy)
	cfg.set_value("run", "turn", turn_number)
	cfg.set_value("run", "hand", hand_data)
	var draw_data: Array = []
	for card in draw_pile:
		draw_data.append(card)
	var discard_data: Array = []
	for card in discard_pile:
		discard_data.append(card)
	cfg.set_value("run", "draw_pile", draw_data)
	cfg.set_value("run", "discard_pile", discard_data)
	cfg.set_value("run", "passive_used", god_passive_used)
	cfg.set_value("run", "node_type", current_node_type)
	cfg.set_value("run", "node_idx", current_node_idx)
	cfg.set_value("run", "relics", player_relics)
	cfg.set_value("run", "relic_turns", relic_turns)
	cfg.set_value("run", "bonus_cards", run_bonus_card_ids)
	cfg.save(SAVE_PATH)
	_refresh_has_run_save()

func _clear_run() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	if cfg.has_section("run"):
		cfg.erase_section("run")
		cfg.save(SAVE_PATH)
	_refresh_has_run_save()

func _save_map() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var done: Array = []
	for i in range(map_nodes.size()):
		if map_nodes[i].done:
			done.append(i)
	cfg.set_value("map", "seed", map_seed)
	cfg.set_value("map", "done", done)
	cfg.set_value("map", "gold", run_gold)
	cfg.set_value("map", "god", selected_god)
	cfg.set_value("map", "player_hp", player_hp)
	cfg.set_value("map", "player_max_hp", player_max_hp)
	cfg.save(SAVE_PATH)
	_refresh_has_run_save()

func _clear_map() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	if cfg.has_section("map"):
		cfg.erase_section("map")
		cfg.save(SAVE_PATH)
	_refresh_has_run_save()

func _continue_run() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	in_run = cfg.has_section("map")
	if in_run:
		map_seed = cfg.get_value("map", "seed", randi())
		run_gold = cfg.get_value("map", "gold", 0)
		_generate_map()
		var done: Array = cfg.get_value("map", "done", [])
		for idx in done:
			if idx >= 0 and idx < map_nodes.size():
				map_nodes[idx].done = true
		selected_god = cfg.get_value("map", "god", selected_god)
		player_hp = cfg.get_value("map", "player_hp", player_hp)
		player_max_hp = cfg.get_value("map", "player_max_hp", player_max_hp)
	if cfg.has_section("run"):
		player_block = cfg.get_value("run", "player_block", 0)
		enemy_hp = cfg.get_value("run", "enemy_hp", 55)
		enemy_block = cfg.get_value("run", "enemy_block", 0)
		enemy_strength = cfg.get_value("run", "enemy_strength", 0)
		enemy_fatigue = cfg.get_value("run", "enemy_fatigue", 0)
		player_fatigue = cfg.get_value("run", "player_fatigue", 0)
		enemy_counter = cfg.get_value("run", "enemy_counter", 0)
		enemy_block_bonus = cfg.get_value("run", "enemy_block_bonus", 0)
		shield_cards_played = cfg.get_value("run", "shield_cards_played", 0)
		enemy_action_count = cfg.get_value("run", "enemy_action_count", 0)
		enemy_move_idx = cfg.get_value("run", "enemy_move_idx", 0)
		energy = cfg.get_value("run", "energy", 3)
		turn_number = cfg.get_value("run", "turn", 1)
		god_passive_used = cfg.get_value("run", "passive_used", false)
		current_node_type = cfg.get_value("run", "node_type", "")
		current_node_idx = cfg.get_value("run", "node_idx", -1)
		player_relics = cfg.get_value("run", "relics", [])
		relic_turns = cfg.get_value("run", "relic_turns", {})
		run_bonus_card_ids = cfg.get_value("run", "bonus_cards", [])
		enemy_kind = cfg.get_value("run", "enemy_kind", "minotaur" if current_node_type == "elite" else "guardian")
		enemy_title = "MINOTAURO" if enemy_kind == "minotaur" else ("GUARDIANO DEL TEMPIO · ÉLITE" if current_node_type == "elite" else ("GUARDIANO DEL TEMPIO · SIGNORE" if current_node_type == "boss" else "GUARDIANO DEL TEMPIO"))
		hand.clear()
		for card in cfg.get_value("run", "hand", []):
			hand.append(card)
		draw_pile.clear()
		for card in cfg.get_value("run", "draw_pile", []):
			draw_pile.append(card)
		discard_pile.clear()
		for card in cfg.get_value("run", "discard_pile", []):
			discard_pile.append(card)
		for i in range(run_bonus_card_ids.size()):
			if run_bonus_card_ids[i] == "scudo_atena":
				run_bonus_card_ids[i] = "luce_di_giustizia"
			elif run_bonus_card_ids[i] == "dardo_di_minerva":
				run_bonus_card_ids[i] = "lancia_perforante"
		for pile in [hand, draw_pile, discard_pile]:
			for card in pile:
				if card.get("id", "") == "scudo_atena":
					card["id"] = "luce_di_giustizia"
					card["name"] = "Luce di Giustizia"
				elif card.get("id", "") == "dardo_di_minerva":
					card["id"] = "lancia_perforante"
					card["name"] = "Lancia Perforante"
		if draw_pile.is_empty() and discard_pile.is_empty() and not hand.is_empty():
			_rebuild_piles_excluding_hand()
		log_lines.clear()
		battle_finished = false
		battle_busy = false
		battle_ui_ready = false
		_add_log("La battaglia riprende da dove l'avevi lasciata.")
		_show_battle()
	elif in_run:
		_show_map()

func _show_card_list(god_filter := "") -> void:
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
	var title := _make_label("ELENCO CARTE", 30, Color("#f0c66b"))
	title.add_theme_font_override("font", FONT_SPARTACUS)
	title.position = Vector2(490, 8)
	title.size = Vector2(300, 36)
	box.add_child(title)
	var back_btn := _make_button("Indietro", _show_menu, Vector2(180, 44))
	back_btn.position = Vector2(1080, 10)
	back_btn.add_theme_font_size_override("font_size", 17)
	box.add_child(back_btn)
	var filter_row := HBoxContainer.new()
	filter_row.position = Vector2(340, 58)
	filter_row.add_theme_constant_override("separation", 10)
	box.add_child(filter_row)
	for god_name in ["Tutti", "Atena", "Zeus", "Poseidone", "Ade"]:
		var god_key: String = "" if god_name == "Tutti" else god_name
		var god_btn := _make_button(god_name, _show_card_list.bind(god_key), Vector2(120, 36))
		god_btn.add_theme_font_size_override("font_size", 15)
		if god_key == god_filter:
			god_btn.modulate = Color(1.35, 1.25, 0.7)
		filter_row.add_child(god_btn)
	if discovered_cards.is_empty():
		var empty := _make_label("Nessuna carta scoperta. Inizia una partita per rivelarle.", 20, Color("#b9adc9"))
		empty.position = Vector2(340, 340)
		empty.size = Vector2(600, 30)
		box.add_child(empty)
	else:
		var scroll := ScrollContainer.new()
		scroll.position = Vector2(10, 108)
		scroll.size = Vector2(1260, 588)
		album_scroll = scroll
		box.add_child(scroll)
		var pad := MarginContainer.new()
		pad.add_theme_constant_override("margin_left", 12)
		pad.add_theme_constant_override("margin_top", 12)
		pad.add_theme_constant_override("margin_right", 12)
		pad.add_theme_constant_override("margin_bottom", 12)
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.add_child(pad)
		var list := HFlowContainer.new()
		list.custom_minimum_size = Vector2(1220, 0)
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("h_separation", 16)
		list.add_theme_constant_override("v_separation", 16)
		pad.add_child(list)
		var shown_ids := {}
		for pool in [CARD_POOL, REWARD_POOL]:
			for card in pool:
				if shown_ids.has(card.id) or not discovered_cards.has(card.id):
					continue
				if god_filter != "" and not card.get("gods", []).has(god_filter):
					continue
				shown_ids[card.id] = true
				var cb := Button.new()
				cb.custom_minimum_size = CARD_SIZE
				cb.disabled = true
				cb.text = ""
				var ctheme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
				_build_card_frame(cb, card, ctheme)
				for ch in cb.get_children():
					_ignore_mouse_deep(ch)
				list.add_child(cb)
		var bottom_pad := Control.new()
		bottom_pad.custom_minimum_size = Vector2(0, 30)
		list.add_child(bottom_pad)

func _add_card_row(list: VBoxContainer, card: Dictionary) -> void:
	pass

func _god_portrait(god_name: String) -> Texture2D:
	var god_dir := "res://assets/characters/%s/" % god_name.to_snake_case()
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var candidate: String = god_dir + god_name.to_snake_case() + "_portrait." + ext
		if ResourceLoader.exists(candidate) or FileAccess.file_exists(candidate):
			return load(candidate)
	return GOD_ART_FULL[god_name]

func _show_god_selection() -> void:
	var box := _build_base("SCEGLI LA TUA DIVINITÀ", 40)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	box.add_child(row)
	for god_name in GODS.keys():
		var data: Dictionary = GODS[god_name]
		var panel := GREEK_PANEL.new()
		panel.custom_minimum_size = Vector2(260, 360)
		_greek_panel(panel, Color("#241d38"), data.color, Vector4(24, 24, 24, 24))
		var portrait_bg := TextureRect.new()
		portrait_bg.texture = _god_portrait(god_name)
		portrait_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(portrait_bg)
		var content := VBoxContainer.new()
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 12)
		panel.add_child(content)
		var panel_name := _make_label(god_name, 30, data.color)
		panel_name.add_theme_font_override("font", FONT_SPARTACUS)
		panel_name.add_theme_constant_override("outline_size", 6)
		content.add_child(panel_name)
		content.add_child(_make_button("Vedi scheda", _show_god_detail.bind(god_name), Vector2(140, 38)))
		row.add_child(panel)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(_make_button("Indietro", _show_menu, Vector2(240, 50)))

func _show_god_detail(god_name: String) -> void:
	var data: Dictionary = GODS[god_name]
	var god_dir := "res://assets/characters/%s/" % god_name.to_snake_case()
	var god_bg_path := ""
	for suffix in ["_bg", "_bp"]:
		for ext in ["png", "jpg", "jpeg", "webp"]:
			var candidate: String = god_dir + god_name.to_snake_case() + suffix + "." + ext
			if ResourceLoader.exists(candidate) or FileAccess.file_exists(candidate):
				god_bg_path = candidate
				break
		if god_bg_path != "":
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
	var sprite_panel := GREEK_PANEL.new()
	sprite_panel.custom_minimum_size = Vector2(380, 392)
	_greek_panel(sprite_panel, Color("#171330"), data.color, Vector4(10, 10, 10, 10))
	var sprite_margin := MarginContainer.new()
	sprite_margin.add_theme_constant_override("margin_left", 8)
	sprite_margin.add_theme_constant_override("margin_right", 8)
	sprite_margin.add_theme_constant_override("margin_top", 8)
	sprite_margin.add_theme_constant_override("margin_bottom", 8)
	sprite_panel.add_child(sprite_margin)
	var sprite := TextureRect.new()
	sprite.texture = GOD_ART_FULL[god_name]
	sprite.custom_minimum_size = Vector2(0, 370)
	sprite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sprite.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite_margin.add_child(sprite)
	row.add_child(sprite_panel)
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(460, 0)
	info.add_theme_constant_override("separation", 12)
	row.add_child(info)
	var sheet_name := _make_label(god_name, 46, data.color)
	sheet_name.add_theme_font_override("font", FONT_SPARTACUS)
	sheet_name.add_theme_constant_override("outline_size", 8)
	info.add_child(sheet_name)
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
	buttons.add_child(_make_button("Inizia spedizione", _begin_run.bind(god_name), Vector2(280, 58)))
	buttons.add_child(_make_button("Indietro", _show_god_selection, Vector2(200, 54)))
	var deck_label := _make_label("Mazzo iniziale — carte estratte dal pool", 17, Color("#f0c66b"))
	deck_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(deck_label)
	var deck_area := Control.new()
	deck_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(deck_area)
	var deck_row := HBoxContainer.new()
	deck_row.add_theme_constant_override("separation", 10)
	var deck_cards := _deck_pool(god_name)
	for card in deck_cards:
		deck_row.add_child(_make_static_card(card))
	var card_count := deck_cards.size()
	var needed_w := float(card_count) * CARD_SIZE.x + float(maxi(card_count - 1, 0)) * 10.0
	var avail_w := 1208.0
	var fit_scale := minf(1.0, avail_w / needed_w)
	deck_row.size = Vector2(needed_w, CARD_SIZE.y)
	deck_row.scale = Vector2(fit_scale, fit_scale)
	deck_row.position = Vector2((avail_w - needed_w * fit_scale) * 0.5, 0)
	deck_area.custom_minimum_size = Vector2(0, CARD_SIZE.y * fit_scale)
	deck_area.add_child(deck_row)

func _make_static_card(card: Dictionary) -> Button:
	var theme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
	var card_button := Button.new()
	card_button.custom_minimum_size = CARD_SIZE
	card_button.size = CARD_SIZE
	card_button.text = ""
	card_button.disabled = true
	card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card_button.add_theme_stylebox_override("normal", _themed_card_stylebox(theme, "normal"))
	card_button.add_theme_stylebox_override("disabled", _themed_card_stylebox(theme, "normal"))
	_build_card_frame(card_button, card, theme)
	for child in card_button.get_children():
		_ignore_mouse_deep(child)
	return card_button

func _refresh_has_run_save() -> void:
	var cfg := ConfigFile.new()
	has_run_save = cfg.load(SAVE_PATH) == OK and (cfg.has_section("run") or cfg.has_section("map"))

func _begin_run(god_name: String) -> void:
	selected_god = god_name
	player_hp = int(GODS[god_name].hp)
	player_max_hp = player_hp
	player_block = 0
	player_buffs.clear()
	player_relics.clear()
	run_bonus_card_ids.clear()
	energy = 3
	enemy_hp = 55
	enemy_max_hp = 55
	enemy_block = 0
	turn_number = 1
	battle_finished = false
	battle_busy = false
	battle_ui_ready = false
	in_run = true
	run_gold = 0
	map_seed = randi()
	_generate_map()
	log_lines.clear()
	hand.clear()
	_save_map()
	_show_map()

func _generate_map() -> void:
	map_nodes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var rows := 13
	for r in range(rows):
		var count := 1 if r == 0 or r == rows - 1 else 2 + (r % 2)
		for c in range(count):
			var type := "battle"
			if r == 0:
				type = "start"
			elif r == rows - 1:
				type = "boss"
			else:
				type = _roll_node_type(r, rng)
			map_nodes.append({"type": type, "row": r, "col": c, "done": false, "links": []})
	for i in range(map_nodes.size()):
		var node: Dictionary = map_nodes[i]
		if node.row >= rows - 1:
			continue
		var nexts := _row_indices(node.row + 1)
		nexts.sort_custom(func(a, b): return absi(map_nodes[a].col - node.col) < absi(map_nodes[b].col - node.col))
		var safe_types := ["rest", "shop", "event", "treasure"]
		var extra := 0
		if not safe_types.has(node.type) and rng.randf() < 0.4 and nexts.size() > 1:
			extra = 1
		for j in range(mini(1 + extra, nexts.size())):
			node.links.append(nexts[j])
	for r in range(1, rows):
		for idx in _row_indices(r):
			var has_parent := false
			for i in range(map_nodes.size()):
				var other: Dictionary = map_nodes[i]
				if other.row == r - 1 and other.links.has(idx):
					has_parent = true
					break
			if not has_parent:
				var best := -1
				var best_dist := 999
				for i in _row_indices(r - 1):
					var dist := absi(map_nodes[i].col - map_nodes[idx].col)
					if dist < best_dist:
						best_dist = dist
						best = i
				if best >= 0:
					map_nodes[best].links.append(idx)
	var has_rest := false
	var has_shop := false
	for node in map_nodes:
		if node.type == "rest" and node.row >= 4:
			has_rest = true
		if node.type == "shop" and node.row >= 4:
			has_shop = true
	if not has_rest or not has_shop:
		var candidates: Array = []
		for i in range(map_nodes.size()):
			var node: Dictionary = map_nodes[i]
			if node.type == "battle" and node.row >= 4 and node.row <= 10:
				candidates.append(i)
		candidates.shuffle()
		var ci := 0
		for i in candidates:
			if ci >= 2:
				break
			map_nodes[i].type = "rest" if not has_rest else "shop"
			ci += 1
			if map_nodes[i].type == "rest":
				has_rest = true
			else:
				has_shop = true
	var chest_count := 0
	var chest_candidates: Array = []
	for i in range(map_nodes.size()):
		var cn: Dictionary = map_nodes[i]
		if cn.type == "battle" and cn.row >= 9 and cn.row <= 11:
			chest_candidates.append(i)
	chest_candidates.shuffle()
	for i in chest_candidates:
		if chest_count >= 2:
			break
		map_nodes[i].type = "chest"
		chest_count += 1
	map_nodes[0].done = true

func _roll_node_type(row: int, rng: RandomNumberGenerator) -> String:
	if row >= 3 and row <= 10 and rng.randf() < 0.08:
		return "treasure"
	var roll := rng.randf()
	if row <= 2:
		return "event" if roll < 0.3 else "battle"
	if row <= 5:
		if roll < 0.45: return "battle"
		if roll < 0.6: return "elite"
		if roll < 0.8: return "event"
		return "rest"
	if row <= 8:
		if roll < 0.3: return "battle"
		if roll < 0.5: return "elite"
		if roll < 0.65: return "event"
		if roll < 0.82: return "rest"
		return "shop"
	if row <= 10:
		if roll < 0.25: return "battle"
		if roll < 0.4: return "elite"
		if roll < 0.62: return "rest"
		if roll < 0.82: return "shop"
		return "event"
	if roll < 0.4: return "rest"
	if roll < 0.7: return "shop"
	return "battle"

func _row_indices(row: int) -> Array:
	var result: Array = []
	for i in range(map_nodes.size()):
		if map_nodes[i].row == row:
			result.append(i)
	return result

func _current_node_idx() -> int:
	var best := -1
	var best_row := -1
	for i in range(map_nodes.size()):
		if map_nodes[i].done and map_nodes[i].row > best_row:
			best_row = map_nodes[i].row
			best = i
	return best

func _is_node_available(idx: int) -> bool:
	var node: Dictionary = map_nodes[idx]
	if node.done:
		return false
	var cur := _current_node_idx()
	if cur < 0:
		return false
	var current: Dictionary = map_nodes[cur]
	return node.row == current.row + 1 and current.links.has(idx)

const MAP_CONTENT_W := 1600.0
const MAP_CONTENT_H := 1400.0

func _node_positions() -> Dictionary:
	var positions := {}
	var counts := {}
	for node in map_nodes:
		counts[node.row] = counts.get(node.row, 0) + 1
	for i in range(map_nodes.size()):
		var node: Dictionary = map_nodes[i]
		var count: int = counts[node.row]
		var x: float = MAP_CONTENT_W * 0.5 + (node.col - (count - 1) * 0.5) * 260.0
		var y: float = 60.0 + (12 - node.row) * 103.0
		positions[i] = Vector2(x, y)
	return positions

func _node_stylebox(node: Dictionary, available: bool) -> StyleBoxFlat:
	var colors := {
		"start": [Color("#26263a"), Color("#556")],
		"battle": [Color("#2c3a55"), Color("#7f9cc4")],
		"elite": [Color("#4a2530"), Color("#c47f7f")],
		"rest": [Color("#4a3520"), Color("#c4a07f")],
		"event": [Color("#3a2c55"), Color("#9c7fc4")],
		"shop": [Color("#4a3d20"), Color("#c4b07f")],
		"treasure": [Color("#1f4a38"), Color("#7fc4a0")],
		"chest": [Color("#4a3517"), Color("#e8c34d")],
		"boss": [Color("#4a3a10"), Color("#e8c34d")]
	}
	var pair: Array = colors.get(node.type, colors.battle)
	var sb := StyleBoxFlat.new()
	if node.done:
		sb.bg_color = pair[0].darkened(0.55)
		sb.border_color = Color("#4a4a5c")
	else:
		sb.bg_color = pair[0] if available else pair[0].darkened(0.5)
		sb.border_color = pair[1] if available else Color("#3a3a4c")
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(10)
	return sb

func _node_frame_color(node: Dictionary, available: bool) -> Color:
	if node.done:
		return Color("#4a4a5c")
	if not available:
		return Color("#3a3a4c")
	var colors := {
		"start": Color("#556"), "battle": Color("#7f9cc4"), "elite": Color("#c47f7f"),
		"rest": Color("#c4a07f"), "event": Color("#9c7fc4"), "shop": Color("#c4b07f"),
		"treasure": Color("#7fc4a0"), "chest": Color("#e8c34d"), "boss": Color("#e8c34d")
	}
	return colors.get(node.type, Color("#7f9cc4"))

func _node_glyph(node: Dictionary) -> String:
	match node.type:
		"event": return "?"
		"start": return "★"
		"boss": return "♛"
		"chest": return "▣"
		"shop": return "¤"
	return ""

func _node_icon_path(node_type: String) -> String:
	for ext in ["png", "jpg", "jpeg", "webp", "svg"]:
		var candidate: String = "res://assets/icons/node_" + node_type + "." + ext
		if ResourceLoader.exists(candidate) or FileAccess.file_exists(candidate):
			return candidate
	match node_type:
		"battle", "elite", "boss": return "res://assets/icons/sword.svg"
		"rest": return "res://assets/icons/heal.svg"
		"treasure": return "res://assets/icons/tesoro.png"
	return ""

func _show_map() -> void:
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
	var title := _make_label("LA MAPPA DEL TEMPIO", 34, Color("#f0c66b"))
	title.position = Vector2(490, 8)
	title.size = Vector2(300, 40)
	box.add_child(title)
	var stats := _make_label("%s    Vida: %d / %d    Oro: %d" % [selected_god, player_hp, player_max_hp, run_gold], 18, Color("#cbb9e8"))
	stats.position = Vector2(430, 50)
	stats.size = Vector2(420, 26)
	box.add_child(stats)
	var abandon_btn := _make_button("Abbandona", _abandon_run, Vector2(100, 34))
	abandon_btn.position = Vector2(950, 10)
	abandon_btn.add_theme_font_size_override("font_size", 15)
	box.add_child(abandon_btn)
	var deck_btn := _make_button("Mazzo", _show_run_deck, Vector2(80, 34))
	deck_btn.position = Vector2(1040, 10)
	deck_btn.add_theme_font_size_override("font_size", 15)
	box.add_child(deck_btn)
	var debug_btn := _make_button("Debug", _show_debug_cards, Vector2(90, 34))
	debug_btn.position = Vector2(1130, 10)
	debug_btn.add_theme_font_size_override("font_size", 15)
	box.add_child(debug_btn)
	var positions := _node_positions()
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(0, 80)
	scroll.size = Vector2(1280, 600)
	box.add_child(scroll)
	map_scroll = scroll
	for bar in [scroll.get_v_scroll_bar(), scroll.get_h_scroll_bar()]:
		bar.visible = false
		bar.modulate.a = 0.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for sb_name in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
			bar.add_theme_stylebox_override(sb_name, StyleBoxEmpty.new())
	var content := Control.new()
	content.custom_minimum_size = Vector2(MAP_CONTENT_W, MAP_CONTENT_H)
	scroll.add_child(content)
	var canvas := MapCanvas.new()
	canvas.size = Vector2(MAP_CONTENT_W, MAP_CONTENT_H)
	for i in range(map_nodes.size()):
		var node: Dictionary = map_nodes[i]
		for link in node.links:
			canvas.links.append([i, link])
	canvas.points = positions
	content.add_child(canvas)
	var first_btn: Button = null
	for i in range(map_nodes.size()):
		var node: Dictionary = map_nodes[i]
		var pos: Vector2 = positions[i]
		var available := _is_node_available(i)
		var btn := Button.new()
		btn.position = pos - Vector2(29, 29)
		btn.size = Vector2(58, 58)
		btn.text = ""
		btn.disabled = not available and not node.done
		btn.add_theme_stylebox_override("normal", _node_stylebox(node, available))
		btn.add_theme_stylebox_override("hover", _node_stylebox(node, true))
		btn.add_theme_stylebox_override("pressed", _node_stylebox(node, true))
		btn.add_theme_stylebox_override("disabled", _node_stylebox(node, false))
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.add_child(center)
		var icon_path := _node_icon_path(node.type)
		if icon_path != "":
			var icon := TextureRect.new()
			icon.texture = load(icon_path)
			icon.custom_minimum_size = Vector2(44, 44)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			center.add_child(icon)
		else:
			var glyph := _node_glyph(node)
			if glyph != "":
				var gl := _make_label(glyph, 24, Color("#f4e9d2"))
				center.add_child(gl)
		_ignore_mouse_deep(center)
		var frame := GREEK_OVERLAY.new()
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.frame_color = _node_frame_color(node, available)
		frame.frame_width = 2.0
		btn.add_child(frame)
		if available:
			btn.pressed.connect(_on_map_node.bind(i))
			if first_btn == null:
				first_btn = btn
		content.add_child(btn)
	if first_btn != null:
		first_btn.grab_focus()
	var cur := _current_node_idx()
	var target_y := MAP_CONTENT_H
	if cur >= 0:
		var frontier_row: int = map_nodes[cur].row + 1
		target_y = 60.0 + (12.0 - float(frontier_row)) * 103.0
	var scroll_y := clampf(target_y - 300.0, 0.0, MAP_CONTENT_H - 600.0)
	scroll.set_deferred("scroll_vertical", scroll_y)
	scroll.set_deferred("scroll_horizontal", (MAP_CONTENT_W - 1280.0) * 0.5)
	var hint := _make_label("Frecce: scorri — Tab: cambia nodo — Invio: seleziona. Partenza in basso, boss in cima.", 15, Color("#81758e"))
	hint.position = Vector2(430, 690)
	hint.size = Vector2(420, 22)
	box.add_child(hint)

func _on_map_node(idx: int) -> void:
	if not _is_node_available(idx):
		return
	current_node_idx = idx
	var node: Dictionary = map_nodes[idx]
	current_node_type = node.type
	match node.type:
		"battle", "elite", "boss":
			_enter_node_battle(node)
		"rest":
			player_hp = mini(player_max_hp, player_hp + int(ceil(player_max_hp * 0.3)))
			_finish_node()
		"treasure":
			player_max_hp += 10
			player_hp += 10
			_finish_node()
		"chest":
			_open_chest()
		"event":
			_show_event()
		"shop":
			_show_shop()

func _finish_node() -> void:
	map_nodes[current_node_idx].done = true
	current_node_idx = -1
	current_node_type = ""
	_save_map()
	_show_map()

func _enter_node_battle(node: Dictionary) -> void:
	if node.type == "elite":
		enemy_kind = "minotaur"
		enemy_title = "MINOTAURO"
		enemy_hp = 80
	elif node.type == "boss":
		enemy_kind = "guardian"
		enemy_title = "GUARDIANO DEL TEMPIO · SIGNORE"
		enemy_hp = 90
	else:
		var roll := randf()
		if roll < 0.34:
			enemy_kind = "fauno"
			enemy_title = "FAUNO"
			enemy_hp = 45
		elif roll < 0.67:
			enemy_kind = "arpia"
			enemy_title = "ARPIA"
			enemy_hp = 50
		else:
			enemy_kind = "guardian"
			enemy_title = "GUARDIANO DEL TEMPIO"
			enemy_hp = 55
	enemy_max_hp = enemy_hp
	enemy_block = 0
	enemy_strength = 0
	enemy_fatigue = 0
	player_fatigue = 0
	enemy_counter = 0
	enemy_block_bonus = 0
	shield_cards_played = 0
	enemy_action_count = 0
	enemy_move_idx = 0
	turn_number = 1
	energy = 3
	player_block = 0
	player_buffs.clear()
	god_passive_used = false
	battle_finished = false
	battle_busy = false
	battle_ui_ready = false
	log_lines.clear()
	hand.clear()
	_build_draw_pile()
	_draw_cards(5)
	relic_turns.clear()
	if player_relics.has("egida_fato"):
		relic_turns["egida_fato"] = randi_range(2, 5)
	if player_relics.has("posizione_medea"):
		relic_turns["posizione_medea"] = randi_range(2, 5)
	if player_relics.has("acqua_lete"):
		enemy_fatigue += 3
		_add_log("Lethe: il nemico inizia con 3 Stanchezza.")
	if player_relics.has("cote"):
		player_buffs["strength"] = int(player_buffs.get("strength", 0)) + 3
		_add_log("Cote: inizi lo scontro con 3 Forza.")
	_add_log("Il %s si erge davanti a te." % enemy_title.to_lower())
	_show_battle()

func _open_chest() -> void:
	var pool: Array = []
	for rid in RELICS.keys():
		if not player_relics.has(rid):
			pool.append(rid)
	var text := ""
	if pool.is_empty():
		run_gold += 25
		text = "Il forziere è vuoto: +25 oro."
	else:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var rid: String = pool[rng.randi() % pool.size()]
		var r: Dictionary = _grant_relic(rid)
		text = "Reliquia trovata: %s\n%s" % [r.name, r.desc]
	_save_run()
	_show_event_result(text)

func _grant_relic(rid: String) -> Dictionary:
	player_relics.append(rid)
	var r: Dictionary = RELICS[rid]
	if r.has("max_hp"):
		player_max_hp += int(r.max_hp)
	if r.has("heal"):
		player_hp = mini(player_max_hp, player_hp + int(r.heal))
	_save_run()
	return r

func _grant_random_relic() -> Dictionary:
	var pool: Array = []
	for rid in RELICS.keys():
		if not player_relics.has(rid):
			pool.append(rid)
	if pool.is_empty():
		return {}
	return _grant_relic(pool[randi() % pool.size()])

func _event_image(event: Dictionary) -> Texture2D:
	for ext in ["png", "jpg", "jpeg", "webp", "svg"]:
		var p: String = "res://assets/events/%s.%s" % [String(event.id), ext]
		if ResourceLoader.exists(p):
			return load(p)
	return null

func _show_event() -> void:
	var event: Dictionary = EVENTS[randi() % EVENTS.size()]
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tex := _event_image(event)
	var bg := TextureRect.new()
	if tex != null:
		bg.texture = tex
	else:
		bg.texture = TEX_BACKGROUND
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(560, 0)
	_greek_panel(panel, Color("#241d38"), Color("#9c7fc4"))
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(right)
	right.add_child(_make_label(String(event.name).to_upper(), 26, Color("#e9d5ff")))
	right.add_child(_make_label(String(event.desc), 16, Color("#cbb9e8")))
	for choice in event.choices:
		var c: Dictionary = choice
		var cost := int(c.get("cost_gold", 0))
		var label_text: String = String(c.label)
		if cost > 0:
			label_text += "  (%d oro)" % cost
		var btn := _make_button(label_text, func(): pass, Vector2(340, 46))
		btn.add_theme_font_size_override("font_size", 16)
		if cost > 0 and run_gold < cost:
			btn.disabled = true
		btn.pressed.connect(_on_event_choice.bind(overlay, c))
		right.add_child(btn)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	add_child(overlay)

func _on_event_choice(overlay: Control, choice: Dictionary) -> void:
	overlay.queue_free()
	_show_event_result(_apply_event_fx(choice))

func _apply_event_fx(choice: Dictionary) -> String:
	var fx: Dictionary = choice.get("fx", {})
	var cost := int(choice.get("cost_gold", 0))
	if cost > 0:
		run_gold -= cost
	var parts: Array = []
	if fx.has("max_hp"):
		var m := int(fx.max_hp)
		player_max_hp = maxi(1, player_max_hp + m)
		player_hp = mini(player_hp, player_max_hp)
		parts.append("%s%d vita massima" % ["+" if m >= 0 else "", m])
	if fx.has("heal"):
		player_hp = mini(player_max_hp, player_hp + int(fx.heal))
		parts.append("+%d vita" % int(fx.heal))
	if fx.has("damage"):
		player_hp = maxi(1, player_hp - int(fx.damage))
		parts.append("-%d vita" % int(fx.damage))
	if fx.has("gold"):
		var g := int(fx.gold)
		run_gold += g
		parts.append("%s%d oro" % ["+" if g >= 0 else "", g])
	if fx.has("relic"):
		var r := _grant_random_relic()
		if r.is_empty():
			parts.append("nessuna reliquia disponibile")
		else:
			parts.append("Reliquia: %s" % r.name)
	if fx.has("card"):
		var c := _roll_card_reward()
		if c.is_empty():
			parts.append("nessuna carta disponibile")
		else:
			run_bonus_card_ids.append(c.id)
			parts.append("Carta: %s" % c.name)
	_save_run()
	var result := String(choice.get("result", "Nulla accade."))
	if not parts.is_empty():
		result += "\n" + ", ".join(parts)
	return result

func _show_event_result(text: String) -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(460, 0)
	_greek_panel(panel, Color("#241d38"), Color("#d4af37"))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	vbox.add_child(_make_label("EVENTO", 24, Color("#f0c66b")))
	var body := _make_label(text, 18)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(body)
	vbox.add_child(_make_button("Continua", func(): overlay.queue_free(); _finish_node(), Vector2(220, 50)))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	add_child(overlay)

func _show_shop() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(480, 0)
	_greek_panel(panel, Color("#241d38"), Color("#c4b07f"))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	vbox.add_child(_make_label("NEGOZIO DEL TEMPIO", 24, Color("#f0c66b")))
	vbox.add_child(_make_label("Oro: %d" % run_gold, 18, Color("#fcd34d")))
	var buy_bless: Button
	buy_bless = _make_button("Benedizione — +10 vita massima (40 oro)", func():
		if run_gold >= 40:
			run_gold -= 40
			player_max_hp += 10
			player_hp += 10
			buy_bless.disabled = true
			_refresh_shop_gold(vbox)
	, Vector2(380, 50))
	vbox.add_child(buy_bless)
	vbox.add_child(_make_button("Abbandona il negozio", func(): overlay.queue_free(); _finish_node(), Vector2(220, 50)))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	add_child(overlay)

func _refresh_shop_gold(vbox: VBoxContainer) -> void:
	for child in vbox.get_children():
		if child is Label and "Oro:" in child.text:
			child.text = "Oro: %d" % run_gold

class MapCanvas extends Control:
	var links: Array = []
	var points: Dictionary = {}
	func _draw() -> void:
		for link in links:
			if points.has(link[0]) and points.has(link[1]):
				draw_line(points[link[0]], points[link[1]], Color(0.85, 0.7, 0.3, 0.45), 3.0)

func _deck_pool(god_name: String) -> Array:
	var pool: Array = []
	for card in CARD_POOL:
		var gods: Array = card.get("gods", [])
		if gods.is_empty() or gods.has(god_name):
			pool.append(card)
	for rid in run_bonus_card_ids:
		for card in REWARD_POOL:
			if card.id == rid:
				var gods2: Array = card.get("gods", [])
				if gods2.is_empty() or gods2.has(god_name):
					pool.append(card)
	return pool

func _build_draw_pile() -> void:
	draw_pile.clear()
	discard_pile.clear()
	for card in _deck_pool(selected_god):
		draw_pile.append(card.duplicate(true))
	draw_pile.shuffle()

func _reshuffle_discard() -> bool:
	if discard_pile.is_empty():
		return false
	draw_pile = discard_pile
	discard_pile = []
	draw_pile.shuffle()
	return true

func _rebuild_piles_excluding_hand() -> void:
	draw_pile.clear()
	discard_pile.clear()
	var bag: Array = []
	for card in _deck_pool(selected_god):
		bag.append(card.duplicate(true))
	for hand_card in hand:
		for i in range(bag.size()):
			if bag[i].id == hand_card.id:
				bag.remove_at(i)
				break
	bag.shuffle()
	draw_pile = bag

func _draw_cards(amount: int) -> void:
	for i in range(amount):
		if draw_pile.is_empty() and not _reshuffle_discard():
			break
		var card: Dictionary = draw_pile.pop_back()
		card["_new"] = true
		hand.append(card)
		if player_buffs.get("free_draw", false) and not card.get("free_cost", false):
			card["free_cost"] = true
			player_buffs.erase("free_draw")
			_add_log("Previsione: %s costa 0 questo turno." % card.name)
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
	battle_box = box
	_build_relic_bar(box)
	var god_color: Color = GODS[selected_god].color
	var subtitle := _make_label(selected_god, 18, god_color)
	subtitle.add_theme_constant_override("outline_size", 6)
	subtitle.position = Vector2(490, 8)
	subtitle.size = Vector2(300, 26)
	box.add_child(subtitle)
	status_label = _make_label("", 20, Color("#f0c66b"))
	status_label.position = Vector2(490, 36)
	status_label.size = Vector2(300, 28)
	box.add_child(status_label)
	var pile_bar := HBoxContainer.new()
	pile_bar.position = Vector2(490, 60)
	pile_bar.add_theme_constant_override("separation", 10)
	box.add_child(pile_bar)
	pile_draw_button = _make_button("", func(): _show_pile_viewer("MAZZO", draw_pile), Vector2(130, 34))
	pile_discard_button = _make_button("", func(): _show_pile_viewer("CIMITERIO", discard_pile), Vector2(150, 34))
	pile_draw_button.add_theme_font_size_override("font_size", 14)
	pile_discard_button.add_theme_font_size_override("font_size", 14)
	pile_bar.add_child(pile_draw_button)
	pile_bar.add_child(pile_discard_button)
	var player_hp := _make_hp_bar(310)
	player_hp_bar = player_hp
	player_hp.wrap.position = Vector2(30, 178)
	box.add_child(player_hp.wrap)
	player_counter_badge = HFlowContainer.new()
	player_counter_badge.position = Vector2(30, 118)
	player_counter_badge.size = Vector2(310, 58)
	player_counter_badge.add_theme_constant_override("h_separation", 4)
	player_counter_badge.add_theme_constant_override("v_separation", 4)
	box.add_child(player_counter_badge)
	var player_art := _make_art(GOD_ART_FULL[selected_god], Vector2(310, 360))
	player_art_wrap = player_art[0]
	player_art_wrap.position = Vector2(30, 215)
	player_mover = player_art[1]
	player_sprite_rect = player_mover.get_child(0) as TextureRect
	box.add_child(player_art_wrap)
	var enemy_texture := _enemy_texture()
	var enemy_size := Vector2(430, 300) if enemy_kind == "fauno" else Vector2(540, 360)
	var enemy_art := _make_art(enemy_texture, enemy_size)
	enemy_art_wrap = enemy_art[0]
	enemy_art_wrap.position = Vector2(725, 290) if enemy_kind == "fauno" else Vector2(720, 230)
	enemy_mover = enemy_art[1]
	enemy_sprite_rect = enemy_mover.get_child(0) as TextureRect
	box.add_child(enemy_art_wrap)
	var next_action := _enemy_next_action()
	var intent_text := ""
	if next_action.type == "charge":
		intent_text = "Caricamento +1"
	elif next_action.type == "heal":
		intent_text = "Baldoria +10"
	elif next_action.type == "block":
		intent_text = "Difesa +10"
	elif int(next_action.hits) > 1:
		intent_text = "Attacco %d x%d%s" % [int(next_action.dmg), int(next_action.hits), " + Maledizione" if next_action.get("curse", false) else ""]
	else:
		intent_text = "Attacco %d%s" % [int(next_action.dmg), " + Maledizione" if next_action.get("curse", false) else ""]
	var is_fauno := enemy_kind == "fauno"
	var label_x := 735.0 if is_fauno else 730.0
	var label_w := 410.0 if is_fauno else 520.0
	intent_label = _make_label(intent_text, 15, Color("#ff5340"))
	intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intent_label.position = Vector2(label_x, 204.0 if is_fauno else 118.0)
	intent_label.size = Vector2(label_w, 24)
	box.add_child(intent_label)
	enemy_label = _make_label("", 21)
	enemy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_label.add_theme_constant_override("outline_size", 6)
	enemy_label.add_theme_font_override("font", FONT_SPARTACUS)
	enemy_label.position = Vector2(label_x, 230.0 if is_fauno else 150.0)
	enemy_label.size = Vector2(label_w, 30)
	box.add_child(enemy_label)
	var enemy_bar_w := int(enemy_size.x) - (60 if enemy_kind == "fauno" else 20)
	var enemy_bar_y := 262.0 if enemy_kind == "fauno" else 184.0
	var enemy_hp := _make_hp_bar(enemy_bar_w)
	enemy_hp_bar = enemy_hp
	enemy_hp.wrap.position = Vector2(enemy_art_wrap.position.x + (enemy_size.x - enemy_bar_w) * 0.5, enemy_bar_y)
	box.add_child(enemy_hp.wrap)
	enemy_buff_badge = HFlowContainer.new()
	enemy_buff_badge.position = Vector2(enemy_art_wrap.position.x + (enemy_size.x - enemy_bar_w) * 0.5, 88.0 if not is_fauno else enemy_bar_y - 62.0)
	enemy_buff_badge.size = Vector2(enemy_bar_w, 58)
	enemy_buff_badge.add_theme_constant_override("h_separation", 4)
	enemy_buff_badge.add_theme_constant_override("v_separation", 4)
	box.add_child(enemy_buff_badge)
	hand_container = Control.new()
	hand_container.position = Vector2(284, 600)
	hand_container.size = Vector2(711, 235)
	box.add_child(hand_container)
	var menu_button := _make_button("Menu", _toggle_battle_menu, Vector2(120, 40))
	menu_button.position = Vector2(1140, 10)
	box.add_child(menu_button)
	var side_panel := GREEK_PANEL.new()
	side_panel.position = Vector2(1024, 58)
	side_panel.custom_minimum_size = Vector2(240, 0)
	_greek_panel(side_panel, Color("#1c1a26"), Color("#8a8296"), Vector4(10, 8, 10, 8))
	var side_box := VBoxContainer.new()
	side_box.add_theme_constant_override("separation", 6)
	side_panel.add_child(side_box)
	side_box.add_child(_make_button("Abbandona", _abandon_run, Vector2(224, 36)))
	side_box.add_child(_make_button("Vinci", func(): _finish_battle(true), Vector2(224, 36)))
	side_panel.visible = false
	box.add_child(side_panel)
	battle_menu_panel = side_panel
	end_turn_button = _make_button("Termina turno", _end_turn, Vector2(250, 52))
	end_turn_button.position = Vector2(1000, 636)
	box.add_child(end_turn_button)

func _make_hp_bar(bar_width: int) -> Dictionary:
	var wrap := Control.new()
	wrap.custom_minimum_size = Vector2(bar_width, 30)
	wrap.size = Vector2(bar_width, 30)
	var back := ColorRect.new()
	back.color = Color("#1c1a26")
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(back)
	var red := ColorRect.new()
	red.color = Color("#c0392b")
	red.position = Vector2(2, 2)
	red.size = Vector2(bar_width - 4, 26)
	wrap.add_child(red)
	var blue := ColorRect.new()
	blue.color = Color("#3a7bd5")
	blue.position = Vector2(bar_width - 2, 2)
	blue.size = Vector2(0, 26)
	wrap.add_child(blue)
	var text := _make_label("", 14, Color.WHITE)
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_color_override("font_outline_color", Color.BLACK)
	text.add_theme_constant_override("outline_size", 5)
	wrap.add_child(text)
	var block_text := _make_label("", 13, Color("#9cc4ff"))
	block_text.position = Vector2(bar_width - 64, 0)
	block_text.size = Vector2(60, 30)
	block_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	block_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	block_text.add_theme_color_override("font_outline_color", Color.BLACK)
	block_text.add_theme_constant_override("outline_size", 5)
	block_text.visible = false
	wrap.add_child(block_text)
	return {"wrap": wrap, "red": red, "blue": blue, "text": text, "block_text": block_text, "width": bar_width}

func _update_hp_bar(bar: Dictionary, hp: int, max_hp: int, block: int) -> void:
	var w: float = bar.width - 4
	var hp_frac := clampf(float(hp) / maxf(max_hp, 1), 0.0, 1.0)
	bar.red.size.x = w * hp_frac
	bar.red.size.y = 26
	var block_frac := clampf(float(block) / maxf(max_hp, 1), 0.0, 1.0)
	var blue_w := w * block_frac
	bar.blue.size.x = blue_w
	bar.blue.size.y = 26
	bar.blue.position.x = 2 + w - blue_w
	bar.text.text = "%d / %d" % [hp, max_hp]
	bar.block_text.text = "+%d" % block
	bar.block_text.visible = block > 0

func _float_damage(pos: Vector2, amount: int, color := Color("#ff6b5e")) -> void:
	if battle_box == null or amount <= 0:
		return
	var label := _make_label("-%d" % amount, 26, color)
	label.position = pos
	label.size = Vector2(140, 36)
	label.z_index = 20
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	battle_box.add_child(label)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", pos.y - 48, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(label.queue_free)

func _update_battle_ui() -> void:
	_update_hp_bar(player_hp_bar, player_hp, player_max_hp, player_block)
	_update_hp_bar(enemy_hp_bar, enemy_hp, enemy_max_hp, enemy_block)
	enemy_label.text = enemy_title
	var next_action := _enemy_next_action()
	var intent_text := ""
	if next_action.type == "charge":
		intent_text = "Caricamento +1"
	elif next_action.type == "heal":
		intent_text = "Baldoria +10"
	elif next_action.type == "block":
		intent_text = "Difesa +10"
	elif int(next_action.hits) > 1:
		intent_text = "Attacco %d x%d%s" % [int(next_action.dmg), int(next_action.hits), " + Maledizione" if next_action.get("curse", false) else ""]
	else:
		intent_text = "Attacco %d%s" % [int(next_action.dmg), " + Maledizione" if next_action.get("curse", false) else ""]
	intent_label.text = intent_text
	status_label.text = "Turno %d     Energia: %d / %d" % [turn_number, energy, 3 + int(player_buffs.get("energy_bonus", 0))]
	if pile_draw_button != null:
		pile_draw_button.text = "Mazzo (%d)" % draw_pile.size()
		pile_discard_button.text = "Cimitero (%d)" % discard_pile.size()
	if end_turn_button != null:
		end_turn_button.disabled = battle_finished or battle_busy
	if player_counter_badge != null:
		for ch in player_counter_badge.get_children():
			ch.queue_free()
		var bb := int(player_buffs.get("block_bonus", 0))
		var ca := int(player_buffs.get("counterattack", 0))
		if bb > 0:
			_make_buff_chip(player_counter_badge, TEX_RAYS, bb, "Luce di Giustizia: le carte che applicano scudi danno +%d, per il resto della battaglia." % bb)
		if ca > 0:
			_make_buff_chip(player_counter_badge, TEX_SPIKE_SHIELD, ca, "Spike: quando il nemico attacca, subisce %d danni (solo questo turno)." % ca)
		if player_buffs.get("keep_block", false):
			_make_buff_chip(player_counter_badge, CARD_KIND_ICONS["block"], -1, "Egida Perenne: i tuoi scudi non si azzerano a fine turno.")
		if player_buffs.get("reflect", false):
			_make_buff_chip(player_counter_badge, TEX_RAYS, -1, "Riflesso: il nemico subisce tanto danno quanto ne infligge in questo turno.")
		var db := int(player_buffs.get("double_block", 0))
		if db > 0:
			_make_buff_chip(player_counter_badge, TEX_RAYS, db, "Equilibrio: le prossime carte che danno scudi li raddoppiano.")
		if player_buffs.get("free_draw", false):
			_make_buff_chip(player_counter_badge, TEX_RAYS, -1, "Previsione: la prossima carta pescata costa 0.")
		if player_fatigue > 0:
			_make_buff_chip(player_counter_badge, TEX_FATIGUE, player_fatigue, "Stanchezza: le tue carte d'attacco infliggono -%d danni." % player_fatigue, true)
		var pstr := int(player_buffs.get("strength", 0))
		if pstr > 0:
			_make_buff_chip(player_counter_badge, CARD_KIND_ICONS["attack"], pstr, "Forza: le tue carte d'attacco infliggono +%d danni." % pstr)
		if player_buffs.get("fatigue_on_hit", false):
			_make_buff_chip(player_counter_badge, TEX_FATIGUE, -1, "Difesa Pesante: quando il nemico attacca, ottiene 1 Stanchezza.")
		var bpe := int(player_buffs.get("block_per_energy", 0))
		if bpe > 0:
			_make_buff_chip(player_counter_badge, TEX_SHIELD, bpe, "Oculatezza: alla fine del turno, ogni energia inutilizzata dà %d scudi." % bpe)
		var drawb := int(player_buffs.get("draw_bonus", 0))
		if drawb > 0:
			_make_buff_chip(player_counter_badge, CARD_KIND_ICONS["block"], drawb, "Lungimiranza: peschi %d carte extra a inizio turno." % drawb)
		var eb := int(player_buffs.get("energy_bonus", 0))
		if eb > 0:
			_make_buff_chip(player_counter_badge, TEX_ENERGY_ICON, eb, "Inesaustibile: ottieni %d energia extra a ogni turno." % eb)
		var fb := int(player_buffs.get("fatigue_block", 0))
		if fb > 0:
			_make_buff_chip(player_counter_badge, TEX_FATIGUE, fb, "Prevenzione: ogni volta che applichi Stanchezza a un nemico, ottieni %d scudi." % fb)
		var sob := int(player_buffs.get("spike_on_block", 0))
		if sob > 0:
			_make_buff_chip(player_counter_badge, TEX_SPIKE_SHIELD, sob, "Astuzia: ogni volta che ottieni scudi, ottieni anche %d Spike." % sob)
		if player_buffs.get("half_damage_block", false):
			_make_buff_chip(player_counter_badge, TEX_SHIELD, -1, "Moderazione: i tuoi attacchi infliggono la metà dei danni, la parte tagliata diventa scudo. Non puoi giocare carte scudo.")
	if enemy_buff_badge != null:
		for ch in enemy_buff_badge.get_children():
			ch.queue_free()
		if enemy_kind == "minotaur" and enemy_strength > 0:
			_make_buff_chip(enemy_buff_badge, CARD_KIND_ICONS["attack"], enemy_strength, "Forza del Minotauro: i suoi attacchi infliggono +%d danni." % enemy_strength)
		if enemy_fatigue > 0:
			_make_buff_chip(enemy_buff_badge, TEX_FATIGUE, enemy_fatigue, "Stanchezza: i suoi attacchi infliggono -%d danni." % enemy_fatigue, true)
		if enemy_counter > 0:
			_make_buff_chip(enemy_buff_badge, TEX_SPIKE_SHIELD, enemy_counter, "Spike: quando attacchi, subisci %d danni." % enemy_counter, true)
		if enemy_block_bonus > 0:
			_make_buff_chip(enemy_buff_badge, TEX_SHIELD, enemy_block_bonus, "Difesa: i suoi scudi aumentano di %d." % enemy_block_bonus)
	_render_hand()
	_save_run()

func _build_relic_bar(box: Control) -> void:
	if player_relics.is_empty():
		return
	var bar := HBoxContainer.new()
	bar.position = Vector2(12, 8)
	bar.add_theme_constant_override("separation", 6)
	for rid in player_relics:
		var r: Dictionary = RELICS.get(rid, {})
		if r.is_empty():
			continue
		var p := Panel.new()
		p.custom_minimum_size = Vector2(36, 36)
		p.add_theme_stylebox_override("panel", _panel_stylebox(Color("#241d38"), Color("#c4b07f"), 1, 8))
		var tr := TextureRect.new()
		tr.texture = load(r.icon)
		tr.position = Vector2(7, 7)
		tr.size = Vector2(22, 22)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(tr)
		if relic_turns.has(rid):
			var num := _make_label(str(relic_turns[rid]), 10, Color("#f4d58d"))
			num.position = Vector2(21, 23)
			num.size = Vector2(15, 13)
			num.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p.add_child(num)
		p.mouse_entered.connect(_show_relic_tip.bind(rid, p))
		p.mouse_exited.connect(func():
			if relic_tip != null and is_instance_valid(relic_tip):
				relic_tip.visible = false)
		bar.add_child(p)
	box.add_child(bar)

func _show_relic_tip(rid: String, anchor: Control) -> void:
	if battle_box == null:
		return
	if relic_tip == null or not is_instance_valid(relic_tip):
		relic_tip = null
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _panel_stylebox(Color("#1c1430"), Color("#c4b07f"), 2, 10, Vector4(12, 8, 12, 8)))
		panel.z_index = 40
		var label := _make_label("", 13, Color("#e9e2ff"))
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(230, 0)
		panel.add_child(label)
		battle_box.add_child(panel)
		relic_tip = panel
	var r: Dictionary = RELICS[rid]
	var label := relic_tip.get_child(0) as Label
	label.text = "%s\n%s" % [r.name, r.desc]
	var gp: Vector2 = anchor.get_global_position()
	relic_tip.position = Vector2(clampf(gp.x - 90, 10, 1000), clampf(gp.y + 44, 10, 560))
	relic_tip.visible = true

func _make_buff_chip(parent: Control, icon_tex: Texture2D, value: int, tip: String, debuff := false) -> void:
	var chip := PanelContainer.new()
	chip.custom_minimum_size = Vector2(46, 26)
	var chip_bg := Color("#2a1418") if debuff else Color("#142a1e")
	var chip_border := Color("#c25b5b") if debuff else Color("#4fae62")
	var chip_text := Color("#e2a07e") if debuff else Color("#7ee2a0")
	chip.add_theme_stylebox_override("panel", _panel_stylebox(chip_bg, chip_border, 1, 6, Vector4(4, 1, 4, 1)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 3)
	var tr := TextureRect.new()
	tr.texture = icon_tex
	tr.custom_minimum_size = Vector2(14, 14)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(tr)
	if value >= 0:
		var lb := _make_label(str(value), 12, chip_text)
		row.add_child(lb)
	chip.add_child(row)
	_ignore_mouse_deep(row)
	chip.mouse_entered.connect(func(): _show_buff_tip(tip, chip))
	chip.mouse_exited.connect(func():
		if buff_tip != null and is_instance_valid(buff_tip):
			buff_tip.visible = false)
	parent.add_child(chip)

func _show_buff_tip(text: String, anchor: Control) -> void:
	if battle_box == null:
		return
	if buff_tip == null or not is_instance_valid(buff_tip):
		buff_tip = null
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _panel_stylebox(Color("#1c1430"), Color("#7ee2a0"), 2, 10, Vector4(12, 8, 12, 8)))
		panel.z_index = 40
		var label := _make_label("", 13, Color("#e9e2ff"))
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(240, 0)
		panel.add_child(label)
		battle_box.add_child(panel)
		buff_tip = panel
	var label := buff_tip.get_child(0) as Label
	label.text = text
	var gp: Vector2 = anchor.get_global_position()
	buff_tip.position = Vector2(clampf(gp.x - 100, 10, 1000), clampf(gp.y + 40, 10, 560))
	buff_tip.visible = true

func _show_pile_viewer(title_text: String, cards: Array) -> void:
	if battle_box == null:
		return
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 30
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(980, 0)
	_greek_panel(panel, Color("#241d38"), Color("#c4b07f"), Vector4(20, 16, 20, 16))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	vbox.add_child(_make_label(title_text, 24, Color("#f0c66b")))
	if cards.is_empty():
		vbox.add_child(_make_label("Nessuna carta.", 17, Color("#b9adc9")))
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(0, 260)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vbox.add_child(scroll)
		var pile_margin := MarginContainer.new()
		pile_margin.add_theme_constant_override("margin_top", 10)
		pile_margin.add_theme_constant_override("margin_bottom", 8)
		pile_margin.add_theme_constant_override("margin_left", 10)
		pile_margin.add_theme_constant_override("margin_right", 10)
		scroll.add_child(pile_margin)
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		for card in cards:
			row.add_child(_make_static_card(card))
		pile_margin.add_child(row)
	vbox.add_child(_make_button("Chiudi", func(): overlay.queue_free(), Vector2(200, 46)))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	battle_box.add_child(overlay)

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
			bg = theme.outer.darkened(0.45)
			border_color = theme.border.darkened(0.35)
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

func _greek_panel(panel: PanelContainer, bg: Color, border: Color, margins := Vector4(20, 16, 20, 16)) -> void:
	panel.add_theme_stylebox_override("panel", _panel_stylebox(bg, border, 2, 4, margins))
	panel.set("frame_color", border)

func _render_hand() -> void:
	hand_buttons.clear()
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
		card_button.mouse_entered.connect(_on_card_hover.bind(card_button, card, true))
		card_button.mouse_exited.connect(_on_card_hover.bind(card_button, card, false))
		var is_new: bool = card.get("_new", false)
		if is_new:
			card.erase("_new")
			card_button.modulate.a = 0.0
			card_button.position.y += 110
		hand_container.add_child(card_button)
		hand_buttons.append(card_button)
		if is_new:
			var draw_tween := card_button.create_tween()
			draw_tween.set_parallel(true)
			draw_tween.tween_property(card_button, "position:y", 0.0, 0.35).set_delay(index * 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			draw_tween.tween_property(card_button, "modulate:a", 1.0, 0.25).set_delay(index * 0.07)

func _ignore_mouse_deep(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse_deep(child)

var _desc_font_cache: Font = null

func _get_desc_font() -> Font:
	if _desc_font_cache == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Georgia", "Times New Roman", "serif"])
		f.font_weight = 400
		_desc_font_cache = f
	return _desc_font_cache

func _build_card_frame(card_button: Button, card: Dictionary, theme: Dictionary) -> void:
	card_button.custom_minimum_size = CARD_SIZE
	card_button.size = CARD_SIZE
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
	var card_slug := String(card.get("id", card.name)).to_snake_case()
	var art_path := ""
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var candidate: String = CARD_ART_DIR + card_slug + "." + ext
		if ResourceLoader.exists(candidate) or FileAccess.file_exists(candidate) or FileAccess.file_exists(candidate):
			art_path = candidate
			break
	if art_path != "":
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
	desc_panel.clip_contents = true
	desc_panel.add_theme_stylebox_override("panel", _panel_stylebox(theme.text_bg, theme.border, 1, 4, Vector4(6, 7, 6, 7)))
	var desc_text := String(card.get("description", ""))
	if String(card.get("id", "")) == "pioggia_di_lance" and battle_ui_ready:
		desc_text += "\nScudi giocati: %d — danni: %d" % [shield_cards_played, shield_cards_played * 3]
	var fsize := 12
	var tlen := desc_text.length()
	if tlen > 120:
		fsize = 9
	elif tlen > 90:
		fsize = 10
	elif tlen > 60:
		fsize = 11
	var desc_center := CenterContainer.new()
	desc_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var desc_label := RichTextLabel.new()
	desc_label.bbcode_enabled = true
	desc_label.scroll_active = false
	desc_label.fit_content = true
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.custom_minimum_size = Vector2(128, 0)
	desc_label.add_theme_font_override("normal_font", _get_desc_font())
	desc_label.add_theme_font_size_override("normal_font_size", int(round(fsize * 1.18)))
	desc_label.add_theme_color_override("default_color", theme.text)
	desc_label.text = _tinted_desc(card, desc_text)
	desc_center.add_child(desc_label)
	desc_panel.add_child(desc_center)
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

func _card_keyword(card: Dictionary) -> String:
	var kw := String(card.get("keyword", ""))
	if kw != "" and KEYWORDS.has(kw):
		return kw
	var text := String(card.get("name", "")) + " " + String(card.get("description", ""))
	for k in KEYWORDS.keys():
		if text.contains(k):
			return k
	return ""

func _on_card_hover(card_button: Button, card: Dictionary, entered: bool) -> void:
	if entered:
		hand_container.move_child(card_button, hand_container.get_child_count() - 1)
		var kw := _card_keyword(card)
		if kw != "":
			_show_keyword_tooltip(kw, card_button)
	elif keyword_tooltip != null:
		keyword_tooltip.visible = false
	var tw := card_button.create_tween()
	tw.tween_property(card_button, "position:y", -HAND_RAISE if entered else 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _show_keyword_tooltip(keyword: String, card_button: Button) -> void:
	if battle_box == null:
		return
	if keyword_tooltip == null or not is_instance_valid(keyword_tooltip):
		keyword_tooltip = null
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _panel_stylebox(Color("#1c1430"), Color("#a78bfa"), 2, 10, Vector4(12, 8, 12, 8)))
		panel.z_index = 40
		var label := _make_label("", 13, Color("#e9e2ff"))
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(220, 0)
		panel.add_child(label)
		battle_box.add_child(panel)
		keyword_tooltip = panel
	var label := keyword_tooltip.get_child(0) as Label
	label.text = "%s: %s" % [keyword, KEYWORDS[keyword]]
	var card_pos: Vector2 = card_button.position + hand_container.position
	var tip_x := card_pos.x + CARD_SIZE.x + 10
	if tip_x + 250 > 1280:
		tip_x = card_pos.x - 260
	keyword_tooltip.position = Vector2(clampf(tip_x, 10, 1050), clampf(card_pos.y - 40, 10, 560))
	keyword_tooltip.visible = true

func _play_card(index: int) -> void:
	if battle_finished or battle_busy or index < 0 or index >= hand.size():
		return
	var card: Dictionary = hand[index]
	if player_buffs.get("half_damage_block", false) and card.kind == "block":
		_add_log("%s: non puoi giocare carte che danno scudi." % card.name)
		return
	var cost := int(card.cost)
	if card.get("free_cost", false):
		cost = 0
	if energy < cost:
		return
	energy -= cost
	var value := int(card.get("value", 0))
	match card.kind:
		"attack":
			_play_player_attack_anim()
			value = _attack_effective_value(card)
			if player_buffs.get("half_damage_block", false):
				var gained := _attack_effective_value(card, false) - value
				if gained > 0:
					player_block += gained
					_on_block_gained()
					_add_log("%s: la metà del danno diventa %d scudi." % [card.name, gained])
			var hits := int(card.get("hits", 1))
			var dealt := 0
			for i in range(hits):
				var hit_value := value
				if i == 0 and selected_god == "Zeus" and not god_passive_used:
					hit_value += 2
					god_passive_used = true
				var damage := maxi(0, hit_value - enemy_block)
				enemy_block = maxi(0, enemy_block - hit_value)
				enemy_hp -= damage
				dealt += damage
				_float_damage(Vector2(1010, 360), damage)
				if enemy_hp <= 0:
					break
			if dealt > 0:
				_screen_shake(4.0)
			_add_log("%s: %d danni al Guardiano." % [card.name, dealt])
			if selected_god == "Atena" and not god_passive_used:
				player_block += 3
				_on_block_gained()
				god_passive_used = true
			if card.has("fatigue"):
				enemy_fatigue += int(card.fatigue)
				_add_log("%s: applica %d Stanchezza." % [card.name, int(card.fatigue)])
				_enemy_fatigued()
			if card.has("self_block"):
				player_block += int(card.self_block)
				_on_block_gained()
				_add_log("%s: ottieni %d scudi." % [card.name, int(card.self_block)])
			if card.has("self_fatigue"):
				player_fatigue += int(card.self_fatigue)
				_add_log("%s: la fatica ti opprime (%d Stanchezza)." % [card.name, int(card.self_fatigue)])
			if enemy_counter > 0:
				var cdmg := maxi(0, enemy_counter - player_block)
				player_block = maxi(0, player_block - enemy_counter)
				player_hp -= cdmg
				_float_damage(Vector2(160, 330), cdmg)
				_add_log("Il nemico contrattacca: %d danni." % cdmg)
				enemy_counter -= 1
		"block":
			value = _block_effective_value(card)
			var dbl := int(player_buffs.get("double_block", 0))
			if dbl > 0:
				player_buffs["double_block"] = dbl - 1
			if card.has("bonus_block") and player_block >= int(card.get("bonus_block_req", 10)):
				_add_log("%s: i tuoi scudi precedenti alimentano la difesa!" % card.name)
			if selected_god == "Poseidone" and not god_passive_used:
				god_passive_used = true
			player_block += value
			shield_cards_played += 1
			_on_block_gained()
			if card.has("counter"):
				player_buffs["counterattack"] = int(player_buffs.get("counterattack", 0)) + int(card.counter)
			_add_log("%s: ottieni %d scudi." % [card.name, value])
		"curse":
			_add_log("Scarti l'Ombra del Fauno: avoids the Ritorsione.")
		"power":
			match String(card.get("effect", "")):
				"free_draw":
					player_buffs["free_draw"] = true
					_add_log("%s: la prossima carta pescata costerà 0." % card.name)
				"fatigue_on_hit":
					player_buffs["fatigue_on_hit"] = true
					_add_log("%s: il nemico sarà affaticato ad ogni attacco." % card.name)
				"energy_gain":
					energy += int(card.get("value", 0))
					_add_log("%s: ottieni %d energia." % [card.name, int(card.get("value", 0))])
				"block_per_energy":
					player_buffs["block_per_energy"] = int(card.get("value", 9))
					_add_log("%s: l'energia inutilizzata diventerà scudo." % card.name)
				"draw_bonus":
					player_buffs["draw_bonus"] = int(player_buffs.get("draw_bonus", 0)) + int(card.get("value", 1))
					_add_log("%s: peschi carte extra a inizio turno." % card.name)
				"energy_bonus":
					player_buffs["energy_bonus"] = int(player_buffs.get("energy_bonus", 0)) + int(card.get("value", 1))
					_add_log("%s: avrai energia extra a ogni turno." % card.name)
				"fatigue_block":
					player_buffs["fatigue_block"] = int(card.get("value", 2))
					_add_log("%s: gli scudi ti proteggeranno dalla fatica." % card.name)
				"spike_on_block":
					player_buffs["spike_on_block"] = int(card.get("value", 1))
					_add_log("%s: i tuoi scudi nutriranno il tuo Spike." % card.name)
				"keep_block":
					player_buffs["keep_block"] = true
					_add_log("%s: i tuoi scudi non si azzerano più." % card.name)
				"half_damage_block":
					player_buffs["half_damage_block"] = true
					_add_log("%s: i danni si dimezzano e diventano scudo, ma niente carte scudo." % card.name)
				_:
					player_buffs["block_bonus"] = int(player_buffs.get("block_bonus", 0)) + value
					_add_log("%s: i tuoi scudi aumentano di %d." % [card.name, value])
		"skill":
			match String(card.get("effect", "")):
				"keep_block":
					player_buffs["keep_block"] = true
					_add_log("%s: i tuoi scudi non si azzerano più." % card.name)
				"free_draw":
					player_buffs["free_draw"] = true
					_add_log("%s: la prossima carta pescata costerà 0." % card.name)
				"reflect":
					player_buffs["reflect"] = true
					_add_log("%s: il nemico subirà il danno che ti infligge." % card.name)
				"equilibrio":
					var others: Array = []
					for i in range(hand.size()):
						if i != index:
							others.append(i)
					if not others.is_empty():
						var victim: int = others[randi() % others.size()]
						var victim_card: Dictionary = hand[victim]
						hand.remove_at(victim)
						if victim < hand_buttons.size():
							hand_buttons.remove_at(victim)
						if victim < index:
							index -= 1
						discard_pile.append(victim_card)
						_add_log("%s: scarti una carta." % card.name)
					player_buffs["double_block"] = int(player_buffs.get("double_block", 0)) + 1
					_add_log("%s: la prossima carta che dà scudi li raddoppia." % card.name)
				"spike_last":
					player_buffs["spike_last"] = int(player_buffs.get("spike_last", 0)) + 1
					_add_log("%s: il tuo Spike durerà un turno in più." % card.name)
				"fatigue_enemy":
					var f := int(card.get("value", 3))
					enemy_fatigue += f
					player_fatigue += f
					_add_log("%s: tutti subiscono %d Stanchezza." % [card.name, f])
					_enemy_fatigued()
				"cleanse":
					var options: Array = []
					if player_fatigue > 0:
						options.append("fatigue")
					if options.is_empty():
						_add_log("%s: nessun debuff da eliminare." % card.name)
					else:
						var removed := mini(int(card.get("value", 4)), player_fatigue)
						player_fatigue -= removed
						_add_log("%s: elimini %d Stanchezza." % [card.name, removed])
				"partizione":
					for k in ["block_bonus", "double_block"]:
						var v := int(player_buffs.get(k, 0))
						var keep := int(ceil(v / 2.0))
						player_buffs[k] = keep
						enemy_block_bonus += v - keep
					for k in ["counterattack", "spike_last"]:
						var v := int(player_buffs.get(k, 0))
						var keep := int(ceil(v / 2.0))
						player_buffs[k] = keep
						enemy_counter += v - keep
					var foe := enemy_strength
					var foe_keep := int(ceil(foe / 2.0))
					enemy_strength = foe_keep
					if foe - foe_keep > 0:
						player_buffs["strength"] = int(player_buffs.get("strength", 0)) + (foe - foe_keep)
					var ec := enemy_counter
					var ec_keep := int(ceil(ec / 2.0))
					enemy_counter = ec_keep
					player_buffs["counterattack"] = int(player_buffs.get("counterattack", 0)) + (ec - ec_keep)
					var eb := enemy_block_bonus
					var eb_keep := int(ceil(eb / 2.0))
					enemy_block_bonus = eb_keep
					player_buffs["block_bonus"] = int(player_buffs.get("block_bonus", 0)) + (eb - eb_keep)
					var total_f := player_fatigue + enemy_fatigue
					player_fatigue = int(ceil(total_f / 2.0))
					enemy_fatigue = int(floor(total_f / 2.0))
					_add_log("%s: buff e debuff spartiti equamente." % card.name)
				"fatigue_cond":
					var f := int(card.get("value", 4))
					enemy_fatigue += f
					_add_log("%s: applica %d Stanchezza." % [card.name, f])
					_enemy_fatigued()
					if enemy_fatigue >= int(card.get("fatigue_req", 6)):
						var f2 := int(card.get("bonus_fatigue", 2))
						enemy_fatigue += f2
						_add_log("%s: il nemico è stremato: altre %d Stanchezza!" % [card.name, f2])
						_enemy_fatigued()
				"analisi":
					_show_analisi_picker()
					_add_log("%s: osservi il fondale del mazzo." % card.name)
				"provocazione":
					player_buffs["provocazione"] = player_hp
					_add_log("%s: il nemico vorrà sangue." % card.name)
	if selected_god == "Ade" and not god_passive_used:
		player_hp = mini(player_max_hp, player_hp + 1)
		god_passive_used = true
	var played_button: Button = null
	if index < hand_buttons.size():
		played_button = hand_buttons[index]
	hand.remove_at(index)
	if index < hand_buttons.size():
		hand_buttons.remove_at(index)
	card.erase("free_cost")
	if not card.get("exhaust", false):
		discard_pile.append(card)
	var finish_result := 0
	if enemy_hp <= 0:
		finish_result = 1
	elif player_hp <= 0:
		finish_result = -1
	if played_button != null and is_instance_valid(played_button):
		_animate_played_card(played_button, card, finish_result)
	elif finish_result != 0:
		_finish_battle(finish_result > 0)
	else:
		_update_battle_ui()

func _lock_battle_input() -> void:
	if end_turn_button != null:
		end_turn_button.disabled = true
	for b in hand_buttons:
		if is_instance_valid(b):
			b.disabled = true

func _animate_played_card(card_button: Button, card: Dictionary, finish_result: int) -> void:
	if battle_box == null or not is_instance_valid(card_button):
		if finish_result != 0:
			_finish_battle(finish_result > 0)
		else:
			_update_battle_ui()
		return
	battle_busy = true
	_lock_battle_input()
	card_button.disabled = true
	card_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_button.pivot_offset = card_button.size * 0.5
	card_button.reparent(battle_box)
	var center_local: Vector2 = battle_box.get_global_transform_with_canvas().affine_inverse() * Vector2(640, 360)
	var center_pos := center_local - card_button.size * 0.5
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(card_button, "position", center_pos, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(card_button, "scale", Vector2(1.12, 1.12), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(_card_play_phase2.bind(card_button, card, finish_result))

func _card_play_phase2(card_button: Button, card: Dictionary, finish_result: int) -> void:
	if not is_instance_valid(card_button):
		_end_card_animation(null, finish_result)
		return
	var tw := create_tween()
	if card.get("exhaust", false):
		var burn_pos: Vector2 = card_button.position + Vector2(0, -140)
		tw.set_parallel(true)
		tw.tween_property(card_button, "position", burn_pos, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(card_button, "modulate", Color(1.0, 0.35, 0.15, 0.0), 0.4)
		tw.tween_property(card_button, "scale", Vector2(0.7, 0.7), 0.4)
	else:
		var target_global := Vector2(1150, 640)
		if pile_discard_button != null and is_instance_valid(pile_discard_button):
			target_global = pile_discard_button.get_global_rect().get_center()
		var target_local: Vector2 = battle_box.get_global_transform_with_canvas().affine_inverse() * target_global
		var target_pos := target_local - card_button.size * 0.175
		tw.set_parallel(true)
		tw.tween_property(card_button, "position", target_pos, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(card_button, "scale", Vector2(0.35, 0.35), 0.28)
		tw.tween_property(card_button, "modulate:a", 0.0, 0.28)
	tw.chain().tween_callback(_end_card_animation.bind(card_button, finish_result))

func _end_card_animation(card_button: Button, finish_result: int) -> void:
	if card_button != null and is_instance_valid(card_button):
		card_button.queue_free()
	battle_busy = false
	if finish_result != 0:
		_finish_battle(finish_result > 0)
	else:
		_update_battle_ui()

func _enemy_kind_texture(want_attack: bool) -> Texture2D:
	if enemy_kind == "guardian":
		return null
	var dir := DirAccess.open("res://assets/enemies/" + enemy_kind)
	if dir == null:
		return null
	for f in dir.get_files():
		var is_attack := f.get_basename().to_lower().contains("attacco")
		if is_attack != want_attack:
			continue
		if ["png", "jpg", "jpeg", "webp"].has(f.get_extension().to_lower()):
			return load("res://assets/enemies/%s/%s" % [enemy_kind, f])
	return null

func _enemy_texture() -> Texture2D:
	var custom := _enemy_kind_texture(false)
	return custom if custom != null else TEX_ENEMY

func _toggle_battle_menu() -> void:
	if battle_menu_panel != null:
		battle_menu_panel.visible = not battle_menu_panel.visible

func _enemy_attack_texture() -> Texture2D:
	return _enemy_kind_texture(true)

func _play_enemy_attack_anim() -> void:
	if enemy_mover == null:
		return
	var attack_tex := _enemy_attack_texture()
	var base_tex := _enemy_texture()
	if attack_tex != null and enemy_sprite_rect != null:
		enemy_sprite_rect.texture = attack_tex
	var tw := enemy_mover.create_tween()
	tw.tween_property(enemy_mover, "position:x", -110.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(enemy_mover, "position:x", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if attack_tex != null and enemy_sprite_rect != null:
		tw.tween_callback(func(): enemy_sprite_rect.texture = base_tex)

func _player_attack_texture() -> Texture2D:
	var slug := selected_god.to_snake_case()
	var god_dir := "res://assets/characters/%s/" % slug
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var p: String = "%s%s_attacco.%s" % [god_dir, slug, ext]
		if ResourceLoader.exists(p):
			return load(p)
	return null

func _play_player_attack_anim() -> void:
	if player_mover == null:
		return
	var attack_tex := _player_attack_texture()
	var base_tex: Texture2D = GOD_ART_FULL.get(selected_god)
	var wide := attack_tex != null and player_sprite_rect != null
	if wide:
		player_sprite_rect.texture = attack_tex
		player_mover.size = Vector2(580, 320)
		player_mover.position = Vector2(-135.0, 20.0)
	var home_x := -135.0 if wide else 0.0
	var lunge_x := -25.0 if wide else 110.0
	var tw := player_mover.create_tween()
	tw.tween_property(player_mover, "position:x", lunge_x, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(player_mover, "position:x", home_x, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if wide:
		tw.tween_callback(func():
			player_sprite_rect.texture = base_tex
			player_mover.size = Vector2(310, 360)
			player_mover.position = Vector2.ZERO
		)

func _enemy_next_action() -> Dictionary:
	var action := _enemy_next_action_raw()
	if action.has("dmg"):
		action["dmg"] = maxi(0, int(action.dmg) - enemy_fatigue)
	return action

func _enemy_next_action_raw() -> Dictionary:
	if enemy_kind == "minotaur":
		if enemy_action_count % 3 == 2:
			return {"type": "charge"}
		var moves := [{"dmg": 9, "hits": 1}, {"dmg": 14, "hits": 1}, {"dmg": 3, "hits": 3}]
		var move: Dictionary = moves[enemy_move_idx]
		return {"type": "attack", "dmg": int(move.dmg) + enemy_strength, "hits": int(move.hits)}
	if enemy_kind == "fauno":
		if enemy_action_count % 2 == 1:
			var curse_moves := [{"dmg": 6, "hits": 1}, {"dmg": 3, "hits": 3}, {"dmg": 10, "hits": 1}]
			var curse_move: Dictionary = curse_moves[enemy_move_idx]
			return {"type": "attack", "dmg": int(curse_move.dmg), "hits": int(curse_move.hits), "curse": true}
		var util := [{"type": "attack", "dmg": 7, "hits": 1}, {"type": "block"}, {"type": "heal"}]
		return util[(enemy_action_count / 2) % 3]
	if enemy_kind == "arpia":
		var moves := [
			{"dmg": 2, "hits": 3},
			{"dmg": 4, "hits": 2, "fatigue": 1},
			{"dmg": 3, "hits": 2, "counter": 2},
			{"dmg": 6, "hits": 1, "fatigue": 2}
		]
		var move: Dictionary = moves[enemy_move_idx]
		var a := {"type": "attack", "dmg": int(move.dmg) + enemy_strength, "hits": int(move.hits)}
		if move.has("fatigue"):
			a["p_fatigue"] = int(move.fatigue)
		if move.has("counter"):
			a["p_counter"] = int(move.counter)
		return a
	return {"type": "attack", "dmg": 8 if turn_number % 2 == 1 else 12, "hits": 1}

func _screen_shake(amount := 7.0, duration := 0.28) -> void:
	if battle_box == null:
		return
	var origin: Vector2 = battle_box.position
	var tw := battle_box.create_tween()
	for i in range(5):
		tw.tween_property(battle_box, "position", origin + Vector2(randf_range(-amount, amount), randf_range(-amount, amount)), duration / 10.0)
	tw.tween_property(battle_box, "position", origin, duration / 10.0)

func _end_turn() -> void:
	if battle_finished or battle_busy:
		return
	battle_busy = true
	_lock_battle_input()
	await get_tree().create_timer(0.35).timeout
	if battle_finished:
		return
	var action := _enemy_next_action()
	if player_relics.has("posizione_medea") and turn_number == int(relic_turns.get("posizione_medea", 0)):
		_add_log("Posizione di Medea: il nemico resta immobile.")
		action = {"type": "stun"}
	var total_incoming := 0
	if action.type == "charge":
		enemy_strength += 1
		_add_log("Il Minotauro prende slancio: +1 forza.")
	elif action.type == "heal":
		enemy_hp = mini(enemy_max_hp, enemy_hp + 10)
		_add_log("Il Fauno esegue una baldoria sfrenata: +10 vita.")
		_play_enemy_attack_anim()
	elif action.type == "block":
		enemy_block += 10 + enemy_block_bonus
		_add_log("Il Fauno alza 10 scudi.")
		_play_enemy_attack_anim()
	elif action.type == "stun":
		pass
	else:
		for i in range(int(action.hits)):
			var hit_value := int(action.dmg)
			var absorbed_hit := mini(player_block, hit_value)
			player_block -= absorbed_hit
			var actual_hit := hit_value - absorbed_hit
			player_hp -= actual_hit
			total_incoming += actual_hit
			_float_damage(Vector2(160, 330), actual_hit)
			if player_buffs.get("reflect", false):
				var rdmg := maxi(0, hit_value - enemy_block)
				enemy_block = maxi(0, enemy_block - hit_value)
				enemy_hp -= rdmg
				_float_damage(Vector2(1010, 360), rdmg)
		if action.has("p_fatigue"):
			player_fatigue += int(action.p_fatigue)
			_add_log("L'Arpia fiacca il tuo spirito: +%d Stanchezza." % int(action.p_fatigue))
		if action.has("p_counter"):
			enemy_counter += int(action.p_counter)
			_add_log("L'Arpia conficca i suoi artigli: +%d Spike." % int(action.p_counter))
		_add_log("%s attacca: %d danni subiti." % [enemy_title, total_incoming])
		if total_incoming > 0:
			_screen_shake(9.0)
		_play_enemy_attack_anim()
		player_buffs.erase("reflect")
		if player_buffs.get("fatigue_on_hit", false):
			enemy_fatigue += 1
			_add_log("Difesa Pesante avvolge il nemico: +1 Stanchezza.")
			_enemy_fatigued()
	enemy_action_count += 1
	if enemy_hp <= 0:
		battle_busy = false
		_finish_battle(true)
		return
	if action.type == "attack" and (enemy_kind == "minotaur" or enemy_kind == "arpia"):
		enemy_move_idx = (enemy_move_idx + 1) % (3 if enemy_kind == "minotaur" else 4)
	if action.get("curse", false):
		enemy_move_idx = (enemy_move_idx + 1) % 3
		draw_pile.append(FAUNO_CURSE.duplicate(true))
		draw_pile.shuffle()
		_add_log("Il Fauno infonde un'Ombra del Fauno nel tuo mazzo!")
	if player_hp <= 0:
		battle_busy = false
		_finish_battle(false)
		return
	var counter := int(player_buffs.get("counterattack", 0))
	if counter > 0:
		var counter_damage := maxi(0, counter - enemy_block)
		enemy_block = maxi(0, enemy_block - counter)
		enemy_hp -= counter_damage
		_add_log("La Egida di Atena trafigge il nemico: %d danni." % counter_damage)
		_float_damage(Vector2(1010, 360), counter_damage)
		if int(player_buffs.get("counterattack", 0)) > 0:
			if int(player_buffs.get("spike_last", 0)) > 0:
				player_buffs["spike_last"] = int(player_buffs["spike_last"]) - 1
			else:
				player_buffs.erase("counterattack")
		if enemy_hp <= 0:
			battle_busy = false
			_finish_battle(true)
			return
	var curse_damage := 0
	for c in hand:
		if c.get("curse", false):
			curse_damage += int(c.value)
	if curse_damage > 0:
		var absorbed_curse := mini(player_block, curse_damage)
		player_block -= absorbed_curse
		var curse_hp := curse_damage - absorbed_curse
		player_hp -= curse_hp
		_add_log("L'Ombra del Fauno ti avvolge: %d danni." % curse_hp)
		_float_damage(Vector2(160, 330), curse_hp)
		if player_hp <= 0:
			battle_busy = false
			_finish_battle(false)
			return
	if not player_buffs.get("keep_block", false):
		player_block = 0
	if player_buffs.has("provocazione"):
		if player_hp >= int(player_buffs["provocazione"]):
			enemy_fatigue += 3
			_add_log("Provocazione: il nemico è stremato (+3 Stanchezza).")
			_enemy_fatigued()
		player_buffs.erase("provocazione")
	turn_number += 1
	if turn_number == int(relic_turns.get("egida_fato", 0)):
		player_block += 15 + int(player_buffs.get("block_bonus", 0))
		_add_log("Egida si attiva: +15 scudi.")
		_on_block_gained()
	var bpe := int(player_buffs.get("block_per_energy", 0))
	if bpe > 0 and energy > 0:
		player_block += energy * bpe
		_add_log("Oculatezza: %d energia inutilizzata diventano %d scudi." % [energy, energy * bpe])
		_on_block_gained()
	energy = 3 + int(player_buffs.get("energy_bonus", 0))
	god_passive_used = false
	enemy_fatigue = maxi(0, enemy_fatigue - 1)
	player_fatigue = maxi(0, player_fatigue - 1)
	for leftover in hand:
		leftover.erase("free_cost")
		discard_pile.append(leftover)
	hand.clear()
	_draw_cards(5 + int(player_buffs.get("draw_bonus", 0)))
	await get_tree().create_timer(0.5).timeout
	battle_busy = false
	_update_battle_ui()

func _attack_effective_value(card: Dictionary, halve := true) -> int:
	if card.has("req_no_block") and player_block > 0:
		return 0
	var value := int(card.get("value", 0))
	if player_buffs.get("counterattack", 0) > 0 and card.has("spike_value"):
		value = int(card.spike_value)
	value += int(player_buffs.get("strength", 0))
	if card.has("fatigue_dmg"):
		value += int(card.fatigue_dmg) * (enemy_fatigue / int(card.get("fatigue_per", 3)))
	if card.has("shield_dmg"):
		value += int(card.shield_dmg) * shield_cards_played
	value = maxi(0, value - player_fatigue)
	if halve and player_buffs.get("half_damage_block", false):
		value = int(value / 2)
	return value

func _block_effective_value(card: Dictionary) -> int:
	var value := int(card.get("value", 0))
	if selected_god == "Poseidone" and not god_passive_used:
		value += 3
	value += int(player_buffs.get("block_bonus", 0))
	if int(player_buffs.get("double_block", 0)) > 0:
		value *= 2
	if card.has("bonus_block") and player_block >= int(card.get("bonus_block_req", 10)):
		value += int(card.bonus_block)
	return value

func _escape_bbcode(s: String) -> String:
	return s.replace("[", "[lb]")

func _tinted_desc(card: Dictionary, desc_text: String) -> String:
	var kind := String(card.get("kind", ""))
	var base := int(card.get("value", 0))
	if not battle_ui_ready or base <= 0 or (kind != "attack" and kind != "block"):
		return _escape_bbcode(desc_text)
	var eff := _attack_effective_value(card) if kind == "attack" else _block_effective_value(card)
	if eff == base:
		return _escape_bbcode(desc_text)
	var re := RegEx.new()
	re.compile("\\b" + str(base) + "\\b")
	var m := re.search(desc_text)
	if m == null:
		return _escape_bbcode(desc_text)
	var color := "#22c55e" if eff > base else "#f87171"
	return _escape_bbcode(desc_text.substr(0, m.get_start())) + "[color=%s]%d[/color]" % [color, eff] + _escape_bbcode(desc_text.substr(m.get_end()))

func _enemy_fatigued() -> void:
	var fb := int(player_buffs.get("fatigue_block", 0))
	if fb > 0:
		player_block += fb
		_add_log("Prevenzione: ottieni %d scudi." % fb)
		_on_block_gained()

func _on_block_gained() -> void:
	var s := int(player_buffs.get("spike_on_block", 0))
	if s > 0:
		player_buffs["counterattack"] = int(player_buffs.get("counterattack", 0)) + s
		_add_log("Astuzia: +%d Spike." % s)

func _show_analisi_picker() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 60
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(720, 0)
	_greek_panel(panel, Color("#241d38"), Color("#c4b07f"))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	vbox.add_child(_make_label("Analisi — scegli una carta da mettere in cima al mazzo", 20, Color("#f0c66b")))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	vbox.add_child(row)
	var n := draw_pile.size()
	var k := mini(3, n)
	for j in range(k):
		var card: Dictionary = draw_pile[n - 1 - j]
		var cb := Button.new()
		cb.custom_minimum_size = CARD_SIZE
		cb.size = CARD_SIZE
		cb.text = ""
		var ctheme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
		_build_card_frame(cb, card, ctheme)
		for ch in cb.get_children():
			_ignore_mouse_deep(ch)
		cb.pressed.connect(_analisi_pick.bind(j, overlay))
		row.add_child(cb)
	if k == 0:
		vbox.add_child(_make_label("Il mazzo è vuoto.", 16, Color("#e9e2ff")))
	vbox.add_child(_make_button("Salta", func(): overlay.queue_free(), Vector2(200, 44)))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	add_child(overlay)

func _analisi_pick(idx: int, overlay: Control) -> void:
	var n := draw_pile.size()
	var k := mini(3, n)
	if idx < 0 or idx >= k:
		return
	var chosen_pos := n - 1 - idx
	var chosen: Dictionary = draw_pile[chosen_pos]
	var others: Array = []
	for j in range(k):
		var pos := n - 1 - j
		if pos != chosen_pos:
			others.append(draw_pile[pos])
	for j in range(k):
		draw_pile.remove_at(draw_pile.size() - 1)
	others.shuffle()
	for c in others:
		draw_pile.append(c)
	draw_pile.append(chosen)
	_add_log("Analisi: %s va in cima al mazzo." % chosen.name)
	if is_instance_valid(overlay):
		overlay.queue_free()
	if battle_ui_ready:
		_update_battle_ui()

func _abandon_run() -> void:
	_clear_run()
	_clear_map()
	in_run = false
	_show_menu()

func _show_run_deck() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(920, 0)
	_greek_panel(panel, Color("#241d38"), Color("#c4b07f"))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(880, 480)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 12)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_right", 12)
	pad.add_theme_constant_override("margin_bottom", 12)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(pad)
	var flow := HFlowContainer.new()
	flow.custom_minimum_size = Vector2(840, 0)
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	pad.add_child(flow)
	var counts := {}
	var order: Array = []
	for card in _deck_pool(selected_god):
		if not counts.has(card.id):
			counts[card.id] = {"card": card, "n": 0}
			order.append(card.id)
		counts[card.id].n += 1
	for cid in order:
		var entry: Dictionary = counts[cid]
		var card: Dictionary = entry.card
		var cb := Button.new()
		cb.custom_minimum_size = CARD_SIZE
		cb.size = CARD_SIZE
		cb.text = ""
		cb.disabled = true
		var ctheme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
		_build_card_frame(cb, card, ctheme)
		for ch in cb.get_children():
			_ignore_mouse_deep(ch)
		if int(entry.n) > 1:
			var count_lbl := _make_label("×%d" % int(entry.n), 18, Color("#f0c66b"))
			count_lbl.position = Vector2(CARD_SIZE.x - 34, CARD_SIZE.y - 30)
			count_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
			count_lbl.add_theme_constant_override("outline_size", 4)
			cb.add_child(count_lbl)
		flow.add_child(cb)
	vbox.add_child(_make_button("Chiudi", func(): overlay.queue_free(), Vector2(200, 46)))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	add_child(overlay)

const REWARD_RARITY_WEIGHTS := {"common": 55, "rare": 32, "legendary": 13}

func _roll_card_reward(exclude: Array = []) -> Dictionary:
	if REWARD_POOL.is_empty():
		return {}
	var pool: Array = []
	for card in REWARD_POOL:
		var gods: Array = card.get("gods", [])
		if (gods.is_empty() or gods.has(selected_god)) and not run_bonus_card_ids.has(card.id) and not exclude.has(card.id):
			pool.append(card)
	if pool.is_empty():
		return {}
	var roll := randi() % 100
	var acc := 0
	var picked := ""
	for rarity in ["common", "rare", "legendary"]:
		acc += int(REWARD_RARITY_WEIGHTS[rarity])
		if roll < acc:
			picked = rarity
			break
	var same: Array = pool.filter(func(c): return String(c.get("rarity", "common")) == picked)
	if same.is_empty():
		same = pool
	return same[randi() % same.size()]

func _roll_card_rewards() -> Array:
	var cards: Array = []
	var first := _roll_card_reward()
	if first.is_empty():
		return cards
	cards.append(first)
	if randf() < 0.35:
		var second := _roll_card_reward([first.id])
		if not second.is_empty():
			cards.append(second)
			if randf() < 0.15:
				var third := _roll_card_reward([first.id, second.id])
				if not third.is_empty():
					cards.append(third)
	return cards

func _show_battle_rewards(gold: int, cards: Array) -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(520, 0)
	_greek_panel(panel, Color("#241d38"), Color("#d4af37"))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	vbox.add_child(_make_label("RICOMPENSE", 26, Color("#f0c66b")))
	vbox.add_child(_make_label("Clicca sugli oggetti per prenderli — il resto sarà perduto.", 14, Color("#cbb9e8")))
	if gold > 0:
		var gold_btn := _make_button("+%d oro" % gold, func(): pass, Vector2(300, 46))
		gold_btn.icon = TEX_GOLD
		gold_btn.add_theme_constant_override("icon_max_width", 22)
		gold_btn.pressed.connect(func():
			run_gold += gold
			_save_run()
			gold_btn.disabled = true
			gold_btn.text = "+%d oro  ✓" % gold)
		vbox.add_child(gold_btn)
	if not cards.is_empty():
		var tip := PanelContainer.new()
		tip.visible = false
		tip.z_index = 40
		tip.add_theme_stylebox_override("panel", _panel_stylebox(Color("#1c1430"), Color("#c4b07f"), 2, 10, Vector4(8, 8, 8, 8)))
		overlay.add_child(tip)
		for card in cards:
			var card_btn := _make_button(card.name, func(): pass, Vector2(300, 46))
			card_btn.pressed.connect(_claim_reward_card.bind(card, card_btn))
			card_btn.mouse_entered.connect(_show_reward_tip.bind(tip, card_btn, card))
			card_btn.mouse_exited.connect(func(): tip.visible = false)
			vbox.add_child(card_btn)
	vbox.add_child(_make_button("Continua", func(): overlay.queue_free(); _show_map(), Vector2(220, 50)))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	center.add_child(panel)
	add_child(overlay)

func _claim_reward_card(card: Dictionary, btn: Button) -> void:
	if not run_bonus_card_ids.has(card.id):
		run_bonus_card_ids.append(card.id)
		_save_run()
	btn.disabled = true
	btn.text = card.name + "  ✓"

func _show_reward_tip(tip: PanelContainer, card_btn: Button, card: Dictionary) -> void:
	for ch in tip.get_children():
		ch.queue_free()
	var tip_card := Button.new()
	tip_card.custom_minimum_size = CARD_SIZE
	tip_card.size = CARD_SIZE
	tip_card.text = ""
	tip_card.disabled = true
	var tip_theme: Dictionary = CARD_THEMES[CARD_KIND_MAP.get(card.kind, "attack")]
	_build_card_frame(tip_card, card, tip_theme)
	for child in tip_card.get_children():
		_ignore_mouse_deep(child)
	tip.add_child(tip_card)
	var gp: Vector2 = card_btn.get_global_position()
	tip.position = Vector2(clampf(gp.x + 320, 10, 1080), clampf(gp.y - 120, 10, 620))
	tip.visible = true

func _show_debug_cards() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := GREEK_PANEL.new()
	panel.custom_minimum_size = Vector2(560, 0)
	_greek_panel(panel, Color("#241d38"), Color("#d4af37"))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	vbox.add_child(_make_label("DEBUG — carte ricompensa", 24, Color("#f0c66b")))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, 400)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	for card in REWARD_POOL:
		var owned := run_bonus_card_ids.has(card.id)
		var btn := _make_button("%s  [%s]%s" % [card.name, String(card.get("rarity", "common")).to_upper(), "  ✓" if owned else ""], func(): pass, Vector2(480, 40))
		btn.add_theme_font_size_override("font_size", 16)
		btn.pressed.connect(func():
			if not run_bonus_card_ids.has(card.id):
				run_bonus_card_ids.append(card.id)
				_save_run()
			btn.disabled = true
			btn.text = "%s  [%s]  ✓" % [card.name, String(card.get("rarity", "common")).to_upper()])
		list.add_child(btn)
	vbox.add_child(_make_button("Chiudi", func(): overlay.queue_free(), Vector2(200, 46)))
	var title := _make_label("IL TUO MAZZO", 30, Color("#f0c66b"))
	title.add_theme_font_override("font", FONT_SPARTACUS)
	title.position = Vector2(490, 14)
	title.size = Vector2(300, 36)
	overlay.add_child(title)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	overlay.add_child(center)
	add_child(overlay)

func _finish_battle(victory: bool) -> void:
	battle_finished = true
	if player_relics.has("ambrosia"):
		player_hp = mini(player_max_hp, player_hp + 3)
		_add_log("Ambrosia: recuperi 3 vita.")
	_clear_run()
	if not victory:
		_clear_map()
		in_run = false
		var box := _build_base("SCONFITTA")
		box.add_child(_make_label("Il tempio reclama un altro eroe.", 24))
		box.add_child(_make_label("Divinità: " + selected_god, 20, GODS[selected_god].color))
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(spacer)
		box.add_child(_make_button("Torna al menu", _show_menu, Vector2(300, 60)))
		return
	if in_run and current_node_type != "boss":
		var reward_gold := 50 if current_node_type == "elite" else 30
		if current_node_idx >= 0 and current_node_idx < map_nodes.size():
			map_nodes[current_node_idx].done = true
		current_node_idx = -1
		current_node_type = ""
		_save_map()
		_show_battle_rewards(reward_gold, _roll_card_rewards())
		return
	_clear_map()
	in_run = false
	var box := _build_base("VITTORIA")
	box.add_child(_make_label("Il Guardiano del Tempio è stato sconfitto.", 24))
	box.add_child(_make_label("Divinità: " + selected_god, 20, GODS[selected_god].color))
	box.add_child(_make_label("Vita rimasta: " + str(maxi(0, player_hp)) + "    Oro: " + str(run_gold), 18))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(_make_button("Torna al menu", _show_menu, Vector2(300, 60)))
