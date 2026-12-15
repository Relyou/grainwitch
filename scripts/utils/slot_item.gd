class_name SlotItem
extends Control


@onready var item_texture: TextureRect = $ItemTexture
@onready var amount_label: Label = $AmountLabel

# 库存格子数据，包括：item: ItemData 和 count: int
var slot: Slot

# 物品更新函数
func slot_item_update():
	if !slot or !slot.item: # 没有格子或者格子物品不存在，直接返回
		return
	
	# 有物品时显示纹理
	item_texture.visible = true
	item_texture.texture = slot.item.texture
	
	if slot.count > 1:   # 数量大于 1 时可见
		amount_label.visible = true
		amount_label.text = str(slot.count)
	else:
		amount_label.visible = false
		
