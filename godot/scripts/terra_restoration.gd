extends RefCounted
## Persistent Terra supplies, gathered-node ledger and restoration progression.
## Inventory and stage are written together so a successful restoration cannot
## save its stage without also saving the resource deduction.

signal stage_changed(new_stage: int)
signal inventory_changed(inventory: Dictionary)

const SAVE_PATH := "user://terra_restoration.cfg"
const MAX_STAGE := 4
const VALID_RESOURCES := ["wood", "stone", "fiber", "herbs", "food", "ore", "monster_cores"]

var current_stage := 0
var stage_definitions: Array = []
var inventory: Dictionary = {}
var gathered_nodes: Array[String] = []
var processed_expeditions: Array[String] = []

func configure(layout_data: Dictionary) -> void:
	stage_definitions = layout_data.get("restoration_stages", [])
	_load_state()

func _default_inventory() -> Dictionary:
	var result := {}
	for resource in VALID_RESOURCES:
		result[resource] = 0
	return result

func _load_state() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	inventory = _default_inventory()
	gathered_nodes.clear()
	processed_expeditions.clear()
	if err == OK:
		current_stage = clampi(int(config.get_value("terra", "restoration_stage", 0)), 0, MAX_STAGE)
		var saved_inventory: Variant = config.get_value("terra", "inventory", {})
		if saved_inventory is Dictionary:
			for resource in VALID_RESOURCES:
				inventory[resource] = maxi(0, int(saved_inventory.get(resource, 0)))
		var saved_expeditions: Variant = config.get_value("terra", "processed_expeditions", [])
		if saved_expeditions is Array:
			for expedition_id in saved_expeditions:
				processed_expeditions.append(str(expedition_id))
		var saved_nodes: Variant = config.get_value("terra", "gathered_nodes", [])
		if saved_nodes is Array:
			for node_id in saved_nodes:
				gathered_nodes.append(str(node_id))
	else:
		current_stage = 0

func _save_state(next_stage: int, next_inventory: Dictionary, next_gathered: Array[String], next_expeditions: Array[String] = []) -> Error:
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		return load_error
	config.set_value("terra", "restoration_stage", next_stage)
	config.set_value("terra", "inventory", next_inventory.duplicate(true))
	config.set_value("terra", "gathered_nodes", next_gathered.duplicate())
	config.set_value("terra", "processed_expeditions", next_expeditions.duplicate())
	return config.save(SAVE_PATH)

func add_resource(resource: String, amount: int) -> Dictionary:
	if not VALID_RESOURCES.has(resource) or amount <= 0:
		return {"success": false, "reason": "Unknown resource or invalid amount."}
	var next_inventory := inventory.duplicate(true)
	next_inventory[resource] = int(next_inventory.get(resource, 0)) + amount
	var err := _save_state(current_stage, next_inventory, gathered_nodes, processed_expeditions)
	if err != OK:
		return {"success": false, "reason": "Could not save supplies (error %s)." % err}
	inventory = next_inventory
	inventory_changed.emit(inventory.duplicate(true))
	return {"success": true, "inventory": inventory.duplicate(true), "reason": "Collected %d %s." % [amount, resource]}

func gather_node(node_id: String, resource: String, amount: int) -> Dictionary:
	if gathered_nodes.has(node_id):
		return {"success": false, "reason": "This resource node has already been gathered."}
	if not VALID_RESOURCES.has(resource) or amount <= 0:
		return {"success": false, "reason": "Unknown resource or invalid yield."}
	var next_inventory := inventory.duplicate(true)
	next_inventory[resource] = int(next_inventory.get(resource, 0)) + amount
	var next_gathered := gathered_nodes.duplicate()
	next_gathered.append(node_id)
	var err := _save_state(current_stage, next_inventory, next_gathered, processed_expeditions)
	if err != OK:
		return {"success": false, "reason": "Could not save gathered supplies (error %s)." % err}
	inventory = next_inventory
	gathered_nodes = next_gathered
	inventory_changed.emit(inventory.duplicate(true))
	return {"success": true, "inventory": inventory.duplicate(true), "reason": "Gathered %d %s." % [amount, resource]}


