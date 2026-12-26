extends Control
## Reusable Essencebound exploration HUD. UI shell only; gameplay data is supplied by the parent.
signal panel_requested(panel_name: String)
signal interaction_requested
signal steward_choice_requested(choice_id: String)

const GOLD := Color("#c7a86a")
const GOLD_LIGHT := Color("#ecd8a6")
const DARK := Color("#211d17")
const PAPER := Color("#d9c79e")

var panel_layer: PanelContainer
var panel_title: Label
var panel_body: Label
var vitals_label: Label
var essence_label: Label
var profile: Node
var panel_column: VBoxContainer
var creation_name: LineEdit
var race_picker: OptionButton
var background_picker: OptionButton
var creation_status: Label
var creation_preview := false
var creation_controls: VBoxContainer
var confirm_button: Button
var dialogue_controls: VBoxContainer
var world_resources := {"wood": 0, "stone": 0, "herbs": 0, "forage": 0}
var objective_active := false
var objective_completed := false
var objective_supplies_ready := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	profile = get_node_or_null("/root/PlayerProfile")
	_build_hud()
	_build_panel()
	if profile != null:
		profile.profile_changed.connect(_refresh_profile)
	var world := get_parent().get_parent()
	if world != null:
		if world.has_signal("world_state_changed"):
			world.world_state_changed.connect(set_world_state)
		if world.has_signal("steward_dialogue_requested"):
			world.steward_dialogue_requested.connect(_show_steward_dialogue)
		if world.has_signal("location_interacted"):
			world.location_interacted.connect(_show_location_interaction)
	_refresh_profile()
	_resized()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_resized()

func _build_hud() -> void:
	var top := PanelContainer.new()
	top.add_theme_stylebox_override("panel", _style(DARK, GOLD, 2, 8))
	top.anchor_left = 0.02
	top.anchor_top = 0.025
	top.anchor_right = 0.98
	top.anchor_bottom = 0.16
	add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	top.add_child(row)
	var identity := VBoxContainer.new()
	row.add_child(identity)
	var brand := Label.new()
	brand.text = "ESSENCEBOUND"
	brand.add_theme_color_override("font_color", GOLD_LIGHT)
	brand.add_theme_font_size_override("font_size", 20)
	identity.add_child(brand)
	var location := Label.new()
	location.text = "THE GUILD REFUGE"
	location.add_theme_color_override("font_color", GOLD)
	location.add_theme_font_size_override("font_size", 11)
	identity.add_child(location)
	var vitals := VBoxContainer.new()
	vitals.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(vitals)
	vitals_label = Label.new()
	vitals_label.text = "♥  NO CHARACTER SAVE LOADED"
	vitals_label.add_theme_color_override("font_color", GOLD_LIGHT)
	vitals.add_child(vitals_label)
	var hp := ProgressBar.new()
	hp.max_value = 100
	hp.value = 100
	hp.show_percentage = false
	hp.custom_minimum_size.y = 10
	hp.add_theme_stylebox_override("background", _style(Color("#49352c"), Color("#49352c"), 0, 3))
	hp.add_theme_stylebox_override("fill", _style(Color("#a84b3e"), Color("#a84b3e"), 0, 3))
	vitals.add_child(hp)
	essence_label = Label.new()
	essence_label.text = "✦  ESSENCE: NONE"
	essence_label.add_theme_color_override("font_color", GOLD_LIGHT)
	essence_label.add_theme_font_size_override("font_size", 12)
	vitals.add_child(essence_label)

	var left := VBoxContainer.new()
	left.anchor_left = 0.02
	left.anchor_top = 0.20
	left.anchor_bottom = 0.62
	left.add_theme_constant_override("separation", 8)
	add_child(left)
	for caption in ["YOU", "ALLY"]:
		var portrait := Button.new()
		portrait.text = "♙\n" + caption
		portrait.custom_minimum_size = Vector2(64, 66)
		portrait.add_theme_font_size_override("font_size", 15)
		portrait.add_theme_color_override("font_color", GOLD_LIGHT)
		portrait.add_theme_stylebox_override("normal", _style(DARK, GOLD, 1, 5))
		portrait.add_theme_stylebox_override("hover", _style(Color("#493a25"), GOLD_LIGHT, 1, 5))
		left.add_child(portrait)

	var nav := VBoxContainer.new()
	nav.anchor_left = 0.90
	nav.anchor_right = 0.98
	nav.anchor_top = 0.20
	nav.anchor_bottom = 0.70
	nav.add_theme_constant_override("separation", 6)
	add_child(nav)
	var navigation := [["♙", "character"], ["▤", "inventory"], ["☷", "journal"], ["⌖", "map"], ["✧", "abilities"]]
	if profile == null or not profile.loaded:
		navigation.push_front(["＋", "create"])
	for entry in navigation:
		var button := Button.new()
		button.text = entry[0]
		button.tooltip_text = entry[1].capitalize()
		button.custom_minimum_size = Vector2(48, 44)
		button.add_theme_color_override("font_color", GOLD_LIGHT)
		button.add_theme_stylebox_override("normal", _style(DARK, GOLD, 1, 4))
		button.add_theme_stylebox_override("hover", _style(Color("#493a25"), GOLD_LIGHT, 1, 4))
		button.pressed.connect(_open_panel.bind(entry[1]))
		nav.add_child(button)

	var bottom := HBoxContainer.new()
	bottom.anchor_left = 0.27
	bottom.anchor_right = 0.73
	bottom.anchor_top = 0.84
	bottom.anchor_bottom = 0.98
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 6)
	add_child(bottom)
	for entry in [["✧","abilities"],["⚔","abilities"],["◈","abilities"],["▣","inventory"],["☏","talk"],["♙","character"]]:
		var button := Button.new()
		button.text = entry[0]
		button.custom_minimum_size = Vector2(48, 46)
		button.add_theme_color_override("font_color", GOLD_LIGHT)
		button.add_theme_stylebox_override("normal", _style(DARK, GOLD, 1, 4))
		button.pressed.connect(_open_panel.bind(entry[1]))
		bottom.add_child(button)

