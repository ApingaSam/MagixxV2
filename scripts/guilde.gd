extends Lieu


func _ready() -> void:
	taille_ecran = Vector2(1280, 720)
	super._ready()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, taille_ecran), Color("9A8665"))
	draw_rect(Rect2(Vector2(220, 140), Vector2(840, 420)), Color("D4C3A1"))
	draw_rect(Rect2(Vector2(220, 140), Vector2(840, 420)), Color("3F3328"), false, 8.0)
	draw_rect(Rect2(Vector2(500, 500), Vector2(280, 220)), Color("C2B696"))
	draw_rect(Rect2(Vector2(540, 450), Vector2(200, 270)), Color("5C4A36"))
	draw_string(ThemeDB.fallback_font, Vector2(490, 230), "GUILDE DES AVENTURIERS",
			HORIZONTAL_ALIGNMENT_CENTER, 300, 28, Color("222E76"))
