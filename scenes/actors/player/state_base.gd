# state_base.gd
class_name State
extends Node

var character: CharacterBody2D
@onready var animation_player

# 移动方向,要和状态拼接，如 move_down
var direction: Vector2 = Vector2.ZERO
var anim_map := {
	Vector2(0, 0): "_down", # 默认方向
	Vector2(0, 1): "_down",
	Vector2(0, -1): "_up",
	Vector2(1, 0): "_right",
	Vector2(-1, 0): "_left",
	Vector2(1, 1): "_down_right",
	Vector2(-1, 1): "_down_left",
	Vector2(1, -1): "_up_right",
	Vector2(-1, -1): "_up_left"
}

@warning_ignore("unused_signal")
signal transition_requested(new_state_name: String)


func _ready() -> void:
	# 当前代码“停一下”，等游戏的下一个“物理帧”到了，确保所有节点都已经准备好，再继续往下执行。
	await get_tree().physics_frame

func enter() ->void:
	pass

func exit() ->void:
	pass

func process_update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass
