extends Control

@onready var bag_slot_container: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer
@onready var hot_bar_container: HBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/HotBarContainer

@onready var bag_slots:Array = hot_bar_container.get_children() + bag_slot_container.get_children()

@onready var bag_inventory: Inventory = preload("res://scripts/bag_info/player_inventory.tres")

# 预加载 slot_item 场景
@onready var slot_item_scene := preload("res://scripts/utils/slot_item.tscn")


var mouse_item: SlotItem = null # 当前鼠标抓取选中的物品

func _ready() -> void:
	connect_signal()
	bag_update()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func connect_signal():
	for slot_button in bag_slots:
		slot_button.mouse_button_left_press.connect(mouse_left_slot_button)
		slot_button.mouse_button_right_press.connect(mouse_right_slot_button)
	
func mouse_left_slot_button(slot_button: SlotButton):
	print("test")
	
	# 1:点击格子是空的，且鼠标有抓取物品，此时应该全部放入
	if slot_button.is_empty() and mouse_item:
		pass
	# 2：点击格子有物品，且鼠标没有抓取物品，此时应该抓取
	elif !slot_button.is_empty() and !mouse_item:
		print("d")
		take_item_from_slot(slot_button)

func mouse_right_slot_button(slot_button: SlotButton):
	pass

#func open_bag(player_inventory: Inventory):
#	set_player_inventory()

# 从格子抓取物品
func take_item_from_slot(slot_button: SlotButton):
	mouse_item = slot_button.take_item()
	add_child(mouse_item)
	item_fellow_mouse()

func bag_update():
	
	if bag_inventory.slots.size() != bag_slots.size():
		return
	
	for i in range(bag_slots.size()) :
		var inventory_slots: Slot = bag_inventory.slots[i]
		# 检查当前插槽是否为空
		if !inventory_slots:
			if bag_slots[i].slot_item:
				bag_slots[i].slot_item.queue_free()
				bag_slots[i].slot_item = null
			bag_slots[i].reset_color()
			continue
		
		# 检查当前插槽内是否有物品
		if !inventory_slots.item:
			if bag_slots[i].slot_item:
				bag_slots[i].slot_item.queue_free()
				bag_slots[i].slot_item = null
			bag_slots[i].reset_color()
			continue
		
		var one_slot_item: SlotItem = bag_slots[i].slot_item
		
		# 如果UI格子里没有物品显示节点，就实例化一个
		if !one_slot_item:
			one_slot_item = slot_item_scene.instantiate()
			bag_slots[i].insert(one_slot_item)
		
		one_slot_item.slot = inventory_slots
		
		one_slot_item.slot_item_update()

# 物品跟随鼠标函数
func item_fellow_mouse() -> void:
	# 没有鼠标抓取物品直接返回
	if !mouse_item:
		return
		
	# 物体跟随鼠标
	mouse_item.global_position = get_global_mouse_position() + Vector2(40, 40)
	
func _input(_event: InputEvent) -> void:
	item_fellow_mouse()
