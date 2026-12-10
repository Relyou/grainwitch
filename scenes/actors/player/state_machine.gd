# state_machine.gb
class_name StateMachine
extends Node

var debug: bool = false

@export var initial_state: State

var states: Dictionary = {}
var current_state: State
var character: CharacterBody2D
var anim_player: AnimationPlayer

func _ready() -> void:
	character = get_parent() as CharacterBody2D
	anim_player = character.get_node("AnimationPlayer")
	
	
	# 遍历所有子节点
	for child in get_children():
		if child is State:
			states[child.name] = child
			# 连接信号
			child.transition_requested.connect(_on_transition_requested)
			# 统一注入依赖
			child.character = character
			child.animation_player = anim_player
	
	# 设置初始状态，通常为IdleState
	if initial_state:
		initial_state.enter()
		current_state = initial_state
	else:
		push_error("警告：状态机没有设置初始状态")

# ————执行当前状态的逻辑————

func _process(delta: float) -> void:
	if current_state:
		current_state.process_update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

# ————状态切换逻辑————
func _on_transition_requested(new_state_name: String) ->void:
	# 判断状态是否存在，状态是否为当前状态
	if not states.has(new_state_name):
		push_error("报错：状态不存在")
		return
		
	if current_state.name == new_state_name:
		push_warning("警告：返回原状态")
		return 
	
	# 先执行原状态的退出程序
	if current_state:
		current_state.exit()

	# 在执行新状态的进入程序
	current_state = states[new_state_name]
	if current_state:
		if debug:
			print("已经切换到状态：", current_state.name)
		current_state.enter()
		
