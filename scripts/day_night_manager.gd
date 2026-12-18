extends Node

signal periode_changee(nouvelle_periode: String)
signal heure_changee(heure: float)

@export var secondes_par_heure := 20.0
@export var heure_debut := 8.0

var heure: float = 8.0
var periode := "jour"
var _accumulateur := 0.0


func _ready() -> void:
	heure = clampf(GameState.heure_jeu, 0.0, 24.0)
	periode = GameState.periode_actuelle
	if periode == "":
		_maj_periode(true)


func _process(delta: float) -> void:
	_accumulateur += delta
	if _accumulateur >= secondes_par_heure:
		_accumulateur -= secondes_par_heure
		heure = fmod(heure + 1.0, 24.0)
		GameState.heure_jeu = heure
		heure_changee.emit(heure)
		_maj_periode()


func _maj_periode(silencieux: bool = false) -> void:
	var nouvelle := "jour" if heure >= 6.0 and heure < 20.0 else "nuit"
	if nouvelle != periode or silencieux:
		periode = nouvelle
		GameState.periode_actuelle = nouvelle
		if not silencieux:
			periode_changee.emit(nouvelle)
