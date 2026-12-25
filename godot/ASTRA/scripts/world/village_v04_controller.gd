extends "res://scripts/world/village_controller.gd"

const NPC_SPRITE := "res://assets/characters/npcs/village_64/%s_idle_front_64x64_v01.png"
const QUEST_PATH := "res://data/quests/star_river_intro.json"
const QuestTracker := preload("res://scripts/systems/quest_tracker.gd")

var quests := QuestTracker.new()
var quest_marker: Node2D

func _configure_world() -> void:
	world_size = Vector2(2048, 1280)
	exit_rect = Rect2(1984, 576, 64, 128)

func _ready() -> void:
	super._ready()
	var camera := player.get_node("Camera2D") as Camera2D
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(world_size.x)
	camera.limit_bottom = int(world_size.y)
	camera.limit_enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.zoom = Vector2(1.08, 1.08)
	quest_marker = _build_quest_marker()
	quests.changed.connect(_refresh_quest_ui)
	quests.notice_requested.connect(hud.show_notice)
	hud.dialogue_finished.connect(quests.finish_talk)
	hud.quest_pressed.connect(_travel_to_quest_target)
	quests.load_quest(QUEST_PATH)

func _interact_with_npc(item: Dictionary) -> void:
	var npc_id := str(item["id"])
	var lines := quests.lines_for(npc_id)
	if lines.is_empty():
		lines = [item["dialogue"]]
	_pending_npc = {}
	player.facing = player.global_position.direction_to(item["node"].global_position)
	npc_interaction_requested.emit(npc_id, str(item["role"]))
	hud.show_dialogue_lines(str(item["name"]), lines, npc_id)

func _refresh_quest_ui() -> void:
	hud.set_star_coins(quests.star_coins)
	hud.set_quest(
		quests.title(),
		"已完成" if quests.is_completed() else quests.objective(),
		not _quest_target().is_empty()
	)
	if quest_marker.get_parent() != null:
		quest_marker.get_parent().remove_child(quest_marker)
	var target := _quest_target()
	if not target.is_empty():
		target["node"].add_child(quest_marker)

func _quest_target() -> Dictionary:
	for item in npcs:
		if item["id"] == quests.target_npc():
			return item
	return {}

func _travel_to_quest_target() -> void:
	var target := _quest_target()
	if not target.is_empty():
		_approach_npc(target)

func _process(delta: float) -> void:
	super._process(delta)
	var target := _quest_target()
	if target.is_empty():
		hud.hide_quest_arrow()
	else:
		var npc: Node2D = target["node"]
		hud.point_to_quest_target(npc.get_global_transform_with_canvas().origin)

func _build_quest_marker() -> Node2D:
	# Drawn as shapes because the bundled font is only loaded by the HUD.
	var marker := Node2D.new()
	marker.name = "QuestMarker"
	marker.position = Vector2(0, -70)
	for part in [
		[Color("#111a30"), [Vector2(0, -15), Vector2(13, 0), Vector2(0, 15), Vector2(-13, 0)]],
		[Color("#ffe08a"), [Vector2(0, -12), Vector2(10, 0), Vector2(0, 12), Vector2(-10, 0)]],
		[Color("#111a30"), [Vector2(-2, -7), Vector2(2, -7), Vector2(1, 2), Vector2(-1, 2)]],
		[Color("#111a30"), [Vector2(-1.5, 4), Vector2(1.5, 4), Vector2(1.5, 7), Vector2(-1.5, 7)]]
	]:
		var shape := Polygon2D.new()
		shape.color = part[0]
		shape.polygon = PackedVector2Array(part[1])
		marker.add_child(shape)
	return marker

func _exit_tree() -> void:
	if quest_marker != null and quest_marker.get_parent() == null:
		quest_marker.free()

