extends Node2D

const CHECK_SIZE := 32
const CHECK_COLS := 23
const CHECK_ROWS := 40

func _draw() -> void:
	for row in range(CHECK_ROWS):
		for col in range(CHECK_COLS):
			var color := Color("202936") if (row + col) % 2 == 0 else Color("2b3543")
			draw_rect(Rect2(col * CHECK_SIZE, row * CHECK_SIZE, CHECK_SIZE, CHECK_SIZE), color)
