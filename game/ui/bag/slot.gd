# slot.gd
# ==========
# 和 slot_view 区别：
# Slot是资源节点，用于存储某件物品及其数量
# slot_view 是显示节点，控制背包里对应格子显示的物品图片以及个数
# 真实库存以 slot 为准
# ==========

class_name Slot
extends Resource

@export var item: ItemData = null # 表示格子里物品的种类
@export var count: int = 0 # 表示格子里物品的数量
