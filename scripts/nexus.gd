extends Lieu


func _ready() -> void:
	taille_ecran = Vector2(1280, 720)
	super._ready()


func _creer_obstacles() -> void:
	var obstacles: Array[Dictionary] = [
		{"pos": Vector2(180, 360), "size": Vector2(180, 420)},
		{"pos": Vector2(1100, 360), "size": Vector2(180, 420)},
		{"pos": Vector2(640, 520), "size": Vector2(260, 120)},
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
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, taille_ecran), Color("6F7183"))
	draw_rect(Rect2(Vector2(280, 180), Vector2(720, 360)), Color("BFC2C9"))
	draw_rect(Rect2(Vector2(280, 180), Vector2(720, 360)), Color("4A4D60"), false, 8.0)
	draw_circle(Vector2(640, 360), 70, Color("78C1FF"))
	draw_circle(Vector2(640, 360), 32, Color("F5B700"))
