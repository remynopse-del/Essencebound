extends Node2D
## First playable dungeon exploration slice. Rooms and corridors are procedural;
## combat and salvage are Essencebound-original prototype systems, not book canon.

const EXPEDITION_SCRIPT = preload("res://scripts/dungeon_expedition.gd")
const TILESET_PATH := "res://assets/dungeon/pixel_dungeon/character and tileset/Dungeon_Tileset.png"
const PLAYER_ATLAS_PATH := "res://assets/dungeon/pixel_dungeon/character and tileset/Dungeon_Character.png"
const SKELETON_FRAME_PATH := "res://assets/dungeon/pixel_dungeon/Character_animation/monsters_idle/skeleton1/v1/"
const TILE := 32
const MAP_W := 40
const MAP_H := 28
const MAX_ENEMIES := 4
const MAX_DUNGEON_FLOOR := 100

var expedition
var tileset: Texture2D
var player_atlas: Texture2D
var skeleton_frames: Array[Texture2D] = []
var floor_cells: Dictionary = {}
var rooms: Array[Rect2i] = []
var enemies: Array[Dictionary] = []
var player_cell := Vector2i(0, 0)
var player_hp := 100
var move_cooldown := 0.0
var enemy_clock := 0.0
var animation_clock := 0.0
var frame_index := 0
var floor_cleared := false
var boss_defeated := false
var touch_direction := Vector2.ZERO
var status_label: Label
var floor_label: Label
var hp_label: Label
var loot_label: Label
var descend_button: Button
var attack_button: Button
var kit_warning: Label

func _ready() -> void:
	expedition = EXPEDITION_SCRIPT.new()
	expedition.configure()
	if not expedition.active:
		var started: Dictionary = expedition.start_expedition("terra_resume_%d" % int(Time.get_unix_time_from_system()))
		if not bool(started.get("success", false)):
			push_warning(str(started.get("reason", "Could not start dungeon expedition.")))
	tileset = load(TILESET_PATH) as Texture2D
	player_atlas = load(PLAYER_ATLAS_PATH) as Texture2D
	for i in range(1, 5):
		var texture := load(SKELETON_FRAME_PATH + "skeleton_v1_%d.png" % i) as Texture2D
		if texture != null:
			skeleton_frames.append(texture)
	_build_hud()
	if tileset == null or player_atlas == null or skeleton_frames.is_empty():
		kit_warning.text = "Dungeon art missing — extract Essencebound_Dungeon_Art_Starter_Kit.zip at the repository root."
	_build_floor()
	_refresh_hud()

func _process(delta: float) -> void:
	animation_clock += delta
	if animation_clock >= 0.16:
		animation_clock = 0.0
		frame_index = (frame_index + 1) % maxi(1, skeleton_frames.size())
		queue_redraw()
	move_cooldown = maxf(0.0, move_cooldown - delta)
	enemy_clock += delta
	if enemy_clock >= 0.72 and not floor_cleared and player_hp > 0:
		enemy_clock = 0.0
		_enemy_turn()
	if touch_direction != Vector2.ZERO and move_cooldown <= 0.0 and not floor_cleared:
		_try_step(Vector2i(roundi(touch_direction.x), roundi(touch_direction.y)))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var direction := Vector2i.ZERO
		match event.keycode:
			KEY_W, KEY_UP: direction = Vector2i.UP
			KEY_S, KEY_DOWN: direction = Vector2i.DOWN
			KEY_A, KEY_LEFT: direction = Vector2i.LEFT
			KEY_D, KEY_RIGHT: direction = Vector2i.RIGHT
			KEY_SPACE: _attack()
			KEY_E: _return_to_terra()
		if direction != Vector2i.ZERO:
			_try_step(direction)

