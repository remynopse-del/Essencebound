extends Control
## Reusable Essencebound exploration HUD. UI shell only; gameplay data is supplied by the parent.
signal panel_requested(panel_name: String)
signal interaction_requested

const GOLD := Color("#c7a86a")
const GOLD_LIGHT := Color("#ecd8a6")
const DARK := Color("#211d17")
const PAPER := Color("#d9c79e")

var panel_layer: PanelContainer
var panel_title: Label
var panel_body: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_hud()
	_build_panel()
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
	var health := Label.new()
	health.text = "♥  100 / 100     •     LEVEL 1"
	health.add_theme_color_override("font_color", GOLD_LIGHT)
	vitals.add_child(health)
	var hp := ProgressBar.new()
	hp.max_value = 100
	hp.value = 100
	hp.show_percentage = false
	hp.custom_minimum_size.y = 10
	hp.add_theme_stylebox_override("background", _style(Color("#49352c"), Color("#49352c"), 0, 3))
	hp.add_theme_stylebox_override("fill", _style(Color("#a84b3e"), Color("#a84b3e"), 0, 3))
	vitals.add_child(hp)
	var essence := Label.new()
	essence.text = "✦  ESSENCE: DORMANT     •     XP 0 / 100"
	essence.add_theme_color_override("font_color", GOLD_LIGHT)
	essence.add_theme_font_size_override("font_size", 12)
	vitals.add_child(essence)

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
	for entry in [["♙", "character"], ["▤", "inventory"], ["☷", "journal"], ["⌖", "map"], ["✧", "abilities"]]:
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
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel_layer.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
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
	column.add_child(panel_body)

func _open_panel(panel_name: String) -> void:
	if panel_name == "talk":
		interaction_requested.emit()
		return
	var descriptions := {
		"character": "ADVENTURER  •  LEVEL 1\nHealth 100 / 100\nEssence dormant\nAttributes and equipment will be connected to the character save.",
		"inventory": "INVENTORY\nWeapons  •  Armour  •  Consumables\nMaterials: Wood 0   Stone 0   Herbs 0   Forage 0",
		"journal": "JOURNAL\nFirst Days\nSurvivors have gathered behind the Guild's walls. The forest beyond the East Gate remains unexplored.",
		"map": "THE GUILD REFUGE\nKnown: Guild Hall, Wayfarer Inn, Field Infirmary, Market Row and East Gate.\nBeyond the walls: unexplored.",
		"abilities": "ABILITIES\nEssence: Dormant\nBasic attack: available\nNo Essence abilities have been learned."
	}
	panel_title.text = panel_name.to_upper()
	panel_body.text = descriptions.get(panel_name, "No details available.")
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
