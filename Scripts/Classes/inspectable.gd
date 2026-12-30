extends Area3D
class_name Inspectable

@export var inspect_camera : Camera3D
@export var snap_strength : float = 7.0

var inspecting : bool = false

func _process(delta: float) -> void:
	if Global.curr_inspectable != self: 
		inspecting = false
		return
	
	var camera : Camera3D = Global.player.camera
	camera.global_position = lerp(camera.global_position, inspect_camera.global_position, delta * snap_strength)
	camera.global_rotation = lerp(camera.global_rotation, inspect_camera.global_rotation, delta * snap_strength)
	camera.fov = lerp(camera.fov, inspect_camera.fov, delta * snap_strength)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc") and inspecting:
		set_inspect(false)

func set_inspect(to : bool):
	inspecting = to
	
	# set the inspect object to this obj if now inspecting, otherwise null if it currently is ourself
	Global.curr_inspectable = self if to else (null if Global.curr_inspectable == self else Global.curr_inspectable)
