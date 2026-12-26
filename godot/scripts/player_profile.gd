extends Node
## Loads the version-1 character save contract used by the character-creation foundation.
signal profile_changed

const SAVE_PATH := "user://character.json"
const REQUIRED_ATTRIBUTES := ["power", "speed", "spirit", "recovery"]

var character: Dictionary = {}
var loaded := false
var last_error := ""

func _ready() -> void:
	load_profile()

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
	if not errors.is_empty():
		last_error = "; ".join(errors)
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
	var skills: Variant = data.get("background_skills", [])
	if typeof(skills) != TYPE_ARRAY:
		errors.append("Background skills must be an array.")
	var equipment: Variant = data.get("equipment", [])
	if typeof(equipment) != TYPE_ARRAY:
		errors.append("Equipment must be an array.")
	var essences: Variant = data.get("essences", [])
	if typeof(essences) != TYPE_ARRAY:
		errors.append("Essences must be an array.")
	if typeof(data.get("creation_confirmed", null)) != TYPE_BOOL:
		errors.append("Creation confirmation flag is required.")
	return errors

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
