extends Minijeu

const COULEURS := [
	Color("76B729"),
	Color("C0392B"),
	Color("F5B700"),
	Color("2E86C1"),
]
const SYMBOLES := ["NATURE", "FEU", "LUMIERE", "EAU"]
const SPRITES_RUNES := [
	"res://images/game 2/sprites/rune_nature.png",
	"res://images/game 2/sprites/rune_feu.png",
	"res://images/game 2/sprites/rune_lumiere.png",
	"res://images/game 2/sprites/rune_eau.png",
]
const COULEURS_PANNEAU := [
	Color("31482C"),
	Color("63372B"),
	Color("65552A"),
	Color("294652"),
]

var _niveau := 1
var _sequence: Array[int] = []
var _reponse: Array[int] = []
var _en_lecture := false
var _boutons: Array[Button] = []
var _label: Label
var _bouton_depart: Button


func _ready() -> void:
	super._ready()
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	_construire_interface()


func _construire_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)
	var fond := ColorRect.new()
	fond.color = Color("DCE7D2")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(fond)

	_label = Label.new()
	_label.text = "Niveau 1 - prépare quatre runes"
	_label.position = Vector2(220, 38)
	_label.custom_minimum_size = Vector2(840, 68)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 32)
	_label.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label)

	for i in 4:
		var bouton := Button.new()
		var colonne := i % 2
		var ligne := i / 2
		bouton.position = Vector2(390 + colonne * 300, 150 + ligne * 205)
		bouton.size = Vector2(200, 185)
		bouton.add_theme_stylebox_override("normal", _style_rune(i, false))
		bouton.add_theme_stylebox_override("hover", _style_rune(i, true))
		bouton.add_theme_stylebox_override("pressed", _style_rune(i, true))
		bouton.add_theme_stylebox_override("disabled", _style_rune(i, false))
		bouton.add_theme_stylebox_override("focus", _style_rune(i, true))
		bouton.add_theme_constant_override("outline_size", 0)
		var image := TextureRect.new()
		image.texture = load(SPRITES_RUNES[i])
		image.position = Vector2(40, 8)
		image.size = Vector2(120, 120)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bouton.add_child(image)
		var nom_rune := Label.new()
		nom_rune.text = SYMBOLES[i]
		nom_rune.position = Vector2(4, 140)
		nom_rune.size = Vector2(192, 34)
		nom_rune.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nom_rune.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nom_rune.add_theme_font_size_override("font_size", 18)
		nom_rune.add_theme_color_override("font_color", Color("FFF0C2"))
		nom_rune.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bouton.add_child(nom_rune)
		bouton.pressed.connect(_choisir.bind(i))
		couche.add_child(bouton)
		_boutons.append(bouton)

	_bouton_depart = Button.new()
	_bouton_depart.text = "Commencer"
	_bouton_depart.position = Vector2(520, 590)
	_bouton_depart.size = Vector2(240, 70)
	_bouton_depart.add_theme_font_size_override("font_size", 22)
	_bouton_depart.pressed.connect(_demarrer)
	couche.add_child(_bouton_depart)


func _style_rune(index: int, survol: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = COULEURS_PANNEAU[index].lightened(0.1) if survol else COULEURS_PANNEAU[index]
	style.border_color = Color("F4D58A") if survol else COULEURS[index].lightened(0.2)
	style.set_border_width_all(3 if survol else 2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(8)
	return style


func _demarrer() -> void:
	_niveau = 1
	_sequence.clear()
	_bouton_depart.disabled = true
	_preparer_niveau()


func _preparer_niveau() -> void:
	_reponse.clear()
	var longueur := 2 + _niveau
	_sequence.clear()
	for i in longueur:
		_sequence.append(randi() % 4)
	_label.text = "Niveau %d - mémorise %d runes" % [_niveau, longueur]
	_lire_sequence()


func _lire_sequence() -> void:
	_en_lecture = true
	for bouton in _boutons:
		bouton.disabled = true
	_jouer_runes(0)


func _jouer_runes(index: int) -> void:
	if index >= _sequence.size():
		_en_lecture = false
		for bouton in _boutons:
			bouton.disabled = false
		_label.text = "A ton tour - niveau %d" % _niveau
		return
	var rune := _sequence[index]
	var bouton := _boutons[rune]
	_activer_bouton(bouton, rune)
	await get_tree().create_timer(1.5).timeout
	_jouer_runes(index + 1)


func _activer_bouton(bouton: Button, rune: int) -> void:
	var original: Color = COULEURS[rune].darkened(0.15)
	bouton.modulate = COULEURS[rune].lightened(0.35)
	var tween := create_tween()
	tween.tween_property(bouton, "modulate", original, 0.32)


func _choisir(rune: int) -> void:
	if _en_lecture:
		return
	_activer_bouton(_boutons[rune], rune)
	_reponse.append(rune)
	var index := _reponse.size() - 1
	if index >= _sequence.size() or rune != _sequence[index]:
		_label.text = "Erreur - recommence la séquence"
		_reponse.clear()
		await get_tree().create_timer(0.7).timeout
		_lire_sequence()
		return
	if _reponse.size() == _sequence.size():
		_niveau += 1
		if _niveau > 4:
			terminer(true, 4)
		else:
			await get_tree().create_timer(0.5).timeout
			_preparer_niveau()