func _build_floor() -> void:
	floor_cells.clear()
	rooms.clear()
	enemies.clear()
	floor_cleared = false
	boss_defeated = false
	var rng := RandomNumberGenerator.new()
	rng.seed = int(expedition.current_floor) * 9187 + 4421
	for attempt in range(80):
		if rooms.size() >= 7:
			break
		var w := rng.randi_range(5, 9)
		var h := rng.randi_range(4, 7)
		var x := rng.randi_range(2, MAP_W - w - 2)
		var y := rng.randi_range(2, MAP_H - h - 2)
		var candidate := Rect2i(x, y, w, h)
		var overlaps := false
		for room in rooms:
			if room.grow(1).intersects(candidate):
				overlaps = true
				break
		if not overlaps:
			rooms.append(candidate)
	if rooms.is_empty():
		rooms.append(Rect2i(4, 4, 8, 6))
	for room in rooms:
		for y in range(room.position.y, room.end.y):
			for x in range(room.position.x, room.end.x):
				floor_cells[Vector2i(x, y)] = true
	for i in range(1, rooms.size()):
		var previous := _room_center(rooms[i - 1])
		var current := _room_center(rooms[i])
		var cursor := previous
		while cursor.x != current.x:
			floor_cells[cursor] = true
			cursor.x += 1 if current.x > cursor.x else -1
		while cursor.y != current.y:
			floor_cells[cursor] = true
			cursor.y += 1 if current.y > cursor.y else -1
		floor_cells[current] = true
	player_cell = _room_center(rooms[0])
	if expedition.is_boss_floor():
		var boss_room := rooms[rooms.size() - 1]
		enemies.append({"cell": _room_center(boss_room), "hp": 120, "max_hp": 120, "boss": true, "name": "Floor Guardian"})
	else:
		for i in range(1, mini(rooms.size(), MAX_ENEMIES + 1)):
			enemies.append({"cell": _room_center(rooms[i]), "hp": 35, "max_hp": 35, "boss": false, "name": "Dungeon Skeleton"})
	queue_redraw()

func _room_center(room: Rect2i) -> Vector2i:
	return Vector2i(room.position.x + room.size.x / 2, room.position.y + room.size.y / 2)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(275, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#17151deF")
	style.border_color = Color("#b99b68")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 3)
	panel.add_child(stack)
	floor_label = Label.new()
	floor_label.add_theme_color_override("font_color", Color("#f0d49b"))
	stack.add_child(floor_label)
	hp_label = Label.new()
	stack.add_child(hp_label)
	loot_label = Label.new()
	loot_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(loot_label)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(status_label)
	kit_warning = Label.new()
	kit_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kit_warning.add_theme_color_override("font_color", Color("#e6bc75"))
	kit_warning.add_theme_font_size_override("font_size", 10)
	stack.add_child(kit_warning)
	var controls := HBoxContainer.new()
	controls.position = Vector2(12, 420)
	layer.add_child(controls)
	_add_move_button(controls, "↑", Vector2.UP)
	_add_move_button(controls, "←", Vector2.LEFT)
	_add_move_button(controls, "↓", Vector2.DOWN)
	_add_move_button(controls, "→", Vector2.RIGHT)
	attack_button = Button.new()
	attack_button.text = "ATTACK"
	attack_button.custom_minimum_size = Vector2(100, 52)
	attack_button.pressed.connect(_attack)
	controls.add_child(attack_button)
	descend_button = Button.new()
	descend_button.text = "DESCEND"
	descend_button.disabled = true
	descend_button.custom_minimum_size = Vector2(105, 52)
	descend_button.pressed.connect(_descend)
	controls.add_child(descend_button)
	var return_button := Button.new()
	return_button.text = "RETURN TO TERRA"
	return_button.custom_minimum_size = Vector2(145, 52)
	return_button.pressed.connect(_return_to_terra)
	controls.add_child(return_button)

