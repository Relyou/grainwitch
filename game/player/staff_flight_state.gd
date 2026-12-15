# staff_filght_state.gd
extends State

func enter() -> void:
	print("进入 StaffFlight 状态")
	character.velocity = Vector2.ZERO
	animation_player.play("staff_flight")
	
func process_update(_delta: float) -> void:
	# 检查是否需要切换到待机态
	if Input.is_action_just_pressed("mount_staff"):
		transition_requested.emit("IdleState")

func exit() ->void:
	print("离开 StaffFlight 状态")
