# farm_manager.gd
# 管理地块数据 + 作物生长 + 分发给各地图
extends Node

# 当前天气元素：restore 土 , "water" 水 , fire: 火
var _weather_element: String = "restore"

# 场景表：id -> 该场景的日结算回调（签名：func(element: String) -> void）
var _grids: Dictionary[StringName, Callable] = {}
# 地块表
var terrain_array: Dictionary[Vector2i, String] = {}


func _ready() -> void:
	# 10 = 世界模拟层
	GameClock.register_day_handler(grid_advanced_day, 10)

# ====== 地块工具类 ======
var _grid_layer: TileMapLayer = null ## 参考地块，用于计算坐标
@export var LUBOUNDARY: Vector2i = Vector2i(0, 0)   ## 地块左上边界
@export var RDBOUNDARY: Vector2i = Vector2i(100, 100) ## 地块右下边界
const DEFAULT_TERRAIN := "wasteland"     ## 荒地：绝大多数格子的默认值

func register_grid_layer(layer: TileMapLayer) -> void:
	_grid_layer = layer

## 世界坐标 → 格子坐标
func world_to_cell(world_pos: Vector2) -> Vector2i:
	if _grid_layer == null:
		push_error("FarmManager: 尚未注册地形图层")
		return Vector2i.ZERO
	return _grid_layer.local_to_map(_grid_layer.to_local(world_pos))

		
## 格子坐标 → 世界坐标（格子中心）
func cell_to_world(cell: Vector2i) -> Vector2:
	if _grid_layer == null:
		push_error("FarmManager: 尚未注册地形图层")
		return Vector2.ZERO
	return _grid_layer.to_global(_grid_layer.map_to_local(cell))

## 判断坐标在区域内
func in_bounds(coords: Vector2i) -> bool:
	if LUBOUNDARY.x <= coords.x && coords.x <= RDBOUNDARY.x \
		&& LUBOUNDARY.y <= coords.y && coords.y <= RDBOUNDARY.y :
		return true
	return false

## 从坐标获取地块
func get_terrain(coords: Vector2i) -> String:
	if not in_bounds(coords):
		push_warning("当前查询地址超出范围！！！")
		return terrain_array.get(coords, DEFAULT_TERRAIN)
		
	var terrain_type = terrain_array.get(coords, DEFAULT_TERRAIN)
	# print("已成功获取坐标", coords, "处的地块类型为：", terrain_type)
	return terrain_type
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
