extends Node2D
## First native rendering pass for Terra. Separate from the authoritative Guild Refuge scene.
## Uses the user's supplied 32x32 isometric atlas as a texture atlas; no TileSet is claimed yet.

const LAYOUT_PATH := "res://data/terra_island.layout.json"
const TERRAIN_ATLAS_PATH := "res://assets/terra/Terra_Overworld/Terrain/spritesheet.png"
const BUILDING_ATLAS_PATH := "res://assets/terra/Terra_Overworld/Buildings/ready_to_use_houses.png"
const TILE_PX := 32
const BUILDING_SCALE := 0.5
const RESTORATION_SCRIPT = preload("res://scripts/terra_restoration.gd")
const DUNGEON_SCRIPT = preload("res://scripts/dungeon_expedition.gd")
const GRID_STEP_X := 16.0
const GRID_STEP_Y := 8.0
const WALK_SPEED := 5.0

var layout: Dictionary = {}
var terrain_atlas: Texture2D
var building_atlas: Texture2D
var restoration_stage := 0
var restoration_manager
var dungeon_manager
var expedition_label: Label
var player_grid := Vector2(37, 48)
var touch_origin := Vector2.ZERO
var touch_direction := Vector2.ZERO
var touch_active := false
var map_valid := false
var status_label: Label
var stage_label: Label
var inventory_label: Label
var cost_label: Label
var restore_button: Button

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
	dungeon_manager = DUNGEON_SCRIPT.new()
	dungeon_manager.configure()
	dungeon_manager.expedition_changed.connect(_on_expedition_changed)
	restoration_manager.stage_changed.connect(_on_restoration_stage_changed)
	restoration_manager.inventory_changed.connect(_on_inventory_changed)
	restoration_stage = restoration_manager.current_stage
	_build_restoration_hud()
	_refresh_restoration_hud()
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
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_interact_nearby()
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x <= 300.0 and event.position.y <= 430.0:
			touch_active = false
			touch_direction = Vector2.ZERO
			return
		touch_active = event.pressed
		if event.pressed:
			touch_origin = event.position
			touch_direction = Vector2.ZERO
		else:
			touch_direction = Vector2.ZERO
	elif event is InputEventScreenDrag and touch_active:
		var drag := event.position - touch_origin
		touch_direction = Vector2(drag.x, drag.y).normalized() if drag.length() > 18.0 else Vector2.ZERO


func _build_restoration_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TerraHUD"
	layer.layer = 10
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(14, 66)
	panel.custom_minimum_size = Vector2(260, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#18232be8")
	panel_style.border_color = Color("#a98b58")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 12
	panel_style.content_margin_right = 12
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 5)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "TERRA  /  SETTLEMENT"
	heading.add_theme_color_override("font_color", Color("#f0d49b"))
	stack.add_child(heading)
	stage_label = Label.new()
	stage_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(stage_label)
	inventory_label = Label.new()
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(inventory_label)
	cost_label = Label.new()
	cost_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cost_label.add_theme_color_override("font_color", Color("#d8c49e"))
	cost_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(cost_label)
	expedition_label = Label.new()
	expedition_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	expedition_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(expedition_label)
	var gather_button := Button.new()
	gather_button.text = "INTERACT / GATHER  [E]"
	gather_button.pressed.connect(_interact_nearby)
	stack.add_child(gather_button)
	restore_button = Button.new()
	restore_button.text = "RESTORE SETTLEMENT"
	restore_button.pressed.connect(_restore_next_stage)
	stack.add_child(restore_button)
	status_label = Label.new()
	status_label.text = "Explore Terra and gather supplies."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(status_label)

func _refresh_restoration_hud() -> void:
	if restoration_manager == null or stage_label == null:
		return
	var current_name := "Unknown"
	for definition in layout.get("restoration_stages", []):
		if int(definition.get("stage", -1)) == restoration_stage:
			current_name = str(definition.get("name", current_name))
	stage_label.text = "Stage %d / 4 — %s" % [restoration_stage, current_name]
	var inv: Dictionary = restoration_manager.inventory
	inventory_label.text = "SUPPLIES\nWood %d   Stone %d   Fiber %d   Herbs %d\nFood %d   Ore %d   Cores %d" % [
		int(inv.get("wood", 0)), int(inv.get("stone", 0)), int(inv.get("fiber", 0)), int(inv.get("herbs", 0)),
		int(inv.get("food", 0)), int(inv.get("ore", 0)), int(inv.get("monster_cores", 0))
	]
	_refresh_expedition_hud()
	var next_stage := restoration_manager.get_next_stage_definition()
	if next_stage.is_empty():
		cost_label.text = "Terra has reached its final restoration stage."
		restore_button.disabled = true
		restore_button.text = "TERRA RESTORED"
	else:
		var cost: Dictionary = next_stage.get("cost", {})
		var parts: Array[String] = []
		for resource in cost:
			parts.append("%s %d" % [str(resource).replace("_", " "), int(cost[resource])])
		cost_label.text = "NEXT: %s\nRequired: %s" % [str(next_stage.get("name", "Next stage")), "  •  ".join(parts)]
		restore_button.disabled = false
		restore_button.text = "RESTORE: %s" % str(next_stage.get("name", "SETTLEMENT")).to_upper()


