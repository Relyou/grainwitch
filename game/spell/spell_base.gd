# spell_base.gd —— 法术基类
class_name SpellBase
extends Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer # 动画播放器
@onready var front: AnimatedSprite2D = $Front                # 前景
@onready var back: AnimatedSprite2D = $Back                  # 后景

# ====== 传入变量 ======
@export var spell_data: SpellData  # 传入的法术资源表
var player_pos: Vector2            # 玩家位置
var target_pos: Vector2            # 命中目标所在位置
var spell_lv: int                  # 施法等级
# =====================

var debug: bool = false
var _t: float = 0                  # 时间

@warning_ignore("unused_signal")
# 信号，法术影响范围（中心点 + 范围）
signal finished(global_pos: Vector2, spell_dic: Dictionary)  # 法术结束信号


func _ready() -> void:
	# 此部分为所有法术场景统一的 _ready
	if(spell_data == null):
		push_error("未指定法术")
	
	# 设置俩序列动画z_index
	front.z_index = 3001
	back.z_index = -1
	
	# 前后景偏移
	front.position = spell_data.frame_offset
	back.position = spell_data.frame_offset
	
	_on_ready()
	
	# 播放动画
	set_anim(spell_data.anim_name)
	
# 子类重写ready
func _on_ready():
	push_warning("未重写子类ready")

func _process(delta: float) -> void:
	_t += delta
	_on_process(delta)

# 子类重写process
func _on_process(_delta: float) -> void:
	push_warning("未重写子类process")

# ====== 外部使用 ======
# spell_manager 管理注入，脚本内不用
func setup(t_player_pos, t_target_pos, t_spell_data) -> void:
	player_pos = t_player_pos
	target_pos = t_target_pos
	spell_data = t_spell_data
# =====================

# ====== 工具类 ======
func set_anim(anim: String) -> void:
	if anim_player.has_animation(anim):
		anim_player.play(anim)
	else:
		push_error("动画: ", anim, "不存在")
# ===================

# ====== 状态类 ======
func _spell_finish() -> void:
	pass

func execute(_caster: Node2D, _target: Vector2, _data: SpellData) -> void:
	push_error("未实现的法术行为")
# ===================
