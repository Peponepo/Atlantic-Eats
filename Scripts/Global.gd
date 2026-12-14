extends Node

const COLORS : Dictionary[String, Color] = {
	# text/dialog - https://coolors.co/ffbe46-ff4545-31cb83-7345ff-353642
	"item" : Color("ffbe46"),
	"bad" : Color("ff4545"),
	"good" : Color("31CB83"),
	"interesting" : Color("7345FF"),
	"boring" : Color("353642")
}


var customer_manager : CustomerManager
var player : Player


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	

func _input(event):
	if event.is_action_pressed("esc"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE else Input.MOUSE_MODE_VISIBLE
