extends Node3D
class_name Clock

@onready var textbox : RichTextLabel = %Over

func _ready() -> void:
	Global.clock = self

func _process(delta: float) -> void:
	var hms : Array = Util.convert_hms(roundi(Global.time))
	textbox.text = ("0" if hms[0] < 10 else "") + str(hms[0]) + "[b]:[/b]" + ("0" if hms[1] < 10 else "") + str(hms[1])
