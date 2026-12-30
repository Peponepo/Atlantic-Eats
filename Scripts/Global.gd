extends Node

const COLORS : Dictionary[String, Color] = {
	# text/dialog - https://coolors.co/ffbe46-ff4545-31cb83-7345ff-353642
	"item" : Color("6edd00ff"),
	"drink" : Color("45a2ffff"),
	"energy" : Color("ff4545ff"),
	"bad" : Color("ff4545"),
	"good" : Color("31CB83"),
	"interesting" : Color("7345FF"),
	"boring" : Color("353642"),
	"spoiled" : Color("7d9050")
}


var customer_manager : CustomerManager
var player : Player
var clock : Clock
var map_screen : MapScreen

var curr_inspectable : Inspectable
var interactable : Interactable

const MIN_PER_DAY : float = 12.0
const DAY_START : float = 9.0  # 9am
const DAY_END : float = 17.0 # 5pm
var TIME_SCALE = get_timescale()

signal day_end

var time_advancing : bool
var time : float

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	day_end.connect(_on_day_end)
	#start_new_day()

func get_timescale() -> float:
	var day_time : float = (DAY_END - DAY_START) * 3600.0
	var sec_per_day : float = MIN_PER_DAY * 60.0
	return day_time / sec_per_day

func start_new_day():
	time = DAY_START * 3600.0
	time_advancing = true

func _on_day_end():
	time_advancing = false

func _process(delta: float) -> void:
	if time_advancing:
		time += delta * TIME_SCALE
		if time > DAY_END * 3600.0:
			day_end.emit()

func _input(event):
	if event.is_action_pressed("esc"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE else Input.MOUSE_MODE_VISIBLE
