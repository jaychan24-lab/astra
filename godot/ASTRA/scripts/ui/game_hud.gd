extends CanvasLayer

signal prompt_pressed
signal quest_pressed
signal dialogue_finished(topic: String)

const PIXEL_FONT := "res://assets/ui/fonts/Cubic_11.woff2"
const NOTICE_SECONDS := 4.0

var prompt_panel: Panel
var prompt_label: Label
var dialogue_panel: Panel
var dialogue_title: Label
var dialogue_text: Label
var dialogue_hint: Label
var coins_label: Label
var quest_panel: Panel
var quest_label: Label
var quest_hint: Label
var quest_arrow: Polygon2D
var notice_panel: Panel
var notice_title: Label
var notice_detail: Label
var _dialogue_lines: Array = []
var _dialogue_index: int = 0
var _dialogue_topic: String = ""
var _notice_tween: Tween
var settings_panel: Panel
var settings_button: Button

func _ready() -> void:
	_build_hud()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud_theme := Theme.new()
	hud_theme.default_font = load(PIXEL_FONT) as Font
	hud_theme.default_font_size = 18
	root.theme = hud_theme
	add_child(root)

	# Compact status plaque with a warm metal edge and an explicit HP meter.
	var top_panel := Panel.new()
	top_panel.position = Vector2(18, 18)
	top_panel.size = Vector2(684, 108)
	top_panel.add_theme_stylebox_override("panel", _panel_style(Color("#111a30"), Color("#d6b96d"), 2, 5))
	root.add_child(top_panel)

	var crest := Label.new()
	crest.position = Vector2(17, 12)
	crest.size = Vector2(40, 38)
	crest.text = "✦"
	crest.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crest.add_theme_font_size_override("font_size", 30)
	crest.add_theme_color_override("font_color", Color("#f2d27d"))
	_use_drawn_star_on_web(crest, 13.0)
	top_panel.add_child(crest)

	var title := Label.new()
	title.position = Vector2(62, 12)
	title.size = Vector2(390, 32)
	title.text = "失落的星界"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#f2d27d"))
	top_panel.add_child(title)

	var zone := Label.new()
	zone.position = Vector2(64, 45)
	zone.size = Vector2(280, 24)
	zone.text = "星河村　·　夜巡"
	zone.add_theme_font_size_override("font_size", 16)
	zone.add_theme_color_override("font_color", Color("#9dd8d0"))
	top_panel.add_child(zone)

	var level := Label.new()
	level.position = Vector2(365, 18)
	level.size = Vector2(100, 24)
	level.text = "旅人　Lv.1"
	level.add_theme_font_size_override("font_size", 15)
	level.add_theme_color_override("font_color", Color("#dfebf4"))
	top_panel.add_child(level)

	coins_label = Label.new()
	coins_label.position = Vector2(365, 45)
	coins_label.size = Vector2(190, 24)
	coins_label.add_theme_font_size_override("font_size", 15)
	coins_label.add_theme_color_override("font_color", Color("#f2d27d"))
	top_panel.add_child(coins_label)

	var hp_label := Label.new()
	hp_label.position = Vector2(64, 75)
	hp_label.size = Vector2(36, 20)
	hp_label.text = "HP"
	hp_label.add_theme_font_size_override("font_size", 14)
	hp_label.add_theme_color_override("font_color", Color("#e2c978"))
	top_panel.add_child(hp_label)

	var hp_bar := ProgressBar.new()
	hp_bar.position = Vector2(100, 77)
	hp_bar.size = Vector2(218, 14)
	hp_bar.value = 100
	hp_bar.show_percentage = false
	hp_bar.add_theme_stylebox_override("background", _panel_style(Color("#08101f"), Color("#46536b"), 1, 3))
	hp_bar.add_theme_stylebox_override("fill", _panel_style(Color("#65c7a5"), Color("#8be0c0"), 1, 3))
	top_panel.add_child(hp_bar)

	var hp_value := Label.new()
	hp_value.position = Vector2(330, 73)
	hp_value.size = Vector2(125, 22)
	hp_value.text = "100 / 100"
	hp_value.add_theme_font_size_override("font_size", 15)
	hp_value.add_theme_color_override("font_color", Color("#d8e8e8"))
	top_panel.add_child(hp_value)

	settings_button = Button.new()
	settings_button.position = Vector2(574, 31)
	settings_button.size = Vector2(88, 42)
	settings_button.text = "設定"
	_style_button(settings_button)
	settings_button.pressed.connect(_toggle_settings)
	top_panel.add_child(settings_button)

	_build_quest_ui(root)

	# Context prompt sits above a separate control hint bar.
	prompt_panel = Panel.new()
	prompt_panel.anchor_left = 0.5
	prompt_panel.anchor_right = 0.5
	prompt_panel.anchor_top = 1.0
	prompt_panel.anchor_bottom = 1.0
	prompt_panel.offset_left = -250
	prompt_panel.offset_right = 250
	prompt_panel.offset_top = -126
	prompt_panel.offset_bottom = -74
	prompt_panel.visible = false
	prompt_panel.add_theme_stylebox_override("panel", _panel_style(Color("#14243a"), Color("#d6b96d"), 2, 4))
	prompt_panel.gui_input.connect(_on_prompt_gui_input)
	root.add_child(prompt_panel)

	prompt_label = Label.new()
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 18)
	prompt_label.add_theme_color_override("font_color", Color("#f4df9c"))
	prompt_panel.add_child(prompt_label)

	var controls_panel := Panel.new()
	controls_panel.anchor_left = 0.5
	controls_panel.anchor_right = 0.5
	controls_panel.anchor_top = 1.0
	controls_panel.anchor_bottom = 1.0
	controls_panel.offset_left = -342
	controls_panel.offset_right = 342
	controls_panel.offset_top = -62
	controls_panel.offset_bottom = -14
	controls_panel.add_theme_stylebox_override("panel", _panel_style(Color("#0e1728"), Color("#637b8b"), 1, 4))
	root.add_child(controls_panel)

	var controls := Label.new()
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	controls.text = "點擊／觸控地面移動　　點擊角色交談"
	controls.add_theme_font_size_override("font_size", 16)
	controls.add_theme_color_override("font_color", Color("#d8e4ee"))
	controls_panel.add_child(controls)

	# Dialogue card uses a distinct header and body area, sized for portrait play.
	dialogue_panel = Panel.new()
	dialogue_panel.anchor_left = 0.5
	dialogue_panel.anchor_right = 0.5
	dialogue_panel.anchor_top = 1.0
	dialogue_panel.anchor_bottom = 1.0
	dialogue_panel.offset_left = -342
	dialogue_panel.offset_right = 342
	dialogue_panel.offset_top = -280
	dialogue_panel.offset_bottom = -78
	dialogue_panel.visible = false
	dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color("#101a2d"), Color("#e2c474"), 3, 5))
	root.add_child(dialogue_panel)

	var dialogue_crest := Label.new()
	dialogue_crest.position = Vector2(22, 13)
	dialogue_crest.size = Vector2(34, 34)
	dialogue_crest.text = "✦"
	dialogue_crest.add_theme_font_size_override("font_size", 24)
	dialogue_crest.add_theme_color_override("font_color", Color("#f2d27d"))
	_use_drawn_star_on_web(dialogue_crest, 10.0)
	dialogue_panel.add_child(dialogue_crest)

	dialogue_title = Label.new()
	dialogue_title.position = Vector2(62, 15)
	dialogue_title.size = Vector2(590, 32)
	dialogue_title.add_theme_font_size_override("font_size", 22)
	dialogue_title.add_theme_color_override("font_color", Color("#f2d27d"))
	dialogue_panel.add_child(dialogue_title)

	var dialogue_rule := ColorRect.new()
	dialogue_rule.position = Vector2(22, 53)
	dialogue_rule.size = Vector2(638, 2)
	dialogue_rule.color = Color("#637f89")
	dialogue_panel.add_child(dialogue_rule)

	dialogue_text = Label.new()
	dialogue_text.position = Vector2(24, 68)
	dialogue_text.size = Vector2(632, 92)
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.add_theme_font_size_override("font_size", 18)
	dialogue_text.add_theme_color_override("font_color", Color("#e6eef4"))
	dialogue_panel.add_child(dialogue_text)

	dialogue_hint = Label.new()
	dialogue_hint.position = Vector2(24, 165)
	dialogue_hint.size = Vector2(632, 24)
	dialogue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dialogue_hint.add_theme_font_size_override("font_size", 14)
	dialogue_hint.add_theme_color_override("font_color", Color("#9fb6c2"))
	dialogue_panel.add_child(dialogue_hint)

	# Settings card.
	settings_panel = Panel.new()
	settings_panel.anchor_left = 0.5
	settings_panel.anchor_right = 0.5
	settings_panel.anchor_top = 0.5
	settings_panel.anchor_bottom = 0.5
	settings_panel.offset_left = -220
	settings_panel.offset_right = 220
	settings_panel.offset_top = -176
	settings_panel.offset_bottom = 176
	settings_panel.visible = false
	settings_panel.add_theme_stylebox_override("panel", _panel_style(Color("#101a2d"), Color("#e2c474"), 3, 5))
	root.add_child(settings_panel)

	var settings_title := Label.new()
	settings_title.position = Vector2(26, 20)
	settings_title.size = Vector2(368, 36)
	settings_title.text = "遊戲設定"
	settings_title.add_theme_font_size_override("font_size", 24)
	settings_title.add_theme_color_override("font_color", Color("#f2d27d"))
	settings_panel.add_child(settings_title)

	var settings_rule := ColorRect.new()
	settings_rule.position = Vector2(24, 64)
	settings_rule.size = Vector2(392, 2)
	settings_rule.color = Color("#637f89")
	settings_panel.add_child(settings_rule)

	var fullscreen := CheckButton.new()
	fullscreen.position = Vector2(28, 88)
	fullscreen.size = Vector2(360, 42)
	fullscreen.text = "全螢幕"
	fullscreen.add_theme_font_size_override("font_size", 18)
	fullscreen.add_theme_color_override("font_color", Color("#e6eef4"))
	fullscreen.toggled.connect(_set_fullscreen)
	settings_panel.add_child(fullscreen)

	var note := Label.new()
	note.position = Vector2(28, 148)
	note.size = Vector2(380, 84)
	note.text = "星河村　·　夜間模式\n移動方式：點擊或觸控地面"
	note.add_theme_font_size_override("font_size", 16)
	note.add_theme_color_override("font_color", Color("#a9c5cf"))
	settings_panel.add_child(note)

	var close_button := Button.new()
	close_button.position = Vector2(248, 286)
	close_button.size = Vector2(144, 40)
	close_button.text = "返回遊戲"
	_style_button(close_button)
	close_button.pressed.connect(_toggle_settings)
	settings_panel.add_child(close_button)

