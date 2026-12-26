extends RefCounted
## Persistent Terra restoration progression. Inventory remains owned by the caller.

signal stage_changed(new_stage: int)

const SAVE_PATH := "user://terra_restoration.cfg"
const MAX_STAGE := 4

var current_stage := 0
var stage_definitions: Array = []

func configure(layout_data: Dictionary) -> void:
	stage_definitions = layout_data.get("restoration_stages", [])
	_load_state()

func _load_state() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err == OK:
		current_stage = clampi(int(config.get_value("terra", "restoration_stage", 0)), 0, MAX_STAGE)
	else:
		current_stage = 0

func _save_state(next_stage: int) -> Error:
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		return load_error
	config.set_value("terra", "restoration_stage", next_stage)
	return config.save(SAVE_PATH)

func get_next_stage_cost() -> Dictionary:
	var next_stage := current_stage + 1
	if next_stage > MAX_STAGE:
		return {}
	for definition in stage_definitions:
		if int(definition.get("stage", -1)) == next_stage:
			return definition.get("cost", {}).duplicate(true)
	return {}

func check_advance(inventory: Dictionary) -> Dictionary:
	if current_stage >= MAX_STAGE:
		return {"allowed": false, "reason": "Terra is fully restored.", "missing": {}, "next_stage": current_stage}
	var cost := get_next_stage_cost()
	if cost.is_empty():
		return {"allowed": false, "reason": "The next restoration stage has no valid cost definition.", "missing": {}, "next_stage": current_stage + 1}
	var missing := {}
	for resource in cost:
		var required := int(cost[resource])
		var available := int(inventory.get(resource, 0))
		if available < required:
			missing[resource] = required - available
	return {
		"allowed": missing.is_empty(),
		"reason": "" if missing.is_empty() else "More supplies are required.",
		"missing": missing,
		"next_stage": current_stage + 1
	}

func advance(inventory: Dictionary) -> Dictionary:
	var check := check_advance(inventory)
	if not bool(check.allowed):
		return {"success": false, "stage": current_stage, "inventory": inventory.duplicate(true), "missing": check.missing, "reason": check.reason}
	var next_stage := current_stage + 1
	var next_inventory: Dictionary = inventory.duplicate(true)
	var cost := get_next_stage_cost()
	for resource in cost:
		next_inventory[resource] = int(next_inventory.get(resource, 0)) - int(cost[resource])
	var save_error := _save_state(next_stage)
	if save_error != OK:
		return {"success": false, "stage": current_stage, "inventory": inventory.duplicate(true), "missing": {}, "reason": "Could not save Terra restoration progress (error %s)." % save_error}
	current_stage = next_stage
	stage_changed.emit(current_stage)
	return {"success": true, "stage": current_stage, "inventory": next_inventory, "missing": {}, "reason": ""}
