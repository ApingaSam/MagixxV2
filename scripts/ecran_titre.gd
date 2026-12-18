extends Control

var _panneau: PanelContainer
var _volume := 1.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("151A38"))
	GameState.reinitialiser()
	_construire()


func _construire() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var fond := ColorRect.new()
	fond.color = Color("151A38")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)

	var titre := Label.new()
	titre.text = "MAGIXX"
	titre.position = Vector2(340, 140)
	titre.size = Vector2(600, 100)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 72)
	titre.add_theme_color_override("font_color", Color("F5B700"))
	add_child(titre)

	var sous_titre := Label.new()
	sous_titre.text = "RPG aventure - Asteria"
	sous_titre.position = Vector2(340, 250)
	sous_titre.size = Vector2(600, 50)
	sous_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sous_titre.add_theme_font_size_override("font_size", 24)
	sous_titre.add_theme_color_override("font_color", Color.WHITE)
	add_child(sous_titre)

	var menu := VBoxContainer.new()
	menu.position = Vector2(490, 360)
	menu.size = Vector2(300, 180)
	menu.add_theme_constant_override("separation", 18)
	add_child(menu)

	var jouer := Button.new()
	jouer.text = "Jouer"
	jouer.custom_minimum_size = Vector2(300, 62)
	jouer.pressed.connect(_jouer)
	menu.add_child(jouer)

	var parametres := Button.new()
	parametres.text = "Parametres"
	parametres.custom_minimum_size = Vector2(300, 62)
	parametres.pressed.connect(_ouvrir_parametres)
	menu.add_child(parametres)


func _jouer() -> void:
	Transition.aller_vers("res://scenes/cinematique_salle.tscn")


func _ouvrir_parametres() -> void:
	if _panneau != null:
		_panneau.queue_free()
	_panneau = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("222E76")
	style.set_corner_radius_all(12)
	style.set_content_margin_all(24)
	_panneau.add_theme_stylebox_override("panel", style)
	_panneau.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_panneau.offset_left = -260
	_panneau.offset_right = 260
	_panneau.offset_top = -180
	_panneau.offset_bottom = 180
	add_child(_panneau)

	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 14)
	_panneau.add_child(boite)
	var titre := Label.new()
	titre.text = "Parametres"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 30)
	boite.add_child(titre)

	var plein_ecran := Button.new()
	plein_ecran.text = "Plein ecran / Fenetre"
	plein_ecran.pressed.connect(_basculer_plein_ecran)
	boite.add_child(plein_ecran)

	var fermeture := Button.new()
	fermeture.text = "Retour"
	fermeture.pressed.connect(func(): _panneau.queue_free())
	boite.add_child(fermeture)


func _basculer_plein_ecran() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
