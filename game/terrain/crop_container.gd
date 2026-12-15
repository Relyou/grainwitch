extends Node

const CROP: PackedScene = preload("uid://di103c2qrp32y")
@onready var terrain_manager: Node = $"../TerrainManager"

func _ready() -> void :
	GameClock.register_day_handler(on_day_update, 15)
	plant()

func plant() -> void:
	
	for i in range(6, 10):
		for j in range(3, 6):
			var crop_scene = CROP.instantiate()
			crop_scene.setup(terrain_manager.cell_to_world(Vector2i(i, j)))
			add_child(crop_scene)

# 更新子节点，即所有作物
func on_day_update(_day) -> void:
	for node in get_children():
		node.on_day_update(_day)
