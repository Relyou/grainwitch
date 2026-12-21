extends Node

const CROP_SCENE: PackedScene = preload("uid://di103c2qrp32y")
@onready var terrain_manager: Node = $"../TerrainManager"
static var _noise: FastNoiseLite
var _t: float = 0.0


# 作物网格数组
var crop_array: Dictionary[Vector2i, CropData]

func _ready() -> void :
	add_to_group(&"crop_container")
	GameClock.register_day_handler(on_day_update, 15)

func _process(delta: float) -> void:
	_t += delta
	crop_update()

func crop_update() -> void:
	for crop in get_children():
		crop._on_wind_update(value_at(crop.cell_pos, _t))

# 产生风吹拂噪声
static func _ensure_noise() -> void:
	if _noise != null:
		return
	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 0.25
	_noise.fractal_octaves = 2

# 获取风噪声在对应位置的值
static func value_at(cell: Vector2i, t: float) -> int:
	_ensure_noise()
	var p := Vector2(cell)

	# ① 主波：斜向传播的大浪
	var w := sin(p.x * 0.25 + p.y * 0.12 + t * 1.8)

	# ② 阵风包络：让整片时强时弱
	w *= 0.7 + 0.3 * sin(p.x * 0.07 + p.y * 0.05 + t * 0.35)

	# ③ 空间噪声：打破正弦的规律感，但往"漂移"
	w += _noise.get_noise_2d(p.x + t * 1.2, p.y) * 0.45

	return clampi(roundi(w * 2.0), -2, 2)

# 种植函数，输入global坐标和作物数据
func plant(_global_pos: Vector2, _crop_data: CropData) -> void:
	# 种植前已经确保了目标位置无作物，这里二次确认
	var _cell: Vector2i = FarmManager.world_to_cell(_global_pos)
	if crop_array.keys().find(_cell) >= 0:
		return
	
	# 更新作物表
	crop_array[_cell] = _crop_data
	
	# 种植挂载
	var crop_scene = CROP_SCENE.instantiate()
	crop_scene.setup(_global_pos, _crop_data)
	add_child(crop_scene)

# 去除作物函数，输入global坐标
func erase_plant(_global_pos: Vector2):
	var _cell = FarmManager.world_to_cell(_global_pos)
	crop_array.erase(_cell)

# 更新子节点，即所有作物
func on_day_update(_day) -> void:
	for node in get_children():
		node.on_day_update(_day)
