# spell_upgrade_condition.gd
class_name SpellUpgradeCondition
extends Resource

# 瞬时条件，此刻条件成立吗
func is_met() -> void:
	pass

# 需要持续的时间
func require_time(count_time: float) -> void:
	print(count_time)
	pass
