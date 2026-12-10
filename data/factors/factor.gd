# factor.gd
extends Node2D

@onready var sprite: Sprite2D = $Sprite
@onready var trail: Line2D = $Trail
const TRAIL_MAX: int = 20 # 流光最多保留几个点

var cur_factor: FactorData = null
var max_speed: int = 2000
var debug: bool = false
var move_speed: Vector2 = Vector2.ZERO
var acceleration: float = 3000

func _ready() -> void:
	sprite.texture = cur_factor.texture
	
	# 设置流光
	_setup_trail()
	
	# 先随机向周围发射
	rand_shoot()
	# 在 process 中飞向角色


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# 运动逻辑
	if global_position.distance_to(PlayerStats.player_pos) < 20:
		queue_free()
		
	move_speed = move_speed.move_toward((PlayerStats.player_pos - global_position).normalized() * max_speed, acceleration * delta)
	global_position += move_speed * delta
	
	# 流光轨迹
	trail.add_point(global_position)
	while trail.get_point_count() > TRAIL_MAX:
		trail.remove_point(0)

func setup(t_cur_factor: FactorData, pos: Vector2):
	cur_factor = t_cur_factor
	
	global_position	= pos
	if debug:
		print("因子产生中心点为: ",global_position)

# 因子初始化，随机向周围发射
func rand_shoot() -> void:
	var random_angle = randf_range(0.0, TAU) 
	var direction = Vector2.from_angle(random_angle)
	var shoot_distance = randf_range(20, 40)
	var tween = create_tween()
	if debug:
		print("当前坐标：", global_position)
	tween.tween_property(self, "position", global_position + shoot_distance * direction, 0.1)
	
	# 再给一个随机初速度
	random_angle = randf_range(0.0, TAU) 
	direction = Vector2.from_angle(random_angle)
	move_speed = Vector2(direction.x * randf_range(50, 200), direction.y * randf_range(50, 200))

# 设置流光（之后改成自定义颜色）
func _setup_trail() -> void:
	# 渐变：尾巴透明 → 头部亮
	var g := Gradient.new()
	g.set_color(0, Color(1, 0, 0, 0.0))
	g.set_color(1, Color(1, 0, 0, 0.8))
	trail.gradient = g
	
	var curve = Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.3))
	trail.width_curve = curve
	
