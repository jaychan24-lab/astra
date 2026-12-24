extends CharacterBody2D

signal interact_requested

@export var move_speed: float = 220.0
var facing: Vector2 = Vector2.DOWN

func _physics_process(_delta: float) -> void:
    var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if input_dir.length() > 0.05:
        facing = input_dir.normalized()
    velocity = input_dir * move_speed
    move_and_slide()
    if Input.is_action_just_pressed("interact"):
        interact_requested.emit()

func _draw() -> void:
    # Temporary modern-anime pixel-art style placeholder; replaceable by sprite assets.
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
