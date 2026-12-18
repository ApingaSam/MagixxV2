extends Lieu

const LARGEUR_CASES := 80
const HAUTEUR_CASES := 60
const TAILLE_CASE := 32

var _road_cells: Dictionary = {}


func _ready() -> void:
	taille_ecran = Vector2(LARGEUR_CASES * TAILLE_CASE, HAUTEUR_CASES * TAILLE_CASE)
	_creer_couches_tilemap()
	_creer_decorations()
	super._ready()
	_configurer_camera()


func _configurer_camera() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		return
	var camera := Camera2D.new()
	camera.name = "CameraVille"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(taille_ecran.x)
	camera.limit_bottom = int(taille_ecran.y)
	joueur.add_child(camera)
	camera.make_current()


func _creer_couches_tilemap() -> void:
	var image := Image.create(TAILLE_CASE * 4, TAILLE_CASE, false, Image.FORMAT_RGBA8)
	image.fill(Color("79A85B"))
	for x in TAILLE_CASE:
		for y in TAILLE_CASE:
			var rx := TAILLE_CASE + x
			if (x + y) % 7 == 0:
				image.set_pixel(rx, y, Color("B5A98A"))
			elif (x * 3 + y) % 13 == 0:
				image.set_pixel(rx, y, Color("A99F86"))
			else:
				image.set_pixel(rx, y, Color("C2B696"))
	for x in TAILLE_CASE:
		for y in TAILLE_CASE:
			image.set_pixel(TAILLE_CASE * 2 + x, y, Color("72A18A") if (x + y) % 2 else Color("7DAF94"))
	for x in TAILLE_CASE:
		for y in TAILLE_CASE:
			var couleur := Color("5F8F52")
			if (x + y) % 9 == 0:
				couleur = couleur.lightened(0.12)
			image.set_pixel(TAILLE_CASE * 3 + x, y, couleur)

	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TAILLE_CASE, TAILLE_CASE)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(TAILLE_CASE, TAILLE_CASE)
	for i in 4:
		source.create_tile(Vector2i(i, 0))
	tileset.add_source(source, 0)

	var ground := TileMapLayer.new()
	ground.name = "GroundLayer"
	ground.tile_set = tileset
	var roads := TileMapLayer.new()
	roads.name = "RoadLayer"
	roads.tile_set = tileset
	var details := TileMapLayer.new()
	details.name = "GroundDetailsLayer"
	details.tile_set = tileset
	add_child(ground)
	add_child(roads)
	add_child(details)

	for x in LARGEUR_CASES:
		for y in HAUTEUR_CASES:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(3, 0))

	_remplir_route(roads, 38, 22, 5, 36)
	_remplir_route(roads, 28, 31, 24, 4)
	_remplir_route(roads, 37, 43, 6, 16)
	_remplir_route(roads, 20, 18, 41, 3)
	_remplir_route(roads, 53, 22, 3, 18)
	_remplir_route(roads, 55, 31, 18, 4)
	_remplir_route(roads, 22, 40, 15, 3)
	_remplir_route(roads, 35, 49, 11, 3)

	for pos in [Vector2i(40, 32), Vector2i(40, 22), Vector2i(29, 32), Vector2i(51, 32), Vector2i(40, 43), Vector2i(40, 57)]:
		details.set_cell(pos, 0, Vector2i(1, 0))


func _remplir_route(layer: TileMapLayer, x: int, y: int, largeur: int, hauteur: int) -> void:
	for cx in range(x, x + largeur):
		for cy in range(y, y + hauteur):
			layer.set_cell(Vector2i(cx, cy), 0, Vector2i(1, 0))
			_road_cells[Vector2i(cx, cy)] = true


func _creer_decorations() -> void:
	pass


func _creer_obstacles() -> void:
	var definitions: Array[Dictionary] = [
		{"pos": Vector2(1760, 608), "size": Vector2(448, 320), "color": Color("6D5A42"), "label": "GUILDE"},
		{"pos": Vector2(768, 608), "size": Vector2(384, 288), "color": Color("805D45"), "label": "RUNEFORGER"},
		{"pos": Vector2(2080, 1088), "size": Vector2(480, 448), "color": Color("8B744C"), "label": "COMMERCES"},
		{"pos": Vector2(1280, 992), "size": Vector2(112, 112), "color": Color("79A6B8"), "label": "FONTaine"},
		{"pos": Vector2(1280, 1824), "size": Vector2(300, 96), "color": Color("777879"), "label": "PORTE"},
		{"pos": Vector2(440, 300), "size": Vector2(230, 180), "color": Color("9A7B5A"), "label": "MAISON"},
		{"pos": Vector2(1000, 250), "size": Vector2(250, 180), "color": Color("A58B68"), "label": "MAISON"},
		{"pos": Vector2(1600, 224), "size": Vector2(210, 150), "color": Color("92775A"), "label": "MAISON"},
		{"pos": Vector2(760, 1560), "size": Vector2(280, 190), "color": Color("A18160"), "label": "MAISON"},
		{"pos": Vector2(1480, 1580), "size": Vector2(230, 170), "color": Color("94765A"), "label": "MAISON"},
		{"pos": Vector2(1280, 1200), "size": Vector2(160, 110), "color": Color("5C9A57"), "label": "JARDIN"},
	]
	for definition in definitions:
		_creer_obstacle_rect(definition)


