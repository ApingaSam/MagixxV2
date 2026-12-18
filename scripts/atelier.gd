extends Lieu


func _ready() -> void:
	taille_ecran = Vector2(1280, 720)
	super._ready()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, taille_ecran), Color("A68A69"))
	draw_rect(Rect2(Vector2(120, 130), Vector2(1040, 430)), Color("80624C"))
	draw_rect(Rect2(Vector2(120, 130), Vector2(1040, 430)), Color("3F3328"), false, 8.0)
	draw_rect(Rect2(Vector2(520, 520), Vector2(240, 200)), Color("C2B696"))
	draw_rect(Rect2(Vector2(290, 300), Vector2(180, 100)), Color("5D4A3D"))
	draw_string(ThemeDB.fallback_font, Vector2(490, 210), "ATELIER DU RUNEFORGER",
			HORIZONTAL_ALIGNMENT_CENTER, 300, 28, Color("222E76"))
