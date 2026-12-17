extends Control

var debug: bool = true

# ====== 预加载节点 ======
@onready var bag_slot_container: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer
@onready var hot_bar_container: HBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/HotBarContainer

# player_inventory 只是角色的库存清单，bag_slot_button 是真实库存格子实现
@onready var bag_slot_button:Array = hot_bar_container.get_children() + bag_slot_container.get_children()

# player_inventory: 真实角色仓库
var player_inventory: Inventory:
	get:
		return PlayerStats.player_inventory

var held: Slot = null
var held_view: SlotView = null

# 预加载 slot_view 场景
const SLOT_VIEW_SCENE := preload("uid://bdcjsqwfviupk")
# =======================

var mouse_slot_view: SlotView = null # 当前鼠标抓取选中的物品显示节点

func _ready() -> void:
	connect_signal()
	setup_slot_button()
	_bag_update()


func connect_signal():
	for _slot_button in bag_slot_button:
		_slot_button.mouse_button_left_press.connect(mouse_left_click)
		_slot_button.mouse_button_right_press.connect(mouse_right_click)
		#_slot_button.mouse_wheel_up.connect(mouse_wheel_up_slot_button)
		#_slot_button.mouse_wheel_down.connect(mouse_wheel_down_slot_button)
	#player_inventory.inventory_update.connect(_on_player_inventory_update)

# 初始化背包格子
func setup_slot_button() -> void:
	for i in range(bag_slot_button.size()):
		bag_slot_button[i].setup(i)

func _input(_event: InputEvent) -> void:
	item_fellow_mouse()
	
# 物品跟随鼠标函数
func item_fellow_mouse() -> void:
	# 没有鼠标抓取物品直接返回
	if !held:
		return
		
	# 物体跟随鼠标
	held_view.global_position = get_global_mouse_position() + Vector2(40, 40)

# 鼠标更新持有
func _mouse_update_preview() -> void:
	if held == null:
		if held_view: held_view.queue_free()
		held_view = null
		return
	if held_view == null:
		held_view = SLOT_VIEW_SCENE.instantiate()
		add_child(held_view)
	held_view.show_slot(held)
	held_view.global_position = get_global_mouse_position() + Vector2(40, 40)

# 背包更新，只读数据
func _bag_update():
	if debug:
		print("bag_ui: 开始背包更新")
	if player_inventory.slots.size() != bag_slot_button.size():
		push_error("背包格子和角色 Inventory 不匹配")
		return
	
	for i in range(bag_slot_button.size()) :	
		bag_slot_button[i].refresh()
		
	if debug:
		print("bag_ui: 背包更新完成")

# ====== 信号 ======
func mouse_left_click(_index: int):
	# 鼠标为空，左键全取
	if held == null:
		held = player_inventory.take_slot(_index)
	# 鼠标不为空，左键交换
	else:
		held = player_inventory.put_slot(_index, held)
	_mouse_update_preview()
	_bag_update()
	return

func mouse_right_click(_index: int):
	# 鼠标为空，右键取一个
	if held == null:
		held = player_inventory.take_slot(_index, 1)
	# 鼠标不为空，右键交换
	else:
		held = player_inventory.put_slot(_index, held)
	_mouse_update_preview()
	_bag_update()
	return

"""
func mouse_wheel_up(_index: int):
	# 鼠标为空，向上无用
	if held == null:
		pass
	# 鼠标不为空且格子空或
	else:
		held = player_inventory.put_slot(_index, held, 1)
	_mouse_update_preview()
	_bag_update()
	return
"""
#func mouse_wheel_down(_index: int):
	
"""
func mouse_wheel_up_slot_button(slot_button: SlotButton):
	# 鼠标空
	if !mouse_slot_view:
		return
	# 如果鼠标取物和目标格子都有物品但是种类不同，直接跳过
	if mouse_slot_view and slot_button and mouse_slot_view.slot.item.id != slot_button.slot_view.slot.item.id:
		return
	# 目标格子满了
	if slot_button.slot_view.slot.count == slot_button.slot_view.slot.item.max_stack:
		return
	# 鼠标取物向格子传递
	var _tmp_slot_view: SlotView = mouse_slot_view.duplicate()
	_tmp_slot_view.slot.count -= 1
	slot_button.add_slot_view(_tmp_slot_view)
	#slot_button

func mouse_wheel_down_slot_button(slot_button: SlotButton):
	# 如果目标格子为空
	if !slot_button or slot_button.slot_view.slot.count <= 0:
		return
	# 如果鼠标取物和目标格子都有物品但是种类不同，直接跳过
	if mouse_slot_view and slot_button and mouse_slot_view.slot.item.id != slot_button.slot_view.slot.item.id:
		return
	# 鼠标取满了
	if mouse_slot_view.slot.count == mouse_slot_view.slot.item.max_stack:
		return 
	# 格子向鼠标传递
	var _tmp_slot_view: SlotView = slot_button.take_slot_view(1)
	if !mouse_slot_view:
		mouse_slot_view = _tmp_slot_view
	else:
		mouse_slot_view.slot.count += 1

func _on_player_inventory_update() ->void :
	bag_update()
# ==================

# ====== 工具类 ======
func _copy_mouse_slot_view() -> SlotView:
	var _tmp_slot_view: SlotView = mouse_slot_view.duplicate()
	_tmp_slot_view.slot = mouse_slot_view.slot.duplicate()
	return _tmp_slot_view

#func open_bag(player_inventory: Inventory):
#	set_player_inventory()

func close_bag():
	pass

# 从格子抓取物品 taked_num__ 为取的数量，负数表示全取
func take_item_from_slot(slot_button: SlotButton, _taked_num: int):
	# 先更改显示
	mouse_slot_view = slot_button.take_slot_view(-1)
	add_child(mouse_slot_view)
	item_fellow_mouse()




#func open_bag(player_inventory: Inventory):
#	set_player_inventory(player_inventory)
#	show()


"""
