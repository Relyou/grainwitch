# spell_model_for_cpoy.gd - spell 脚本的子类范本
# 为了规范，之后的子类都先复制该脚本，在此基础上修改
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


# =============================

func _on_ready():
	pass

func _on_process(_delta: float) -> void:
	pass

# ====== 工具类 ======

# ===================

# ====== 状态类 ======
func _spell_finish() -> void:
	pass
# ===================
