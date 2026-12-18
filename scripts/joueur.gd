class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Le personnage utilise les sprites et animations fournis dans images/01_Personnages_Joueur.

@export var vitesse := 240.0
@export var couleur := Color("76B729")
@export var taille_case := 32.0
@export var echelle_sprite := 0.65

var _destination: Vector2
var _en_mouvement := false
var _direction := Vector2.DOWN
var _direction_animation := "down"

const DOSSIER_SPRITES := "res://images/01_Personnages_Joueur/"


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_creer_animations()
	$AnimatedSprite2D.scale = Vector2.ONE * echelle_sprite
	_jouer_animation("idle")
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
			_jouer_animation("idle")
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
	if direction == Vector2.DOWN:
		_direction_animation = "down"
	elif direction == Vector2.UP:
		_direction_animation = "up"
	elif direction == Vector2.LEFT:
		_direction_animation = "left"
	else:
		_direction_animation = "right"
	_destination = cible
	_en_mouvement = true
	_jouer_animation("walk")


func _creer_animations() -> void:
	var animations := SpriteFrames.new()
	animations.remove_animation("default")
	_ajouter_animation(animations, "idle_down", [load(DOSSIER_SPRITES + "sprite_01.png")], 1.0)
	_ajouter_animation(animations, "walk_down", _frames_marche_bas(), 8.0)
	_ajouter_animation(animations, "idle_right", [load(DOSSIER_SPRITES + "sprite_06.png")], 1.0)
	_ajouter_animation(animations, "walk_right", _charger_poses(["06", "07", "08", "09", "10"]), 8.0)
	_ajouter_animation(animations, "idle_left", [load(DOSSIER_SPRITES + "sprite_11.png")], 1.0)
	_ajouter_animation(animations, "walk_left", _charger_poses(["11", "12", "13", "14", "15"]), 8.0)
	_ajouter_animation(animations, "idle_up", [load(DOSSIER_SPRITES + "sprite_16.png")], 1.0)
	_ajouter_animation(animations, "walk_up", _charger_poses(["16", "17", "18"]), 8.0)
	$AnimatedSprite2D.sprite_frames = animations


func _frames_marche_bas() -> Array[Texture2D]:
	var resultat: Array[Texture2D] = []
	var atlas: Texture2D = load(DOSSIER_SPRITES + "sprite_02.png")
	for i in 3:
		var frame := AtlasTexture.new()
		frame.atlas = atlas
		var x := i * 53
		var largeur := 54 if i == 2 else 53
		frame.region = Rect2(x, 0, largeur, 64)
		resultat.append(frame)
	return resultat


func _charger_poses(numeros: Array[String]) -> Array[Texture2D]:
	var resultat: Array[Texture2D] = []
	for numero in numeros:
		resultat.append(load(DOSSIER_SPRITES + "sprite_" + numero + ".png"))
	return resultat


func _ajouter_animation(animations: SpriteFrames, nom: String, images: Array[Texture2D], fps: float) -> void:
	animations.add_animation(nom)
	animations.set_animation_speed(nom, fps)
	animations.set_animation_loop(nom, nom.begins_with("walk"))
	for image in images:
		animations.add_frame(nom, image)


func _jouer_animation(etat: String) -> void:
	var nom := etat + "_" + _direction_animation
	if $AnimatedSprite2D.animation != nom:
		$AnimatedSprite2D.play(nom)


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


