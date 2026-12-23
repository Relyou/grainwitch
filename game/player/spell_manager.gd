# spell_manager.gd
extends Node2D

const debug: bool = true
# 施法信号
#signal cast_succeeded(spell: SpellData, cells: Array[Vector2i])
#signal cast_failed(reason: String)

# ====== 显示类 ======
# 施法充能条，后景为实际条，前景为抉择条
@onready var front_bar: ProgressBar = $FrontBar
@onready var back_bar: ProgressBar = $BackBar

# 每点充能值对应充能条长度
const PIXELS_PER_VALUE := 0.4

# 施法位置
var center: Vector2 

# 角色所在场景的 terrain_manager :采用延迟读取
## 属性访问器写法
var terrain: Node:
	get:
		return owner.terrain
# ===================

# ====== 法术类 ======
@onready var mana_charge_speed: float = 50   # 法术充能速度
var mana_charge: float = 0.0                 # 充能法力值
var mana_charge_max: float = 2000            # 所有可能法术中最高耗魔量，这里随便写了个大值
var spell_level: int = 0                     # 施法等级，0~2
var spell_type: int = 0                      # 施法种类
var is_spelling: bool:                       # 正在施法
	get: return PlayerStats.is_spelling
	set(_v): PlayerStats.is_spelling = _v
var mana_cost_by_level: Array = [10, 20, 40] # 三级施法强度表副本
# 法术数据
var spell_data: SpellData:
	get:
		return SpellList.ALL[spell_type] if spell_type < 4 else null
# ===================

func _ready() -> void:
	# 加入输入组，方便之后屏蔽
	# add_to_group(&"player_input")
	
	# 获取屏幕中心
	center = get_viewport_rect().size * 0.5

func _process(delta: float) -> void:
	# 没有选中法杖，直接返回
	if !PlayerStats.is_holding_staff:
		return
	# 左键按下：选择法术
	## 只有在施法状态且有施法轮盘时可选择
	if is_spelling and Input.is_action_just_pressed("mouse_left_click"):
		var coffset = get_viewport().get_mouse_position() - center # 鼠标相对轮盘中心偏移
		if coffset.y < -abs(coffset.x):
			trans_spell(0)
		elif coffset.y > abs(coffset.x):
			trans_spell(1)
		elif coffset.x < -abs(coffset.y):
			trans_spell(2)
		else:
			trans_spell(2)
			
		SpellWheel.close()
		
	# 右键按下：开始施法充能
	if Input.is_action_just_pressed("mouse_right_click"):
		if debug:
			print("开始吟唱")
		is_spelling = true
		SpellWheel.open()
	
	# 右键按住：施法充能中
	if Input.is_action_pressed("mouse_right_click"):
		mana_charge = min(mana_charge + delta * mana_charge_speed, mana_charge_max)
	
	# 右键松开：释放法术
	if Input.is_action_just_released("mouse_right_click"):
		if debug:
			print("开始释放法术")
		
		if mana_charge < mana_cost_by_level[spell_level]:
			SpellWheel.close()
			mana_charge = 0
			
			if debug:
				print("法力值不足，释放失败")
			return 

		cast(get_global_mouse_position())
		is_spelling = false
		SpellWheel.close()
		mana_charge = 0
		
		if debug:
			print("施法完成")
	
	# 滚轮向上：增加施法强度
	if Input.is_action_just_pressed("spell_level_up"):
		spell_level = min(2, spell_level + 1)
	
	# 滚轮向下：降低施法强度
	if Input.is_action_just_pressed("spell_level_down"):
		spell_level = max(0, spell_level - 1)
	
	# 法术充能条显示
	_update_bar()

# ====== 显示类 ======
# 更新充能条
func _update_bar() -> void:
	var mana_max_in_bar = back_bar.max_value
	# 后景：实际值
	back_bar.value = min(mana_max_in_bar, mana_charge)
	# 前景：分段阶跃，实际消耗法术值
	front_bar.value = min(mana_charge, mana_cost_by_level[spell_level])

# 修改俩充能条长度,（待修改，需要显示三级的指针，目前只有最大值）
func _set_bar_max_value(new_max: int) -> void:
	front_bar.max_value = new_max
	back_bar.max_value = new_max
	
	var target_length: float = new_max * PIXELS_PER_VALUE
	if debug:
		print("充能条实际新长度为：", target_length)
	# 修改条长度
	front_bar.size.y = target_length 
	back_bar.size.y = target_length
# ===================

# ====== 法术类 ======

# 法术释放完成的回返(此处目前仅仅负责地块的修改)
func _on_spell_finished(global_pos: Vector2, spell_dic: Dictionary) -> void:
	if terrain == null:
		return 
	var cur_pos: Vector2i = FarmManager.world_to_cell(global_pos)
	terrain.apply_magic_boundary(cur_pos, spell_dic)

# 法术释放逻辑
func cast(target: Vector2) ->void:
	var s := spell_data
	if s == null or terrain == null or s.visual_scene == null:
		push_error("法术数据缺失 / 地块数据缺失 / 法术实例场景缺失")
		return
	
	# 魔力足够消耗
	var cost_mana = s.mana_cost_by_level[spell_level] # 应该消耗魔力值
	if PlayerStats.mana < cost_mana:
		return
	
	# 实际消耗
	PlayerStats.change_mana(-cost_mana)

	# 生成魔法
	var v := s.visual_scene.instantiate()
	if not v.has_method("setup"):
		push_error("%s 缺少 setup()" % s.visual_scene.resource_path)
		v.queue_free()
		return
	v.setup(global_position, target, s)    # 只传入三个参数： 人物坐标， 目标坐标， 法术信息表
	v.finished.connect(_on_spell_finished) # 连接完成信号
	get_tree().current_scene.add_child(v)

	# 结算
	#PlayerStats.mana -= s.mana_cost
	
# 切换至另一法术
func trans_spell(type: int) -> void:
	spell_type = type
	
	# 获取当前新法术三级施法消耗表的副本，方便
	mana_cost_by_level = spell_data.mana_cost_by_level
	
	# 更新法术充能条
	if debug:
		print("新充能条的最大值为：", mana_cost_by_level[2])
	_set_bar_max_value(mana_cost_by_level[2])
# ===================
