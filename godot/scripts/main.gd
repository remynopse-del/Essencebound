extends Node2D

const MAP_W := 44
const MAP_H := 36
const TILE_W := 32.0
const TILE_H := 16.0
const MOVE_SPEED := 4.0
const PLAYER_START := Vector2(21, 23)

var player_grid := PLAYER_START
var camera_offset := Vector2.ZERO
var resources := {"wood": 0, "stone": 0, "herbs": 0, "forage": 0}
var gathered: Array[String] = []
var message := "Welcome to the Guild Refuge. Explore the sanctuary."
var active_touch := Vector2.ZERO
var interact_requested := false
var poi := [
	{"name":"Guild Hall", "cell":Vector2(22,10), "kind":"building", "desc":"The Guild Steward coordinates the sanctuary and its survivors."},
	{"name":"Wayfarer Inn", "cell":Vector2(13,15), "kind":"building", "desc":"A warm room, a meal and rumours from the survivors."},
	{"name":"Field Infirmary", "cell":Vector2(30,15), "kind":"building", "desc":"The infirmary treats injuries from the first days after Initialization."},
	{"name":"Blacksmith", "cell":Vector2(14,25), "kind":"building", "desc":"The forge is cold for now. Tools and repairs will become available here."},
	{"name":"Stables", "cell":Vector2(29,25), "kind":"building", "desc":"The stable hands are tending the settlement animals."},
	{"name":"System Beacon", "cell":Vector2(21,19), "kind":"beacon", "desc":"The System Beacon hums softly. Its light marks where survivors first gathered."},
	{"name":"Old Well", "cell":Vector2(18,20), "kind":"prop", "desc":"A deep stone well. Fresh water is precious to the settlement."},
	{"name":"Market Row", "cell":Vector2(21,24), "kind":"prop", "desc":"Survivors trade food, tools and salvaged goods beneath patched awnings."},
	{"name":"Survivor Camp", "cell":Vector2(11,26), "kind":"prop", "desc":"Families and newcomers share a crowded camp inside the walls."},
	{"name":"Community Fields", "cell":Vector2(12,24), "kind":"prop", "desc":"Small crop beds are being prepared to feed the sanctuary."},
	{"name":"East Gate", "cell":Vector2(35,19), "kind":"gate", "desc":"The gate is guarded. Beyond it, dense forest stretches into unknown territory."},
	{"name":"River Bridge", "cell":Vector2(41,19), "kind":"bridge", "desc":"The crossing leads away from the Guild. The forest beyond has not been surveyed."}
]
var nodes := [
	{"id":"wood_a","type":"wood","cell":Vector2(5,22)}, {"id":"wood_b","type":"wood","cell":Vector2(39,27)},
	{"id":"stone_a","type":"stone","cell":Vector2(4,10)}, {"id":"stone_b","type":"stone","cell":Vector2(38,8)},
	{"id":"herbs_a","type":"herbs","cell":Vector2(4,27)}, {"id":"herbs_b","type":"herbs","cell":Vector2(38,31)},
	{"id":"forage_a","type":"forage","cell":Vector2(6,17)}, {"id":"forage_b","type":"forage","cell":Vector2(38,22)}
]

func _ready() -> void:
	queue_redraw()

func _process(delta: float) -> void:
	var direction := Vector2(
		float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
		float(Input.is_action_pressed("move_down")) - float(Input.is_action_pressed("move_up"))
	) + active_touch
	if direction.length() > 1.0:
		direction = direction.normalized()
	var step := direction * MOVE_SPEED * delta
	var next_x := player_grid.x + step.x
	var next_y := player_grid.y + step.y
	if not _blocked(Vector2(next_x, player_grid.y)):
		player_grid.x = next_x
	if not _blocked(Vector2(player_grid.x, next_y)):
		player_grid.y = next_y
	if Input.is_action_just_pressed("interact") or interact_requested:
		interact_requested = false
		_interact()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var p := event.position
			if p.x < 150 and p.y > get_viewport_rect().size.y - 170:
				active_touch = Vector2((p.x - 75.0) / 55.0, (p.y - (get_viewport_rect().size.y - 110.0)) / 55.0)
				active_touch = active_touch.limit_length(1.0)
			elif p.x > get_viewport_rect().size.x - 120 and p.y > get_viewport_rect().size.y - 150:
				interact_requested = true
		else:
			active_touch = Vector2.ZERO

func _blocked(cell: Vector2) -> bool:
	if cell.x < 8 or cell.x > 35 or cell.y < 6 or cell.y > 29:
		return true
	if cell.y <= 6.0 or cell.y >= 29.0 or cell.x <= 8.0:
		return true
	if cell.x >= 35.0 and not (cell.y >= 17.0 and cell.y <= 20.0):
		return true
	if cell.x >= 38.0 and cell.x <= 43.0 and cell.y >= 13.0 and cell.y <= 24.0:
		if not (cell.x >= 40.0 and cell.x <= 42.0 and cell.y >= 18.0 and cell.y <= 20.0):
			return true
	for p in poi:
		if p.kind == "building" and absf(cell.x - p.cell.x) <= 1.4 and absf(cell.y - p.cell.y) <= 1.1:
			return true
	return false