func _refresh_expedition_hud() -> void:
	if expedition_label == null or dungeon_manager == null:
		return
	if not dungeon_manager.active:
		expedition_label.text = "DUNGEON\nNo active expedition. Restore the Survivor Outpost to unlock the gate."
		return
	var loot_parts: Array[String] = []
	for resource in dungeon_manager.salvage:
		loot_parts.append("%s %d" % [str(resource).replace("_", " "), int(dungeon_manager.salvage[resource])])
	var boss_note := "  •  BOSS FLOOR" if dungeon_manager.is_boss_floor() else ""
	expedition_label.text = "EXPEDITION — Floor %d%s\nUnbanked salvage: %s\nReturn to the Portal of Refuge to extract." % [
		dungeon_manager.current_floor, boss_note,
		", ".join(loot_parts) if not loot_parts.is_empty() else "none"
	]

func _on_expedition_changed(_snapshot: Dictionary) -> void:
	_refresh_expedition_hud()

func _on_inventory_changed(_inventory: Dictionary) -> void:
	_refresh_restoration_hud()

func _restore_next_stage() -> void:
	var result: Dictionary = restoration_manager.advance()
	status_label.text = str(result.get("reason", ""))
	_refresh_restoration_hud()
	queue_redraw()

func _interact_nearby() -> void:
	if not map_valid or restoration_manager == null:
		return
	var nearest_resource: Dictionary = {}
	var resource_distance := 999.0
	for node in layout.get("resources", []):
		if restoration_manager.gathered_nodes.has(str(node.get("id", ""))):
			continue
		var grid: Array = node.get("grid", [0, 0])
		var distance := player_grid.distance_to(Vector2(float(grid[0]), float(grid[1])))
		if distance < resource_distance:
			resource_distance = distance
			nearest_resource = node
	if not nearest_resource.is_empty() and resource_distance <= 2.0:
		var result: Dictionary = restoration_manager.gather_node(
			str(nearest_resource.get("id", "")),
			str(nearest_resource.get("type", "")),
			int(nearest_resource.get("yield", 1))
		)
		status_label.text = str(result.get("reason", ""))
		_refresh_restoration_hud()
		queue_redraw()
		return
	var nearest_poi: Dictionary = {}
	var poi_distance := 999.0
	for poi in layout.get("points_of_interest", []):
		var grid: Array = poi.get("grid", [0, 0])
		var distance := player_grid.distance_to(Vector2(float(grid[0]), float(grid[1])))
		if distance < poi_distance:
			poi_distance = distance
			nearest_poi = poi
	if not nearest_poi.is_empty() and poi_distance <= 2.5:
		var poi_id := str(nearest_poi.get("id", ""))
		if poi_id == "dungeon_gate":
			if restoration_stage < 1:
				status_label.text = "The System Dungeon remains sealed until Terra reaches Survivor Outpost."
			else:
				if not dungeon_manager.active:
					var run_id := "terra_%d" % int(Time.get_unix_time_from_system())
					var started: Dictionary = dungeon_manager.start_expedition(run_id)
					status_label.text = str(started.get("reason", ""))
					if not bool(started.get("success", false)):
						return
				get_tree().change_scene_to_file("res://scenes/dungeon_expedition.tscn")
		elif poi_id == "refuge_portal" and dungeon_manager.active:
			var extracted: Dictionary = dungeon_manager.extract_to_terra(restoration_manager)
			status_label.text = str(extracted.get("reason", ""))
		else:
			status_label.text = "%s — %s" % [str(nearest_poi.get("name", "Location")), str(nearest_poi.get("function", ""))]
		_refresh_expedition_hud()
		_refresh_restoration_hud()
	else:
		status_label.text = "Nothing close enough to interact with. Move beside a resource or location."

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


## Update the visible settlement tier after a persisted restoration transition.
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
	_refresh_restoration_hud()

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
