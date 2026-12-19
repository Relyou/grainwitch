extends Control
# ====== 一些问题 ======
# 目前采用的是每次鼠标相关输入后更新背包显示
# 这样使得 inventory 发送的库存更新信号毫无用处
# 先记下，之后决定改不改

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
		_slot_button.mouse_wheel_up.connect(mouse_wheel_up)
		_slot_button.mouse_wheel_down.connect(mouse_wheel_down)
		
	# 暂时没用到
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

func mouse_wheel_up(_index: int):
	if held == null:
		return
	var _slot := player_inventory.slots[_index]
	# 目标有不同类物品,不交换
	if _slot != null and _slot.item != null and _slot.item.id != held.item.id:
		return

	# 构造一个 count=1 的 Slot，复用 add_slot
	var _one := Slot.new()
	_one.item = held.item
	_one.count = 1
	var _left := player_inventory.put_slot(_index, _one)

	if _left == null:          # 放成功了
		held.count -= 1
		if held.count <= 0:
			held = null

	_mouse_update_preview()
	_bag_update()
	return

func mouse_wheel_down(_index: int):
	var _slot := player_inventory.slots[_index]
	# 目标格子为空
	if _slot == null:
		return 
	# 鼠标持有且和格子物品种类不同
	if held and held.item.id != _slot.item.id:
		return 
	# 鼠标持有且到达上限
	if held != null and held.count >= held.item.max_stack:
		return
	
	 # 构造一个 count=1 的 Slot，复用 add_slot
	var _one := player_inventory.take_slot(_index, 1)
	
	if _one == null:   # 取失败了
		return
	if held == null:
		held = _one
	else:
		held.count += 1

	_mouse_update_preview()
	_bag_update()
	return
# ===================
