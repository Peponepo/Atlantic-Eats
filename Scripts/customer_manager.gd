extends Node3D
class_name CustomerManager

const CUSTOMER = preload("res://Scenes/customer.tscn")

@export_category("Queue")
@export var queue_direction : Vector3 = Vector3(0.0, 0.0, -1.0)
@export var queue_spacing : float = 2.0

@export_category("Path")
@export var spawn_offset : Vector3 = Vector3(18.0, 0.0, 0.0)
@export var rest_offset : Vector3 = Vector3(1.0, 0.0, 0.3)
@export var min_spawn : Marker3D
@export var front : Marker3D

var customer_queue : Array[Customer]
var prev_customers : Array[String]
var hold_line : bool = false

var current_ask : Array[Item]
var front_customer : Customer:
	get():
		return customer_queue[0] if customer_queue.size() > 0 else null


func _ready() -> void:
	Global.customer_manager = self
	add_new_customer("level1")
	add_new_customer("level1")
	add_new_customer("level1")
	add_new_customer("level1")
	add_new_customer("level1")
	add_new_customer("level1")
	add_new_customer("level1")
	add_new_customer("level1")

func _process(delta: float) -> void:
	var pos : Vector3 = front.position
	var rng : RandomNumberGenerator = RandomNumberGenerator.new()
	if (not front_customer or hold_line): return
	rng.seed = front_customer.get_instance_id()
	for customer : Customer in customer_queue:
		if customer == front_customer:
			customer.movement_target = pos
			pos += queue_direction.normalized() * queue_spacing
			continue
		
		# intentionally using biased randf_range to make it so that npcs tend to rest on the extreme sides of the line so you see whats coming next
		customer.movement_target = pos + Vector3(rng.randf_range(-1,1), rng.randf_range(-1,1), rng.randf_range(-1,1)).normalized() * rest_offset
		pos += queue_direction.normalized() * queue_spacing
	
	if not front_customer.moving and not front_customer.talking:
		current_ask = front_customer.items
		front_customer.talk("request")

func add_new_customer(pool : String) -> void:
	var pos : Vector3 = min_spawn.position + spawn_offset * (randi_range(0, 1) * 2 - 1)
	var inst : Customer = CUSTOMER.instantiate()
	inst.position = pos
	inst.customer_pool = pool
	customer_queue.append(inst)
	add_child(inst)

var anything_submitted_correct : bool = false
var anything_submitted_imperfect : bool = false
func submit_item(item : Item):
	if current_ask.size() == 0 : return
	print("item submitted: ", item.item_id)
	if item.has_modifier(Item.ItemModifiers.SPOILED): 
		complete_customer("bad")
		return
	
	for asked_item_index : int in current_ask.size():
		var asked_item : Item = current_ask[asked_item_index]
		
		
		if item.equals(asked_item, true):
			current_ask.remove_at(asked_item_index)
			if current_ask.size() == 0:
				if anything_submitted_imperfect: complete_customer("okay")
				else : complete_customer("good")
			else:
				anything_submitted_correct = true
				front_customer.talk("feedback")
			
			return
		
		elif item.equals(asked_item, false):
			current_ask.remove_at(asked_item_index)
			print("not really")
			
			if current_ask.size() == 0:
				complete_customer("okay")
			else:
				
				anything_submitted_imperfect = true
				front_customer.talk("feedback")
				
			#complete_customer("okay")
			return
	
	if anything_submitted_correct and not anything_submitted_imperfect:
		complete_customer("okay")
	else:
		complete_customer("bad")
	


func complete_customer(end_catagory : String):
	assert(front_customer != null, "No customers to complete")
	current_ask = []
	anything_submitted_correct = false
	anything_submitted_imperfect = false
	front_customer.talk("closer_" + end_catagory)
	var to_move : Customer = customer_queue.pop_front()
	hold_line = true
	await Util.sleep(0.5)
	hold_line = false
	to_move.movement_target = front.position + spawn_offset * (randi_range(0, 1) * 2 - 1)
	
