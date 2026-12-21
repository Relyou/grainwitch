extends CanvasLayer

# ====== 说明 ======
# 当前选中快捷栏采用改背景颜色的方式，还比较粗糙，之后改
# ==================

const debug: bool = false

# ====== 快捷栏control ======
@onready var h_box_container: HBoxContainer = $HotBar/HBoxContainer

# 快捷栏，是角色仓储的前 10 格
@onready var hotbar_slot_button := h_box_container.get_children() 

# 角色仓储引用
var player_inventory: Inventory:
	get:
		return PlayerStats.player_inventory
# 背包最大行数
var max_raws: int:
	get:
		return PlayerStats.max_raws
# ===========================

# ====== 运行时状态 ======
# 当前快捷栏使用第几行
var cur_raw: int = 0
# 当前快捷栏使用该行第几格（0~9）
var cur_slot_button: int = 0 
# 当前选中物品的index
var select_index: int:
	get:
		return PlayerStats.select_index
	set(_v):
		PlayerStats.select_index = _v
# 当前选中的物品，本脚本动态赋值
var select_slot: Slot:
	get:
		return PlayerStats.select_slot
	set(_slot):
		if !_slot or !_slot.item:
			push_warning("赋值了一个无效的 slot")
		PlayerStats.select_slot = _slot
# =======================

func _ready() -> void:
	connect_signal()    # 连接信号
	setup_slot_button() # 传递给快捷栏序号
	_update_select_slot()
	hotbar_slot_button[cur_slot_button].change_background(Color(1,0,0,1))

func connect_signal():
	for _slot_button in hotbar_slot_button:
		_slot_button.mouse_button_left_press.connect(mouse_left_click)
		#_slot_button.mouse_button_right_press.connect(mouse_right_click)
		#_slot_button.mouse_wheel_up.connect(mouse_wheel_up)
		#_slot_button.mouse_wheel_down.connect(mouse_wheel_down)
		pass
	PlayerStats.player_inventory.inventory_update.connect(_on_inventory_update)
	# 暂时没用到
	#player_inventory.inventory_update.connect(_on_player_inventory_update)

# 初始化快捷栏格子
func setup_slot_button() -> void:
	for i in range(hotbar_slot_button.size()):
		hotbar_slot_button[i].setup(cur_raw * 10 + i)
	_hotbar_update()

# 角色仓储更新
func _on_inventory_update():
	_hotbar_update()

# 快捷栏更新，只读数据
func _hotbar_update():
	if debug:
		print("bag_ui: 开始快捷栏更新")
	
	for i in range(hotbar_slot_button.size()) :
		hotbar_slot_button[i].refresh()
		
	if debug:
		print("bag_ui: 快捷栏更新完成")

# 保持 PlayerStates 中 select_slot 更新
func _update_select_slot() -> void:
	select_index = cur_raw * 10 + cur_slot_button

func mouse_left_click(_index):
	print("点击，", _index % 10)
	hotbar_slot_button[cur_slot_button].change_background(Color(0,1,0,1))
	cur_slot_button = _index % 10
	hotbar_slot_button[cur_slot_button].change_background(Color(1,0,0,1))
	_update_select_slot()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				hotbar_slot_button[cur_slot_button].change_background(Color(0,1,0,1))
				cur_slot_button = (cur_slot_button + 9) % 10
				hotbar_slot_button[cur_slot_button].change_background(Color(1,0,0,1))
				_update_select_slot()
			MOUSE_BUTTON_WHEEL_DOWN:
				hotbar_slot_button[cur_slot_button].change_background(Color(0,1,0,1))
				cur_slot_button = (cur_slot_button + 1) % 10
				hotbar_slot_button[cur_slot_button].change_background(Color(1,0,0,1))
				_update_select_slot()
