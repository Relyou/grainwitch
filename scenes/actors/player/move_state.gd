# move_state.gb
extends State

@export var move_speed: float = 200.0

func enter() ->void:
	print("进入 Move 状态")
	
	# 播放移动动画
	var dir_key = Vector2(sign(direction.x), sign(direction.y))
	animation_player.play("move" + anim_map[dir_key])
	print("当前运动 move" + anim_map[dir_key])

func process_update(_delta: float) -> void:
	# 获取移动方向
	direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# 检查是否需要切换到待机态
	
	# 播放移动动画
	var dir_key = Vector2(sign(direction.x), sign(direction.y))
	animation_player.play("move" + anim_map[dir_key])
	
	if direction.is_zero_approx():
		transition_requested.emit("IdleState")
		return 
	
	# 检查是否需要切换到其他态
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func physics_update(_delta: float) -> void:
	character.velocity = direction * move_speed
	character.move_and_slide()
	
func exit() ->void:
	print("离开 Move 态")
