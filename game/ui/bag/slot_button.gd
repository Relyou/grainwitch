# slot_button.gd
class_name SlotButton
extends Button

const debug: bool = true

# ====== 信号 ======
signal mouse_button_left_press  # 鼠标左键点击
signal mouse_button_right_press # 鼠标右键点击
signal mouse_wheel_up           # 鼠标滚轮向上
signal mouse_wheel_down         # 鼠标滚轮向下
# ==================

# ====== 引用 ======
@onready var slot_background: ColorRect = $SlotBackground
@onready var center_container: CenterContainer = $SlotBackground/CenterContainer
const SLOT_VIEW_SCENE := preload("uid://bdcjsqwfviupk")
# =================

# ====== 数据 ======
# 角色物品 Inventory
var player_inventory: Inventory:
	get:
		return PlayerStats.player_inventory
		
# 当前格子在容器中的序号
var index: int = 0
# 当前格子显示节点
@onready var slot_view: SlotView = $SlotBackground/CenterContainer/slot_view
# =================

func _ready() -> void:
	button_mask = MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT # 同时允许左右键接受信号
	slot_background.color = Color(0.5, 0.5, 0.5, 0.6)

# ====== 工具类 ======
# 判断格子是否为空
func is_empty(): 
	return !slot_view

# 改变背景颜色
func change_background(_color: Color):
	slot_background.color =  _color
# ===================

# ====== 状态类 ======
# 更新显示，使显示与真实库存一致
func refresh() -> void:
	slot_view.show_slot(player_inventory.slots[index])

# 初始化，设置index
func setup(_index: int) -> void:
	index = _index 
# ===================

# gui输入
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			mouse_button_left_press.emit(index)
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			mouse_button_right_press.emit(index) 
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			mouse_wheel_up.emit(index)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			mouse_wheel_down.emit(index)
