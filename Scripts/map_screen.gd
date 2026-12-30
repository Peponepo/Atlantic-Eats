extends Control
class_name MapScreen

@onready var cursor_holder: Node2D = %CursorHolder

var active : bool = false

func _ready() -> void:
	Global.map_screen = self

func _process(delta: float) -> void:
	pass

func set_focus_map(to : bool):
	active = to
	cursor_holder.active = to
