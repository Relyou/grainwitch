# spell_ice_lance.gd -冰枪术
extends SpellBase

## ====== 父类变量 ======
#@onready var anim_player: AnimationPlayer = $AnimationPlayer # 动画播放器
#@onready var front: AnimatedSprite2D = $Front                # 前景
#@onready var back: AnimatedSprite2D = $Back                  # 后景

# ====== 传入变量 ======
#@export var spell_data: SpellData  # 传入的法术资源表
#var player_pos: Vector2            # 玩家位置
#var target_pos: Vector2            # 命中目标所在位置
#var spell_lv: int                  # 施法等级
# =====================

#var debug: bool = false
#var _t: float = 0                  # 时间

# 信号，法术影响范围（中心点 + 范围）
#signal finished(global_pos: Vector2, spell_dic: Dictionary)  # 法术结束信号
## ===================

# ====== 该法术另外用的参数 ======
@export var projectile_speed: float = 300
# =============================

func _on_ready():
	pass
	
func _on_process(_delta: float) -> void:
	var duration := (target_pos - player_pos).length() / projectile_speed
	if _t >= duration:
		global_position = target_pos          # ← 精确落在目标
		
		_spell_finish()
		
		return
		
	# 插值：位置永远由时间比例决定
	global_position = player_pos.lerp(target_pos, _t / duration)
	
	keep_direction()

# ====== 工具类 ======
func keep_direction() -> void:
	set_rotation((target_pos - player_pos).angle()) # 保持方向和
# ===================

# ====== 状态类 ======
func _spell_finish() -> void:
	finished.emit(target_pos, spell_data.aoe_area)
	
	# 产生因子
	for factor_name in spell_data.create_factor_lv1.keys():
		PlayerStats.add_factor(factor_name, spell_data.create_factor_lv1[factor_name], global_position)
	
	queue_free() 
# ===================
