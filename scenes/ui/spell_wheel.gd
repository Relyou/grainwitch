extends CanvasLayer

@onready var dim: ColorRect = $Dim
@onready var wheel_root: Control = $WheelRoot

var is_open := false

var wheel_root_mid_pos: Vector2

func _ready() -> void:
	# dim 遮罩初始化
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.04, 0.04, 0.10, 0.0)
	dim.z_index = 110

	# WheelRect 初始化
	
func open() -> void:
	if is_open: return
	is_open = true
	visible = true
	Engine.time_scale = 0.15 # 时间慢放
	get_tree().call_group(&"player_input", &"set_process", false)
	get_tree().call_group(&"player_input", &"set_physics_process", false)
	get_tree().call_group(&"player_input", &"set_process_unhandled_input", false)

	# dim
	var tw := create_tween()
	tw.set_ignore_time_scale(true)  # 
	tw.tween_property(dim, "color:a", 0.75, 0.15)
	
	# wheelroot
	wheel_root.visible = true
	
func close() -> void:
	if not is_open: return
	is_open = false

	# dim
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(dim, "color:a", 0.0, 0.10)
	tw.tween_callback(func() -> void:
		visible = false
		Engine.time_scale = 1.0
		get_tree().call_group(&"player_input", &"set_process", true)
		get_tree().call_group(&"player_input", &"set_physics_process", true)
		get_tree().call_group(&"player_input", &"set_process_unhandled_input", true)
	)
	
	# wheel_root
	wheel_root.visible = false

func open_colorrect() -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			pass
			
func _exit_tree() -> void:
	Engine.time_scale = 1.0                            # ← 兜底
