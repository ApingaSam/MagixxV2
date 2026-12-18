class_name Minijeu
extends Node2D
## Classe de base de tous les minijeux.
##
## Contrat : un minijeu est une scène autonome qui hérite de cette classe et
## appelle terminer(reussi, score) quand la partie est finie.
## Le reste (enregistrement du résultat, écran de fin, retour au lieu) est géré ici.
##
## Pour tester un minijeu seul : ouvrez sa scène et lancez-la avec F6.

signal fini(reussi: bool, score: int)

## Nom utilisé si aucun lieu n'a fixé GameState.minijeu_en_cours (test seul).
@export var nom_minijeu := "minijeu"

var _termine := false
var _bouton_retour: Button


func _ready() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 30
	add_child(couche)
	_bouton_retour = Button.new()
	_bouton_retour.text = "Quitter le mini-jeu"
	_bouton_retour.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_bouton_retour.offset_left = -220
	_bouton_retour.offset_top = 18
	_bouton_retour.offset_right = -24
	_bouton_retour.offset_bottom = 62
	_bouton_retour.pressed.connect(_quitter)
	couche.add_child(_bouton_retour)


func _input(event: InputEvent) -> void:
	if not _termine and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_quitter()


func terminer(reussi: bool, score: int) -> void:
	if _termine:
		return
	_termine = true
	_bouton_retour.disabled = true
	var nom := GameState.minijeu_en_cours
	if nom == "":
		nom = nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	if reussi:
		match nom:
			"runeforging":
				GameState.recompenser_minijeu(nom, 20)
				GameState.poser_drapeau("baton_obtenu")
				GameState.poser_drapeau("runeforging_reussi")
				GameState.poser_drapeau("foret_debloquee")
			"combat_foret":
				GameState.recompenser_minijeu(nom, 30)
				GameState.poser_drapeau("combat_reussi")
				GameState.poser_drapeau("sanctuaire_debloque")
	fini.emit(reussi, score)
	_afficher_resultat(reussi, score)
	await get_tree().create_timer(1.6).timeout
	retour()


func retour() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		get_tree().reload_current_scene()


func _quitter() -> void:
	if _termine:
		return
	_termine = true
	retour()


func _afficher_resultat(reussi: bool, score: int) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 20
	add_child(couche)
	var fond := ColorRect.new()
	if reussi:
		fond.color = Color(0.13, 0.18, 0.46, 0.88)
	else:
		fond.color = Color(0.45, 0.12, 0.12, 0.88)
	couche.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var texte := Label.new()
	if reussi:
		texte.text = "Défi réussi !"
	else:
		texte.text = "Défi raté…"
	texte.text += "\nScore : " + str(score)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 56)
	texte.add_theme_color_override("font_color", Color.WHITE)
	couche.add_child(texte)
	texte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
