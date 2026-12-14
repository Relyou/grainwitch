# crop.gd
## 作物管理脚本
extends Node

@export var crop_data: CropData = preload("uid://b8r1yutbjai4")
@onready var sprite: Sprite2D = $Sprite

# ====== 作物状态 ======
var growth_day: int = 0        # 生长天数
var cur_growth_stage: int = 0  # 当前生长阶段
var growth_stage: int:         # 当前生长阶段
	get:
		return _get_growth_stage()
# =====================



func _ready() -> void:
	# sprite 相关
	sprite.texture = crop_data.texture
	sprite.hframes = crop_data.max_growth_stage
	sprite.frame = 0

	GameClock.register_day_handler(on_day_update, 15)
	
func _process(_delta: float) -> void:
	pass

# 获取当前生长阶段
func _get_growth_stage() -> int:
	while(cur_growth_stage + 1 < crop_data.max_growth_stage and growth_day >= crop_data.growth_stage_num[cur_growth_stage + 1]):
		cur_growth_stage += 1
	return cur_growth_stage

# 初始化设置: 
func setup():
	growth_day = 0

# 日期更新
func on_day_update(_day: int) -> void:
	# 先判断作物能否正常生长，(这里先当作一定成功，之后改）
	growth_day += 1
	# 然后更新sprite
	sprite.frame = growth_stage
