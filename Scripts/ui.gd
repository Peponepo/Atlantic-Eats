extends Control

@onready var cursor_holder: Node2D = %CursorHolder
@onready var dialog_hide_marker: Marker2D = %DialogHideMarker
@onready var dialog: TextureRect = %Dialog
@onready var dialog_extention: TextureRect = %DialogExtention
@onready var dialog_animations: AnimationPlayer = %DialogAnimations
@onready var dialog_box: RichTextLabel = %DialogBox
@onready var fade_to_black_rect: ColorRect = %FadeToBlackRect

enum Transition {
	FADE_BLACK
}

const DIALOG_HIDE_AMOUNT : float = 0.3
const DIALOG_HIDE_SPEED : float = 10.0

const DIALOG_EXT_SIDE = preload("uid://c2pjdgbvf6s4g")
const DIALOG_EXT_DOWN = preload("uid://cww5bidugs1xa")

const DIALOG_EXT_SNAP : float = 10.0

@export var ext_start : float
@export var ext_end: float

var dialog_active : bool = false
var dialog_centered = false

var dialog_pos : Vector3 = Vector3.ZERO

signal dialog_bubble_shown(shown : bool, left : bool)

func _ready() -> void:
	dialog.hide()
	clear_dialog()

var prev_facing : Player.Facing
func _process(delta: float) -> void:
	if dialog_box.text == "": return
	dialog.modulate.a = lerpf(dialog.modulate.a, DIALOG_HIDE_AMOUNT if cursor_holder.global_position.y > dialog_hide_marker.global_position.y else 1.0, delta * DIALOG_HIDE_SPEED) 
	var camera : Camera3D = Global.player.camera
	#print(Global.player.rotation_direction)
	var facing : Player.Facing = Global.player.rotation_direction
	if facing == Player.Facing.FRONT:
		if dialog_active: 
			_hide_dialog(prev_facing == Player.Facing.LEFT)
	
	elif facing == Player.Facing.LEFT or facing == Player.Facing.RIGHT:
		if dialog_centered: _uncenter_dialog()
		if not dialog_active: _show_dialog(facing == Player.Facing.LEFT)
	
	elif not dialog_centered:
		_center_dialog()
	
	if dialog_active:
		dialog_extention.position.x = lerpf(dialog_extention.position.x, ext_start if facing == Player.Facing.RIGHT else (ext_end if facing == Player.Facing.LEFT else (ext_end + ext_start) / 2.0), delta * DIALOG_EXT_SNAP)
		dialog_extention.position.y = lerpf(dialog_extention.position.y, -87 if not dialog_centered else -70, delta * DIALOG_EXT_SNAP)
		dialog_extention.flip_h = facing == Player.Facing.LEFT
	
	prev_facing = facing

func _show_dialog(from_left : bool):
	#print(from_left)
	dialog_bubble_shown.emit(true, from_left)
	dialog_animations.play("appearR" if from_left else "appearL")
	dialog_extention.show()
	dialog.show()
	dialog_extention.position.x = ext_end if from_left else ext_start
	dialog_active = true

func _hide_dialog(to_left : bool):
	dialog_bubble_shown.emit(false, to_left)
	dialog_animations.play_backwards("appearR" if to_left else "appearL")
	dialog_active = false
	await Util.animation_finished(dialog_animations)
	dialog.hide()
	

func _center_dialog():
	#dialog_extention.hide()
	dialog_centered = true
	dialog_extention.texture = DIALOG_EXT_DOWN

func _uncenter_dialog():
	#dialog_extention.show()
	dialog_centered = false
	dialog_extention.position.x = (ext_end + ext_start) / 2.0
	dialog_extention.texture = DIALOG_EXT_SIDE

func set_dialog(to : String, from_pos : Vector3):
	dialog_pos = from_pos
	dialog_box.text = to
	if dialog_active:
		dialog_animations.play("new")

func clear_dialog():
	dialog_box.text = ""

func set_player(to : Node3D):
	cursor_holder.player = to

func set_tooltip(to : String):
	cursor_holder.tooltip.text = to

func transition_in(method : Transition, time : float):
	match method:
		Transition.FADE_BLACK:
			await Util.fade_in_modulate(fade_to_black_rect, time, true).finished

func transition_out(method : Transition, time : float):
	match method:
		Transition.FADE_BLACK:
			await Util.fade_out_modulate(fade_to_black_rect, time, true).finished
