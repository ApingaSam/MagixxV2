extends Lieu

var _bâtiments: Array[Dictionary] = []


func _ready() -> void:
	taille_ecran = Vector2(1280, 720)
	super._ready()


func _creer_obstacles() -> void:
	_bâtiments = [
		{"pos": Vector2(240, 230), "size": Vector2(360, 170), "nom": "GUILDE"},
		{"pos": Vector2(1040, 230), "size": Vector2(300, 170), "nom": "RUNEFORGER"},
		{"pos": Vector2(1020, 570), "size": Vector2(360, 140), "nom": "COMMERCES"},
	]
	for batiment in _bâtiments:
		var corps := StaticBody2D.new()
		corps.position = batiment["pos"]
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = batiment["size"]
		forme.shape = rectangle
		corps.add_child(forme)
		add_child(corps)
