extends Node2D

var _finie := false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("20243D"))
	await get_tree().process_frame
	await Dialogue.jouer("cinematique_salle")
	_finie = true
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn")