func _create_world_collisions() -> void:
	# The east boundary is intentionally open at the forest gate.
	_add_wall(Rect2(-32, -32, world_size.x + 64.0, 32))
	_add_wall(Rect2(-32, world_size.y, world_size.x + 64.0, 32))
	_add_wall(Rect2(-32, 0, 32, world_size.y))
	_add_wall(Rect2(world_size.x, 0, 32, 560))
	_add_wall(Rect2(world_size.x, 704, 32, world_size.y - 704.0))
	# The northern eight tile rows are a distant mountain skyline, not walkable ground.
	_add_wall(Rect2(0, 0, world_size.x, 256))

	# Player home, three shops, and material shop.
	_add_building_collision(Rect2(96, 256, 320, 224), 64.0)
	_add_building_collision(Rect2(1344, 128, 256, 224), 64.0)
	_add_building_collision(Rect2(1664, 128, 256, 224), 64.0)
	_add_building_collision(Rect2(1344, 384, 256, 160), 64.0)

	# Player residence courtyard trees and stone lantern bases.
	_add_wall(Rect2(80, 544, 32, 32))
	_add_wall(Rect2(400, 544, 32, 32))
	_add_wall(Rect2(144, 480, 32, 32))
	_add_wall(Rect2(336, 480, 32, 32))

	# Pond water on both sides of the wooden bridge. The stone road across its north end stays open.
	_add_wall(Rect2(384, 992, 96, 128))
	_add_wall(Rect2(512, 992, 128, 128))

	# Trees, jars, lanterns and other props block exactly the cell they are painted on.
	var decorations := get_node("DecorationLayer") as TileMapLayer
	for cell_id in decorations.get_used_cells():
		if not navigation.is_point_solid(cell_id):
			_add_wall(Rect2(Vector2(cell_id) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE)))

func _add_building_collision(rect: Rect2, _doorway_width: float) -> void:
	# Buildings are landmarks in this phase; visible doors are not entrances.
	_add_wall(rect)

func _npc_data() -> Array:
	return [
		{
			"id": "quest_elder", "role": "quest", "name": "星河長老",
			"position": Vector2(928, 560), "sprite": NPC_SPRITE % "quest_elder",
			"dialogue": "星象正沿著古老的軌跡移動。先在村裡熟悉環境，再決定下一步吧。"
		},
		{
			"id": "village_guard", "role": "quest", "name": "巡守・青岑",
			"position": Vector2(1088, 672), "sprite": NPC_SPRITE % "village_guard",
			"dialogue": "東側石道通往星林。村外入口已標記，森林探索會在後續版本開放。"
		},
		{
			"id": "weapon_shop", "role": "shop_weapon", "name": "兵器舖・鐵禾",
			"position": Vector2(1472, 368), "sprite": NPC_SPRITE % "weapon_shop",
			"dialogue": "兵器舖介面預留完成，商品與購買流程將在裝備系統階段加入。"
		},
		{
			"id": "armor_shop", "role": "shop_armor", "name": "衣甲舖・青鈴",
			"position": Vector2(1792, 384), "sprite": NPC_SPRITE % "armor_shop",
			"dialogue": "衣甲舖介面預留完成，裝備內容將在後續系統階段加入。"
		},
		{
			"id": "material_shop", "role": "shop_materials", "name": "山貨舖・禾田",
			"position": Vector2(1472, 576), "sprite": NPC_SPRITE % "material_shop",
			"dialogue": "材料舖介面預留完成，採集與材料交易尚未開放。"
		},
		{
			"id": "gardener", "role": "life", "name": "花匠・小滿",
			"position": Vector2(256, 1056), "sprite": NPC_SPRITE % "gardener",
			"dialogue": "庭院裡的花苗正在長大。這裡會預留給生活與寵物活動。"
		},
		{
			"id": "pet_keeper", "role": "pet", "name": "照料人・阿絮",
			"position": Vector2(672, 1104), "sprite": NPC_SPRITE % "pet_keeper",
			"dialogue": "寵物活動區已經留好位置，夥伴系統會在後續版本接上。"
		}
	]

func _draw() -> void:
	# The v0.4 map is authored with independent TileMapLayer assets.
	# Do not draw placeholder terrain over the tile layers.
	pass
