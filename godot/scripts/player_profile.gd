extends Node
## Godot implementation of the existing version-1 character-creation contract.
signal profile_changed
signal draft_changed

const SAVE_PATH := "user://character.json"
const REQUIRED_ATTRIBUTES := ["power", "speed", "spirit", "recovery"]
const VALID_GIFT_STATES := ["innate", "latent", "locked", "awakened", "evolved", "unknown"]

var character: Dictionary = {}
var draft: Dictionary = {}
var loaded := false
var last_error := ""
var races: Array = []
var backgrounds: Array = []
var baseline: Dictionary = {}

func _ready() -> void:
	_load_catalogues()
	load_profile()

func _load_catalogues() -> void:
	var race_data := _read_json("res://data/races.json")
	var background_data := _read_json("res://data/backgrounds.json")
	if race_data is Dictionary:
		races = race_data.get("races", [])
	if background_data is Dictionary:
		backgrounds = background_data.get("backgrounds", [])
		baseline = background_data.get("attribute_model", {}).get("baseline", {})

func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		last_error = "Missing data file: " + path
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Could not read: " + path
		return null
	return JSON.parse_string(file.get_as_text())

func selectable_races() -> Array:
	var result: Array = []
	for race in races:
		if race.get("selection_enabled", false) and race.get("starting_attribute_allocation") is Dictionary:
			result.append(race)
	return result

func available_backgrounds() -> Array:
	return backgrounds.duplicate(true)

func create_draft(display_name: String, race_id: String, background_id: String) -> bool:
	last_error = ""
	if loaded:
		last_error = "A confirmed character already exists in this save slot. It will not be overwritten."
		return false
	var race: Dictionary = _find_by_id(races, race_id)
	var background: Dictionary = _find_by_id(backgrounds, background_id)
	if race.is_empty():
		last_error = "That Nature is not available for selection."
		return false
	if background.is_empty():
		last_error = "Unknown background."
		return false
	var race_allocation: Variant = race.get("starting_attribute_allocation")
	if not race.get("selection_enabled", false) or not race_allocation is Dictionary:
		last_error = "Nature is not currently selectable: " + race_id
		return false
	var bg_allocation: Dictionary = background.get("attributes", {})
	var attrs: Dictionary = {}
	for key in REQUIRED_ATTRIBUTES:
		if not baseline.has(key) or not race_allocation.has(key) or not bg_allocation.has(key):
			last_error = "Missing attribute allocation: " + key
			return false
		attrs[key] = int(baseline[key]) + int(race_allocation[key]) + int(bg_allocation[key])
	var gifts: Array = []
	for gift in race.get("gift_slots", []):
		var catalogue_state := str(gift.get("state", "unknown"))
		var save_state := catalogue_state if VALID_GIFT_STATES.has(catalogue_state) else "unknown"
		gifts.append({
			"slot": int(gift.get("slot", gifts.size() + 1)),
			"gift_id": gift.get("gift_id", null),
			"state": save_state,
			"catalogue_state": catalogue_state,
			"evidence": gift.get("evidence", "UNVERIFIED"),
			"source": gift.get("source", null),
			"evolution_history": []
		})
	if gifts.size() != 6:
		last_error = "A Nature must provide exactly six racial-gift slots."
		return false
	var now := Time.get_datetime_string_from_system(true)
	var skills: Array = []
	for skill_id in background.get("proficiencies", []):
		skills.append({"skill_id": skill_id, "proficiency": 1})
	draft = {
		"schema_version": 1,
		"character_id": "character-" + str(Time.get_unix_time_from_system()),
		"player_id": "",
		"display_name": display_name.strip_edges(),
		"race_id": race_id,
		"background_id": background_id,
		"appearance": {},
		"attributes": attrs,
		"attribute_sources": {
			"baseline": baseline.duplicate(true),
			"race_allocation": race_allocation.duplicate(true),
			"background_allocation": bg_allocation.duplicate(true),
			"racial_modifiers": {},
			"progression_modifiers": {}
		},
		"racial_gifts": gifts,
		"background_skills": skills,
		"equipment": background.get("equipment", []).duplicate(),
		"essences": [],
		"boss_reward_claims": [],
		"tutorial_progress": {},
		"creation_confirmed": false,
		"created_at": now,
		"updated_at": now
	}
	var errors := validate_profile(draft)
	if not errors.is_empty():
		last_error = "; ".join(errors)
		draft = {}
		return false
	draft_changed.emit()
	return true

