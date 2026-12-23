# staff_slot_button.gd
# 法杖节点专用脚本
# 不需要改动数量，种类，显示，直接写死

extends Button

const debug: bool = true

# ====== 信号 ======
signal mouse_button_left_press  # 鼠标左键点击
signal mouse_button_right_press # 鼠标右键点击
signal mouse_wheel_up           # 鼠标滚轮向上
signal mouse_wheel_down         # 鼠标滚轮向下
signal select_staff
# ==================

# ====== 引用 ======
@onready var slot_background: ColorRect = $SlotBackground
@onready var center_container: CenterContainer = $SlotBackground/CenterContainer
const SLOT_VIEW_SCENE := preload("uid://bdcjsqwfviupk")
# =================

# ====== 数据 ======
## 当前格子在容器中的序号，固定 -1
const index: int = -1
# 当前格子显示节点
@onready var slot_view: SlotView = $SlotBackground/CenterContainer/slot_view
## 法杖的 slot
var staff_slot: Slot = Slot.new()
# =================

func _ready() -> void:
	button_mask = MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT # 同时允许左右键接受信号
	slot_background.color = Color(0.5, 0.5, 0.5, 0.6)
	staff_slot.item = preload("uid://caikkst6ha6os") as ItemData
	staff_slot.count = 1
	refresh()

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
	slot_view.show_slot(staff_slot)

# 初始化，设置index
func setup(_index: int) -> void:
	push_error("staff_slot_button: 你错误的设置了法杖节点的 index")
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
