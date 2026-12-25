extends Node2D

# Draws the player's body and equipment as separate layers that share one frame index.
# Reads facing and movement from the parent; it never changes navigation or input.
const CELL := 64
const WALK_FPS := 8.0
# The sheet's feet are on its last row; this puts them where the old 32 px sprite stood.
const TOP_LEFT := Vector2(-32, -50)
const DOWN := 0
const LEFT := 1
const RIGHT := 2
const UP := 3
# Back-to-front draw order for each direction row.
const DRAW_ORDER := {
	DOWN: ["body", "main_hand", "off_hand"],
	LEFT: ["main_hand", "body", "off_hand"],
	RIGHT: ["off_hand", "body", "main_hand"],
	UP: ["off_hand", "main_hand", "body"],
}

# 4 x 4 walk sheets: rows are down, left, right, up. The first column is the standing pose.
@export var body: Texture2D
@export var main_hand: Texture2D
@export var off_hand: Texture2D

var direction := DOWN
var frame := 0
var _walk_time := 0.0

func _process(delta: float) -> void:
	var player := get_parent()
	var next_direction := _direction_for(player.facing)
	var next_frame := 0
	if player.is_moving():
		_walk_time += delta
		# Start on a stride so a one-tile step still shows movement.
		next_frame = (int(_walk_time * WALK_FPS) + 1) % 4
	else:
		_walk_time = 0.0
	if next_direction != direction or next_frame != frame:
		direction = next_direction
		frame = next_frame
		queue_redraw()

func _direction_for(facing: Vector2) -> int:
	if absf(facing.x) > absf(facing.y):
		return RIGHT if facing.x > 0.0 else LEFT
	return UP if facing.y < 0.0 else DOWN

func _draw() -> void:
	var source := Rect2(frame * CELL, direction * CELL, CELL, CELL)
	for layer: String in DRAW_ORDER[direction]:
		var texture: Texture2D = get(layer)
		if texture != null:
			draw_texture_rect_region(texture, Rect2(TOP_LEFT, Vector2(CELL, CELL)), source)