func has_processed_expedition(expedition_id: String) -> bool:
	return processed_expeditions.has(expedition_id)

func deposit_expedition_salvage(expedition_id: String, salvage: Dictionary) -> Dictionary:
	if expedition_id.is_empty():
		return {"success": false, "reason": "Expedition ID is missing."}
	if processed_expeditions.has(expedition_id):
		return {"success": false, "reason": "This expedition's salvage has already been deposited."}
	var next_inventory := inventory.duplicate(true)
	for resource in salvage:
		var amount := int(salvage[resource])
		if not VALID_RESOURCES.has(str(resource)) or amount < 0:
			return {"success": false, "reason": "Expedition salvage contains an invalid resource or amount."}
		next_inventory[str(resource)] = int(next_inventory.get(str(resource), 0)) + amount
	var next_expeditions := processed_expeditions.duplicate()
	next_expeditions.append(expedition_id)
	var err := _save_state(current_stage, next_inventory, gathered_nodes, next_expeditions)
	if err != OK:
		return {"success": false, "reason": "Could not save expedition salvage (error %s)." % err}
	inventory = next_inventory
	processed_expeditions = next_expeditions
	inventory_changed.emit(inventory.duplicate(true))
	return {"success": true, "inventory": inventory.duplicate(true), "reason": "Expedition salvage deposited in Terra's stores."}

func get_next_stage_definition() -> Dictionary:
	var next_stage := current_stage + 1
	if next_stage > MAX_STAGE:
		return {}
	for definition in stage_definitions:
		if int(definition.get("stage", -1)) == next_stage:
			return definition.duplicate(true)
	return {}

func get_next_stage_cost() -> Dictionary:
	return get_next_stage_definition().get("cost", {}).duplicate(true)

func check_advance(candidate_inventory: Dictionary = {}) -> Dictionary:
	if current_stage >= MAX_STAGE:
		return {"allowed": false, "reason": "Terra is fully restored.", "missing": {}, "next_stage": current_stage}
	var source_inventory := inventory if candidate_inventory.is_empty() else candidate_inventory
	var definition := get_next_stage_definition()
	var cost: Dictionary = definition.get("cost", {})
	if cost.is_empty():
		return {"allowed": false, "reason": "The next restoration stage has no valid cost definition.", "missing": {}, "next_stage": current_stage + 1}
	var missing := {}
	for resource in cost:
		var required := int(cost[resource])
		var available := int(source_inventory.get(resource, 0))
		if available < required:
			missing[resource] = required - available
	return {
		"allowed": missing.is_empty(),
		"reason": "" if missing.is_empty() else "More supplies are required.",
		"missing": missing,
		"next_stage": current_stage + 1,
		"next_name": str(definition.get("name", "Next stage"))
	}

func advance(candidate_inventory: Dictionary = {}) -> Dictionary:
	var source_inventory: Dictionary = inventory if candidate_inventory.is_empty() else candidate_inventory
	var check := check_advance(source_inventory)
	if not bool(check.allowed):
		return {"success": false, "stage": current_stage, "inventory": source_inventory.duplicate(true), "missing": check.missing, "reason": check.reason}
	var next_stage := current_stage + 1
	var next_inventory: Dictionary = source_inventory.duplicate(true)
	var cost := get_next_stage_cost()
	for resource in cost:
		next_inventory[resource] = int(next_inventory.get(resource, 0)) - int(cost[resource])
	var save_error := _save_state(next_stage, next_inventory, gathered_nodes, processed_expeditions)
	if save_error != OK:
		return {"success": false, "stage": current_stage, "inventory": source_inventory.duplicate(true), "missing": {}, "reason": "Could not save Terra restoration progress (error %s)." % save_error}
	current_stage = next_stage
	inventory = next_inventory
	stage_changed.emit(current_stage)
	inventory_changed.emit(inventory.duplicate(true))
	return {"success": true, "stage": current_stage, "inventory": inventory.duplicate(true), "missing": {}, "reason": "Terra advanced to %s." % check.next_name}
