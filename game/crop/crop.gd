# crop.gd
## 作物管理脚本
extends Node2D

const debug: bool = false

# ====== 作物状态 ======
@export var crop_data: CropData
@onready var sprite: Sprite2D = $Sprite
var cell_pos: Vector2i = Vector2i.ZERO # 地块坐标
var base_sprite: int = 2 # 当前阶段基础帧
var growth_day: int = 0        # 生长天数
var cur_growth_stage: int = 0  # 当前生长阶段
var growth_stage: int:         # 当前生长阶段
	get:
		return _get_growth_stage()
# =====================

# ====== 作物产出 ======
# 基础产出，由 crop_data 决定 
## 产出别的作物时
var harvest_item: ItemData
var harvest_count : int
# =====================

func _ready() -> void:
	assert(crop_data != null, "crop.gd: 没有作物数据")

	# 数据更新
	harvest_item = crop_data.harvest_item
	harvest_count = crop_data.harvest_count
	
	# sprite 相关
	sprite.texture = crop_data.texture
	sprite.hframes = crop_data.max_growth_stage
	sprite.vframes = 5
	base_sprite = 2
	sprite.frame = 2
	sprite.offset = crop_data.texture_offset
	_validate_frames()
	
	# 设置位置
	z_index = position.y

	
func _process(_delta: float) -> void:
	pass

# ====== 工具类 ======
# 获取当前生长阶段
func _get_growth_stage() -> int:
	while(cur_growth_stage + 1 < crop_data.max_growth_stage and growth_day >= crop_data.growth_stage_num[cur_growth_stage + 1]):
		cur_growth_stage += 1
	return cur_growth_stage

# 初始化设置: 给出坐标，作物种类
func setup(_global_pos: Vector2, _crop_data: CropData):
	cell_pos = FarmManager.world_to_cell(_global_pos)
	position = FarmManager.cell_to_world(cell_pos)

	crop_data = _crop_data
	growth_day = 0

# 贴图有效性检验
func _validate_frames() -> void:
	var tex := crop_data.texture
	if tex == null:
		push_error("作物缺少贴图")
		return
# ====================

# ====== 状态类 ======
# 日期更新
func on_day_update(_day: int) -> void:
	# 先判断作物能否正常生长，(这里先当作一定成功，之后改）
	growth_day += 1
	# 然后更新sprite
	if debug:
		print("当前作物生长阶段为： ", growth_stage)
	base_sprite = growth_stage * 5 + 2
	sprite.frame = base_sprite

# 状态更新
func _on_wind_update(wind_offset__: int) -> void:
	if wind_offset__ < -2 or wind_offset__ > 2:
		push_error("风强度出错")
		return
	sprite.frame = base_sprite + wind_offset__
# ====================

# ====== 产出 ======
# 判断是否成熟
func _is_mature() -> bool:
	return  growth_stage == crop_data.max_growth_stage - 1 

# 收获函数
func harvest() -> void:
	if not _is_mature():
		return
	# 生成一个 Slot 塞进背包
	var s := Slot.new()
	s.item = crop_data.harvest_item
	s.count = crop_data.harvest_count
	PlayerStats.player_inventory.add_slot(s)
	queue_free()
# ==================
