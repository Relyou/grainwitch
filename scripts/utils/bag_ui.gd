extends Control

@onready var bag_slot_container: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer
@onready var hot_bar_container: HBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/HotBarContainer

@onready var bag_slots:Array = hot_bar_container.get_children() + bag_slot_container.get_children()

@onready var bag_inventory: Inventory = preload("res://scripts/bag_info/player_inventory.tres")

# 预加载 slot_item 场景
@onready var slot_item_scene := preload("res://scripts/utils/slot_item.tscn")

# 当前鼠标选中的物品
var mouse_item: SlotItem = null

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
	
func mouse_left_slot_button(slot_button: SlotItem):
	print("test")
	if slot_button and mouse_item:
		pass
	else:
		take_item_from_slot(slot_button)

func mouse_right_slot_button(slot_button: SlotItem):
	pass

# 从格子抓取物品
func take_item_from_slot(slot_button: SlotItem):
	mouse_item = slot_button
	add_child(mouse_item)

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
		
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_action_pressed("open_bag"):
		visible = !visible
