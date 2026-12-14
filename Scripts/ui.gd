extends Control

@onready var cursor_holder: Node2D = %CursorHolder

func set_player(to : Node3D):
	cursor_holder.player = to
	
