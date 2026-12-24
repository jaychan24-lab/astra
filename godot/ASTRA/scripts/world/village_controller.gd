extends Node2D

const WORLD_SIZE := Vector2(1900, 1200)
const NPC_DATA := [
	{"name": "村民・米菈", "position": Vector2(720, 380),
	 "dialogue": "最近夜裡的星光變得很奇怪……村外的古老遺跡，似乎又有光芒了。"},
	{"name": "見習守衛・洛恩", "position": Vector2(1130, 650),
	 "dialogue": "村外有魔物出沒。先熟悉移動方式，再從東側道路離開村莊吧。"}
]
const EXIT_RECT := Rect2(1680, 520, 140, 150)

var player: CharacterBody2D
var npcs: Array[Dictionary] = []
var walls: Array[StaticBody2D] = []
var hud: CanvasLayer
var navigation := AStarGrid2D.new()
var active_route: PackedVector2Array = PackedVector2Array()

func _ready() -> void:
	player = get_node("Player")
	hud = get_node("GameHUD")
	player.interact_requested.connect(_on_interact_requested)
	_build_navigation_grid()
	_create_world_collisions()
	_create_npcs()
	queue_redraw()
	get_viewport().size_changed.connect(queue_redraw)

func _build_navigation_grid() -> void:
	navigation.region = Rect2i(Vector2i.ZERO, Vector2i(60, 38))
	navigation.cell_size = Vector2(32, 32)
	navigation.offset = Vector2(16, 16)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	navigation.update()

func _world_to_cell(world_position: Vector2) -> Vector2i:
	var relative := world_position - navigation.offset
	return Vector2i(
		floori(relative.x / navigation.cell_size.x),
		floori(relative.y / navigation.cell_size.y)
	)

func _input(event: InputEvent) -> void:
	var hovered := get_viewport().gui_get_hovered_control()
	if hovered != null:
		return
	var destination := Vector2.ZERO
	var has_destination := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		destination = get_global_mouse_position()
		has_destination = true
	elif event is InputEventScreenTouch and event.pressed:
		destination = get_global_transform_with_canvas().affine_inverse() * event.position
		has_destination = true
	if has_destination:
		_move_player_to(destination)
		get_viewport().set_input_as_handled()

func _move_player_to(destination: Vector2) -> void:
	if destination.x < 0.0 or destination.y < 0.0 or destination.x >= WORLD_SIZE.x or destination.y >= WORLD_SIZE.y:
		return
	for item in npcs:
		var npc: Node2D = item["node"]
		if destination.distance_to(npc.position) < 24.0:
			return
	var target_id: Vector2i = _world_to_cell(destination)
	target_id = _nearest_walkable_cell(target_id)
	if target_id.x < 0:
		return
	var start_id: Vector2i = _world_to_cell(player.position)
	if navigation.is_point_solid(start_id):
		start_id = _nearest_walkable_cell(start_id)
	if start_id.x < 0:
		return
	var path := navigation.get_point_path(start_id, target_id)
	if path.is_empty():
		return
	active_route = path
	player.set_move_path(path)
	queue_redraw()

func _nearest_walkable_cell(origin: Vector2i) -> Vector2i:
	for radius in range(0, 8):
		for y in range(origin.y - radius, origin.y + radius + 1):
			for x in range(origin.x - radius, origin.x + radius + 1):
				var candidate := Vector2i(x, y)
				if not navigation.is_in_boundsv(candidate):
					continue
				if maxi(abs(x - origin.x), abs(y - origin.y)) != radius:
					continue
				if not navigation.is_point_solid(candidate):
					return candidate
	return Vector2i(-1, -1)

func _create_world_collisions() -> void:
	_add_wall(Rect2(-40, -40, 1980, 40))
	_add_wall(Rect2(-40, 1200, 1980, 40))
	_add_wall(Rect2(-40, 0, 40, 1200))
	_add_wall(Rect2(1900, 0, 40, 1200))
	_add_wall(Rect2(250, 160, 260, 150))
	_add_wall(Rect2(800, 150, 330, 190))
	_add_wall(Rect2(300, 760, 390, 170))
	_add_wall(Rect2(1110, 820, 350, 180))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.position = rect.position + rect.size * 0.5
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	walls.append(body)
	var blocked := rect.grow(14.0)
	for y in range(38):
		for x in range(60):
			var cell_id := Vector2i(x, y)
			if blocked.has_point(navigation.get_point_position(cell_id)):
				navigation.set_point_solid(cell_id, true)

func _create_npcs() -> void:
	for data in NPC_DATA:
		var npc := Node2D.new()
		npc.position = data["position"]
		npc.set_meta("npc_name", data["name"])
		npc.set_meta("dialogue", data["dialogue"])
		add_child(npc)
		npcs.append({"node": npc, "name": data["name"], "dialogue": data["dialogue"]})

