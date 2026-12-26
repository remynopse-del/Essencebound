extends Node2D
## First native rendering pass for Terra. Separate from the authoritative Guild Refuge scene.
## Uses the user's supplied 32x32 isometric atlas as a texture atlas; no TileSet is claimed yet.

const LAYOUT_PATH := "res://data/terra_island.layout.json"
const TERRAIN_ATLAS_PATH := "res://assets/terra/Terra_Overworld/Terrain/spritesheet.png"
const BUILDING_ATLAS_PATH := "res://assets/terra/Terra_Overworld/Buildings/ready_to_use_houses.png"
const TILE_PX := 32
const BUILDING_SCALE := 0.5
const RESTORATION_SCRIPT = preload("res://scripts/terra_restoration.gd")
const GRID_STEP_X := 16.0
const GRID_STEP_Y := 8.0
const WALK_SPEED := 5.0

var layout: Dictionary = {}
var terrain_atlas: Texture2D
var building_atlas: Texture2D
var restoration_stage := 0
var restoration_manager
var player_grid := Vector2(37, 48)
var touch_origin := Vector2.ZERO
var touch_direction := Vector2.ZERO
var touch_active := false
var map_valid := false

func _ready() -> void:
	var file := FileAccess.open(LAYOUT_PATH, FileAccess.READ)
	if file == null:
		push_error("Terra layout could not be opened: " + LAYOUT_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Terra layout is not a JSON object.")
		return
	layout = parsed
	restoration_manager = RESTORATION_SCRIPT.new()
	restoration_manager.configure(layout)
	restoration_manager.stage_changed.connect(_on_restoration_stage_changed)
	restoration_stage = restoration_manager.current_stage
	var dimensions: Dictionary = layout.get("dimensions", {})
	if int(dimensions.get("columns", 0)) != 80 or int(dimensions.get("rows", 0)) != 60:
		push_error("Terra layout dimensions must remain 80x60.")
		return
	var atlas_image := load(TERRAIN_ATLAS_PATH)
	if atlas_image == null or not (atlas_image is Texture2D):
		push_warning("Terra art is not imported yet. Run the Terra starter-kit importer first.")
		return
	terrain_atlas = atlas_image as Texture2D
	var buildings_image := load(BUILDING_ATLAS_PATH)
	if buildings_image is Texture2D:
		building_atlas = buildings_image as Texture2D
	else:
		push_warning("Terra building atlas is not imported yet; POI markers will remain visible.")
	var spawn: Array = layout.get("start", {}).get("spawn", [37, 48])
	player_grid = Vector2(float(spawn[0]), float(spawn[1]))
	map_valid = true
	queue_redraw()

func _process(delta: float) -> void:
	if not map_valid:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_active and touch_direction.length() > 0.18:
		direction = touch_direction
	if direction.length() <= 0.01:
		return
	var next_position := player_grid + direction.normalized() * WALK_SPEED * delta
	if _is_land(next_position):
		player_grid = next_position
		queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		touch_active = event.pressed
		if event.pressed:
			touch_origin = event.position
			touch_direction = Vector2.ZERO
		else:
			touch_direction = Vector2.ZERO
	elif event is InputEventScreenDrag and touch_active:
		var drag := event.position - touch_origin
		touch_direction = Vector2(drag.x, drag.y).normalized() if drag.length() > 18.0 else Vector2.ZERO

func _draw() -> void:
	if not map_valid or terrain_atlas == null:
		_draw_missing_assets()
		return
	var viewport_size := get_viewport_rect().size
	var player_iso := _grid_to_iso(player_grid)
	var camera := viewport_size * 0.5 - player_iso
	var columns := int(layout.dimensions.columns)
	var rows := int(layout.dimensions.rows)

	# Back-to-front order keeps overlapping 32x32 iso sprites visually consistent.
	for diagonal in range(columns + rows - 1):
		for x in range(columns):
			var y := diagonal - x
			if y < 0 or y >= rows:
				continue
			var cell := Vector2(x, y)
			var tile_id := _terrain_tile(cell)
			_draw_atlas_tile(tile_id, _grid_to_iso(cell) + camera)

	_draw_decorations(camera)
	_draw_restored_buildings(camera)
	_draw_points_of_interest(camera)
	var player_screen := _grid_to_iso(player_grid) + camera
	draw_circle(player_screen + Vector2(0, -5), 7.0, Color("#f4d78c"))
	draw_arc(player_screen + Vector2(0, -5), 10.0, 0.0, TAU, 24, Color("#392b1d"), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(18, 30), "TERRA  •  THE LAST SANCTUARY", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f0dfb3"))
	draw_string(ThemeDB.fallback_font, Vector2(18, 52), "80 × 60 ISOMETRIC  |  DRAG TO MOVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#d3c29a"))

func _draw_missing_assets() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("#162b34"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 48), "TERRA ART NOT IMPORTED", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0dfb3"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 76), "Run tools/import_terra_art_starter_kit.py with your private starter kit.", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#d3c29a"))

