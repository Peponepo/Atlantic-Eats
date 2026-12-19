extends Node3D
class_name Customer

#### CUSTOMER AND DIALOG WRITING
const CUSTOMER_POOL : Dictionary = {
	"level1" : { # the name of the level internally, never shown to the player - could just be incramental (e.g. level1, level2, etc...)
		# the chance of each item to be picked - so with {"cigs" : 2.0, "energy" : 1.0, "shake" : 1.0}, cigs will appear as a request about twice as often as energy drinks or shakes 
		"item_weights" : {
			"cigs" : 2.0, 
			"bull_energy" : 1.0, 
			"lev_energy" : 1.0,
			"chips_blue" : 0.333,
			"chips_purple" : 0.333,
			"chips_red" : 0.333,
			"tacs" : 1.0,
			"gummies" : 1.0,
			"sour_gummies" : 1.0,
			"feshener_sandalwood" : 0.333,
			"feshener_beach_breeze" : 0.333,
			"freshener_sundrunk" : 0.333,
			"soda" : 1.0,
			"shake" : 1.0,
			"coffee" : 1.0,
			"fish_fillet" : 1.0,
			"hotdog" : 1.0
		}, 
		
		# the minimum and maximum amount of time in seconds the customer will wait, will be randomized
		"patience" : [30.0, 45.0], 
		
		# the percentage chance an item has to gain the quality, ommited values are given a 0% chance, so with {Item.ItemModifiers.COOKED : 30}, theres a 30% that *if an item can be cooked* it will be
		#"chances" : {Item.ItemModifiers.COOKED : 80}, 
		
		# the game will pick a random customer from this pool to spawn in whenever a customer is made
		"customers" : { 
			"test_customer1" : { # the customers name internally
				# texture of the customer, can be set by dragging the desired image from the left while holding ctrl into here
				"texture" : preload("uid://dap7hgcmqye6r"), 
				
				# how fast the customer moves, would recomend to multiply the default walk speed
				"walk_speed" : DEFAULT_WALK_SPEED * 0.6,
				
				# invalid dialog options /items that the customer will never pick/ask for - valid starts are "opener:", "request:", "closer_good:", "closer_okay:", "closer:bad", and "item:" - with the id of the dialog option or item after
				"limits" : ["request:demanding", "closer_good:suck", "item:cigs", "request:crazy"]
			},
			"test_customer2" : {
				"texture" : preload("uid://bl5phxfqmpm8q"),
				"walk_speed" : DEFAULT_WALK_SPEED,
				"limits" : ["request:polite", "closer_good:hungry", "request:crazy"]
			},
			"test_customer3" : {
				"texture" : preload("uid://e0feyrbmfrri"),
				"walk_speed" : DEFAULT_WALK_SPEED,
				"limits" : ["closer_good:whatever", "request:crazy"]
			}
		},
		"dialog" : {
			"opener" : {
				"direct": "Hey, gimme [request]!!",
				"hesitant": "I would like... umm... uhh... [request]",
				"mad" : "Just give me [request] or whatever."
			},
			"request" : {
				"polite" : "[a] [item] and [a] [item]",
				"demanding" : "[a] [item]. now",
				"crazy" : "NOTHING!! I WANT, NOTHING!"
			},
			"closer_good" : {
				"thanks" : "Thanks!",
				"hungry" : "Ugh that looks so good",
				"whatever" : "thank u or whatever."
			}, 
			"closer_okay" : {
				"guess" : "okay i guess...",
				"ordered" : "not really what I ordered :P"
			}, 
			"closer_bad" : {
				"thanks" : "What the fweek?!",
				"suck" : "U suck!",
				"whatever" : "Whatever."
			},
			"closer_time" : {
				"forever" : "can't wait forever...",
				"slow_food" : "more like slow food...",
				"whatever" : "Whatever."
			}, 
		}
	}
}

### CUSTOMER LOGIC
const DEFAULT_WALK_SPEED : float = 2.0 * 10.0
const ACCEL : float = 1.0
const DIST_MAX : float = 0.05

@onready var sprite: Sprite3D = %Sprite
@onready var animations: AnimationPlayer = %Animations
@onready var text_animations: AnimationPlayer = %TextAnimations
@onready var dialog_box: RichTextLabel = %DialogBox
@onready var slurp_pos: Marker3D = %SlurpPos

var movement_target : Vector3 = Vector3.ZERO
var walk_speed : float = DEFAULT_WALK_SPEED
var speed : float = 0.0

var customer_pool : String = ""
var customer_exclude : Array[String]

var customer : String
var request : String
var closer_good : String
var closer_okay : String
var closer_bad : String
var closer_time : String
var items : Array[Item]
var patience : float

var talking : bool = false
var moving : bool:
	get():
		return position.distance_to(movement_target) > DIST_MAX

var leaving : bool = false

func _ready() -> void:
	if customer_pool == "" : return
	generate_customer(customer_pool, customer_exclude)
	UI.dialog_bubble_shown.connect(_on_dialog_bubble_shown)

