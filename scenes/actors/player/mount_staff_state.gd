# mount_staff_state.gd
extends State

func enter() -> void:
	print("进入 MountStaff 状态")
	character.velocity = Vector2.ZERO
	animation_player.play("mount_staff")
	
func process_update(_delta: float) -> void:
	## 动画播放完自动进入悬浮态，不用检测
	pass
	# 检查是否需要切换到其他态
	
func trans_to_hover():
	transition_requested.emit("StaffFlightState")

func exit() ->void:
	print("离开 MountStaff 状态")