func _build_panel() -> void:
	panel_layer = PanelContainer.new()
	panel_layer.visible = false
	panel_layer.anchor_left = 0.15
	panel_layer.anchor_top = 0.20
	panel_layer.anchor_right = 0.85
	panel_layer.anchor_bottom = 0.80
	panel_layer.add_theme_stylebox_override("panel", _style(Color("#211d17f5"), GOLD, 2, 10))
	add_child(panel_layer)
	panel_column = VBoxContainer.new()
	panel_column.add_theme_constant_override("separation", 12)
	panel_layer.add_child(panel_column)
	var header := HBoxContainer.new()
	panel_column.add_child(header)
	panel_title = Label.new()
	panel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_title.add_theme_color_override("font_color", GOLD_LIGHT)
	panel_title.add_theme_font_size_override("font_size", 22)
	header.add_child(panel_title)
	var close := Button.new()
	close.text = "CLOSE  ×"
	close.pressed.connect(func(): panel_layer.hide())
	header.add_child(close)
	panel_body = Label.new()
	panel_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_body.add_theme_color_override("font_color", PAPER)
	panel_body.add_theme_font_size_override("font_size", 16)
	panel_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_column.add_child(panel_body)
	_build_creation_controls()
	_build_dialogue_controls()

func _open_panel(panel_name: String) -> void:
	if panel_name == "talk":
		interaction_requested.emit()
		return
	var descriptions := {
		"character": _character_summary(),
		"inventory": _inventory_summary(),
		"journal": _journal_summary(),
		"map": "THE GUILD REFUGE\nKnown: Guild Hall, Wayfarer Inn, Field Infirmary, Market Row and East Gate.\nBeyond the walls: unexplored.",
		"abilities": "ABILITIES\nEssence: Dormant\nBasic attack: available\nNo Essence abilities have been learned."
	}
	panel_title.text = panel_name.to_upper()
	panel_body.text = descriptions.get(panel_name, "No details available.")
	creation_controls.visible = panel_name == "create"
	if dialogue_controls != null:
		dialogue_controls.visible = false
	panel_body.visible = panel_name != "create"
	if panel_name == "create":
		_reset_creation_form()
	panel_layer.show()
	panel_requested.emit(panel_name)

