# terrain_manager
# 通用地块管理脚本
## 需要注意的是以下地块必须挂载在当前脚本之下
extends Node

# 地块种类表
var terrain_type_array: Dictionary[String,TileMapDual] 
# 地块 tilemap 引用
@onready var waste_land: TileMapDual = $WasteLand # 荒地
@onready var grass_land: TileMapDual = $GrassLand # 草甸
@onready var lava_1: TileMapDual = $Lava1
@onready var lava_2: TileMapDual = $Lava2
@onready var lava_3: TileMapDual = $Lava3
@onready var topsoil_1: TileMapDual = $Topsoil1
@onready var topsoil_2: TileMapDual = $Topsoil2


# ====== 私有变量 ======
# 地块表
var _terrain_array: Dictionary[Vector2i, String] = {}


@export var map_id: StringName                      # 地图 id，注册用
@export var LUBOUNDARY: Vector2i = Vector2i(0, 0)   # 地块左上边界
@export var RDBOUNDARY: Vector2i = Vector2i(100, 100) # 地块右下边界


# ====== 常量 ======
const DEBUG_TERRAIN := false          # DEBUG模式开关
const DEFAULT_TERRAIN := "wasteland"     # 荒地：绝大多数格子的默认值
const NEIGHBORS_8 := [
	Vector2i(-1,-1), Vector2i(0,-1), Vector2i(1,-1),
	Vector2i(-1, 0),                 Vector2i(1, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]
## 地块更新常量
const BASE_PROB := 0.10        # 边缘格每日基础变化概率
const EDGE_PLUS_PROB := 0.05    # 边缘格子周围非同类增加变化概率
const INTERIOR_PROB := 0.002   # 内部格极小概率（防止整片永不变化）
# =================


func _ready() -> void:
	# @onready 要在ready前才初始化完成，所以赋值必须在ready
	
	terrain_type_array = {
		TerrainTypes.WASTELAND: waste_land, 
		TerrainTypes.GRASSLAND: grass_land,
		TerrainTypes.LAVA_1: lava_1,
		TerrainTypes.LAVA_2: lava_2,
		TerrainTypes.LAVA_3: lava_3,
		TerrainTypes.TOPSOIL_1: topsoil_1,
		TerrainTypes.TOPSOIL_2: topsoil_2
	}
	# 根据预设的获取terrain_type_array
	build_terrain_array()
	
	# 注册区域
	FarmManager.register_grid(map_id, _on_day_advanced)
	
	# 退出绑定
	tree_exiting.connect(_unregister)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
# 根据预设的获取terrain_array
func build_terrain_array() -> void:
	_terrain_array.clear()
	for terrain_id in terrain_type_array:
		var layer: TileMapDual = terrain_type_array[terrain_id]
		for cell: Vector2i in layer.get_used_cells():
			if _terrain_array.has(cell):
				push_warning("格子 %s 同时存在于地形 %d 和 %d" % [
					cell, _terrain_array[cell], terrain_id])
			_terrain_array[cell] = terrain_id
	print("初始化完成，共 %d 格" % _terrain_array.size())


# ====== 工具函数 =======
func _unregister() -> void:
	FarmManager.unregister_grid("farm", _on_day_advanced)

# 判断坐标在区域内
func in_bounds(coords: Vector2i) -> bool:
	if LUBOUNDARY.x <= coords.x && coords.x <= RDBOUNDARY.x \
		&& LUBOUNDARY.y <= coords.y && coords.y <= RDBOUNDARY.y :
		return true
	return false

# 遍历所有地块
func all_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(LUBOUNDARY.y, RDBOUNDARY.y + 1):
		for x in range(LUBOUNDARY.x, RDBOUNDARY.x + 1):
			out.append(Vector2i(x, y))
	return out

# 世界坐标 → 格子坐标
#func world_to_cell(pos: Vector2) -> Vector2i:
#	return Vector2i(int(pos.x / 16), int(pos.y / 16))
func world_to_cell(world_pos: Vector2) -> Vector2i:
	var layer: TileMapDual = terrain_type_array.values()[0]
	return layer.local_to_map(layer.to_local(world_pos))
		
# 格子坐标 → 世界坐标（格子中心）
func cell_to_world(cell: Vector2i) -> Vector2:
	var layer: TileMapDual = terrain_type_array.values()[0]
	return layer.to_global(layer.map_to_local(cell))
# ======================

# ====== 地块相关逻辑 ======
# 从坐标获取地块
func get_terrain(coords: Vector2i) -> String:
	if not in_bounds(coords):
		push_warning("当前查询地址超出范围！！！")
		return _terrain_array.get(coords, DEFAULT_TERRAIN)
		
	var terrain_type = _terrain_array.get(coords, DEFAULT_TERRAIN)
	# print("已成功获取坐标", coords, "处的地块类型为：", terrain_type)
	return terrain_type
	
# 根据坐标设置地块
func set_terrain(coords:Vector2i, type: String = 'wasteland') -> void:
	# 1.先判断是否能设置
	## 判断区域合适
	if not in_bounds(coords):
		return
	
	# 2.判断没变化就跳过
	var old :String = get_terrain(coords)
	if old == type:
		return 

	# 3.修改,必须先去除原先地块
	## 去除原先地块美术
	if terrain_type_array.has(old):
		terrain_type_array[old].erase_cell(coords)
		
	# 4.更新字典
	_terrain_array[coords] = type
	
	# 5.无该地块种类就跳过，注意fallback
	if terrain_type_array.has(type):
		terrain_type_array[type].draw_cell(coords, 1)
	## 将更新通知别人（待办）
	#terrain_changed.emit(coords, old, id)

# 对某一格施加魔法
func apply_magic(cell: Vector2i, element: String, level: int) -> void:
	if not in_bounds(cell):
		return
	var cur := get_terrain(cell)
	var nxt := TerrainTable.resolve(cur, element, level)
	if nxt != cur:
		set_terrain(cell, nxt)

# 范围施加魔法
func apply_magic_boundary(cell: Vector2i, effect_dic: Dictionary) -> void:
	for key in effect_dic.keys():
		var pos :Vector2i = cell + key
		apply_magic(pos, effect_dic[key][0], effect_dic[key][1])
# ====================




# ====== 地块更新逻辑 ======

# 数周围不同格子个数，只读，不能改
func _count_edge(coords: Vector2i, cur: String) -> int:
	var cnt :int = 0 
	for offset in NEIGHBORS_8:
		var corrds_offset: Vector2i = coords + offset
		if not in_bounds(corrds_offset):
			continue
		if get_terrain(corrds_offset) != cur:
			cnt += 1
	return cnt

# 日期更新逻辑
func _on_day_advanced(_day: int, weather_element: String) -> void:
	print("开始该场景的地块更新")
	
	# 先只读，最后统一修改
	var pending: Dictionary[Vector2i, String] = {} # 更新地块列表

	for coords in all_cells():
		# cur: 当前地块种类
		var cur: String = get_terrain(coords)
		if cur == TerrainTypes.EMPTY:
			continue
		var cnt_edge :int =_count_edge(coords, cur)
		### print("当前地块种类为：", cur, "位置在：", coords," ，周围有", cnt_edge,'个不同地块')
		# 地块更新逻辑
		## 概率更新地块
		var p :float = (BASE_PROB + cnt_edge * EDGE_PLUS_PROB) if cnt_edge > 0 else INTERIOR_PROB
		if randf() >= p:
			continue
		
		## 更新
		var nxt: String = TerrainTable.resolve(cur, weather_element, 1)
		### print("当前地块开始更新，由：",cur, "，更新为：", nxt)
		if nxt != cur:
			pending[coords] = nxt

	# 最后统一写入
	for coords in pending:
		set_terrain(coords, pending[coords])

# ========================
