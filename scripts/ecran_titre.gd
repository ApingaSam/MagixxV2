extends Control

var _panneau: PanelContainer
var _volume := 1.0
var _police: Font

const COULEUR_OR := Color("F5D17A")
const COULEUR_CREME := Color("FFF4D6")


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("151A38"))
	GameState.reinitialiser()
	_construire()


func _construire() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_police = SystemFont.new()
	_police.font_names = ["DejaVu Serif", "serif"]
	_police.font_weight = 600

	var fond := TextureRect.new()
	fond.texture = load("res://images/cinematique/couv.png")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)

	var menu_panel := PanelContainer.new()
	menu_panel.position = Vector2(48, 410)
	menu_panel.size = Vector2(370, 250)
	menu_panel.add_theme_stylebox_override("panel", _style_panneau())
	add_child(menu_panel)

	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 12)
	menu_panel.add_child(menu)
	menu.add_theme_font_override("font", _police)

	var accroche := Label.new()
	accroche.text = "L'aventure commence"
	accroche.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	accroche.add_theme_font_size_override("font_size", 25)
	accroche.add_theme_color_override("font_color", COULEUR_OR)
	menu.add_child(accroche)

	var jouer := Button.new()
	jouer.text = "Jouer"
	jouer.custom_minimum_size = Vector2(320, 64)
	_styliser_bouton(jouer, true)
	jouer.pressed.connect(_jouer)
	menu.add_child(jouer)

	var parametres := Button.new()
	parametres.text = "Paramètres"
	parametres.custom_minimum_size = Vector2(320, 58)
	_styliser_bouton(parametres, false)
	parametres.pressed.connect(_ouvrir_parametres)
	menu.add_child(parametres)


func _style_panneau() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.16, 0.91)
	style.border_color = Color(0.83, 0.64, 0.29, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)
	style.set_content_margin_all(18)
	style.shadow_color = Color(0.02, 0.025, 0.08, 0.55)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0, 6)
	return style


func _style_bouton(couleur_fond: Color, couleur_bord: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = couleur_fond
	style.border_color = couleur_bord
	style.set_border_width_all(2)
	style.set_corner_radius_all(13)
	style.set_content_margin_all(10)
	return style


func _styliser_bouton(bouton: Button, principal: bool) -> void:
	var fond := Color(0.36, 0.25, 0.12, 0.96) if principal else Color(0.13, 0.18, 0.31, 0.96)
	var bord := COULEUR_OR if principal else Color(0.55, 0.64, 0.8)
	bouton.add_theme_font_override("font", _police)
	bouton.add_theme_font_size_override("font_size", 22 if principal else 19)
	bouton.add_theme_color_override("font_color", COULEUR_CREME)
	bouton.add_theme_color_override("font_hover_color", Color.WHITE)
	bouton.add_theme_color_override("font_pressed_color", COULEUR_OR)
	bouton.add_theme_stylebox_override("normal", _style_bouton(fond, bord))
	bouton.add_theme_stylebox_override("hover", _style_bouton(fond.lightened(0.18), COULEUR_OR))
	bouton.add_theme_stylebox_override("pressed", _style_bouton(fond.darkened(0.12), COULEUR_OR))
	bouton.add_theme_stylebox_override("focus", _style_bouton(fond, bord))


func _jouer() -> void:
	Transition.aller_vers("res://scenes/cinematique_salle.tscn")


func _ouvrir_parametres() -> void:
	if _panneau != null:
		_panneau.queue_free()
	_panneau = PanelContainer.new()
	_panneau.add_theme_stylebox_override("panel", _style_panneau())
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
	titre.text = "Paramètres"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 30)
	titre.add_theme_color_override("font_color", COULEUR_OR)
	titre.add_theme_font_override("font", _police)
	boite.add_child(titre)

	var plein_ecran := Button.new()
	plein_ecran.text = "Plein écran / Fenêtre"
	plein_ecran.custom_minimum_size = Vector2(300, 52)
	_styliser_bouton(plein_ecran, false)
	plein_ecran.pressed.connect(_basculer_plein_ecran)
	boite.add_child(plein_ecran)

	var fermeture := Button.new()
	fermeture.text = "Retour"
	fermeture.custom_minimum_size = Vector2(300, 48)
	_styliser_bouton(fermeture, true)
	fermeture.pressed.connect(func(): _panneau.queue_free())
	boite.add_child(fermeture)


func _basculer_plein_ecran() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
