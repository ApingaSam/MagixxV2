class_name Lieu
extends Node2D
## Scène de base d'un lieu : un écran fixe de 1280 x 720.
## Chaque lieu du jeu est une scène qui utilise ce script.
##
## Le script gère :
##   - les murs autour de l'écran ;
##   - le placement du joueur sur le bon repère à l'arrivée ;
##   - le dialogue d'arrivée (joué une seule fois) ;
##   - le lancement automatique du minijeu à la première arrivée ;
##   - une petite barre d'information (titre du lieu et objets).
##
## Repères attendus dans la scène (noeuds nommés) :
##   Joueur  : instance de joueur.tscn
##   Depart  : Marker2D, position par défaut du joueur
##   Borne   : (facultatif) Interactif pour relancer le minijeu

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
@export var dialogue_arrivee := ""
@export_file("*.tscn") var minijeu_scene := ""
@export var minijeu_nom := ""
@export var taille_ecran := Vector2(1280, 720)

var _label_hud: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(couleur_fond)
	_creer_murs()
	_creer_obstacles()
	_creer_hud()
	_placer_joueur()
	if has_node("Borne"):
		get_node("Borne").active.connect(lancer_minijeu)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	GameState.pieces_changees.connect(_on_pieces_changees)
	GameState.objet_cache_collecte.connect(_on_objet_cache_collecte)
	if DayNightManager.has_signal("periode_changee"):
		DayNightManager.periode_changee.connect(_on_periode_changee)
	_appliquer_periode()
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)


## Lance le minijeu du lieu (appelée à l'arrivée ou par la borne).
func lancer_minijeu() -> void:
	if minijeu_scene == "" or Dialogue.actif or Transition.occupe:
		return
	if GameState.minijeu_reussi(minijeu_nom):
		Dialogue.dire("", "Ce défi est déjà réussi.")
		return
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_file_path
	Transition.aller_vers(minijeu_scene)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		push_warning("Aucun noeud « Joueur » dans ce lieu.")
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "Murs"
	add_child(murs)
	var e := 60.0
	var l := taille_ecran.x
	var h := taille_ecran.y
	var definitions := [
		[Vector2(l / 2.0, -e / 2.0), Vector2(l, e)],
		[Vector2(l / 2.0, h + e / 2.0), Vector2(l, e)],
		[Vector2(-e / 2.0, h / 2.0), Vector2(e, h)],
		[Vector2(l + e / 2.0, h / 2.0), Vector2(e, h)],
	]
	for d in definitions:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = d[1]
		forme.shape = rectangle
		forme.position = d[0]
		murs.add_child(forme)


func _creer_obstacles() -> void:
	var obstacles: Array[Dictionary] = []
	match nom_lieu:
		"asteria":
			obstacles = [
				{"pos": Vector2(300, 180), "size": Vector2(180, 120)},
				{"pos": Vector2(980, 180), "size": Vector2(220, 120)},
			]
		"foret":
			obstacles = [
				{"pos": Vector2(300, 170), "size": Vector2(260, 100)},
				{"pos": Vector2(900, 400), "size": Vector2(180, 160)},
				{"pos": Vector2(620, 290), "size": Vector2(100, 100)},
			]
		"nexus":
			obstacles = [
				{"pos": Vector2(260, 300), "size": Vector2(100, 220)},
				{"pos": Vector2(1020, 300), "size": Vector2(100, 220)},
				{"pos": Vector2(640, 360), "size": Vector2(180, 100)},
			]
	for definition in obstacles:
		var corps := StaticBody2D.new()
		corps.position = definition["pos"]
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = definition["size"]
		forme.shape = rectangle
		corps.add_child(forme)
		add_child(corps)
	queue_redraw()


func _creer_hud() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	_label_hud = Label.new()
	_label_hud.position = Vector2(24, 16)
	_label_hud.add_theme_font_size_override("font_size", 22)
	_label_hud.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label_hud)
	_maj_hud()


func _maj_hud() -> void:
	var objets := ", ".join(PackedStringArray(GameState.inventaire))
	var texte := titre
	texte += "  |  %d pieces  |  %s" % [GameState.nombre_pieces, GameState.periode_actuelle.capitalize()]
	var lieu_collection := "asteria"
	if nom_lieu == "riviere" or nom_lieu == "foret":
		lieu_collection = "foret"
	elif nom_lieu == "colline" or nom_lieu == "nexus":
		lieu_collection = "nexus"
	texte += "  |  Tresors : %d/3" % GameState.nombre_objets_caches(lieu_collection)
	if objets != "":
		texte += "   |   Objets : " + objets
	_label_hud.text = texte


func _on_objet_ajoute(_nom: String) -> void:
	_maj_hud()


func _draw() -> void:
	var couleur_grille := Color(0.12, 0.16, 0.35, 0.08)
	for x in range(0, int(taille_ecran.x) + 1, 60):
		draw_line(Vector2(x, 0), Vector2(x, taille_ecran.y), couleur_grille, 1.0)
	for y in range(0, int(taille_ecran.y) + 1, 60):
		draw_line(Vector2(0, y), Vector2(taille_ecran.x, y), couleur_grille, 1.0)

	var obstacles: Array[Dictionary] = []
	match nom_lieu:
		"asteria":
			obstacles = [{"pos": Vector2(300, 180), "size": Vector2(180, 120)}, {"pos": Vector2(980, 180), "size": Vector2(220, 120)}]
		"foret":
			obstacles = [{"pos": Vector2(300, 170), "size": Vector2(260, 100)}, {"pos": Vector2(900, 400), "size": Vector2(180, 160)}, {"pos": Vector2(620, 290), "size": Vector2(100, 100)}]
		"nexus":
			obstacles = [{"pos": Vector2(260, 300), "size": Vector2(100, 220)}, {"pos": Vector2(1020, 300), "size": Vector2(100, 220)}, {"pos": Vector2(640, 360), "size": Vector2(180, 100)}]
	for definition in obstacles:
		var pos: Vector2 = definition["pos"]
		var size: Vector2 = definition["size"]
		draw_rect(Rect2(pos - size / 2.0, size), Color("222E76").lightened(0.55))
		draw_rect(Rect2(pos - size / 2.0, size), Color("222E76"), false, 3.0)

func _on_pieces_changees(_nombre: int) -> void:
	_maj_hud()

func _on_objet_cache_collecte(_lieu: String, _nombre: int) -> void:
	_maj_hud()

func _on_periode_changee(_periode: String) -> void:
	_appliquer_periode()
	_maj_hud()


func _appliquer_periode() -> void:
	if GameState.periode_actuelle == "nuit":
		RenderingServer.set_default_clear_color(couleur_fond.darkened(0.55))
	else:
		RenderingServer.set_default_clear_color(couleur_fond)