func _process(delta: float) -> void:
	if talking:
		if Global.customer_manager.front_customer == self: 
			patience -= delta
			if patience <= 0:
				Global.customer_manager.complete_customer("time")
	
	elif moving:
		speed = lerpf(speed, walk_speed, delta * ACCEL)
		if not animations.current_animation == "walk": animations.play("walk", 0.5)
		position += speed * position.direction_to(movement_target) * delta
	
	else: 
		if leaving: queue_free()
		if not animations.current_animation == "idle": animations.play("idle", 0.25)
		speed = 0.0

func talk(dialog_catagory : String):
	talking = true
	animations.play("talk")
	if get(dialog_catagory): 
		dialog_box.text = get(dialog_catagory)
		text_animations.play("appear")
		if dialog_catagory == "request" : UI.set_dialog(request, global_position + Vector3.UP)
	
	await Util.animation_finished(animations)
	match(dialog_catagory):
		"closer_good", "closer_okay", "closer_bad", "closer_time": 
			UI.set_dialog(get(dialog_catagory), global_position + Vector3.UP)
			leave()
		
		_: if animations.current_animation != "walk": animations.play("idle", 0.25)

func leave():
	talking = false
	animations.play("walk", 0.5)
	await Util.sleep(3.0)
	leaving = true




## used to create the data for a new customer, the [param pool] is the first key in CUSTOMER_POOL, 
## based on which level we are currently in, and [param exclude] is an array of item ids to ignore when selecting items
func generate_customer(pool : String, exclude : Array[String]) -> void:
	var new_customer : String
	for i : int in 100:
		new_customer = CUSTOMER_POOL[pool]["customers"].keys().pick_random()
		if not new_customer in exclude : break
	
	var customer_data : Dictionary = CUSTOMER_POOL[pool]["customers"][new_customer]
	var limits : Array = customer_data["limits"].duplicate()# CUSTOMER_POOL[pool]["limits"].duplicate()
	
	var new_opener : String = pick_random_dialog(pool, "opener", limits)
	var new_request : String = pick_random_dialog(pool, "request", limits)
	var new_closer_good : String = pick_random_dialog(pool, "closer_good", limits)
	var new_closer_okay : String = pick_random_dialog(pool, "closer_okay", limits)
	var new_closer_bad : String = pick_random_dialog(pool, "closer_bad", limits)
	var new_closer_time : String = pick_random_dialog(pool, "closer_time", limits)
	
	new_opener = new_opener.replace("[request]", new_request)
	var splits : PackedStringArray = new_opener.split("[item]")
	var full_request : String = ""
	
	var picks : Array = []
	for limit : String in limits:
		if limit.begins_with("item"):
			picks.append(limit.split(":")[1])
	
	var new_items : Array[Item] = []
	for split_index : int in range(splits.size()):
		full_request += splits[split_index]
		if splits.size() == split_index + 1: break
		
		var pick : Item = Item.pick_random_item(picks, CUSTOMER_POOL[pool]["item_weights"])
		picks.append(pick.item_id)
		new_items.append(pick)
		
		#for mod : Item.ItemModifiers in Item.ItemModifiers.values():
			#if pick.modifiers[mod]:
				#full_request +=  "[color=" + Global.COLORS["interesting"].to_html(false)  + "]" + Item.ITEM_MODIFIER_LABELS[mod] + "[/color] "
		
		full_request += "[color=" + pick.color.to_html(false)  + "]" + pick.display_name + "[/color]"
		if full_request.find("[a]") != -1:
			# replace any occurences of the [a] flag in the dialog with "a" or "an" depending on if the following word starts with a vowel
			
			full_request = full_request.replace("[a]", "an" if pick.item_id[0] in "aeiouAEIOU" else "a") 
	
	print(self, " : ", request)
	# set all the values
	customer = new_customer
	patience = Util.randf_array(CUSTOMER_POOL[pool]["patience"])
	sprite.texture = customer_data["texture"]
	walk_speed = customer_data["walk_speed"]
	request = full_request
	closer_good = new_closer_good
	closer_okay = new_closer_okay
	closer_bad = new_closer_bad
	closer_time = new_closer_time
	items = new_items


## this picks a random dialog option from a key [param section] in DIALOG_POOL, while making sure that it isnt any of the [param limits] provided 
func pick_random_dialog(pool : String, section : String, limits : Array) -> String:
	var out : String
	var available_selections : Array = CUSTOMER_POOL[pool]["dialog"][section].keys()
	for i : int in range(available_selections.size()):
		out = available_selections.pop_at(randi_range(0, available_selections.size() - 1))
		if not section + ":" + out in limits: break
		assert(available_selections.size() != 0, "could not make dialog selection")
	
	return CUSTOMER_POOL[pool]["dialog"][section][out]

func _on_dialog_bubble_shown(shown : bool, left : bool):
	if Global.customer_manager.front_customer == self and not text_animations.is_playing():
		if shown: text_animations.play("hideL" if left else "hideR")
		else: text_animations.play_backwards("hideR" if left else "hideL")
