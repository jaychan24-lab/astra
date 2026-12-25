extends Node2D

var _path: PackedVector2Array = PackedVector2Array()

func set_path(points: PackedVector2Array) -> void:
	_path = points
	queue_redraw()

func _draw() -> void:
	if _path.is_empty():
		return
	if _path.size() > 1:
		draw_polyline(_path, Color("#8fe5ff"), 4.0, false)
	var destination := _path[_path.size() - 1]
	draw_circle(destination, 8.0, Color("#fff0bd"))
	draw_arc(destination, 16.0, 0.0, TAU, 24, Color("#8fe5ff"), 3.0, false)
