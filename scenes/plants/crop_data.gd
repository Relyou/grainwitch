# crop_data.gd
class_name CropData
extends Resource

@export_group("生长状态")
# 生长天数等运行时变量不应该放到资源中
@export var max_growth_stage: int = 5 # 总共生长阶段：
@export var growth_stage_num: Array[int] = [0, 1, 2, 3, 5] # 不同阶段最小天数

@export_group("显示")
@export var texture: Texture = preload("uid://dk5jqgggkenai")
