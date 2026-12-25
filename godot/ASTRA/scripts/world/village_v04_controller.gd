extends "res://scripts/world/village_controller.gd"

const CHARACTER_ATLAS := "res://assets/characters/npcs/village_characters_temporary.png"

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

	# Pond banks leave one tile-wide stone bridge passage.
	_add_wall(Rect2(384, 928, 96, 192))
	_add_wall(Rect2(512, 928, 128, 192))

	# Tree trunks and garden boulders.
	for rect in [
		Rect2(128, 864, 32, 32), Rect2(192, 800, 32, 32),
		Rect2(608, 832, 32, 32), Rect2(704, 960, 32, 32),
		Rect2(736, 1056, 32, 32), Rect2(832, 1056, 32, 32),
		Rect2(1056, 864, 32, 32), Rect2(1088, 928, 32, 32),
		Rect2(1792, 960, 32, 32), Rect2(1856, 1024, 32, 32)
	]:
		_add_wall(rect)

func _add_building_collision(rect: Rect2, _doorway_width: float) -> void:
	# Buildings are landmarks in this phase; visible doors are not entrances.
	_add_wall(rect)

func _npc_data() -> Array:
	return [
		{
			"id": "quest_elder", "role": "quest", "name": "星河長老",
			"position": Vector2(928, 560), "sprite_cell": Vector2i(1, 0),
			"dialogue": "星象正沿著古老的軌跡移動。先在村裡熟悉環境，再決定下一步吧。"
		},
		{
			"id": "village_guard", "role": "quest", "name": "巡守・青岑",
			"position": Vector2(1088, 672), "sprite_cell": Vector2i(2, 0),
			"dialogue": "東側石道通往星林。村外入口已標記，森林探索會在後續版本開放。"
		},
		{
			"id": "weapon_shop", "role": "shop_weapon", "name": "兵器舖・鐵禾",
			"position": Vector2(1472, 384), "sprite_cell": Vector2i(3, 0),
			"dialogue": "兵器舖介面預留完成，商品與購買流程將在裝備系統階段加入。"
		},
		{
			"id": "armor_shop", "role": "shop_armor", "name": "衣甲舖・青鈴",
			"position": Vector2(1792, 384), "sprite_cell": Vector2i(4, 0),
			"dialogue": "衣甲舖介面預留完成，裝備內容將在後續系統階段加入。"
		},
		{
			"id": "material_shop", "role": "shop_materials", "name": "山貨舖・禾田",
			"position": Vector2(1472, 576), "sprite_cell": Vector2i(5, 0),
			"dialogue": "材料舖介面預留完成，採集與材料交易尚未開放。"
		},
		{
			"id": "gardener", "role": "life", "name": "花匠・小滿",
			"position": Vector2(256, 1056), "sprite_cell": Vector2i(6, 0),
			"dialogue": "庭院裡的花苗正在長大。這裡會預留給生活與寵物活動。"
		},
		{
			"id": "pet_keeper", "role": "pet", "name": "照料人・阿絮",
			"position": Vector2(672, 1104), "sprite_cell": Vector2i(7, 0),
			"dialogue": "寵物活動區已經留好位置，夥伴系統會在後續版本接上。"
		}
	]

func _draw() -> void:
	# The v0.4 map is authored with independent TileMapLayer assets.
	# Do not draw placeholder terrain over the tile layers.
	pass
