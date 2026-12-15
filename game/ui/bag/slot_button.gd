# slot_button.gd
class_name SlotButton
extends Button

signal mouse_button_left_press  # 鼠标左键点击
signal mouse_button_right_press # 鼠标右键点击

@onready var slot_background: ColorRect = $SlotBackground
@onready var center_container: CenterContainer = $SlotBackground/CenterContainer

# 当前格子显示节点
var slot_item: SlotItem

func _ready() -> void:
	button_mask = MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT # 同时允许左右键接受信号
	slot_background.color = Color(0.5, 0.5, 0.5, 0.6)
	
func reset_color(): # 重置格子背景颜色
	slot_background.color = Color(0.5, 0.5, 0.5, 0.6)
	
func insert(sl: SlotItem):
	slot_item = sl
	
	# 居中显示
	center_container.add_child(slot_item)
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			mouse_button_left_press.emit(self)
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			mouse_button_right_press.emit(self) 

# 抓取物品
func take_item():
	# 选中物品
	var taked_item = slot_item
	# 从居中容器中移除物品
	center_container.remove_child(slot_item)
	# 格子重置为空
	slot_item = null
	
	reset_color()
	
	return taked_item

# 判断格子是否为空
func is_empty(): 
	return !slot_item
