class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Remplacez le dessin (_draw) par un AnimatedSprite2D pour habiller le personnage.

@export var vitesse := 240.0
@export var couleur := Color("76B729")
@export var taille_case := 60.0

var _destination: Vector2
var _en_mouvement := false
var _direction := Vector2.DOWN


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
		return

	if _en_mouvement:
		velocity = _direction * vitesse
		move_and_slide()
		if global_position.distance_to(_destination) <= vitesse * _delta + 2.0:
			global_position = _destination
			_en_mouvement = false
			velocity = Vector2.ZERO
		return

	var direction := Vector2.ZERO
	if Input.is_action_pressed("gauche"):
		direction = Vector2.LEFT
	elif Input.is_action_pressed("droite"):
		direction = Vector2.RIGHT
	elif Input.is_action_pressed("haut"):
		direction = Vector2.UP
	elif Input.is_action_pressed("bas"):
		direction = Vector2.DOWN
	if direction != Vector2.ZERO:
		_direction = direction
		_commencer_deplacement(direction)
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func _commencer_deplacement(direction: Vector2) -> void:
	var cible := global_position + direction * taille_case
	if test_move(global_transform, direction * taille_case):
		return
	_destination = cible
	_en_mouvement = true


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 18, couleur)
	draw_arc(Vector2.ZERO, 18, 0, TAU, 32, Color("222E76"), 3.0)
	draw_circle(Vector2(-6, -4), 3, Color("222E76"))
	draw_circle(Vector2(6, -4), 3, Color("222E76"))