func _grid_to_iso(cell: Vector2) -> Vector2:
	var origin: Array = layout.get("projection", {}).get("origin_px", [1280, 180])
	return Vector2((cell.x - cell.y) * GRID_STEP_X, (cell.x + cell.y) * GRID_STEP_Y) - Vector2(float(origin[0]), float(origin[1]))

func _draw_atlas_tile(tile_id: int, center: Vector2) -> void:
	var atlas_x := tile_id % 11
	var atlas_y := floori(float(tile_id) / 11.0)
	var source := Rect2(Vector2(atlas_x * TILE_PX, atlas_y * TILE_PX), Vector2(TILE_PX, TILE_PX))
	draw_texture_rect_region(terrain_atlas, Rect2(center - Vector2(16, 16), Vector2(32, 32)), source)

func _terrain_tile(cell: Vector2) -> int:
	if not _is_land(cell):
		return 115 + int(posmod(int(cell.x * 7.0 + cell.y * 11.0), 6))
	var biome := _biome_for(cell)
	var seed := int(cell.x * 73856093.0) ^ int(cell.y * 19349663.0)
	if biome == "highridge" or biome == "oldruins":
		return [28, 29, 30, 31, 32, 35, 36, 37][posmod(seed, 8)]
	if biome == "eastmarsh":
		return [22, 23, 24, 35, 36, 37][posmod(seed, 6)]
	return [22, 23, 24, 48, 49, 50, 51][posmod(seed, 7)]

func _draw_decorations(camera: Vector2) -> void:
	for y in range(2, 58):
		for x in range(2, 78):
			var cell := Vector2(x, y)
			if not _is_land(cell):
				continue
			var seed := int(x * 92821 + y * 68917)
			var biome := _biome_for(cell)
			var chance := 19 if biome == "northwood" else 11
			if posmod(seed, 100) < chance and not _near_poi(cell, 3.0):
				var decor := 39 + posmod(seed >> 2, 9)
				_draw_atlas_tile(decor, _grid_to_iso(cell) + camera + Vector2(0, -4))
			elif posmod(seed, 83) == 0 and not _near_poi(cell, 2.0):
				_draw_atlas_tile(52 + posmod(seed, 7), _grid_to_iso(cell) + camera + Vector2(0, -2))


## Update the visible settlement tier. This is a scene-level visual hook only;
## resource costs and save persistence will be connected by the restoration system.
func set_restoration_stage(next_stage: int) -> void:
	# Debug/preview hook. Normal progression must use try_advance_restoration().
	restoration_stage = clampi(next_stage, 0, 4)
	queue_redraw()

func try_advance_restoration(inventory: Dictionary) -> Dictionary:
	return restoration_manager.advance(inventory) if restoration_manager != null else {
		"success": false, "stage": restoration_stage, "inventory": inventory.duplicate(true),
		"missing": {}, "reason": "Terra restoration manager is not ready."
	}

func _on_restoration_stage_changed(new_stage: int) -> void:
	set_restoration_stage(new_stage)

