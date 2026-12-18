extends Lieu


func _ready() -> void:
	taille_ecran = Vector2(1280, 720)
	super._ready()


func _creer_obstacles() -> void:
	var obstacles: Array[Dictionary] = [
		{"pos": Vector2(220, 280), "size": Vector2(300, 160)},
		{"pos": Vector2(1060, 240), "size": Vector2(260, 180)},
		{"pos": Vector2(620, 470), "size": Vector2(180, 130)},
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
