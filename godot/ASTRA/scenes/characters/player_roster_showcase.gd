extends Control

const PLAYER_ROOT := "res://assets/characters/player/"
const IDS := ["PLAYER001", "PLAYER002", "PLAYER003", "PLAYER004"]
const NAMES := ["PLAYER001 / Swordsman", "PLAYER002 / Swordswoman", "PLAYER003 / Mage / Reference pending", "PLAYER004 / Mage / Reference pending"]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("101522")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var heading := Label.new()
	heading.text = "ASTRA / PLAYER ROSTER / ART REVIEW"
	heading.add_theme_font_size_override("font_size", 26)
	heading.add_theme_color_override("font_color", Color("d9e9f3"))
	column.add_child(heading)
	var note := Label.new()
	note.text = "Isolated preview scaffold / No connection to active Player"
	note.add_theme_color_override("font_color", Color("91a5b4"))
	column.add_child(note)

	var grid := GridContainer.new()
	grid.columns = 1
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	column.add_child(grid)

	for i in IDS.size():
		var id: String = IDS[i]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var style := StyleBoxFlat.new()
		style.bg_color = Color("1a2634")
		style.border_color = Color("385064")
		style.set_border_width_all(1)
		style.set_corner_radius_all(7)
		style.content_margin_left = 16
		style.content_margin_top = 12
		style.content_margin_right = 16
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)
		grid.add_child(card)

		var body := HBoxContainer.new()
		body.add_theme_constant_override("separation", 16)
		card.add_child(body)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 6)
		body.add_child(details)
		var title := Label.new()
		title.text = NAMES[i]
		title.add_theme_font_size_override("font_size", 19)
		title.add_theme_color_override("font_color", Color("f0eadb"))
		details.add_child(title)
		var load_state := Label.new()
		load_state.text = "Sprite loaded" if ResourceLoader.exists(PLAYER_ROOT + id + "/sprite/preview.png") else "Production pixel sprite pending"
		load_state.add_theme_color_override("font_color", Color("a7c9d5"))
		details.add_child(load_state)
		var equipment := Label.new()
		equipment.text = _equipment_text(id)
		equipment.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		equipment.add_theme_color_override("font_color", Color("c2cbd0"))
		details.add_child(equipment)
		var animations := Label.new()
		animations.text = "Idle / Walk / Attack / Hurt / Death / 4-direction spec defined"
		animations.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		animations.add_theme_color_override("font_color", Color("91a5b4"))
		details.add_child(animations)

func _equipment_text(id: String) -> String:
	if id == "PLAYER001" or id == "PLAYER002":
		return "Main hand: one-handed sword\nOff hand: shield or separate dagger"
	return "Main hand: staff\nOff hand: magic book or talisman"
