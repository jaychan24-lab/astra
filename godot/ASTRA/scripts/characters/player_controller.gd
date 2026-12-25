extends CharacterBody2D

signal interact_requested

@export var move_speed: float = 220.0
var facing: Vector2 = Vector2.DOWN
var _path: PackedVector2Array = PackedVector2Array()
var _path_index: int = 0

func _physics_process(delta: float) -> void:
    if _path_index < _path.size():
        var destination := _path[_path_index]
        var offset := destination - global_position
        if offset.length() <= maxf(move_speed * delta, 2.0):
            global_position = destination
            _path_index += 1
            if _path_index >= _path.size():
                _path = PackedVector2Array()
                _path_index = 0
                velocity = Vector2.ZERO
                queue_redraw()
                return
            destination = _path[_path_index]
            offset = destination - global_position
        velocity = offset.normalized() * move_speed
        if velocity.length_squared() > 0.0:
            facing = velocity.normalized()
        move_and_slide()
        if get_slide_collision_count() > 0:
            # Navigation already routes around walls; stop safely if physics finds an unexpected blocker.
            _path = PackedVector2Array()
            _path_index = 0
            velocity = Vector2.ZERO
            queue_redraw()
    else:
        velocity = Vector2.ZERO

    if Input.is_action_just_pressed("interact"):
        interact_requested.emit()

func set_move_path(points: PackedVector2Array) -> void:
    _path = points
    _path_index = 0
    if not _path.is_empty() and global_position.distance_to(_path[0]) < 2.0:
        _path_index = 1
    if _path_index >= _path.size():
        _path = PackedVector2Array()
        _path_index = 0
    queue_redraw()

func is_moving() -> bool:
    return _path_index < _path.size()

func _draw() -> void:
    if get_node_or_null("SpriteVisual") != null:
        return
    # Temporary v0.3 drawing remains as a fallback when no sprite child is present.
    draw_circle(Vector2(0, 4), 14.0, Color(0.04, 0.08, 0.12, 0.24))
    draw_circle(Vector2.ZERO, 11.0, Color("#f1d7b5"))
    draw_circle(Vector2(-3.5, -2.0), 1.5, Color("#26384a"))
    draw_circle(Vector2(3.5, -2.0), 1.5, Color("#26384a"))
    draw_arc(Vector2(0, 1), 4.0, 0.25, PI - 0.25, 12, Color("#9b5e59"), 1.2)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-10, 9), Vector2(10, 9), Vector2(13, 25),
        Vector2(-13, 25)
    ]), Color("#547f9c"))
    draw_rect(Rect2(-8, 21, 5, 7), Color("#28394a"))
    draw_rect(Rect2(3, 21, 5, 7), Color("#28394a"))
    draw_circle(Vector2(0, -10), 7.0, Color("#493a36"))
    draw_rect(Rect2(-9, -11, 18, 5), Color("#493a36"))
