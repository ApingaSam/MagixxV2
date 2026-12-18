extends Node
## État global du jeu (autoload « GameState »).
## Il mémorise l'avancement : drapeaux, objets, résultats des minijeux.
## Il définit aussi les touches du jeu (voir _creer_actions).

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)
signal pieces_changees(nombre: int)
signal objet_cache_collecte(lieu: String, nombre: int)

## Drapeaux : petites informations vrai/faux (ex. "parle_rado").
var drapeaux: Dictionary = {}
## Objets collectés, dans l'ordre d'obtention.
var inventaire: Array[String] = []
## Résultats des minijeux : nom -> { "reussi": bool, "score": int }
var minijeux: Dictionary = {}
var nombre_pieces := 20
var achats_effectues: Array[String] = []
var objets_caches: Dictionary = {
	"asteria": {},
	"foret": {},
	"nexus": {},
}
var periode_actuelle := "jour"
var heure_jeu := 8.0
var choix_effectues: Dictionary = {}
var dialogues_deja_vus: Dictionary = {}

## Repère (Marker2D) où le joueur apparaît dans la prochaine scène.
var point_arrivee := ""
## Scène à rejoindre à la fin d'un minijeu.
var lieu_retour := ""
## Nom du minijeu en cours (fixé par le lieu avant le lancement).
var minijeu_en_cours := ""


func _ready() -> void:
	_creer_actions()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Objets -----------------------------------------------------------------

func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	objet_ajoute.emit(nom)


func a_objet(nom: String) -> bool:
	return nom in inventaire


# --- Minijeux ---------------------------------------------------------------

## Appelée par un minijeu à sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le défi est réussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": score}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	nombre_pieces = 20
	achats_effectues.clear()
	objets_caches = {"asteria": {}, "foret": {}, "nexus": {}}
	periode_actuelle = "jour"
	heure_jeu = 8.0
	choix_effectues.clear()
	dialogues_deja_vus.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""
	pieces_changees.emit(nombre_pieces)

# --- Pieces et recompenses -------------------------------------------------

func ajouter_pieces(nombre: int, raison: String = "") -> void:
	nombre_pieces += nombre
	pieces_changees.emit(nombre_pieces)

func depenser_pieces(nombre: int) -> bool:
	if nombre_pieces < nombre:
		return false
	nombre_pieces -= nombre
	pieces_changees.emit(nombre_pieces)
	return true

func recompenser_minijeu(nom: String, montant: int) -> void:
	var drapeau := "recompense_" + nom
	if not a_drapeau(drapeau):
		poser_drapeau(drapeau)
		ajouter_pieces(montant)

# --- Collection -------------------------------------------------------------

func a_collecte_objet_cache(lieu: String, identifiant: String) -> bool:
	return objets_caches.has(lieu) and objets_caches[lieu].has(identifiant)

func collecter_objet_cache(lieu: String, identifiant: String, nom: String = "", pieces: int = 0) -> bool:
	if a_collecte_objet_cache(lieu, identifiant):
		return false
	if not objets_caches.has(lieu):
		objets_caches[lieu] = {}
	objets_caches[lieu][identifiant] = nom
	if nom != "":
		ajouter_objet(nom)
	if pieces > 0:
		ajouter_pieces(pieces)
	objet_cache_collecte.emit(lieu, objets_caches[lieu].size())
	poser_drapeau("cache_" + lieu + "_" + identifiant)
	return true

func nombre_objets_caches(lieu: String) -> int:
	if not objets_caches.has(lieu):
		return 0
	return objets_caches[lieu].size()


## Définit les touches par code : flèches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entrée.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
