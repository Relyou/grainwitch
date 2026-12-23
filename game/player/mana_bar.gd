# mana_bar.gd
# 只负责魔力条的增删改，不影响真实数值
extends ProgressBar

## 只读读取魔力值
var mana: int:
	get:
		return PlayerStats.mana

# 只读读取魔力最大值
var mana_max: int:
	get:
		return PlayerStats.mana_max

func _ready() -> void:
	PlayerStats.mana_changed.connect(_on_mana_changed)
	# 设置初始值
	_on_mana_changed(mana, mana_max)

## 更新魔力条显示
func _on_mana_changed(cur: int, max_v: int) -> void:
	max_value = max_v
	value = cur
	size.y = mana_max * 3
