extends Minijeu

const TAILLE := 6
const COULEURS := [
	Color("76B729"),
	Color("C0392B"),
	Color("F5B700"),
	Color("2E86C1"),
	Color("9B59B6"),
]

var _grille: Array = []
var _boutons: Array = []
var _selection: Vector2i = Vector2i(-1, -1)
var _vie_joueur := 60
var _vie_monstre := 60
var _actif := false
var _label: Label
var _label_joueur: Label
var _label_monstre: Label


func _ready() -> void:
	super._ready()
	RenderingServer.set_default_clear_color(Color("E6E1C9"))
	_construire_interface()
	_generer_grille()
	_actif = true


func _construire_interface() -> void:
	var couche := CanvasLayer.new()
	add_child(couche)
	_label_joueur = Label.new()
	_label_joueur.position = Vector2(40, 40)
	_label_joueur.add_theme_font_size_override("font_size", 26)
	couche.add_child(_label_joueur)
	_label_monstre = Label.new()
	_label_monstre.position = Vector2(920, 40)
	_label_monstre.add_theme_font_size_override("font_size", 26)
	couche.add_child(_label_monstre)
	_label = Label.new()
	_label.position = Vector2(340, 90)
	_label.custom_minimum_size = Vector2(600, 50)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	couche.add_child(_label)
	_maj_infos()

	var grille_ui := GridContainer.new()
	grille_ui.columns = TAILLE
	grille_ui.position = Vector2(360, 180)
	grille_ui.add_theme_constant_override("h_separation", 8)
	grille_ui.add_theme_constant_override("v_separation", 8)
	couche.add_child(grille_ui)
	for y in TAILLE:
		_grille.append([])
		_boutons.append([])
		for x in TAILLE:
			var bouton := Button.new()
			bouton.custom_minimum_size = Vector2(76, 76)
			bouton.pressed.connect(_selectionner.bind(x, y))
			grille_ui.add_child(bouton)
			_boutons[y].append(bouton)


func _generer_grille() -> void:
	for y in TAILLE:
		for x in TAILLE:
			_grille[y].append(randi() % COULEURS.size())
	_resoudre_premiers_alignes()
	_rafraichir()


func _resoudre_premiers_alignes() -> void:
	var aligne := _trouver_alignements()
	while not aligne.is_empty():
		for pos in aligne:
			_grille[pos.y][pos.x] = randi() % COULEURS.size()
		aligne = _trouver_alignements()


func _selectionner(x: int, y: int) -> void:
	if not _actif:
		return
	var position := Vector2i(x, y)
	if _selection == Vector2i(-1, -1):
		_selection = position
		_boutons[y][x].modulate = Color.WHITE
		_boutons[y][x].add_theme_color_override("font_color", Color.BLACK)
		_label.text = "Choisis un cristal adjacent"
	elif _selection == position:
		_selection = Vector2i(-1, -1)
		_label.text = "Selection annulée"
	elif abs(_selection.x - x) + abs(_selection.y - y) == 1:
		_echanger(_selection, position)
		_selection = Vector2i(-1, -1)
	else:
		_selection = position
		_label.text = "Choisis un cristal adjacent"


func _echanger(a: Vector2i, b: Vector2i) -> void:
	var valeur: int = _grille[a.y][a.x]
	_grille[a.y][a.x] = _grille[b.y][b.x]
	_grille[b.y][b.x] = valeur
	_rafraichir()
	var alignements := _trouver_alignements()
	if alignements.is_empty():
		valeur = _grille[a.y][a.x]
		_grille[a.y][a.x] = _grille[b.y][b.x]
		_grille[b.y][b.x] = valeur
		_rafraichir()
		_label.text = "Pas d'alignment"
	else:
		_label.text = "Cristaux alignés"
		_resoudre_alignements()


func _trouver_alignements() -> Array[Vector2i]:
	var trouvees: Array[Vector2i] = []
	for y in TAILLE:
		var debut := 0
		for x in range(1, TAILLE + 1):
			if x == TAILLE or _grille[y][x] != _grille[y][debut]:
				if x - debut >= 3:
					for k in range(debut, x):
						trouvees.append(Vector2i(k, y))
				debut = x
	for x in TAILLE:
		var debut := 0
		for y in range(1, TAILLE + 1):
			if y == TAILLE or _grille[y][x] != _grille[debut][x]:
				if y - debut >= 3:
					for k in range(debut, y):
						trouvees.append(Vector2i(x, k))
				debut = y
	return trouvees


func _resoudre_alignements() -> void:
	var alignements := _trouver_alignements()
	var nombre := alignements.size()
	for pos in alignements:
		_grille[pos.y][pos.x] = -1
	_vie_monstre -= min(24, 8 + nombre * 2)
	_rafraichir()
	await get_tree().create_timer(0.25).timeout
	_faire_tomber()
	_rafraichir()
	_maj_infos()
	if _vie_monstre <= 0:
		_actif = false
		terminer(true, 60 - max(0, _vie_joueur))
	else:
		_vie_joueur -= 6
		_maj_infos()
		if _vie_joueur <= 0:
			_actif = false
			terminer(false, 60 - _vie_monstre)


func _faire_tomber() -> void:
	for x in TAILLE:
		var colonnes: Array[int] = []
		for y in range(TAILLE - 1, -1, -1):
			if _grille[y][x] >= 0:
				colonnes.append(_grille[y][x])
		var premier := TAILLE - colonnes.size()
		for y in TAILLE:
			if y < premier:
				_grille[y][x] = randi() % COULEURS.size()
			else:
				_grille[y][x] = colonnes[y - premier]


func _rafraichir() -> void:
	for y in TAILLE:
		for x in TAILLE:
			var valeur: int = _grille[y][x]
			var bouton: Button = _boutons[y][x]
			if valeur >= 0:
				bouton.modulate = COULEURS[valeur]
				bouton.text = str(valeur + 1)
			else:
				bouton.modulate = Color.WHITE
				bouton.text = ""


func _maj_infos() -> void:
	if _label_joueur:
		_label_joueur.text = "Heros : %d PV" % max(0, _vie_joueur)
	if _label_monstre:
		_label_monstre.text = "Gardien : %d PV" % max(0, _vie_monstre)