func _draw_restored_buildings(camera: Vector2) -> void:
	if building_atlas == null or restoration_stage < 1:
		return
	# Source rectangles are measured from the supplied ready_to_use_houses sheet.
	var building_defs := [
		{"id": "guild_hall", "stage": 1, "grid": [41, 36], "source": Rect2(864, 0, 390, 320)},
		{"id": "wayfarer_inn", "stage": 1, "grid": [33, 35], "source": Rect2(417, 0, 223, 320)},
		{"id": "field_infirmary", "stage": 1, "grid": [46, 36], "source": Rect2(1273, 0, 169, 320)},
		{"id": "market_row", "stage": 1, "grid": [40, 40], "source": Rect2(1692, 0, 132, 320)},
		{"id": "blacksmith", "stage": 2, "grid": [48, 42], "source": Rect2(1472, 0, 191, 320)},
		{"id": "carpenter", "stage": 2, "grid": [29, 40], "source": Rect2(656, 0, 186, 320)},
		{"id": "alchemist", "stage": 2, "grid": [49, 32], "source": Rect2(1273, 0, 169, 320)},
		{"id": "tailor", "stage": 2, "grid": [29, 44], "source": Rect2(417, 0, 223, 320)},
		{"id": "ritual_hall", "stage": 3, "grid": [54, 34], "source": Rect2(864, 0, 390, 320)},
		{"id": "stables", "stage": 3, "grid": [52, 47], "source": Rect2(1692, 0, 132, 320)},
		{"id": "adventure_society", "stage": 3, "grid": [59, 36], "source": Rect2(12, 0, 378, 320)},
		{"id": "magic_society", "stage": 3, "grid": [47, 27], "source": Rect2(656, 0, 186, 320)},
		{"id": "watchtower", "stage": 3, "grid": [58, 52], "source": Rect2(1472, 0, 191, 320)},
		{"id": "archive", "stage": 3, "grid": [44, 27], "source": Rect2(417, 0, 223, 320)},
		{"id": "monster_research", "stage": 4, "grid": [53, 50], "source": Rect2(1692, 0, 132, 320)}
	]
	# Draw in depth order by logical row, not catalogue order.
	building_defs.sort_custom(_building_depth_before)
	for building in building_defs:
		if restoration_stage < int(building.stage):
			continue
		var grid: Array = building.grid
		var base := _grid_to_iso(Vector2(float(grid[0]), float(grid[1]))) + camera
		var source: Rect2 = building.source
		var draw_size := source.size * BUILDING_SCALE
		var destination := Rect2(base - Vector2(draw_size.x * 0.5, draw_size.y), draw_size)
		draw_texture_rect_region(building_atlas, destination, source)

func _building_depth_before(a: Dictionary, b: Dictionary) -> bool:
	var a_grid: Array = a["grid"]
	var b_grid: Array = b["grid"]
	return int(a_grid[0]) + int(a_grid[1]) < int(b_grid[0]) + int(b_grid[1])

func _draw_points_of_interest(camera: Vector2) -> void:
	var font := ThemeDB.fallback_font
	for poi in layout.get("points_of_interest", []):
		var grid: Array = poi.get("grid", [0, 0])
		var cell := Vector2(float(grid[0]), float(grid[1]))
		var point := _grid_to_iso(cell) + camera
		if point.x < -100 or point.x > get_viewport_rect().size.x + 100 or point.y < -80 or point.y > get_viewport_rect().size.y + 80:
			continue
		var active := str(poi.get("initial_state", "")) == "active"
		var marker := Color("#e5c27c") if active else Color("#8b8170")
		draw_circle(point + Vector2(0, -14), 5.0, marker)
		draw_arc(point + Vector2(0, -14), 7.0, 0.0, TAU, 20, Color("#30271e"), 1.5)
		draw_string(font, point + Vector2(10, -12), str(poi.get("name", "Unknown")), HORIZONTAL_ALIGNMENT_LEFT, 220, 10, Color("#f2e6c9"))

func _is_land(cell: Vector2) -> bool:
	var polygon: Array = layout.get("landmass", {}).get("polygon", [])
	return _point_in_polygon(cell, polygon)

func _point_in_polygon(point: Vector2, polygon: Array) -> bool:
	var inside := false
	var j := polygon.size() - 1
	for i in range(polygon.size()):
		var a: Array = polygon[i]
		var b: Array = polygon[j]
		var ax := float(a[0])
		var ay := float(a[1])
		var bx := float(b[0])
		var by := float(b[1])
		var crosses := ((ay > point.y) != (by > point.y)) and (point.x < (bx - ax) * (point.y - ay) / (by - ay) + ax)
		if crosses:
			inside = not inside
		j = i
	return inside

func _biome_for(cell: Vector2) -> String:
	for biome in layout.get("biomes", []):
		if _point_in_polygon(cell, biome.get("polygon", [])):
			return str(biome.get("id", "heartland"))
	return "heartland"

func _near_poi(cell: Vector2, radius: float) -> bool:
	for poi in layout.get("points_of_interest", []):
		var grid: Array = poi.get("grid", [0, 0])
		if cell.distance_to(Vector2(float(grid[0]), float(grid[1]))) <= radius:
			return true
	return false
