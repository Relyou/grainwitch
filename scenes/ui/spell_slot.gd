extends Control

@onready var texture_button: TextureButton = $TextureButton
@onready var description: Label = $Description

@export var spell_data: SpellData = preload("uid://10ccaylbtkuo")

func _ready() -> void:
	# test初始化
	for i in range(spell_data.cur_max_level):
		description.text += spell_data.description_by_level[i] + '\n'
	description.visible = false
	
	# TextureButton 初始化
	texture_button.texture_normal = spell_data.icon
	

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse :
		pass


func _on_mouse_entered() -> void:
	# 设置显示： 未解锁显示未知，三级魔法显示三级文本
	description.visible = true


func _on_mouse_exited() -> void:
	description.visible = false
