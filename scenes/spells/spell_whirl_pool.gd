# spell_whiel_pool.gd -漩涡术
extends SpellBase

# ====== 该法术需要用的参数 ======
@export var duration: float = 2

# =============================
func _on_ready():
	# 前后景偏移为 0 ，不需要偏移
	
	global_position = target_pos
	
	# 动画播放
	set_anim("whirl_pool")
	
func _on_process(_delta: float) -> void:
	if _t >= duration:
		finished.emit(target_pos, spell_data.aoe_area)
		queue_free()
		return
