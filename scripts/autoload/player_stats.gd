# player_stats
# 角色状态记录
extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# 向天数更新系统提交玩家状态优先级
	GameClock.register_day_handler(_refill_mana, 90)


func _refill_mana(_day: int):
	print("玩家魔力已经恢复")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
