# slot_view.gd
# ==========
# 和 slot_view 区别：
# Slot是资源节点，用于存储某件物品及其数量
# slot_view 是显示节点，控制背包里对应格子显示的物品图片以及个数
# 真实库存以 slot 为准
# ==========

class_name SlotView
extends Control

const debug: bool = true

@onready var item_texture: TextureRect = $ItemTexture
@onready var amount_label: Label = $AmountLabel

func _ready() -> void:
	assert(item_texture != null, "slot_view: 缺少 ItemTexture 子节点")
	assert(amount_label != null, "slot_view: 缺少 AmountLabel 子节点")

# ====== 状态类 ======
# 更新图像显示
func show_slot(_slot: Slot) -> void:
	if _slot == null or _slot.item == null:
		if debug:
			print("slot_view: 插槽为空或物品为空")
		visible = false
		return
	visible = true
	item_texture.texture = _slot.item.texture
	amount_label.visible = _slot.count > 1
	amount_label.text = str(_slot.count) if _slot.count > 1 else ""

# 去除图像显示
func clear() -> void:
	visible = false
	return 
# ===================
