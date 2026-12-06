extends Node2D

const TILE := 32
const GRID := Vector2i(20, 11)
const PLAYER_START := Vector2i(9, 7)

var player_tile := PLAYER_START
var facing := Vector2i.DOWN
var message := "WASD ou setas para explorar · Espaço para interagir"
var message_time := 0.0
var grass_tiles: Array[Vector2i] = []
var obstacles: Array[Vector2i] = []

func _ready() -> void:
	for x in range(3, 8):
		grass_tiles.append(Vector2i(x, 3))
		grass_tiles.append(Vector2i(x, 4))
	for x in range(13, 18):
		grass_tiles.append(Vector2i(x, 5))
		grass_tiles.append(Vector2i(x, 6))
	for y in range(1, 4):
		obstacles.append(Vector2i(1, y))
		obstacles.append(Vector2i(18, y))
	for x in range(2, 18):
		obstacles.append(Vector2i(x, 1))
	queue_redraw()

func _process(delta: float) -> void:
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			message = "WASD ou setas para explorar · Espaço para interagir"
			queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var direction := Vector2i.ZERO
	if event.keycode in [KEY_UP, KEY_W]: direction = Vector2i.UP
	if event.keycode in [KEY_DOWN, KEY_S]: direction = Vector2i.DOWN
	if event.keycode in [KEY_LEFT, KEY_A]: direction = Vector2i.LEFT
	if event.keycode in [KEY_RIGHT, KEY_D]: direction = Vector2i.RIGHT
	if direction != Vector2i.ZERO:
		facing = direction
		var next_tile := player_tile + direction
		if _walkable(next_tile):
			player_tile = next_tile
			if grass_tiles.has(player_tile):
				_show_message("A grama se mexeu... será que há um Pokémon por perto?")
		queue_redraw()
	elif event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
		_interact()

func _walkable(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < GRID.x and tile.y < GRID.y and not obstacles.has(tile)

func _interact() -> void:
	var target := player_tile + facing
	if grass_tiles.has(target):
		_show_message("Você ouve um barulho na grama alta!")
	elif target == Vector2i(10, 7):
		_show_message("A jornada começa aqui. Explore a grama alta!")
	else:
		_show_message("Nada por aqui. Continue explorando!")
	queue_redraw()

func _show_message(text: String) -> void:
	message = text
	message_time = 3.0

func _draw() -> void:
	_draw_world()
	_draw_house(Vector2i(8, 5))
	_draw_trainer()
	_draw_hud()

func _draw_world() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(GRID) * TILE), Color("6dbb62"))
	for y in range(GRID.y):
		for x in range(GRID.x):
			var tile := Vector2i(x, y)
			var px := Vector2(x * TILE, y * TILE)
			if (x + y) % 2 == 0:
				draw_rect(Rect2(px, Vector2(TILE, TILE)), Color(0.43, 0.71, 0.34, 0.18))
			if grass_tiles.has(tile):
				_draw_grass(px)
			if obstacles.has(tile):
				draw_rect(Rect2(px, Vector2(TILE, TILE)), Color("497b43"))
				_draw_tree(px + Vector2(16, 16))
		_draw_path()

func _draw_path() -> void:
	for x in range(7, 13):
		draw_rect(Rect2(Vector2(x * TILE, 8 * TILE), Vector2(TILE, TILE)), Color("d8bf83"))
	for y in range(6, 9):
		draw_rect(Rect2(Vector2(9 * TILE, y * TILE), Vector2(TILE, TILE)), Color("d8bf83"))

func _draw_grass(pos: Vector2) -> void:
	var dark := Color("32834d")
	var light := Color("65b85b")
	draw_rect(Rect2(pos + Vector2(5, 12), Vector2(6, 15)), dark)
	draw_rect(Rect2(pos + Vector2(13, 7), Vector2(7, 20)), light)
	draw_rect(Rect2(pos + Vector2(22, 13), Vector2(5, 14)), dark)

func _draw_tree(center: Vector2) -> void:
	draw_rect(Rect2(center + Vector2(-4, 3), Vector2(8, 12)), Color("805638"))
	draw_circle(center + Vector2(0, -3), 13, Color("2e7045"))
	draw_circle(center + Vector2(-6, 0), 8, Color("36834b"))
	draw_circle(center + Vector2(7, 1), 8, Color("397e48"))

func _draw_house(tile: Vector2i) -> void:
	var p := Vector2(tile) * TILE
	draw_rect(Rect2(p + Vector2(4, 10), Vector2(56, 42)), Color("f0dfb5"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 14), p + Vector2(32, -8), p + Vector2(64, 14)]), Color("ad554b"))
	draw_rect(Rect2(p + Vector2(26, 30), Vector2(14, 22)), Color("694b3c"))
	draw_rect(Rect2(p + Vector2(9, 24), Vector2(12, 11)), Color("83c6d0"))
	draw_rect(Rect2(p + Vector2(43, 24), Vector2(12, 11)), Color("83c6d0"))

func _draw_trainer() -> void:
	var p := Vector2(player_tile * TILE)
	_draw_ellipse(p + Vector2(16, 27), Vector2(10, 4), Color(0, 0, 0, 0.22))
	draw_rect(Rect2(p + Vector2(9, 12), Vector2(14, 13)), Color("d34f58"))
	draw_rect(Rect2(p + Vector2(7, 11), Vector2(18, 4)), Color("2d476d"))
	draw_rect(Rect2(p + Vector2(10, 25), Vector2(5, 5)), Color("3c4353"))
	draw_rect(Rect2(p + Vector2(17, 25), Vector2(5, 5)), Color("3c4353"))
	draw_rect(Rect2(p + Vector2(11, 4), Vector2(10, 9)), Color("f1c39e"))
	draw_rect(Rect2(p + Vector2(9, 2), Vector2(14, 4)), Color("315883"))
	draw_rect(Rect2(p + Vector2(17, 7), Vector2(2, 2)), Color("333344"))

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		var point := center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y)
		draw_circle(point, 1.7, color)

func _draw_hud() -> void:
	draw_rect(Rect2(12, 12, 330, 46), Color(0.08, 0.13, 0.18, 0.84))
	draw_string(ThemeDB.fallback_font, Vector2(25, 32), "MEU POKÉMON  ·  ROTA 01", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("fff1c9"))
	draw_string(ThemeDB.fallback_font, Vector2(25, 49), "Uma aventura começa em Vila Aurora", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("b9d7cb"))
	draw_rect(Rect2(12, 310, 616, 38), Color(0.08, 0.13, 0.18, 0.86))
	draw_string(ThemeDB.fallback_font, Vector2(24, 334), message, HORIZONTAL_ALIGNMENT_LEFT, 588, 13, Color("fff1c9"))
