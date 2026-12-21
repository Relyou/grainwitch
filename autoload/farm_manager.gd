# farm_manager.gd
# 管理地块数据 + 作物生长 + 分发给各地图
extends Node

# 当前天气元素：restore 土 , "water" 水 , fire: 火
var _weather_element: String = "restore"

# 场景表：id -> 该场景的日结算回调（签名：func(element: String) -> void）
var _grids: Dictionary[StringName, Callable] = {}
# 地块表
var terrain_array: Dictionary[Vector2i, String] = {}
	
var terrain_width: int = 16

func _ready() -> void:
	# 10 = 世界模拟层
	GameClock.register_day_handler(grid_advanced_day, 10)

# ====== 地块工具类 ======
var _grid_layer: TileMapLayer = null

func register_grid_layer(layer: TileMapLayer) -> void:
	_grid_layer = layer

# 世界坐标 → 格子坐标
func world_to_cell(world_pos: Vector2) -> Vector2i:
	if _grid_layer == null:
		push_error("FarmManager: 尚未注册地形图层")
		return Vector2i.ZERO
	return _grid_layer.local_to_map(_grid_layer.to_local(world_pos))

		
# 格子坐标 → 世界坐标（格子中心）
func cell_to_world(cell: Vector2i) -> Vector2:
	if _grid_layer == null:
		push_error("FarmManager: 尚未注册地形图层")
		return Vector2.ZERO
	return _grid_layer.to_global(_grid_layer.map_to_local(cell))
# ===================
# ====== 场景管理 ======
# 场景注册
func register_grid(grid:StringName, fn:Callable) -> void:
	_grids[grid] = fn

# 场景注销
func unregister_grid(grid: StringName, fn: Callable) -> void:
	if _grids.get(grid) == fn:
		_grids.erase(grid)
		
# 场景遍历
func grid_advanced_day(day: int):
	print("正在进行第", day, "天的场景更新")
	for key in _grids.keys():
		var fn:Callable = _grids[key]
		if fn.is_valid():
			# 要将天气传下去
			fn.call(day, _weather_element)
	print("第", day, "天的场景更新完成")
# ======================

## 换天气
func set_weather(element: String) -> void:
	_weather_element = element
