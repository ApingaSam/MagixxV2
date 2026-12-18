extends Lieu


func _ready() -> void:
	taille_ecran = Vector2(1280, 720)
	super._ready()


func _creer_obstacles() -> void:
	var obstacles := StaticBody2D.new()
	obstacles.name = "ObstaclesSalle"
	add_child(obstacles)
	var limites := [
		# Mur du fond et murs latéraux de la pièce.
		[Vector2(640, 250), Vector2(900, 36)],
		[Vector2(178, 410), Vector2(36, 320)],
		[Vector2(1102, 410), Vector2(36, 320)],
		# Bas de la salle : on laisse l'ouverture de la porte au centre.
		[Vector2(342, 560), Vector2(328, 36)],
		[Vector2(938, 560), Vector2(328, 36)],
		# Murs du petit couloir qui mène à la sortie.
		[Vector2(500, 642), Vector2(36, 164)],
		[Vector2(780, 642), Vector2(36, 164)],
		# Face avant du comptoir de la réception.
		[Vector2(640, 342), Vector2(360, 28)],
	]
	for definition in limites:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = definition[1]
		forme.shape = rectangle
		forme.position = definition[0]
		obstacles.add_child(forme)
