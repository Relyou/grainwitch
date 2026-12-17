extends CharacterBody2D

# ====== 供子节点使用变量传递区 ======
#说明： 缓存 vs 延迟读取
# 每帧调用的开销大的使用缓存，采用 hub 模式：场景传输给本节点后分发给子节点，在 _enter_tree 中缓存
# 少量读取的采用延迟读取 ，使用时读取

@export var terrain: Node  # 角色所在场景的 terrain_manager :采用延迟读取

# ================================

func _ready() -> void:
	# 检测节点获取
	if not terrain:
		push_warning("player 未获取到 terrain 节点")
		
	# 加入输入组，方便之后屏蔽
	add_to_group(&"player_input")
	

func _process(_delta: float) -> void:
	PlayerStats.player_pos = global_position
	z_index = position.y
