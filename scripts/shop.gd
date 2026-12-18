extends CanvasLayer

signal achat_effectue(nom: String)

const ARTICLES := [
	{"nom": "Potion de soin", "prix": 10, "description": "Une potion simple pour les prochaines rencontres."},
	{"nom": "Elixir magique", "prix": 18, "description": "Une ressource instable utile dans l'aventure."},
	{"nom": "Objet mysterieux", "prix": 25, "description": "Son origine semble numerique."},
]

var _fond: PanelContainer
var _liste: VBoxContainer
var _message: Label
var _actif := false


func _ready() -> void:
	layer = 60
	_construire()
	visible = false


func ouvrir() -> void:
	if _actif:
		return
	_actif = true
	visible = true
	_message.text = "Solde : %d pieces" % GameState.nombre_pieces
	_rafraichir()


func fermer() -> void:
	_actif = false
	visible = false


func _construire() -> void:
	var plein := ColorRect.new()
	plein.color = Color(0.05, 0.07, 0.18, 0.72)
	plein.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plein.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(plein)

	_fond = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("F3EFE6")
	style.set_corner_radius_all(12)
	style.set_content_margin_all(24)
	_fond.add_theme_stylebox_override("panel", style)
	_fond.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_fond.offset_left = -360
	_fond.offset_right = 360
	_fond.offset_top = -260
	_fond.offset_bottom = 260
	add_child(_fond)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_fond.add_child(vbox)

	var titre := Label.new()
	titre.text = "Boutique du marche"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 30)
	titre.add_theme_color_override("font_color", Color("222E76"))
	vbox.add_child(titre)

	_message = Label.new()
	_message.text = ""
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_message)

	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 8)
	vbox.add_child(_liste)

	var fermer_bouton := Button.new()
	fermer_bouton.text = "Fermer"
	fermer_bouton.pressed.connect(fermer)
	vbox.add_child(fermer_bouton)


func _rafraichir() -> void:
	for enfant in _liste.get_children():
		enfant.queue_free()
	for article in ARTICLES:
		var ligne := HBoxContainer.new()
		var texte := Label.new()
		texte.text = "%s - %d pieces\n%s" % [article["nom"], article["prix"], article["description"]]
		texte.custom_minimum_size = Vector2(500, 54)
		ligne.add_child(texte)
		var bouton := Button.new()
		bouton.text = "Acheter"
		bouton.pressed.connect(_acheter.bind(article))
		ligne.add_child(bouton)
		_liste.add_child(ligne)


func _acheter(article: Dictionary) -> void:
	if not GameState.depenser_pieces(int(article["prix"])):
		_message.text = "Pieces insuffisantes."
		return
	GameState.ajouter_objet(str(article["nom"]))
	GameState.achats_effectues.append(str(article["nom"]))
	_achat_effectue(str(article["nom"]))


func _achat_effectue(nom: String) -> void:
	_message.text = "%s achete ! Solde : %d pieces" % [nom, GameState.nombre_pieces]
	achat_effectue.emit(nom)


func _unhandled_input(event: InputEvent) -> void:
	if _actif and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		fermer()
