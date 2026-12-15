# item_data.gd
extends Resource

class_name ItemData

@export var id: int # 物品唯一编号
@export var name: String # 物品命名
@export var texture: Texture2D # 物品图标
@export var max_stack: int = 64 # 物品最大堆叠数
@export var description: String = "" # 物品描述