func _add_move_button(parent: HBoxContainer, caption: String, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(48, 52)
	button.button_down.connect(func(): touch_direction = direction)
	button.button_up.connect(func(): touch_direction = Vector2.ZERO)
	parent.add_child(button)

func _refresh_hud() -> void:
	floor_label.text = "SYSTEM DUNGEON  •  FLOOR %d%s" % [expedition.current_floor, "  /  BOSS" if expedition.is_boss_floor() else ""]
	hp_label.text = "VITALITY  %d / 100" % player_hp
	var parts: Array[String] = []
	for resource in expedition.salvage:
		parts.append("%s %d" % [str(resource).replace("_", " "), int(expedition.salvage[resource])])
	loot_label.text = "UNBANKED SALVAGE  " + (", ".join(parts) if not parts.is_empty() else "none")
	if floor_cleared:
		status_label.text = "Floor cleared. Salvage secured. Descend when ready or return to Terra."
		descend_button.disabled = expedition.current_floor >= MAX_DUNGEON_FLOOR
	else:
		status_label.text = "Defeat the dungeon creatures to clear this floor. Move with WASD or the touch controls; attack adjacent enemies."
		descend_button.disabled = true

func _try_step(direction: Vector2i) -> void:
	if move_cooldown > 0.0 or floor_cleared or player_hp <= 0:
		return
	move_cooldown = 0.14
	var target := player_cell + direction
	if not floor_cells.has(target):
		return
	for i in range(enemies.size()):
		if enemies[i].cell == target:
			_attack_enemy(i)
			return
	player_cell = target
	_enemy_turn()
	queue_redraw()

func _attack() -> void:
	if floor_cleared or player_hp <= 0:
		return
	var target_index := -1
	var best_distance := 99
	for i in range(enemies.size()):
		var cell: Vector2i = enemies[i].cell
		var distance := absi(cell.x - player_cell.x) + absi(cell.y - player_cell.y)
		if distance <= 1 and distance < best_distance:
			best_distance = distance
			target_index = i
	if target_index >= 0:
		_attack_enemy(target_index)
	else:
		status_label.text = "No enemy is close enough to strike."

func _attack_enemy(index: int) -> void:
	var enemy: Dictionary = enemies[index]
	enemy.hp = int(enemy.hp) - (60 if bool(enemy.boss) else 25)
	if int(enemy.hp) <= 0:
		if bool(enemy.boss):
			boss_defeated = true
		enemies.remove_at(index)
		status_label.text = "%s defeated." % str(enemy.name)
	else:
		enemies[index] = enemy
		status_label.text = "%s — %d / %d vitality." % [str(enemy.name), int(enemy.hp), int(enemy.max_hp)]
	if enemies.is_empty():
		_clear_floor()
	_refresh_hud()
	queue_redraw()

func _enemy_turn() -> void:
	if floor_cleared:
		return
	for i in range(enemies.size()):
		var enemy: Dictionary = enemies[i]
		var cell: Vector2i = enemy.cell
		var dx := player_cell.x - cell.x
		var dy := player_cell.y - cell.y
		if absi(dx) + absi(dy) <= 1:
			player_hp = maxi(0, player_hp - (12 if bool(enemy.boss) else 5))
		else:
			var step := Vector2i.ZERO
			if absi(dx) >= absi(dy):
				step.x = signi(dx)
			else:
				step.y = signi(dy)
			var candidate := cell + step
			if floor_cells.has(candidate) and candidate != player_cell and not _enemy_at(candidate):
				enemy.cell = candidate
				enemies[i] = enemy
	if player_hp <= 0:
		status_label.text = "You are incapacitated. Return to Terra; your unbanked expedition salvage remains at risk."
	_refresh_hud()
	queue_redraw()

func _enemy_at(cell: Vector2i) -> bool:
	for enemy in enemies:
		if enemy.cell == cell:
			return true
	return false

func _clear_floor() -> void:
	var boss_floor := expedition.is_boss_floor()
	var result: Dictionary = expedition.complete_current_floor(boss_floor and boss_defeated)
	if not bool(result.get("success", false)):
		status_label.text = str(result.get("reason", "Floor completion failed."))
		return
	floor_cleared = true
	_refresh_hud()

func _descend() -> void:
	if not floor_cleared or expedition.current_floor >= expedition.MAX_FLOOR:
		return
	_build_floor()
	_refresh_hud()

func _return_to_terra() -> void:
	get_tree().change_scene_to_file("res://scenes/terra_overworld.tscn")

func _draw() -> void:
	var viewport := get_viewport_rect().size
	var origin := viewport * 0.5 - (Vector2(player_cell) + Vector2(0.5, 0.5)) * TILE
	var floor_region := Rect2i(16, 16, 16, 16)
	var wall_region := Rect2i(16, 0, 16, 16)
	for y in range(MAP_H):
		for x in range(MAP_W):
			var cell := Vector2i(x, y)
			var rect := Rect2(origin + Vector2(x, y) * TILE, Vector2(TILE, TILE))
			if floor_cells.has(cell):
				if tileset != null:
					draw_texture_rect_region(tileset, rect, floor_region)
				else:
					draw_rect(rect, Color("#51404a"))
			else:
				var near_floor := false
				for offset in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					if floor_cells.has(cell + offset):
						near_floor = true
						break
				if near_floor:
					if tileset != null:
						draw_texture_rect_region(tileset, rect, wall_region)
					else:
						draw_rect(rect, Color("#30232e"))
	for enemy in enemies:
		var cell: Vector2i = enemy.cell
		var rect := Rect2(origin + Vector2(cell) * TILE, Vector2(TILE, TILE))
		if not skeleton_frames.is_empty():
			var scale_size := Vector2(48, 48) if bool(enemy.boss) else Vector2(32, 32)
			var draw_rect := Rect2(rect.position + (rect.size - scale_size) * 0.5, scale_size)
			draw_texture_rect(skeleton_frames[frame_index % skeleton_frames.size()], draw_rect, false)
		else:
			draw_rect(rect.grow(-7), Color("#a7a1b5"))
	var player_rect := Rect2(origin + Vector2(player_cell) * TILE, Vector2(TILE, TILE))
	if player_atlas != null:
		draw_texture_rect_region(player_atlas, player_rect, Rect2i(0, 0, 16, 16))
	else:
		draw_rect(player_rect.grow(-8), Color("#e5c27d"))
