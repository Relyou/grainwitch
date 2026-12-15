extends Resource

class_name Inventory

# 库存数据更新信号
signal inventory_update

# 定义一个Slot类型的数组slots，默认空数组，也就是背包容器
@export var slots: Array[Slot]

func remove_slot(slot__: Slot):
	# 查找目标格子
	var index_ = slots.find(slot__)
	
	# 找不到目标格子直接返回
	if index_ < 0: return
	
	# 把数组中该格子替换成新的空slot
	slots[index_] = Slot.new()
	
	# 发送库存更新信号
	inventory_update.emit()
