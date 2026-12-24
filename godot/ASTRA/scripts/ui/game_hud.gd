extends CanvasLayer

var prompt_label: Label
var dialogue_panel: Panel
var dialogue_title: Label
var dialogue_text: Label
var settings_panel: Panel
var settings_button: Button

func _ready() -> void:
    _build_hud()

func _build_hud() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)

    var top_panel := Panel.new()
    top_panel.position = Vector2(20, 20)
    top_panel.size = Vector2(680, 100)
    top_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.12, 0.9)))
    root.add_child(top_panel)

    var title := Label.new()
    title.position = Vector2(16, 9)
    title.text = "失落的星界  |  第一章：星河村"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color("#e5f4ff"))
    top_panel.add_child(title)

    var status := Label.new()
    status.position = Vector2(17, 47)
    status.text = "冒險者 Lv.1     HP 100 / 100"
    status.add_theme_color_override("font_color", Color("#c2d8e5"))
    top_panel.add_child(status)

    settings_button = Button.new()
    settings_button.text = "設定"
    settings_button.position = Vector2(1120, 20)
    settings_button.size = Vector2(130, 42)
    settings_button.anchor_left = 1.0
    settings_button.anchor_right = 1.0
    settings_button.offset_left = -150
    settings_button.offset_right = -20
    settings_button.pressed.connect(_toggle_settings)
    root.add_child(settings_button)

    prompt_label = Label.new()
    prompt_label.anchor_left = 0.5
    prompt_label.anchor_right = 0.5
    prompt_label.anchor_top = 1.0
    prompt_label.anchor_bottom = 1.0
    prompt_label.offset_left = -230
    prompt_label.offset_right = 230
    prompt_label.offset_top = -95
    prompt_label.offset_bottom = -60
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.add_theme_font_size_override("font_size", 18)
    prompt_label.add_theme_color_override("font_color", Color("#fff0bd"))
    root.add_child(prompt_label)

    var controls := Label.new()
    controls.anchor_top = 1.0
    controls.anchor_bottom = 1.0
    controls.offset_left = 20
    controls.offset_top = -38
    controls.offset_right = 650
    controls.offset_bottom = -12
    controls.text = "點擊／觸控地板移動　靠近角色後按 E 互動"
    controls.add_theme_color_override("font_color", Color("#edf5ed"))
    controls.add_theme_font_size_override("font_size", 15)
    root.add_child(controls)

    dialogue_panel = Panel.new()
    dialogue_panel.anchor_left = 0.5
    dialogue_panel.anchor_right = 0.5
    dialogue_panel.anchor_top = 1.0
    dialogue_panel.anchor_bottom = 1.0
    dialogue_panel.offset_left = -336
    dialogue_panel.offset_right = 336
    dialogue_panel.offset_top = -205
    dialogue_panel.offset_bottom = -35
    dialogue_panel.visible = false
    dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.05, 0.085, 0.97)))
    root.add_child(dialogue_panel)

    dialogue_title = Label.new()
    dialogue_title.position = Vector2(22, 14)
    dialogue_title.add_theme_font_size_override("font_size", 21)
    dialogue_title.add_theme_color_override("font_color", Color("#f4d8a8"))
    dialogue_panel.add_child(dialogue_title)

    dialogue_text = Label.new()
    dialogue_text.position = Vector2(22, 52)
    dialogue_text.size = Vector2(625, 82)
    dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_text.add_theme_font_size_override("font_size", 18)
    dialogue_text.add_theme_color_override("font_color", Color("#edf6ff"))
    dialogue_panel.add_child(dialogue_text)

    settings_panel = Panel.new()
    settings_panel.position = Vector2(0, 0)
    settings_panel.anchor_left = 0.5
    settings_panel.anchor_right = 0.5
    settings_panel.anchor_top = 0.5
    settings_panel.anchor_bottom = 0.5
    settings_panel.offset_left = -210
    settings_panel.offset_right = 210
    settings_panel.offset_top = -150
    settings_panel.offset_bottom = 150
    settings_panel.visible = false
    settings_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.065, 0.10, 0.98)))
    root.add_child(settings_panel)

    var settings_title := Label.new()
    settings_title.position = Vector2(24, 18)
    settings_title.text = "遊戲設定"
    settings_title.add_theme_font_size_override("font_size", 24)
    settings_title.add_theme_color_override("font_color", Color("#e5f4ff"))
    settings_panel.add_child(settings_title)

    var fullscreen := CheckButton.new()
    fullscreen.position = Vector2(24, 70)
    fullscreen.text = "全螢幕"
    fullscreen.toggled.connect(_set_fullscreen)
    settings_panel.add_child(fullscreen)

    var close_button := Button.new()
    close_button.position = Vector2(24, 215)
    close_button.size = Vector2(160, 42)
    close_button.text = "返回遊戲"
    close_button.pressed.connect(_toggle_settings)
    settings_panel.add_child(close_button)

    var note := Label.new()
    note.position = Vector2(24, 125)
    note.size = Vector2(350, 65)
    note.text = "畫面採自適應視窗比例。\n更多音量、操作與畫質選項將逐步加入。"
    note.add_theme_color_override("font_color", Color("#c2d8e5"))
    settings_panel.add_child(note)

func _panel_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = Color("#729bb2")
    style.set_border_width_all(2)
    style.set_corner_radius_all(10)
    return style

func set_prompt(text_value: String) -> void:
    prompt_label.text = text_value

func show_dialogue(speaker: String, text_value: String) -> void:
    dialogue_title.text = speaker
    dialogue_text.text = text_value + "\n\n（按 E 關閉）"
    dialogue_panel.visible = true

func _toggle_settings() -> void:
    settings_panel.visible = not settings_panel.visible

func _set_fullscreen(enabled: bool) -> void:
    if enabled:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("interact") and dialogue_panel != null and dialogue_panel.visible:
        dialogue_panel.visible = false
        get_viewport().set_input_as_handled()
    if event.is_action_pressed("ui_cancel") and settings_panel != null:
        settings_panel.visible = not settings_panel.visible
