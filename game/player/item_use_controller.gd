# item_use_controller.gd
extends Node2D

const SLOT_VIEW_SCENE: PackedScene = preload("uid://bdcjsqwfviupk")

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

func _input(_event: InputEvent) -> void:
	_item_fellow_mouse()

# 所持物品跟随鼠标
func _item_fellow_mouse():
	if select_slot_view == null:
		return
	select_slot_view.global_position = get_global_mouse_position() + Vector2(10, 10)

# 更新所持物品
func _mouse_update_preview() -> void:
	if select_slot == null:
		if select_slot_view:
			select_slot_view.queue_free()
		select_slot_view= null
		return
	if select_slot_view == null:
		select_slot_view = SLOT_VIEW_SCENE.instantiate()
		select_slot_view.scale = Vector2(0.3, 0.3)
		add_child(select_slot_view)
	select_slot_view.show_slot(select_slot)
	select_slot_view.global_position = get_global_mouse_position() + Vector2(10, 10)
