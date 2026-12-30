extends Node3D
class_name Player

enum Facing {
	FRONT,
	LEFT,
	RIGHT,
	BEHIND
}

@export var turn_speed: float = 10.0

@export_category("Camera Lean")
@export var max_lean: Vector2 = Vector2(4, 4)
@export var lean_deadzone: Vector2 = Vector2(1, 1)
@export var lean_speed : Vector2 = Vector2.ONE * 0.005
#@export var mouse_sensitivity: float = 0.015

@export_category("Cursor")
@export var snap_cursor: float = 5.0
@export var cursor_default_tex : Texture2D
@export var cursor_default_scale : float = 1.0
@export var cursor_turn_dist : float = 100.0

var target_lean := Vector2.ZERO

var cursor: Node2D
@onready var camera: Camera3D = %Camera
@onready var cursor_raycast: RayCast3D = %CursorRaycast

const MAX_GRAB_DIST = 40.0

var target_rotation: float = 0.0
var held_item : Item
var view_animating : bool = false
var tween : Tween
var can_cook :bool = false

var rotation_direction : Facing = Facing.FRONT

const DEFAULT_CAMERA_POSITION : Vector3 = Vector3(0.0, -0.142, 0.0)
const DEFUALT_CAMERA_SNAP : float = 7.0