func confirm_and_save() -> bool:
	if draft.is_empty() or bool(draft.get("creation_confirmed", false)):
		last_error = "No unconfirmed character draft is ready."
		return false
	var confirmed := draft.duplicate(true)
	confirmed["creation_confirmed"] = true
	confirmed["updated_at"] = Time.get_datetime_string_from_system(true)
	var errors := validate_profile(confirmed)
	if not errors.is_empty():
		last_error = "; ".join(errors)
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		last_error = "Could not create the character save."
		return false
	file.store_string(JSON.stringify(confirmed, "\t"))
	file.close()
	character = confirmed
	draft = {}
	loaded = true
	last_error = ""
	profile_changed.emit()
	draft_changed.emit()
	return true

func cancel_draft() -> void:
	draft = {}
	last_error = ""
	draft_changed.emit()

func load_profile(path: String = SAVE_PATH) -> bool:
	loaded = false
	character = {}
	last_error = ""
	if not FileAccess.file_exists(path):
		last_error = "No character save found."
		profile_changed.emit()
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Could not open character save."
		profile_changed.emit()
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		last_error = "Character save is not a JSON object."
		profile_changed.emit()
		return false
	var errors := validate_profile(parsed)
	if not errors.is_empty() or not bool(parsed.get("creation_confirmed", false)):
		last_error = "; ".join(errors) if not errors.is_empty() else "Character creation is not confirmed."
		profile_changed.emit()
		return false
	character = parsed
	loaded = true
	profile_changed.emit()
	return true

func validate_profile(data: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if int(data.get("schema_version", -1)) != 1:
		errors.append("Unsupported character schema version.")
	for key in ["character_id", "race_id", "background_id"]:
		if str(data.get(key, "")).is_empty():
			errors.append("Missing " + key + ".")
	var attributes: Variant = data.get("attributes", {})
	if typeof(attributes) != TYPE_DICTIONARY:
		errors.append("Attributes must be an object.")
	else:
		for key in REQUIRED_ATTRIBUTES:
			if not attributes.has(key) or typeof(attributes[key]) != TYPE_INT or int(attributes[key]) < 0:
				errors.append("Invalid attribute: " + key + ".")
	var gifts: Variant = data.get("racial_gifts", [])
	if typeof(gifts) != TYPE_ARRAY or gifts.size() != 6:
		errors.append("Exactly six racial-gift slots are required.")
	else:
		for i in range(6):
			if int(gifts[i].get("slot", -1)) != i + 1 or not VALID_GIFT_STATES.has(str(gifts[i].get("state", ""))):
				errors.append("Invalid racial-gift slot " + str(i + 1) + ".")
	for key in ["background_skills", "equipment", "essences", "boss_reward_claims"]:
		if typeof(data.get(key, null)) != TYPE_ARRAY:
			errors.append(key + " must be an array.")
	if typeof(data.get("creation_confirmed", null)) != TYPE_BOOL:
		errors.append("Creation confirmation flag is required.")
	return errors

func _find_by_id(items: Array, item_id: String) -> Dictionary:
	for item in items:
		if str(item.get("id", "")) == item_id:
			return item
	return {}

func get_display_name() -> String:
	return str(character.get("display_name", "Adventurer"))
func get_race_id() -> String:
	return str(character.get("race_id", ""))
func get_background_id() -> String:
	return str(character.get("background_id", ""))
func get_attributes() -> Dictionary:
	return character.get("attributes", {}) as Dictionary
func get_equipment() -> Array:
	return character.get("equipment", []) as Array
func get_background_skills() -> Array:
	return character.get("background_skills", []) as Array
func get_racial_gifts() -> Array:
	return character.get("racial_gifts", []) as Array
func get_essences() -> Array:
	return character.get("essences", []) as Array