func _build_quest_ui(root: Control) -> void:
	quest_arrow = Polygon2D.new()
	quest_arrow.polygon = PackedVector2Array([Vector2(26, 0), Vector2(-14, -20), Vector2(-5, 0), Vector2(-14, 20)])
	quest_arrow.color = Color("#ffe08a")
	quest_arrow.visible = false
	root.add_child(quest_arrow)
	var arrow_edge := Line2D.new()
	arrow_edge.points = quest_arrow.polygon
	arrow_edge.closed = true
	arrow_edge.width = 3.0
	arrow_edge.default_color = Color("#111a30")
	quest_arrow.add_child(arrow_edge)

	quest_panel = Panel.new()
	quest_panel.position = Vector2(18, 134)
	quest_panel.size = Vector2(684, 44)
	quest_panel.gui_input.connect(_on_quest_gui_input)
	quest_panel.visible = false
	quest_panel.add_theme_stylebox_override("panel", _panel_style(Color("#0e1728"), Color("#637b8b"), 1, 4))
	root.add_child(quest_panel)

	quest_label = Label.new()
	quest_label.position = Vector2(20, 0)
	quest_label.size = Vector2(500, 44)
	quest_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quest_label.add_theme_font_size_override("font_size", 16)
	quest_label.add_theme_color_override("font_color", Color("#f4df9c"))
	quest_panel.add_child(quest_label)

	quest_hint = Label.new()
	quest_hint.position = Vector2(524, 0)
	quest_hint.size = Vector2(140, 44)
	quest_hint.text = "點此自動前往"
	quest_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	quest_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quest_hint.add_theme_font_size_override("font_size", 14)
	quest_hint.add_theme_color_override("font_color", Color("#9dd8d0"))
	quest_panel.add_child(quest_hint)

	notice_panel = Panel.new()
	notice_panel.anchor_left = 0.5
	notice_panel.anchor_right = 0.5
	notice_panel.offset_left = -230
	notice_panel.offset_right = 230
	notice_panel.offset_top = 236
	notice_panel.offset_bottom = 332
	# The notice only informs, so taps on it still reach the ground underneath.
	notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice_panel.visible = false
	notice_panel.add_theme_stylebox_override("panel", _panel_style(Color("#14243a"), Color("#e2c474"), 3, 5))
	root.add_child(notice_panel)

	notice_title = _notice_line(14.0, 24, Color("#f2d27d"))
	notice_detail = _notice_line(52.0, 18, Color("#e6eef4"))

