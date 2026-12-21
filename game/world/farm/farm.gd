# farm.gd
extends Node

# ====== 子节点管理 ======
@onready var player: Node2D = get_node("player")
@onready var plant_preview: Node2D = $PlantPreview

# =======================

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if player:
		player.terrain = get_node("TerrainManager")
	else:
		push_warning("未获取到 player 节点")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	if Input.is_action_just_pressed("test1"):
		plant_preview.appear()
	if Input.is_action_just_pressed("test2"):
		plant_preview.disappear()