func _nearest_npc() -> Dictionary:
	var best: Dictionary = {}
	var best_distance := 76.0
	for item in npcs:
		var npc: Node2D = item["node"]
		var distance := player.global_position.distance_to(npc.global_position)
		if distance < best_distance:
			best_distance = distance
			best = item
	return best

func _on_interact_requested() -> void:
	var nearby := _nearest_npc()
	if not nearby.is_empty():
		hud.show_dialogue(str(nearby["name"]), str(nearby["dialogue"]))
	elif EXIT_RECT.has_point(player.position):
		hud.show_dialogue("星河村", "通往星河平原的道路尚未開放。下一個版本將接上村外地圖與戰鬥入口。")

func _process(_delta: float) -> void:
	var nearby := _nearest_npc()
	if not nearby.is_empty():
		hud.set_prompt("按 E 與 %s 交談" % nearby["name"])
	elif EXIT_RECT.has_point(player.position):
		hud.set_prompt("按 E 查看星河村東側道路")
	else:
		hud.set_prompt("")
	if player.is_moving():
		queue_redraw()
	elif not active_route.is_empty():
		active_route = PackedVector2Array()
		queue_redraw()

func _draw() -> void:
	# Base terrain
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#365747"))
	# Soft grass texture
	for x in range(28, 1880, 72):
		for y in range(28, 1170, 68):
			if not Rect2(0, 470, 1900, 170).has_point(Vector2(x, y)) and not Rect2(620, 0, 170, 1200).has_point(Vector2(x, y)):
				draw_circle(Vector2(x, y), 1.5, Color("#63815c"))
	# Main paths
	draw_rect(Rect2(0, 470, 1900, 170), Color("#b4a17c"))
	draw_rect(Rect2(620, 0, 170, 1200), Color("#b4a17c"))
	draw_rect(Rect2(1510, 470, 390, 170), Color("#b4a17c"))
	# Water and shoreline
	_draw_ellipse(Vector2(1430, 260), Vector2(190, 108), Color("#294f62"))
	_draw_ellipse(Vector2(1430, 260), Vector2(166, 84), Color("#4d8794"))
	_draw_ellipse(Vector2(1430, 260), Vector2(128, 57), Color("#5b9aa2"))
	# Buildings
	_draw_building(Rect2(250, 160, 260, 150), Color("#a77d62"), "村長家")
	_draw_building(Rect2(800, 150, 330, 190), Color("#7593a0"), "星河商店")
	_draw_building(Rect2(300, 760, 390, 170), Color("#ad8769"), "旅人休憩所")
	_draw_building(Rect2(1110, 820, 350, 180), Color("#789071"), "村莊倉庫")
	# Exit marker
	draw_rect(EXIT_RECT, Color(0.48, 0.78, 0.91, 0.12), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(1660, 505), "前往星河平原", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#f2f6e9"))
	# NPCs
	for item in npcs:
		_draw_npc(item["node"].position, item["name"])
	if not active_route.is_empty():
		var target := active_route[active_route.size() - 1]
		draw_polyline(active_route, Color("#8fe5ff"), 4.0, true)
		draw_circle(target, 10.0, Color("#fff0bd"))
		draw_arc(target, 16.0, 0.0, TAU, 24, Color("#8fe5ff"), 3.0)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(49):
		var angle := TAU * float(i) / 48.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)

func _draw_building(rect: Rect2, wall_color: Color, label: String) -> void:
	draw_rect(Rect2(rect.position + Vector2(0, 22), rect.size), Color(0.08, 0.10, 0.12, 0.25))
	draw_rect(Rect2(rect.position + Vector2(0, 16), rect.size), wall_color)
	var roof := PackedVector2Array([
		rect.position + Vector2(-18, 24),
		rect.position + Vector2(rect.size.x * 0.5, -40),
		rect.position + Vector2(rect.size.x + 18, 24)
	])
	draw_colored_polygon(roof, Color("#526b79"))
	draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.42, rect.size.y * 0.48), Vector2(48, rect.size.y * 0.52)), Color("#39404a"))
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, rect.size.y + 48), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f6e9d1"))

func _draw_npc(pos: Vector2, npc_name: String) -> void:
	draw_circle(pos + Vector2(0, 4), 13, Color(0.05, 0.08, 0.1, 0.25))
	draw_circle(pos, 10, Color("#f0d0aa"))
	draw_rect(Rect2(pos + Vector2(-9, 8), Vector2(18, 22)), Color("#c18c70"))
	draw_circle(pos + Vector2(0, -3), 2, Color("#263746"))
	draw_string(ThemeDB.fallback_font, pos + Vector2(-45, -23), npc_name, HORIZONTAL_ALIGNMENT_LEFT, 130, 14, Color("#fff4dc"))
