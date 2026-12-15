# state_idle.gd
extends State

func enter() -> void:
	print("进入 idle 状态")
	character.velocity = Vector2.ZERO
	animation_player.play("idle")
	
func process_update(_delta: float) -> void:
	# 检查是否需要切换到移动态
	if not Input.get_vector("move_left", "move_right", "move_up", "move_down").is_zero_approx():
		transition_requested.emit("MoveState")
		return
		
	# 检查是否需要切换到骑乘法杖态
	if Input.is_action_just_pressed("mount_staff"):
		transition_requested.emit("MountStaffState")
		return 
		
	# 检查是否需要切换到其他态
	
func exit() ->void:
	print("离开 idle 状态")
