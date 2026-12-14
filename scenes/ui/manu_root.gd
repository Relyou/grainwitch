extends CanvasLayer

@onready var dim: ColorRect = $Dim
@onready var bag_ui: Control = $PanelHost/bag_ui
@onready var spell_tree: Control = $PanelHost/SpellTree

var max_index = 2 # 菜单页最多页面
var is_open: bool = false
var index: int = 1
#@onready var spell_panel: Control = $PanelHost/SpellPanel

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func toggle() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	is_open = true
	visible = true
	get_tree().paused = true
	show_panel(index)

func close() -> void:
	is_open = false
	visible = false
	get_tree().paused = false

func show_panel(new_index: int) -> void:
	index = new_index
	bag_ui.visible = (index == 0)
	spell_tree.visible = (index == 1)
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_action_pressed("open_bag"):
		if is_open and index == 0:
			close()
		else:
			open()
			show_panel(0)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_action_pressed("open_spell_tree"):
		if is_open and index == 1:
			close()
		else:
			open()
			show_panel(1)
	elif event is InputEventKey and event.is_action_pressed("toggle_menu"):
		toggle()
		get_viewport().set_input_as_handled()
	elif is_open and event is InputEvent and event.is_action_pressed("trans_index"):
		show_panel((index + 1) % max_index)
		get_viewport().set_input_as_handled()
