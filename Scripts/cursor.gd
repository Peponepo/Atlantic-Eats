extends Node2D

const TOOLTIP_OFFSET : float = -0.0

#@export var cursor_distance: float = 100.0

@export var active : bool = true
@export var cursor_sensitivity: float = 0.5
@export var smoothness: float = 8.0
@export var player: Player


@onready var cursor_img: TextureRect = %Cursor
@onready var tooltip: RichTextLabel = %ToolTip
@onready var flies: CPUParticles2D = %Flies

var target_offset := Vector2.ZERO
var window_center : Vector2:
	get(): return get_viewport_rect().size / 2.0

func _ready():
	position = window_center

func _input(event):
	if active and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		target_offset += event.relative * cursor_sensitivity
		target_offset = target_offset.clamp(-window_center, window_center)

func _process(delta):
	if not active: return
	
	var target_position = window_center + target_offset
	
	if player.held_item and player.held_item.modifiers[Item.ItemModifiers.SPOILED]:
		flies.emitting = true
		cursor_img.self_modulate = Global.COLORS.spoiled
	
	else:
		flies.emitting = false
		cursor_img.self_modulate = Color.WHITE
	
	if player.view_animating:
		var weight = (smoothness * delta)
		position = lerp(position, target_position, weight)
		
	else:
		position = target_position
	
	tooltip.position.y = cursor_img.size.y / 2.0 + TOOLTIP_OFFSET
	await RenderingServer.frame_post_draw
	tooltip.text = ""
	#if player.cursor_raycast.is_colliding():
		#var area : Area3D = player.cursor_raycast.get_collider()
			#
		#if area.is_in_group("delivery") and Global.customer_manager.front_customer != null and player.held_item != null:
			#tooltip.text = "Give [color=" + Global.COLORS["item"].to_html(false) + "]" + player.held_item.display_name
	
	#var current_position = position + size / 2
	
	
	#current_position = current_position.lerp(
		#target_position,
		#weight
	#)
#
	#position = current_position - size / 2
