class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joué quand le drapeau « drapeau_apres » est posé
##                  (par exemple après la réussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var couleur := Color("E4572E")
@export_file("*.png") var sprite_path := ""
@export var echelle_sprite := 0.65
@export var ouvre_boutique := false
@export var lance_minijeu := false


func _ready() -> void:
	if sprite_path == "":
		return
	var sprite := Sprite2D.new()
	sprite.texture = load(sprite_path)
	sprite.position = Vector2(0, -16)
	sprite.scale = Vector2.ONE * echelle_sprite
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	var flottement := create_tween().set_loops()
	flottement.tween_property(sprite, "position", Vector2(0, -14), 0.55).from(Vector2(0, -16))
	flottement.tween_property(sprite, "position", Vector2(0, -16), 0.55)


func interagir() -> void:
	if ouvre_boutique:
		Shop.ouvrir()
		return
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)
	if lance_minijeu and not GameState.minijeu_reussi("runeforging"):
		get_parent().lancer_minijeu()


func _draw() -> void:
	if sprite_path == "":
		draw_circle(Vector2.ZERO, 22, couleur)
		draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color("222E76"), 3.0)
		draw_circle(Vector2(-7, -5), 3, Color("222E76"))
		draw_circle(Vector2(7, -5), 3, Color("222E76"))
	_dessiner_texte(nom_affiche, Vector2(0, -34))
	_dessiner_invite()
