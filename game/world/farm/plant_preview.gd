# plant_preview.gd
extends Node2D

var color_offset: float = 0
var pos_offset: float = 0
var max_pos_offset: float = 5
var delta_offset: float = 8

var select_solt: Slot:
	get:
		return PlayerStats.select_slot

func _ready() -> void: 
	visible = false
	disappear()

func _process(delta: float) -> void:
	if select_solt == null or select_solt.item.plant_crop == null:
		disappear()
	else:
		appear()
	pos_offset = clampf(pos_offset + delta_offset * delta * 5, 0, 5)
	color_offset = clampf(color_offset + delta_offset * delta, 0, 1)
	queue_redraw()            # 每帧重画（玩家在动、鼠标在动）

func appear():
	delta_offset = -8
	visible = true

func disappear():
	delta_offset = 8

func _draw() -> void:
	for i in range(1000):
		draw_line(Vector2(0, 16 * i + pos_offset), Vector2(1000, 16 * i + pos_offset), Color(1, 1, 1, 1 - color_offset))
		draw_line(Vector2(16 * i, 0), Vector2(16 * i ,1000), Color(1, 1, 1, 1 - color_offset))
	
	if is_equal_approx(color_offset, 1):
		visible = false
	# 1. 画可种植范围（以玩家为中心的格子）
	# 2. 画鼠标所在格子的高亮（绿/红）
