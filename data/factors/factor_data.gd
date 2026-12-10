# factor_data.gd
class_name FactorData
extends Resource


@export var id: int                   # 因子唯一编号
@export var name: String              # 物品命名
@export var texture: Texture2D        # 因子图标
@export var max_stack: int = 9999     # 因子最大堆叠数
@export var description: String = ""  # 物品描述