func _resized() -> void:
	if panel_layer == null:
		return
	if get_viewport_rect().size.x < 700:
		panel_layer.anchor_left = 0.04
		panel_layer.anchor_right = 0.96
		panel_layer.anchor_top = 0.16
		panel_layer.anchor_bottom = 0.84
	else:
		panel_layer.anchor_left = 0.18
		panel_layer.anchor_right = 0.82
		panel_layer.anchor_top = 0.20
		panel_layer.anchor_bottom = 0.80

func _style(fill: Color, border: Color, border_size: int, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(border_size)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 7
	box.content_margin_bottom = 7
	return box

func _refresh_profile() -> void:
	if vitals_label == null or essence_label == null:
		return
	if profile == null or not profile.loaded:
		vitals_label.text = "♥  NO CHARACTER SAVE LOADED"
		essence_label.text = "✦  CREATE A CHARACTER TO BEGIN"
		return
	var attrs: Dictionary = profile.get_attributes()
	vitals_label.text = "♙  %s  •  %s / %s" % [profile.get_display_name(), profile.get_race_id().capitalize(), profile.get_background_id().replace("_", " ").capitalize()]
	essence_label.text = "✦  POWER %s   SPEED %s   SPIRIT %s   RECOVERY %s" % [attrs.get("power", 0), attrs.get("speed", 0), attrs.get("spirit", 0), attrs.get("recovery", 0)]

func _character_summary() -> String:
	if profile == null or not profile.loaded:
		return "NO CHARACTER SAVE\nCreate a character using the existing character-creation flow.\nExpected save: user://character.json (schema version 1)."
	var attrs: Dictionary = profile.get_attributes()
	var lines := ["%s  •  LEVEL 1" % profile.get_display_name(), "Nature: %s" % profile.get_race_id().capitalize(), "Background: %s" % profile.get_background_id().replace("_", " ").capitalize(), "", "ATTRIBUTES"]
	for key in ["power", "speed", "spirit", "recovery"]:
		lines.append("%s: %s" % [key.capitalize(), attrs.get(key, 0)])
	lines.append("")
	lines.append("Racial gift slots: %s" % profile.get_racial_gifts().size())
	lines.append("Essences: %s" % profile.get_essences().size())
	return "\n".join(lines)

func _inventory_summary() -> String:
	var lines := ["GATHERED SUPPLIES"]
	for key in ["wood", "stone", "herbs", "forage"]:
		lines.append("• %s: %s" % [key.capitalize(), world_resources.get(key, 0)])
	if profile == null or not profile.loaded:
		lines.append("")
		lines.append("NO CHARACTER SAVE LOADED")
		lines.append("Starting equipment appears after character creation.")
		return "\n".join(lines)
	lines.append("")
	lines.append("STARTING EQUIPMENT")
	for item in profile.get_equipment():
		lines.append("• %s" % str(item).replace("_", " ").capitalize())
	lines.append("")
	lines.append("BACKGROUND SKILLS")
	for skill in profile.get_background_skills():
		lines.append("• %s" % str(skill.get("skill_id", "unknown")).replace("_", " ").capitalize())
	return "\n".join(lines)

func _build_creation_controls() -> void:
	creation_controls = VBoxContainer.new()
	creation_controls.visible = false
	creation_controls.add_theme_constant_override("separation", 10)
	panel_column.add_child(creation_controls)
	var name_label := Label.new()
	name_label.text = "ADVENTURER NAME"
	name_label.add_theme_color_override("font_color", GOLD_LIGHT)
	creation_controls.add_child(name_label)
	creation_name = LineEdit.new()
	creation_name.placeholder_text = "Enter a name"
	creation_controls.add_child(creation_name)
	var race_label := Label.new()
	race_label.text = "NATURE"
	race_label.add_theme_color_override("font_color", GOLD_LIGHT)
	creation_controls.add_child(race_label)
	race_picker = OptionButton.new()
	creation_controls.add_child(race_picker)
	var bg_label := Label.new()
	bg_label.text = "EARTH BACKGROUND"
	bg_label.add_theme_color_override("font_color", GOLD_LIGHT)
	creation_controls.add_child(bg_label)
	background_picker = OptionButton.new()
	creation_controls.add_child(background_picker)
	creation_status = Label.new()
	creation_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	creation_status.add_theme_color_override("font_color", PAPER)
	creation_controls.add_child(creation_status)
	var preview_button := Button.new()
	preview_button.text = "REVIEW CHARACTER"
	preview_button.pressed.connect(_preview_character)
	creation_controls.add_child(preview_button)
	confirm_button = Button.new()
	confirm_button.text = "CONFIRM & SAVE"
	confirm_button.visible = false
	confirm_button.pressed.connect(_confirm_character)
	creation_controls.add_child(confirm_button)

func _reset_creation_form() -> void:
	creation_preview = false
	creation_name.text = ""
	race_picker.clear()
	background_picker.clear()
	if profile == null:
		creation_status.text = "Character data service unavailable."
		return
	for race in profile.selectable_races():
		race_picker.add_item(str(race.get("display_name", race.get("id", "Nature"))))
		race_picker.set_item_metadata(race_picker.item_count - 1, str(race.get("id", "")))
	for background in profile.available_backgrounds():
		background_picker.add_item(str(background.get("name", background.get("id", "Background"))))
		background_picker.set_item_metadata(background_picker.item_count - 1, str(background.get("id", "")))
	creation_status.text = "Choose a currently enabled Nature and an Earth-life background. Your starting attributes combine the baseline, Nature allocation and background allocation. No Essence is granted at creation."
	confirm_button.visible = false

func _preview_character() -> void:
	if profile == null or race_picker.item_count == 0 or background_picker.item_count == 0:
		creation_status.text = "Character catalogues could not be loaded."
		return
	var race_id := str(race_picker.get_item_metadata(race_picker.selected))
	var background_id := str(background_picker.get_item_metadata(background_picker.selected))
	if not profile.create_draft(creation_name.text, race_id, background_id):
		creation_status.text = profile.last_error
		return
	var draft_data: Dictionary = profile.draft
	var attrs: Dictionary = draft_data.get("attributes", {})
	creation_status.text = "%s\nNature: %s\nBackground: %s\n\nPOWER %s   SPEED %s\nSPIRIT %s   RECOVERY %s\n\nRacial gift slots: 6\nStarting equipment: %s\nEssences: 0\n\nReview carefully. Confirming writes this character to this device." % [
		str(draft_data.get("display_name", "Adventurer")),
		race_id.capitalize(),
		background_id.replace("_", " ").capitalize(),
		attrs.get("power", 0), attrs.get("speed", 0), attrs.get("spirit", 0), attrs.get("recovery", 0),
		", ".join(draft_data.get("equipment", []))
	]
	creation_preview = true
	confirm_button.visible = true

func _confirm_character() -> void:
	if profile != null and profile.confirm_and_save():
		creation_status.text = "Character saved. Welcome to the Guild Refuge."
		creation_controls.visible = false
		panel_body.visible = true
		panel_title.text = "CHARACTER"
		panel_body.text = _character_summary()
		_refresh_profile()
	else:
		creation_status.text = profile.last_error if profile != null else "Character service unavailable."


func _build_dialogue_controls() -> void:
	dialogue_controls = VBoxContainer.new()
	dialogue_controls.visible = false
	dialogue_controls.add_theme_constant_override("separation", 7)
	panel_column.add_child(dialogue_controls)

func _show_steward_dialogue() -> void:
	panel_title.text = "GUILD STEWARD"
	if objective_completed:
		panel_body.text = "“Thank you for delivering the supplies. The infirmary can begin preparing for the next arrivals.”"
	elif objective_active and objective_supplies_ready:
		panel_body.text = "“You have the supplies. Thank you for bringing them back to the Guild.”"
	else:
		panel_body.text = "The Steward studies you for a moment. “We have walls, a roof and enough hands to keep the refuge running. Beyond the East Gate, the forest is still unknown.”"
	panel_body.visible = true
	creation_controls.visible = false
	dialogue_controls.visible = true
	for child in dialogue_controls.get_children():
		child.queue_free()
	_add_dialogue_choice("Ask about the refuge", "refuge")
	_add_dialogue_choice("Ask about the forest", "forest")
	_add_dialogue_choice("Accept a supply request", "accept_supply_task")
	_add_dialogue_choice("End conversation", "leave")
	panel_layer.show()

func _add_dialogue_choice(caption: String, choice_id: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if choice_id == "accept_supply_task":
		if objective_completed:
			button.text = "Supply request completed"
			button.disabled = true
		elif objective_active:
			button.text = "Supply request accepted"
			button.disabled = true
	button.pressed.connect(_on_dialogue_choice.bind(choice_id))
	dialogue_controls.add_child(button)

func _on_dialogue_choice(choice_id: String) -> void:
	match choice_id:
		"refuge":
			panel_body.text = "“The Guild is the last human sanctuary we know. Everyone who survived Initialization has gathered here. Keep the gates secure and help where you can.”"
		"forest":
			panel_body.text = "“No one from the refuge has surveyed the forest. Stay close to the walls until you are prepared. We know very little about what lies beyond.”"
		"accept_supply_task":
			steward_choice_requested.emit(choice_id)
			panel_body.text = "“The infirmary needs supplies. Bring us at least one bundle of wood and a handful of herbs. Return when you have them.”"
			for child in dialogue_controls.get_children():
				if child is Button and child.text == "Accept a supply request":
					child.disabled = true
		"leave":
			dialogue_controls.visible = false
			panel_layer.hide()

func _show_location_interaction(location_name: String, description: String) -> void:
	panel_title.text = location_name.to_upper()
	panel_body.text = description
	panel_body.visible = true
	creation_controls.visible = false
	if dialogue_controls != null:
		dialogue_controls.visible = false
	panel_layer.show()

func set_world_state(resource_counts: Dictionary, status_message: String) -> void:
	world_resources = resource_counts.duplicate(true)
	if panel_layer != null and panel_layer.visible and panel_title.text == "INVENTORY":
		panel_body.text = _inventory_summary()

func set_objective_state(is_active: bool, is_completed: bool, supplies_ready: bool = false) -> void:
	objective_active = is_active
	objective_completed = is_completed
	objective_supplies_ready = supplies_ready
	if panel_layer != null and panel_layer.visible and panel_title.text == "JOURNAL":
		panel_body.text = _journal_summary()

func _journal_summary() -> String:
	var lines := ["JOURNAL", "First Days", "Survivors have gathered behind the Guild's walls. The forest beyond the East Gate remains unexplored.", "", "CURRENT OBJECTIVE"]
	if objective_completed:
		lines.append("✓ Supply request completed. The infirmary has received wood and herbs.")
	elif objective_active and objective_supplies_ready:
		lines.append("Supplies gathered. Return to the Guild Steward in the Guild Hall to deliver them.")
	elif objective_active:
		lines.append("Gather at least 1 wood and 1 herb, then return to the Guild Steward.")
	else:
		lines.append("Speak with the Guild Steward in the Guild Hall to learn how you can help.")
	return "\n".join(lines)
