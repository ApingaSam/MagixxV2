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
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, taille_ecran), Color("4F7442"))
	for pos in [Vector2(220, 280), Vector2(1060, 240), Vector2(620, 470)]:
		draw_rect(Rect2(pos - Vector2(150, 80), Vector2(300, 160)), Color("355733"))
		draw_rect(Rect2(pos - Vector2(150, 80), Vector2(300, 160)), Color("243E24"), false, 5.0)
	draw_rect(Rect2(Vector2(560, 40), Vector2(160, 100)), Color("777879"))
	draw_string(ThemeDB.fallback_font, Vector2(560, 100), "NEXUS",
			HORIZONTAL_ALIGNMENT_CENTER, 160, 24, Color.WHITE)
