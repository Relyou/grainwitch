# spell_tree.gd
extends Control

@onready var canvas: Control = $Canvas

var _dragging := false             # 是否正在拖动
var _mouse_start := Vector2.ZERO   # 鼠标初始位置
var _canvas_start := Vector2.ZERO

const MIN_SCALE: Vector2 = Vector2(0.5, 0.5)
const MAX_SCALE: Vector2 = Vector2(2.0, 2.0)

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			_mouse_start = event.position
			_canvas_start = canvas.position
		accept_event()

	elif event is InputEventMouseMotion and _dragging:
		var next: Vector2 = _canvas_start + (event.position - _mouse_start)
		var limit: Vector2 = canvas.size - size
		canvas.position = Vector2(
			clampf(next.x, -limit.x, limit.x),
			clampf(next.y, -limit.y, limit.y)
		)
		accept_event()
	
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		var local_mouse := canvas.get_local_mouse_position()
		var old_scale = canvas.scale
		var new_scale = (canvas.scale + Vector2(0.1, 0.1)).clamp(MIN_SCALE, MAX_SCALE)
		canvas.scale = new_scale
		canvas.position += local_mouse  * (old_scale - new_scale)
	
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		var local_mouse := canvas.get_local_mouse_position()
		var old_scale = canvas.scale
		var new_scale = (canvas.scale - Vector2(0.1, 0.1)).clamp(MIN_SCALE, MAX_SCALE)
		canvas.scale = new_scale
		canvas.position += local_mouse  * (old_scale - new_scale)
