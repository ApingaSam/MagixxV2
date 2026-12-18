extends Minijeu

const COULEURS := [
	Color("76B729"),
	Color("C0392B"),
	Color("F5B700"),
	Color("2E86C1"),
]
const SYMBOLES := ["NATURE", "FEU", "LUMIERE", "EAU"]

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
	_label.position = Vector2(340, 40)
	_label.custom_minimum_size = Vector2(600, 60)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 30)
	_label.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label)

	for i in 4:
		var bouton := Button.new()
		bouton.text = SYMBOLES[i]
		bouton.position = Vector2(250 + i * 210, 260)
		bouton.size = Vector2(180, 180)
		bouton.add_theme_font_size_override("font_size", 24)
		bouton.pressed.connect(_choisir.bind(i))
		couche.add_child(bouton)
		_boutons.append(bouton)

	_bouton_depart = Button.new()
	_bouton_depart.text = "Commencer"
	_bouton_depart.position = Vector2(520, 500)
	_bouton_depart.size = Vector2(240, 70)
	_bouton_depart.pressed.connect(_demarrer)
	couche.add_child(_bouton_depart)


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
	bouton.modulate = COULEURS[rune]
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
