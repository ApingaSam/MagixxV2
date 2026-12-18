class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le signal « active » permet de brancher n'importe quelle action
## (la borne d'un minijeu, par exemple).

signal active

@export var libelle := "Borne"
@export var texte_invitation := "E"

## Vrai quand le joueur est à portée (mis à jour par le joueur).
var proche := false


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	proche = valeur
	queue_redraw()


func _draw() -> void:

	_dessiner_texte(libelle, Vector2(0, -34))
	_dessiner_invite()


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	draw_string(ThemeDB.fallback_font, position_texte - Vector2(60, 0), texte,
			HORIZONTAL_ALIGNMENT_CENTER, 120, 18, Color("222E76"))


func _dessiner_invite() -> void:
	if proche:
		if texte_invitation == "E":
			draw_circle(Vector2(0, -66), 14, Color("222E76"))
			draw_string(ThemeDB.fallback_font, Vector2(-14, -60), "E",
					HORIZONTAL_ALIGNMENT_CENTER, 28, 18, Color.WHITE)
		else:
			var largeur := 220.0
			var zone := Rect2(Vector2(-largeur / 2.0, -100), Vector2(largeur, 34))
			draw_rect(zone, Color(0.08, 0.1, 0.18, 0.9))
			draw_rect(zone, Color("F5B700"), false, 2.0)
			draw_string(ThemeDB.fallback_font, Vector2(-largeur / 2.0, -77), texte_invitation,
					HORIZONTAL_ALIGNMENT_CENTER, largeur, 18, Color.WHITE)
