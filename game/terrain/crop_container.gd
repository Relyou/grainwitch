extends Node

const CROP: PackedScene = preload("uid://di103c2qrp32y")
@onready var terrain_manager: Node = $"../TerrainManager"
static var _noise: FastNoiseLite
var _t: float = 0.0

# 种子数据，仅供测试，测完删掉
const ICE_WHEAT_SEED = preload("uid://x0wyhd5lrdxr")

# 作物网格数组
var crop_array: Array[Array]

func _ready() -> void :
	add_to_group(&"crop_container")
	GameClock.register_day_handler(on_day_update, 15)
	plant()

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


func plant() -> void:
	
	for i in range(1, 40):
		for j in range(1, 20):
			var crop_scene = CROP.instantiate()
			crop_scene.setup(FarmManager.cell_to_world(Vector2i(i, j)), ICE_WHEAT_SEED.plant_crop)
			add_child(crop_scene)

# 更新子节点，即所有作物
func on_day_update(_day) -> void:
	for node in get_children():
		node.on_day_update(_day)
