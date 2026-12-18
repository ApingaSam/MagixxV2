class_name ObjetCache
extends Interactif

@export var lieu := "asteria"
@export var identifiant := "objet_1"
@export var nom_objet := "Fragment de rune"
@export var pieces := 5
@export var couleur := Color("F5B700")


func _ready() -> void:
	libelle = nom_objet
	if GameState.a_collecte_objet_cache(lieu, identifiant):
		queue_free()


func interagir() -> void:
	if GameState.collecter_objet_cache(lieu, identifiant, nom_objet, pieces):
		await Dialogue.dire("", "Objet trouve : %s (+%d pieces)" % [nom_objet, pieces])
		queue_free()
