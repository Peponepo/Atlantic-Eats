extends Node3D
class_name CustomerManager

const CUSTOMER = preload("res://Scenes/customer.tscn")

@export_category("Queue")
@export var queue_direction : Vector3 = Vector3(0.0, 0.0, -1.0)
@export var queue_spacing : float = 2.0

@export_category("Path")
@export var spawn_offset : Vector3 = Vector3(18.0, 0.0, 0.0)
@export var min_spawn : Marker3D
@export var front : Marker3D

var customer_queue : Array[Customer]
var prev_customers : Array[String]

var current_ask : Array[Item]

func _ready() -> void:
	Global.customer_manager = self
	add_new_customer("level1")

func _process(delta: float) -> void:
	var pos : Vector3 = front.position
	for customer : Customer in customer_queue:
		customer.movement_target = pos
		pos += queue_direction.normalized() * queue_spacing
	
	if customer_queue.size() > 0:
		var front_customer : Customer = customer_queue[0]
		if not front_customer.moving and not front_customer.talking:
			front_customer.talk("request")

func add_new_customer(pool : String) -> void:
	var pos : Vector3 = min_spawn.position + spawn_offset * (randi_range(0, 1) * 2 - 1)
	var inst : Customer = CUSTOMER.instantiate()
	inst.position = pos
	inst.customer_pool = pool
	customer_queue.append(inst)
	add_child(inst)

func submit_item(item : Item):
	pass