func _interact() -> void:
	var best: Dictionary = {}
	var best_distance := 999.0
	for p in poi:
		var d: float = player_grid.distance_to(p.cell)
		if d < best_distance:
			best_distance = d
			best = p
	for n in nodes:
		var d: float = player_grid.distance_to(n.cell)
		if d < best_distance:
			best_distance = d
			best = n
	if best.is_empty() or best_distance > 2.2:
		message = "Move closer to a location or resource."
	elif best.has("type"):
		var id: String = best.id
		if gathered.has(id):
			message = "This resource has already been gathered."
		else:
			gathered.append(id)
			resources[best.type] += 1
			message = "Gathered %s. Supplies updated." % best.type
	else:
		message = "%s — %s" % [best.name, best.desc]

func _iso(cell: Vector2) -> Vector2:
	return Vector2((cell.x - cell.y) * TILE_W * 0.5, (cell.x + cell.y) * TILE_H * 0.5)

func _draw_diamond(center: Vector2, color: Color) -> void:
	var points := PackedVector2Array([
		center + Vector2(0, -TILE_H * 0.5), center + Vector2(TILE_W * 0.5, 0),
		center + Vector2(0, TILE_H * 0.5), center + Vector2(-TILE_W * 0.5, 0)
	])
	draw_colored_polygon(points, color)

func _draw() -> void:
	var view := get_viewport_rect().size
	var player_pos := _iso(player_grid)
	var offset := view * 0.5 - player_pos
	for y in range(MAP_H):
		for x in range(MAP_W):
			var cell := Vector2(x, y)
			var tint := Color("#426346") if (x * 7 + y * 13) % 9 < 5 else Color("#4b704b")
			_draw_diamond(_iso(cell) + offset, tint)
	for y in range(8, 29):
		for x in range(9, 35):
			if absf(x - 21) < 2 or absf(y - 19) < 1.2 or (x > 16 and x < 26 and y > 17 and y < 26):
				_draw_diamond(_iso(Vector2(x,y)) + offset, Color("#8b7953"))
	for x in range(8, 36):
		_draw_diamond(_iso(Vector2(x,6)) + offset, Color("#9a9276"))
		_draw_diamond(_iso(Vector2(x,29)) + offset, Color("#9a9276"))
	for y in range(7, 29):
		_draw_diamond(_iso(Vector2(8,y)) + offset, Color("#9a9276"))
		if y < 17 or y > 20:
			_draw_diamond(_iso(Vector2(35,y)) + offset, Color("#9a9276"))
	for y in range(13, 25):
		for x in range(38, 44):
			_draw_diamond(_iso(Vector2(x,y)) + offset, Color("#36788a"))
	for p in poi:
		var q: Vector2 = _iso(p.cell) + offset
		if p.kind == "building":
			draw_rect(Rect2(q + Vector2(-15,-25), Vector2(30,25)), Color("#6b5140"))
			draw_colored_polygon(PackedVector2Array([q+Vector2(-19,-25),q+Vector2(0,-42),q+Vector2(19,-25)]),Color("#a77a51"))
		elif p.kind == "beacon":
			draw_circle(q + Vector2(0,-18), 8, Color("#5fd7e4"))
			draw_rect(Rect2(q+Vector2(-2,-33),Vector2(4,20)),Color("#b8faff"))
		else:
			draw_rect(Rect2(q+Vector2(-8,-17),Vector2(16,17)),Color("#b28a55"))
	for n in nodes:
		if not gathered.has(n.id):
			var col := Color("#b47b43") if n.type == "wood" else Color("#b3b6ae") if n.type == "stone" else Color("#7fbd69") if n.type == "herbs" else Color("#d2c57c")
			draw_circle(_iso(n.cell)+offset+Vector2(0,-5),5,col)
	draw_circle(player_pos + offset + Vector2(0,-7), 7, Color("#e6d5ae"))
	draw_rect(Rect2(player_pos+offset+Vector2(-5,-9),Vector2(10,9)),Color("#426d89"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(14,22), "HEALTH 100/100   WOOD %d  STONE %d  HERBS %d  FORAGE %d" % [resources.wood,resources.stone,resources.herbs,resources.forage], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#fff1cf"))
	draw_string(font, Vector2(14, view.y - 54), message, HORIZONTAL_ALIGNMENT_LEFT, view.x - 170, 13, Color("#fff1cf"))
	draw_string(font, Vector2(18, view.y - 18), "◀  ▲  ▼  ▶", HORIZONTAL_ALIGNMENT_LEFT, 130, 16, Color("#fff1cf"))
	draw_string(font, Vector2(view.x - 108, view.y - 25), "INTERACT", HORIZONTAL_ALIGNMENT_LEFT, 100, 12, Color("#fff1cf"))
