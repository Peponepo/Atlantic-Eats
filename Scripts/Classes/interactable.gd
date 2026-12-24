extends Area3D
class_name Interactable
const DEFAULT_SCALE : float = 4.5

@export var tag : String

signal hover
signal interact

var hovering : bool = false

func _process(delta: float) -> void:
	if Global.interactable == self: 
		if not (self is GrabbableItem and Global.player.held_item):
			UI.set_tooltip(tag)
		
	else: 
		hovering = false

func _input(event: InputEvent) -> void:
	if Global.interactable == self and event.is_action_pressed("pick_up"):
		interact.emit(self)
		print("interact ", self)


func set_tag(to : String):
	tag = to

func set_hover(to : bool):
	if to:
		if not hovering:
			Global.interactable = self
			hover.emit()
		
		
	elif Global.interactable == self:
		Global.interactable = null
	
	hovering = to
