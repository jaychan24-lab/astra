extends Node2D

# Isolated art review for the PLAYER001 sword + shield template. Not connected to the active Player.
const ROOT := "res://assets/characters/player/PLAYER001/"
const CELL := 64
const WALK_FPS := 8.0
const DIRECTIONS := ["down", "left", "right", "up"]
const LAYERS := {
	"body": ["sprite/body/PLAYER001_body_%s_v01.png"],
	"main": ["weapon/main_hand/sword/PLAYER001_main_sword_%s_v01.png"],
	"off": ["weapon/off_hand/shield/PLAYER001_off_shield_%s_v01.png"],
}
# Back-to-front draw order for each direction.
const DRAW_ORDER := {
	"down": ["body", "main", "off"],
	"left": ["main", "body", "off"],
	"right": ["off", "body", "main"],
	"up": ["off", "main", "body"],
}

@export var show_off_hand := true
var _textures := {}
var _time := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for layer: String in LAYERS:
		_textures[layer] = {
			"idle": load(ROOT + LAYERS[layer][0] % "idle_4dir_64x64"),
			"walk": load(ROOT + LAYERS[layer][0] % "walk_4dir_4f_64x64"),
		}

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	# Click or tap to hide and show the off-hand layer.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		show_off_hand = not show_off_hand

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color("2b3543"))
	var walk_frame := int(_time * WALK_FPS) % 4
	for direction in DIRECTIONS.size():
		var y := 20.0 + direction * 290.0
		_draw_character(direction, "idle", 0, Rect2(40, y, 256, 256))
		_draw_character(direction, "walk", walk_frame, Rect2(300, y, 256, 256))
		# Actual in-game size.
		_draw_character(direction, "walk", walk_frame, Rect2(590, y + 128, CELL, CELL))

func _draw_character(direction: int, animation: String, frame: int, target: Rect2) -> void:
	var cell := Vector2i(direction, 0) if animation == "idle" else Vector2i(frame, direction)
	for layer: String in DRAW_ORDER[DIRECTIONS[direction]]:
		if layer == "off" and not show_off_hand:
			continue
		draw_texture_rect_region(_textures[layer][animation], target, Rect2(cell * CELL, Vector2(CELL, CELL)))
