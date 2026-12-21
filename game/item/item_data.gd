# item_data.gd

class_name ItemData
extends Resource

@export_group("通用组：所有物品一定要有")
@export var id: int # 物品唯一编号
@export var name: String # 物品命名
@export var texture: Texture2D # 物品图标
@export var max_stack: int = 64 # 物品最大堆叠数
@export var description: String = "" # 物品描述

@export_group("种子组")
@export var plant_crop: CropData = null ## 物品为种子时对应的作物数据，非种子为 null
@export var allowed_terrain: Array = TerrainTypes.ALL   ## 允许种植的地块类型