func _creer_obstacle_rect(definition: Dictionary) -> void:
	var corps := StaticBody2D.new()
	corps.name = str(definition.get("label", "Obstacle"))
	corps.position = definition["pos"]
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = definition["size"]
	forme.shape = rectangle
	corps.add_child(forme)
	add_child(corps)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, taille_ecran), Color("79A85B"))

	_draw_route(Vector2(38, 22), Vector2(5, 36))
	_draw_route(Vector2(28, 31), Vector2(24, 4))
	_draw_route(Vector2(37, 43), Vector2(6, 16))
	_draw_route(Vector2(20, 18), Vector2(41, 3))
	_draw_route(Vector2(53, 22), Vector2(3, 18))
	_draw_route(Vector2(55, 31), Vector2(18, 4))
	_draw_route(Vector2(22, 40), Vector2(15, 3))
	_draw_route(Vector2(35, 49), Vector2(11, 3))

	_draw_place()
	_draw_batiment(Vector2(1760, 608), Vector2(448, 320), Color("6D5A42"), "GUILDE")
	_draw_batiment(Vector2(768, 608), Vector2(384, 288), Color("805D45"), "RUNEFORGER")
	_draw_batiment(Vector2(2080, 1088), Vector2(480, 448), Color("8B744C"), "COMMERCES")
	_draw_maison(Vector2(440, 300), Vector2(230, 180), "MAISON")
	_draw_maison(Vector2(1000, 250), Vector2(250, 180), "MAISON")
	_draw_maison(Vector2(1600, 224), Vector2(210, 150), "MAISON")
	_draw_maison(Vector2(760, 1560), Vector2(280, 190), "MAISON")
	_draw_maison(Vector2(1480, 1580), Vector2(230, 170), "MAISON")
	_draw_arbre(Vector2(1280, 224))
	_draw_arbre(Vector2(1280, 1450))
	_draw_arbre(Vector2(1800, 1400))
	_draw_arbre(Vector2(500, 900))
	_draw_sortie()
	_draw_decorations()


func _draw_route(cell: Vector2, cases: Vector2) -> void:
	var rect := Rect2(cell * TAILLE_CASE, cases * TAILLE_CASE)
	draw_rect(rect, Color("C2B696"))
	draw_rect(rect, Color("A99F86"), false, 3.0)


func _draw_place() -> void:
	var rect := Rect2(Vector2(896, 800), Vector2(768, 512))
	draw_rect(rect, Color("C6B98F"))
	draw_rect(rect, Color("A99F86"), false, 4.0)
	for pos in [Vector2(928, 832), Vector2(928, 1280), Vector2(1632, 832), Vector2(1632, 1280)]:
		draw_circle(pos, 14, Color("F5B700"))


func _draw_batiment(pos: Vector2, size: Vector2, couleur: Color, texte: String) -> void:
	draw_rect(Rect2(pos - size / 2.0, size), couleur)
	draw_rect(Rect2(pos - size / 2.0, size), Color("3F3328"), false, 6.0)
	draw_rect(Rect2(pos + Vector2(-48, size.y / 2.0 - 72), Vector2(96, 72)), Color("4A3828"))
	var font := ThemeDB.fallback_font
	draw_string(font, pos - Vector2(150, 0), texte, HORIZONTAL_ALIGNMENT_CENTER, 300, 24, Color.WHITE)
	draw_rect(Rect2(pos - size / 2.0 - Vector2(20, 20), Vector2(size.x + 40, 26)), couleur.darkened(0.35))


func _draw_maison(pos: Vector2, size: Vector2, texte: String) -> void:
	draw_rect(Rect2(pos - size / 2.0, size), Color("A58B68"))
	draw_rect(Rect2(pos - size / 2.0, size), Color("5C4A36"), false, 5.0)
	draw_rect(Rect2(pos + Vector2(-36, size.y / 2.0 - 56), Vector2(72, 56)), Color("55402E"))
	draw_string(ThemeDB.fallback_font, pos - Vector2(80, 0), texte, HORIZONTAL_ALIGNMENT_CENTER, 160, 18, Color("2F281F"))


func _draw_arbre(pos: Vector2) -> void:
	draw_rect(Rect2(pos - Vector2(10, 8), Vector2(20, 50)), Color("6E4B32"))
	draw_circle(pos + Vector2(0, -38), 42, Color("4F7442"))
	draw_circle(pos + Vector2(-26, -24), 28, Color("5E8548"))
	draw_circle(pos + Vector2(26, -24), 28, Color("5E8548"))


func _draw_sortie() -> void:
	draw_rect(Rect2(Vector2(1118, 1758), Vector2(324, 132)), Color("777879"))
	draw_rect(Rect2(Vector2(1128, 1768), Vector2(304, 112)), Color("3F4247"), false, 8.0)
	draw_string(ThemeDB.fallback_font, Vector2(1180, 1880), "FORET", HORIZONTAL_ALIGNMENT_CENTER, 200, 24, Color.WHITE)


func _draw_decorations() -> void:
	for pos in [Vector2(1120, 1280), Vector2(1440, 1280), Vector2(1120, 930), Vector2(1440, 930)]:
		draw_rect(Rect2(pos - Vector2(54, 12), Vector2(108, 24)), Color("6D5A42"))
	for pos in [Vector2(1280, 992), Vector2(1280, 992)]:
		draw_circle(pos, 56, Color("79A6B8"))
	for pos in [Vector2(1840, 880), Vector2(1980, 880), Vector2(2120, 880)]:
		draw_rect(Rect2(pos, Vector2(100, 50)), Color("C6A56A"))