func _notice_line(top: float, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = Vector2(12, top)
	label.size = Vector2(436, 32)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	notice_panel.add_child(label)
	return label

func _panel_style(fill: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color("#050914b8")
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _use_drawn_star_on_web(label: Label, radius: float) -> void:
	# The bundled font has no star glyph and browsers offer no system font fallback.
	if not OS.has_feature("web"):
		return
	label.text = ""
	var points := PackedVector2Array()
	for i in 8:
		var reach := radius if i % 2 == 0 else radius * 0.32
		points.append(label.size * 0.5 + Vector2.UP.rotated(TAU * i / 8.0) * reach)
	var star := Polygon2D.new()
	star.polygon = points
	star.color = Color("#f2d27d")
	label.add_child(star)

func _style_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _panel_style(Color("#243650"), Color("#d6b96d"), 2, 3))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#35516b"), Color("#f4dc92"), 2, 3))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#17263d"), Color("#8fc7bd"), 2, 3))
	button.add_theme_color_override("font_color", Color("#f4df9c"))
	button.add_theme_color_override("font_hover_color", Color("#fff1bc"))
	button.add_theme_font_size_override("font_size", 16)

func set_prompt(text_value: String) -> void:
	prompt_label.text = text_value
	prompt_panel.visible = not text_value.is_empty()

func set_star_coins(amount: int) -> void:
	coins_label.text = "星幣　%d" % amount

## can_travel turns the tracker into a button that asks for auto-walk to the current target.
func set_quest(title: String, objective: String, can_travel: bool) -> void:
	quest_label.text = "任務　%s：%s" % [title, objective]
	quest_panel.visible = not title.is_empty()
	quest_hint.visible = can_travel
	quest_panel.mouse_filter = Control.MOUSE_FILTER_STOP if can_travel else Control.MOUSE_FILTER_IGNORE

## Points from the screen edge towards an off-screen target; hidden while the target is in view.
func point_to_quest_target(screen_position: Vector2) -> void:
	var view := get_viewport().get_visible_rect()
	var clear := Rect2(0, 184, view.size.x, view.size.y - 184 - 70)
	quest_arrow.visible = not clear.has_point(screen_position)
	if not quest_arrow.visible:
		return
	# The larger bottom margin keeps the arrow above the interaction prompt.
	var inner := Rect2(40, 224, view.size.x - 80, view.size.y - 224 - 166)
	var direction := screen_position - inner.get_center()
	var scale_x := INF if is_zero_approx(direction.x) else inner.size.x * 0.5 / absf(direction.x)
	var scale_y := INF if is_zero_approx(direction.y) else inner.size.y * 0.5 / absf(direction.y)
	quest_arrow.position = inner.get_center() + direction * minf(minf(scale_x, scale_y), 1.0)
	quest_arrow.rotation = (screen_position - quest_arrow.position).angle()

func hide_quest_arrow() -> void:
	quest_arrow.visible = false

func show_notice(title: String, detail: String) -> void:
	notice_title.text = title
	notice_detail.text = detail
	notice_panel.visible = true
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_SECONDS)
	_notice_tween.tween_callback(notice_panel.hide)

