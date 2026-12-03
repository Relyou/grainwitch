# idle_hover_state.gd
extends State

func enter() -> void:
	print("进入 IdleHover 状态")
	character.velocity = Vector2.ZERO
	animation_player.play("idle_hover")
	
func process_update(_delta: float) -> void:
	# 检查是否需要切换到移动态
	if not Input.get_vector("move_left", "move_right", "move_up", "move_down").is_zero_approx():
		transition_requested.emit("MoveState")
		return
		
	# 检查是否需要切换到其他态
	
func exit() ->void:
	print("离开 Idle 状态")
