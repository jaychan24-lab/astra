extends Node2D

const TILE_SIZE := 32.0
const INTERACT_DISTANCE := 76.0
# The part of a 64 px NPC that is drawn, relative to its position, so its head can be tapped too.
const NPC_TAP_AREA := Rect2(-16, -50, 32, 64)
var world_size: Vector2 = Vector2(1900, 1200)
const NPC_DATA := [
	{"id": "mira", "role": "quest", "name": "村民・米菈", "position": Vector2(720, 380),
	 "dialogue": "最近夜裡的星光變得很奇怪……村外的古老遺跡，似乎又有光芒了。"},
	{"id": "guard", "role": "quest", "name": "見習守衛・洛恩", "position": Vector2(1130, 650),
	 "dialogue": "村外有魔物出沒。先熟悉移動方式，再從東側道路離開村莊吧。"}
]
var exit_rect: Rect2 = Rect2(1680, 520, 140, 150)

var player: CharacterBody2D
var npcs: Array[Dictionary] = []
var walls: Array[StaticBody2D] = []
var hud: CanvasLayer
var navigation := AStarGrid2D.new()
var active_route: PackedVector2Array = PackedVector2Array()
var actors_root: Node2D
var _pending_npc: Dictionary = {}
signal npc_interaction_requested(npc_id: String, interaction_type: String)

func _ready() -> void:
	_configure_world()
	actors_root = get_node_or_null("Actors") as Node2D
	if actors_root == null:
		actors_root = self
	var player_node := get_node_or_null("Player")
	if player_node == null and actors_root != self:
		player_node = actors_root.get_node_or_null("Player")
	player = player_node as CharacterBody2D
	hud = get_node("GameHUD")
	player.interact_requested.connect(_on_interact_requested)
	hud.prompt_pressed.connect(_on_interact_requested)
	_build_navigation_grid()
	_create_world_collisions()
	_create_npcs()
	queue_redraw()
	get_viewport().size_changed.connect(queue_redraw)

func _configure_world() -> void:
	pass

func _build_navigation_grid() -> void:
	var columns := ceili(world_size.x / TILE_SIZE)
	var rows := ceili(world_size.y / TILE_SIZE)
	navigation.region = Rect2i(Vector2i.ZERO, Vector2i(columns, rows))
	navigation.cell_size = Vector2(TILE_SIZE, TILE_SIZE)
	# AStar points sit on cell centers so the player never walks tile corners.
	navigation.offset = Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	navigation.update()

func _world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(
		floori(world_position.x / navigation.cell_size.x),
		floori(world_position.y / navigation.cell_size.y)
	)

func _cell_to_world(cell_id: Vector2i) -> Vector2:
	return navigation.get_point_position(cell_id)

func _unhandled_input(event: InputEvent) -> void:
	# HUD controls consume their own presses first. Touches arrive as emulated mouse presses.
	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed and not Input.emulate_mouse_from_touch
	if pressed:
		_move_player_to(get_global_transform_with_canvas().affine_inverse() * event.position)
		get_viewport().set_input_as_handled()

func _move_player_to(destination: Vector2) -> void:
	if destination.x < 0.0 or destination.y < 0.0 or destination.x >= world_size.x or destination.y >= world_size.y:
		return
	_pending_npc = {}
	for item in npcs:
		var npc: Node2D = item["node"]
		var offset := destination - npc.global_position
		if offset.length() < 28.0 or NPC_TAP_AREA.has_point(offset):
			_approach_npc(item)
			return
	_follow_route(_route_to(_world_to_cell(destination)))

func _approach_npc(item: Dictionary) -> void:
	var npc: Node2D = item["node"]
	if player.global_position.distance_to(npc.global_position) < INTERACT_DISTANCE:
		_interact_with_npc(item)
		return
	var npc_cell := _world_to_cell(npc.global_position)
	var best := PackedVector2Array()
	for step: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		var cell_id := npc_cell + step
		if not navigation.is_in_boundsv(cell_id) or navigation.is_point_solid(cell_id):
			continue
		var route := _route_to(cell_id)
		if not route.is_empty() and (best.is_empty() or route.size() < best.size()):
			best = route
	if best.is_empty():
		return
	_pending_npc = item
	_follow_route(best)

func _route_to(target_id: Vector2i) -> PackedVector2Array:
	var start_id: Vector2i = _world_to_cell(player.global_position)
	if player.is_moving():
		# Finish the current step, then turn; restarting from this cell's center would step back.
		start_id = _world_to_cell(player.current_waypoint())
	if navigation.is_point_solid(start_id):
		start_id = _nearest_walkable_cell(start_id)
	if start_id.x < 0:
		return PackedVector2Array()
	if navigation.is_point_solid(target_id):
		target_id = _nearest_walkable_cell(target_id, start_id)
	if target_id.x < 0:
		return PackedVector2Array()
	var path := navigation.get_point_path(start_id, target_id)
	if player.is_moving() and path.size() > 1 and path[1].is_equal_approx(player.previous_waypoint()):
		# The destination really is behind: turn around now instead of overshooting first.
		path = path.slice(1)
	return path

func _follow_route(path: PackedVector2Array) -> void:
	if path.is_empty():
		return
	_set_active_route(path)
	player.set_move_path(path)

func _set_active_route(path: PackedVector2Array) -> void:
	active_route = path
	var route_preview := get_node_or_null("Navigation/PathPreview")
	if route_preview != null and route_preview.has_method("set_path"):
		route_preview.call("set_path", path)
	queue_redraw()

func _nearest_walkable_cell(origin: Vector2i, reachable_from: Vector2i = Vector2i(-1, -1)) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_distance := INF
	for y in range(maxi(0, origin.y - 8), mini(navigation.region.size.y, origin.y + 9)):
		for x in range(maxi(0, origin.x - 8), mini(navigation.region.size.x, origin.x + 9)):
			var candidate := Vector2i(x, y)
			if navigation.is_point_solid(candidate):
				continue
			if reachable_from.x >= 0 and navigation.get_id_path(reachable_from, candidate).is_empty():
				continue
			var distance := _cell_to_world(candidate).distance_squared_to(_cell_to_world(origin))
			if distance < best_distance:
				best_distance = distance
				best = candidate
	return best

func _create_world_collisions() -> void:
	_add_outer_boundaries()
	_add_wall(Rect2(250, 160, 260, 150))
	_add_wall(Rect2(800, 150, 330, 190))
	_add_wall(Rect2(300, 760, 390, 170))
	_add_wall(Rect2(1110, 820, 350, 180))

func _add_outer_boundaries() -> void:
	_add_wall(Rect2(-32, -32, world_size.x + 64.0, 32))
	_add_wall(Rect2(-32, world_size.y, world_size.x + 64.0, 32))
	_add_wall(Rect2(-32, 0, 32, world_size.y))
	_add_wall(Rect2(world_size.x, 0, 32, world_size.y))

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
	var collision_parent := get_node_or_null("CollisionLayer")
	if collision_parent == null:
		add_child(body)
	else:
		collision_parent.add_child(body)
	walls.append(body)
	var blocked := rect.grow(14.0)
	var region := navigation.region
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			var cell_id := Vector2i(x, y)
			if blocked.has_point(_cell_to_world(cell_id)):
				navigation.set_point_solid(cell_id, true)

func _npc_data() -> Array:
	return NPC_DATA

func _create_npcs() -> void:
	for data in _npc_data():
		var npc := Node2D.new()
		npc.name = str(data.get("id", "NPC"))
		npc.position = data["position"]
		npc.set_meta("npc_id", str(data.get("id", "npc")))
		npc.set_meta("npc_role", str(data.get("role", "quest")))
		npc.set_meta("npc_name", data["name"])
		npc.set_meta("dialogue", data["dialogue"])
		var npc_parent := actors_root.get_node_or_null("NPCs")
		if npc_parent == null:
			npc_parent = actors_root
		npc_parent.add_child(npc)
		if data.has("sprite"):
			var visual := Sprite2D.new()
			visual.texture = load(data["sprite"])
			# Feet sit on the last row of the 64 px frame, on the same ground line as the player.
			visual.offset = Vector2(0, -18)
			visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			npc.add_child(visual)
		npcs.append({
			"node": npc,
			"id": str(data.get("id", "npc")),
			"role": str(data.get("role", "quest")),
			"name": data["name"],
			"dialogue": data["dialogue"]
		})

func _interact_with_npc(item: Dictionary) -> void:
	_pending_npc = {}
	npc_interaction_requested.emit(str(item.get("id", "npc")), str(item.get("role", "quest")))
	hud.show_dialogue(str(item["name"]), str(item["dialogue"]))

func _nearest_npc() -> Dictionary:
	var best: Dictionary = {}
	var best_distance := INTERACT_DISTANCE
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
		_interact_with_npc(nearby)
	elif exit_rect.has_point(player.position):
		hud.show_dialogue("星河村", "通往星河平原的道路尚未開放。下一個版本將接上村外地圖與戰鬥入口。")

func _process(_delta: float) -> void:
	if not _pending_npc.is_empty() and not player.is_moving():
		var arrived := _pending_npc
		_pending_npc = {}
		if player.global_position.distance_to(arrived["node"].global_position) < INTERACT_DISTANCE:
			_interact_with_npc(arrived)
	var nearby := _nearest_npc()
	if not nearby.is_empty():
		hud.set_prompt("點擊此處與 %s 交談" % nearby["name"])
	elif exit_rect.has_point(player.position):
		hud.set_prompt("點擊此處查看星河村東側道路")
	else:
		hud.set_prompt("")
	if player.is_moving():
		queue_redraw()
	elif not active_route.is_empty():
		_set_active_route(PackedVector2Array())

func _draw() -> void:
	# Base terrain
	draw_rect(Rect2(Vector2.ZERO, world_size), Color("#365747"))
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
	draw_rect(exit_rect, Color(0.48, 0.78, 0.91, 0.12), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(1660, 505), "前往星河平原", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#f2f6e9"))
	# NPCs
	for item in npcs:
		_draw_npc(item["node"].position, item["name"])
	if not active_route.is_empty():
		var target := active_route[active_route.size() - 1]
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
