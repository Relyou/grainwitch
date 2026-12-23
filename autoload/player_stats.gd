# player_stats
# 角色状态记录
## 1：角色魔力以及更改
## 2：因子获取记录
extends Node

var debug: bool = false
# ====== 角色状态变量 ======
signal mana_changed(cur: int, max_value: int) ## 魔力值变化信号
var mana_max: int = 100
var mana: int =100
var player_pos :Vector2 = Vector2.ZERO
var is_spelling: bool = false ## 正在施法
var is_holding_staff: bool:
	get:
		if select_index == -1: return true
		return false
# ========================

# ====== 因子类变量 ======
const FACTOR_INVENTORY: FactorInventory = preload("uid://b45jtmiddv8ck") # 因子库
const FACTOR: PackedScene = preload("uid://23gmps5101mn") # 因子场景
var factor_count: Dictionary[String, int] = { # 角色持有因子计数
	"fire_factor": 2,
	"ice_factor": 5
} 
# ======================

# ====== 背包类 ======
var max_rows: int = 4 # 解锁的最大行数
var player_inventory: Inventory = preload("uid://b83638uqir3nv")
var select_index: int = 0 ## =-1 表示持有法杖，0~9 正常持有物品
var select_slot: Slot:
	get:
		if select_index < 0 or select_index >= player_inventory.slots.size():
			return null
		return player_inventory.slots[select_index]
# ===================


func _ready() -> void:
	# 向天数更新系统提交玩家状态优先级
	GameClock.register_day_handler(_refill_mana, 90)
	
func _process(_delta: float) -> void:
	pass

# ====== 角色魔力 ======
# 改变定量魔力，默认为正
func change_mana(num: int) -> void:
	# 若消耗空
	if mana + num < 0:
		dead_manager()
	# 到顶则截断
	mana = min(mana_max, mana + num)
	mana_changed.emit(mana, mana_max)

# 恢复魔力至满值
func _refill_mana(_day: int):
	mana = mana_max
	mana_changed.emit(mana, mana_max)
	
# 死亡函数（当前为空）
func dead_manager() -> void:
	print("你死啦！！！")
# =====================

# ====== 因子类 ======
# 产生因子：先真实增加因子数量，然后播放动画
func add_factor(factor_name: String, count: int, pos: Vector2) -> void:
	if debug:
		print("因子名称： ", factor_name, ", 数量: ", count)
	
	# 先加因子数量，放置切场景等打断动画加不上
	var cur_factor: FactorData = FACTOR_INVENTORY.ALL[factor_name]
	if debug:
		print(cur_factor.name)
	factor_count[factor_name] += count

	# 实际产生因子，播放因子产生动画,最多产生10个节点
	for i in range(min(count, 10)):
		var one_factor_scene = FACTOR.instantiate()
		one_factor_scene.setup(cur_factor, pos)
		get_tree().current_scene.add_child(one_factor_scene)
		
		if debug:
			print("player 里设置的坐标: ", one_factor_scene.global_position)
# ===================
