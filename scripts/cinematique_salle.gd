extends Node2D

var _finie := false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("20243D"))
	await get_tree().process_frame
	await Dialogue.jouer("cinematique_salle")
	_finie = true
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("20243D"))
	draw_rect(Rect2(Vector2(100, 150), Vector2(1080, 420)), Color("343A55"))
	draw_rect(Rect2(Vector2(260, 220), Vector2(760, 280)), Color("1A1E32"))
	draw_rect(Rect2(Vector2(330, 250), Vector2(620, 220)), Color("78C1FF"))
	draw_circle(Vector2(640, 360), 52, Color("76B729"))
	draw_rect(Rect2(Vector2(610, 410), Vector2(60, 110)), Color("76B729"))
	draw_rect(Rect2(Vector2(140, 520), Vector2(300, 40)), Color("5B3E2B"))
	draw_rect(Rect2(Vector2(840, 520), Vector2(300, 40)), Color("5B3E2B"))
