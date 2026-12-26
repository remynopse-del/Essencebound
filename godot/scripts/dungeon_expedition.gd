extends RefCounted
## Essencebound-original expedition state machine. It does not simulate combat:
## the combat layer must explicitly report that a floor is cleared and, on
## every tenth floor, that its boss has been defeated.

signal expedition_changed(snapshot: Dictionary)

const SAVE_PATH := "user://dungeon_expedition.cfg"
const BOSS_INTERVAL := 10
const MAX_FLOOR := 100
const REWARDS := {
	"early": {"wood": 2, "stone": 1, "fiber": 1, "food": 1},
	"middle": {"wood": 2, "stone": 2, "fiber": 1, "food": 1, "ore": 1},
	"deep": {"wood": 1, "stone": 2, "fiber": 1, "food": 1, "ore": 2, "herbs": 1}
}

var active := false
var expedition_id := ""
var current_floor := 1
var cleared_floors: Array[int] = []
var salvage: Dictionary = {}
var boss_victories: Array[int] = []

func _ready_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	active = bool(config.get_value("run", "active", false))
	expedition_id = str(config.get_value("run", "expedition_id", ""))
	current_floor = clampi(int(config.get_value("run", "current_floor", 1)), 1, MAX_FLOOR)
	var floors: Variant = config.get_value("run", "cleared_floors", [])
	cleared_floors.clear()
	if floors is Array:
		for floor_number in floors:
			cleared_floors.append(int(floor_number))
	var saved_salvage: Variant = config.get_value("run", "salvage", {})
	salvage = saved_salvage.duplicate(true) if saved_salvage is Dictionary else {}
	var bosses: Variant = config.get_value("run", "boss_victories", [])
	boss_victories.clear()
	if bosses is Array:
		for floor_number in bosses:
			boss_victories.append(int(floor_number))

func configure() -> void:
	_ready_state()

func _save() -> Error:
	var config := ConfigFile.new()
	config.set_value("run", "active", active)
	config.set_value("run", "expedition_id", expedition_id)
	config.set_value("run", "current_floor", current_floor)
	config.set_value("run", "cleared_floors", cleared_floors)
	config.set_value("run", "salvage", salvage)
	config.set_value("run", "boss_victories", boss_victories)
	return config.save(SAVE_PATH)

func start_expedition(new_expedition_id: String) -> Dictionary:
	if active:
		return {"success": false, "reason": "An expedition is already active."}
	if new_expedition_id.strip_edges().is_empty():
		return {"success": false, "reason": "A unique expedition ID is required."}
	active = true
	expedition_id = new_expedition_id
	current_floor = 1
	cleared_floors.clear()
	salvage.clear()
	boss_victories.clear()
	var err := _save()
	if err != OK:
		active = false
		return {"success": false, "reason": "Could not save expedition (error %s)." % err}
	expedition_changed.emit(snapshot())
	return {"success": true, "reason": "Expedition started on floor 1.", "snapshot": snapshot()}

func is_boss_floor(floor_number: int = -1) -> bool:
	var target := current_floor if floor_number < 0 else floor_number
	return target > 0 and target % BOSS_INTERVAL == 0

func _floor_reward(floor_number: int) -> Dictionary:
	var band: Dictionary = REWARDS.early
	if floor_number >= 21:
		band = REWARDS.deep
	elif floor_number >= 6:
		band = REWARDS.middle
	var result: Dictionary = band.duplicate(true)
	# Small deterministic variation: alternate floors yield an additional
	# common material. Values are prototype balance, not source-canon drops.
	if floor_number % 2 == 0:
		result["wood"] = int(result.get("wood", 0)) + 1
	else:
		result["fiber"] = int(result.get("fiber", 0)) + 1
	if is_boss_floor(floor_number):
		result["monster_cores"] = 1 if floor_number < 30 else 2
	return result

func complete_current_floor(boss_defeated: bool = false) -> Dictionary:
	if not active:
		return {"success": false, "reason": "No expedition is active."}
	if current_floor >= MAX_FLOOR and cleared_floors.has(current_floor):
		return {"success": false, "reason": "The prototype dungeon depth limit has been reached."}
	if cleared_floors.has(current_floor):
		return {"success": false, "reason": "This floor is already cleared."}
	if is_boss_floor() and not boss_defeated:
		return {"success": false, "reason": "The floor boss must be defeated before the floor can be cleared."}
	if not is_boss_floor() and boss_defeated:
		return {"success": false, "reason": "There is no scheduled boss on this floor."}
	var next_salvage := salvage.duplicate(true)
	var reward := _floor_reward(current_floor)
	for resource in reward:
		next_salvage[resource] = int(next_salvage.get(resource, 0)) + int(reward[resource])
	var next_cleared := cleared_floors.duplicate()
	next_cleared.append(current_floor)
	var next_bosses := boss_victories.duplicate()
	if is_boss_floor():
		next_bosses.append(current_floor)
	var old_salvage := salvage.duplicate(true)
	var old_cleared := cleared_floors.duplicate()
	var old_bosses := boss_victories.duplicate()
	var old_floor := current_floor
	salvage = next_salvage
	cleared_floors = next_cleared
	boss_victories = next_bosses
	var cleared_floor := current_floor
	current_floor = mini(current_floor + 1, MAX_FLOOR)
	var err := _save()
	if err != OK:
		salvage = old_salvage
		cleared_floors = old_cleared
		boss_victories = old_bosses
		current_floor = old_floor
		return {"success": false, "reason": "Could not save cleared floor (error %s)." % err}

	expedition_changed.emit(snapshot())
	return {"success": true, "floor": cleared_floor, "next_floor": current_floor, "salvage": reward, "boss_floor": is_boss_floor(cleared_floor), "reason": "Floor %d cleared. Salvage secured until extraction." % cleared_floor}

func extract_to_terra(terra_manager: RefCounted) -> Dictionary:
	if not active:
		return {"success": false, "reason": "No expedition is active."}
	if cleared_floors.is_empty():
		return {"success": false, "reason": "Clear at least one floor before extracting."}
	var result: Dictionary = terra_manager.deposit_expedition_salvage(expedition_id, salvage)
	if not bool(result.get("success", false)):
		# If Terra already recorded this expedition, a previous extraction saved
		# the supplies but failed before the dungeon run could be closed.
		if not terra_manager.has_processed_expedition(expedition_id):
			return result
	var deposited := salvage.duplicate(true)
	active = false
	salvage.clear()
	var err := _save()
	if err != OK:
		active = true
		salvage = deposited
		return {"success": false, "reason": "Salvage is safely recorded in Terra, but expedition cleanup could not be saved (error %s)." % err}
	expedition_changed.emit(snapshot())
	return {"success": true, "reason": "Returned safely to Terra. Salvage transferred.", "salvage": deposited, "terra": result}

func abandon_expedition() -> Dictionary:
	if not active:
		return {"success": false, "reason": "No expedition is active."}
	active = false
	salvage.clear()
	var err := _save()
	if err != OK:
		active = true
		return {"success": false, "reason": "Could not save abandoned expedition (error %s)." % err}
	expedition_changed.emit(snapshot())
	return {"success": true, "reason": "Expedition abandoned. Unextracted salvage was lost."}

func snapshot() -> Dictionary:
	return {
		"active": active,
		"expedition_id": expedition_id,
		"current_floor": current_floor,
		"cleared_floors": cleared_floors.duplicate(),
		"salvage": salvage.duplicate(true),
		"boss_victories": boss_victories.duplicate()
	}
