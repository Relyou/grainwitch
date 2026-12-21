# item_use_controller.gd
extends Node2D

const debug := false

const SLOT_VIEW_SCENE: PackedScene = preload("uid://bdcjsqwfviupk")
const CROP_SCENE = preload("uid://di103c2qrp32y") # 基础作物场景

var crop_container: Node:
	get:
		if _crop_container == null or not is_instance_valid(_crop_container):
			_crop_container = get_tree().get_first_node_in_group(&"crop_container")
		return _crop_container
var _crop_container: Node = null

# 场景地块管理节点
var terrain_manager: Node:
	get:
		if _terrain_manager == null or not is_instance_valid(_terrain_manager):
			_terrain_manager = get_tree().get_first_node_in_group(&"terrain_manager")
		return _terrain_manager
var _terrain_manager: Node = null

# 当前所持物品的index：
var select_index: int:
	get:
		return PlayerStats.select_index
# 当前所持物品
var select_slot: Slot:
	get:
		return PlayerStats.select_slot
# 显示节点
var select_slot_view: SlotView = null

func _ready() -> void:
	_mouse_update_preview()
	_item_fellow_mouse()
	
func _process(_delta: float) -> void:
	_mouse_update_preview()
	_is_seed_action()

func _input(_event: InputEvent) -> void:
	_item_fellow_mouse()


# ====== 种植大类 ======
func _is_seed_action() -> void:
	if select_slot == null or select_slot.item.plant_crop == null:
		return
	
	if !_can_plant():
		_unable_to_use()
		return
	# 更改显示
	_able_to_use()
	
	if Input.is_action_just_pressed("mouse_right_click"):

		# 种植逻辑
		_on_crop_plant(get_global_mouse_position())
		
		# 更新仓储
		var _index = PlayerStats.player_inventory.slots.find(select_slot)
		if _index < 0:
			return
		PlayerStats.player_inventory.take_slot(_index, 1)
		
		# 更新鼠标显示
		_mouse_update_preview()

# 判断是否能种植
func _can_plant() -> bool:
	var _cell = FarmManager.world_to_cell(get_global_mouse_position())	
	
	# 1: 已有作物返回
	if _cell in crop_container.crop_array.keys():
		if debug:
			print("item_use_controller: 目标地块已有作物种植")
		return false
	
	# 2: 地块不允许，
	var _one_terrain: = FarmManager.get_terrain(_cell)
	if _one_terrain not in select_slot.item.allowed_terrain:
		if debug:
			print("item_use_controller: 目标地块无法种植该作物")
		return false
	
	# 3: 在角色附近可种植范围内
	
	# 4：在边界内
		
	return true

## 种植函数，调用 crop_container 中plant函数实现
func _on_crop_plant(_global_pos: Vector2) -> void:
	if !select_slot or !select_slot.item.plant_crop:
		return
	crop_container.plant(_global_pos, select_slot.item.plant_crop)
# =================

# ====== 状态更新 ======
## 所持物品跟随鼠标
func _item_fellow_mouse():
	if select_slot_view == null:
		return
	select_slot_view.global_position = get_global_mouse_position() + Vector2(10, 10)

## 更新所持物品显示
func _mouse_update_preview() -> void:
	# 物品实例为空，把显示也清空
	if select_slot == null:
		if select_slot_view:
			select_slot_view.queue_free()
		select_slot_view = null
		return
	# 物品实例不为空，显示节点为空，创建新的显示节点
	if select_slot_view == null:
		select_slot_view = SLOT_VIEW_SCENE.instantiate()
		select_slot_view.scale = Vector2(0.3, 0.3)
		add_child(select_slot_view)
	select_slot_view.show_slot(select_slot)
	select_slot_view.global_position = get_global_mouse_position() + Vector2(10, 10)

## 可以使用时，显示的变化
func _able_to_use() -> void:
	if select_slot_view:
		select_slot_view.modulate = Color(1, 1, 1, 1)

## 无法使用时，显示的变化：如虚化
func _unable_to_use() -> void:
	if(select_slot_view):
		select_slot_view.modulate = Color(1, 1, 1, 0.4)
# =====================