func show_dialogue(speaker: String, text_value: String) -> void:
	show_dialogue_lines(speaker, [text_value])

## Shows lines one tap at a time; dialogue_finished(topic) fires only after the last one is read.
func show_dialogue_lines(speaker: String, lines: Array, topic: String = "") -> void:
	if lines.is_empty():
		return
	dialogue_title.text = speaker
	_dialogue_lines = lines
	_dialogue_topic = topic
	_show_dialogue_line(0)
	dialogue_panel.visible = true

func _show_dialogue_line(index: int) -> void:
	_dialogue_index = index
	dialogue_text.text = str(_dialogue_lines[index])
	if index < _dialogue_lines.size() - 1:
		dialogue_hint.text = "%d / %d　點擊看下一段" % [index + 1, _dialogue_lines.size()]
	else:
		dialogue_hint.text = "點擊任意處關閉對話"

func _advance_dialogue() -> void:
	if _dialogue_index < _dialogue_lines.size() - 1:
		_show_dialogue_line(_dialogue_index + 1)
		return
	close_dialogue()
	dialogue_finished.emit(_dialogue_topic)

func close_dialogue() -> void:
	dialogue_panel.visible = false

func _is_primary_press(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	# Touches normally arrive as emulated mouse presses; count each tap only once.
	return event is InputEventScreenTouch and event.pressed and not Input.emulate_mouse_from_touch

func _on_prompt_gui_input(event: InputEvent) -> void:
	if _is_primary_press(event):
		prompt_panel.accept_event()
		prompt_pressed.emit()

func _on_quest_gui_input(event: InputEvent) -> void:
	if _is_primary_press(event):
		quest_panel.accept_event()
		quest_pressed.emit()

func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible
	if settings_panel.visible:
		dialogue_panel.visible = false

func _set_fullscreen(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _input(event: InputEvent) -> void:
	# An open dialogue takes the next tap or interact press, so it cannot also move the player.
	if dialogue_panel == null or not dialogue_panel.visible:
		return
	if _is_primary_press(event) or event.is_action_pressed("interact"):
		_advance_dialogue()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and settings_panel != null:
		_toggle_settings()
