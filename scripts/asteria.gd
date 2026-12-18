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
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, taille_ecran), Color("79A85B"))

	# Place centrale.
	draw_rect(Rect2(Vector2(390, 250), Vector2(500, 300)), Color("C6B98F"))
	draw_rect(Rect2(Vector2(390, 250), Vector2(500, 300)), Color("A99F86"), false, 3.0)
	draw_circle(Vector2(640, 400), 48, Color("79A6B8"))
	draw_circle(Vector2(640, 400), 18, Color("F3EFE6"))

	# Routes principales sans décor derrière les zones praticables.
	draw_rect(Rect2(Vector2(600, 180), Vector2(80, 360)), Color("C2B696"))
	draw_rect(Rect2(Vector2(390, 390), Vector2(500, 80)), Color("C2B696"))
	draw_rect(Rect2(Vector2(600, 550), Vector2(80, 170)), Color("C2B696"))

	_draw_batiment(Vector2(240, 230), Vector2(360, 170), "GUILDE")
	_draw_batiment(Vector2(1040, 230), Vector2(300, 170), "RUNEFORGER")
	_draw_batiment(Vector2(1020, 570), Vector2(360, 140), "COMMERCES")

	draw_rect(Rect2(Vector2(590, 660), Vector2(100, 60)), Color("777879"))
	draw_string(ThemeDB.fallback_font, Vector2(590, 700), "FORET", HORIZONTAL_ALIGNMENT_CENTER, 100, 18, Color.WHITE)


func _draw_batiment(pos: Vector2, size: Vector2, texte: String) -> void:
	var rect := Rect2(pos - size / 2.0, size)
	draw_rect(rect, Color("6D5A42"))
	draw_rect(rect, Color("3F3328"), false, 5.0)
	draw_rect(Rect2(pos + Vector2(-35, size.y / 2.0 - 58), Vector2(70, 58)), Color("4A3828"))
	draw_string(ThemeDB.fallback_font, pos - Vector2(120, 0), texte,
			HORIZONTAL_ALIGNMENT_CENTER, 240, 22, Color.WHITE)