func rotate_to(angle : float):
	angle = deg_to_rad(angle)
	target_rotation += angle
	angle = target_rotation
	var rotation_int : int = roundi(wrapf(target_rotation, -PI, PI) / (PI / 4.0)) 
	match rotation_int:
		0: rotation_direction = Facing.FRONT
		1, 2: rotation_direction = Facing.LEFT
		-1, -2: rotation_direction = Facing.RIGHT
		_: rotation_direction = Facing.BEHIND
	
	
	view_animating = true
	if tween : tween.stop()
	tween = create_tween()
	tween.tween_property(self, "rotation:y",  lerp_angle(rotation.y, angle, 0.9), 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "rotation:y", lerp_angle(rotation.y, angle, 1.0), 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	await  tween.finished
	view_animating = false
	
func _input(event):
	#if D is pressed, turn right
	if event.is_action_pressed("turn_right"):
		rotate_to(-90)

	#if S is pressed, turn around
	elif event.is_action_pressed("turn_around"):
		rotate_to(180)

	#if A is pressed, turn left
	elif event.is_action_pressed("turn_left"):
		rotate_to(90)
	
	if (event.is_action_pressed("pick_up")) and held_item and cursor_raycast.is_colliding():
		if can_cook:
			held_item.apply_modifier(Item.ItemModifiers.COOKED)
			#held_item.display_name = "Cooked " + held_item.display_name
		
		elif cursor_raycast.get_collider().is_in_group("delivery"):
			Global.customer_manager.submit_item(held_item)
			held_item = null
	
	elif event.is_action_pressed("pick_up"):
		if held_item:
			held_item = null
			print("unheld")
	
	
	
	#elif event.is_action_released("pick_up"):
		#held_item = null
		#print("unheld")

func _on_grabbable_item_click(obj : Interactable):
	print("interact recive")
	if obj is GrabbableItem and not held_item:
		await get_tree().process_frame
		held_item = Item.new(obj.item.item_id)
		print("held ", obj.item.display_name)

func _ready() -> void:
	UI.set_player(self)
	Global.player = self
	cursor = UI.cursor_holder
	
	UI.transition_out(UI.Transition.FADE_BLACK, 0.5)

func _process(delta):
	if Global.curr_inspectable and Global.curr_inspectable.inspecting: return
	camera.position = lerp(camera.position, DEFAULT_CAMERA_POSITION, delta * DEFUALT_CAMERA_SNAP)
	
	# calc camera lean
	#if not Settings.get_setting("motion_sickness"):
	
	var lean_dir : Vector2 = (-cursor.target_offset) * lean_speed
	
	target_lean.x = clamp(lean_dir.x - sign(lean_dir.x) * lean_deadzone.x, -max_lean.x, max_lean.x) if abs(lean_dir.x) > lean_deadzone.x else 0.0
	target_lean.y = clamp(lean_dir.y - sign(lean_dir.y) * lean_deadzone.y, -max_lean.y, max_lean.y) if abs(lean_dir.y) > lean_deadzone.y else 0.0
	
	camera.rotation.x = lerp_angle( camera.rotation.x, deg_to_rad(target_lean.y), snap_cursor * delta)
	camera.rotation.y =  lerp_angle(camera.rotation.y, deg_to_rad(target_lean.x), snap_cursor * delta)
	camera.rotation.z = lerp_angle(camera.rotation.z, 0.0, delta * DEFUALT_CAMERA_SNAP)
	
	var edge_dist : float = Util.window_center.x - abs(cursor.target_offset.x)
	if edge_dist < cursor_turn_dist: 
		rotate_to(90 * sign(-cursor.target_offset.x))
		cursor.target_offset.x *= -1
		cursor.target_offset.x += sign(-cursor.target_offset.x) * cursor_turn_dist
	
	
	# test for grabbable items
	var cursor_normal : Vector3 = camera.project_ray_normal(cursor.position); # get where the plr is looking
	cursor_normal = cursor_normal.rotated(Vector3.UP, -camera.global_rotation.y) # correct for parent rotation
	cursor_raycast.target_position = cursor_normal * MAX_GRAB_DIST
	cursor_raycast.force_raycast_update()
	can_cook = false
	if cursor_raycast.is_colliding() and cursor_raycast.enabled:
		var area : Area3D = cursor_raycast.get_collider()
		if area is Interactable:
			if Global.interactable: Global.interactable.set_hover(false)
			area.set_hover(true)
			if area is GrabbableItem and not area.interact.is_connected(_on_grabbable_item_click):
				area.interact.connect(_on_grabbable_item_click)
		#prints(can_cook)
		
		if area.is_in_group("cook") and held_item:
			if Item.ItemModifiers.COOKED in held_item.modifier_include and not held_item.modifiers[Item.ItemModifiers.COOKED]:
				UI.set_tooltip("Cook [color=" + held_item.color.to_html(false) + "]" + held_item.display_name)
				can_cook = true
			else:
				UI.set_tooltip("Can't cook [color=" + held_item.color.to_html(false) + "]" + held_item.display_name)
		
		if area.is_in_group("map"):
			if Global.time_advancing:
				UI.set_tooltip("[color=" + Global.COLORS["boring"].to_html(false) + "]Map")
			else:
				UI.set_tooltip("Map")
				if Input.is_action_just_pressed("pick_up"):
					move_to_loc(Location.MAP)
		
		
		if area.is_in_group("engine"):
			UI.set_tooltip("Engine Room")
			if Input.is_action_just_pressed("pick_up"):
				move_to_loc(Location.ENGINE)
		
		if area.is_in_group("main"):
			UI.set_tooltip("Selling Floor")
			if Input.is_action_just_pressed("pick_up"):
				move_to_loc(Location.MAIN)
	
	if (not cursor_raycast.is_colliding() or not cursor_raycast.get_collider() is Interactable) and Global.interactable:
		Global.interactable.set_hover(false)
	
	var cursor_img : TextureRect = cursor.cursor_img
	if held_item:
		cursor_img.modulate = Color.WHITE
		cursor_img.texture = held_item.cursor_texture
		cursor_img.scale = Vector2.ONE * held_item.cursor_scale
		#if held_item.modifiers[Item.ItemModifiers.COOKED]: 
			#cursor_img.modulate = Color(0.626, 0.626, 0.626, 1.0)
		
	
	else: 
		cursor_img.texture = cursor_default_tex
		cursor_img.scale = Vector2.ONE * cursor_default_scale
	
	
	#rotation.y = lerp_angle(
		#rotation.y,
		#deg_to_rad(target_rotation),
		#1.0 - exp(-turn_speed * delta)
	#)

enum Location {
	MAIN,
	MAP,
	MAP_SCREEN,
	ENGINE
}

const FOCUS_FOV : float = 75.0
const RELAX_FOV : float = 90.0

const LOCATION_POSITIONS : Dictionary[Location, Vector3] = {
	Location.MAIN: Vector3(0.0268, 1.5594, 0.1391),
	Location.MAP: Vector3(5.3381, 1.5594, 0.1391),
	Location.ENGINE: Vector3(-3.8828, 1.5594, 0.1391)
}

func move_to_loc(loc : Location):
	cursor_raycast.enabled = false
	await UI.transition_in(UI.Transition.FADE_BLACK, 0.5)
	position = LOCATION_POSITIONS[loc]
	Util.tween(camera, "fov", FOCUS_FOV if loc == Location.MAIN else RELAX_FOV, 0.5, Tween.EASE_OUT, Tween.TRANS_CUBIC)
	cursor_raycast.enabled = true
	await UI.transition_out(UI.Transition.FADE_BLACK, 0.5)
	
	#match loc:
		#Location.MAIN:
			#
		#Location.MAP:
			#pass
		#Location.ENGINE:
			#pass
