class_name Item

var item_id : String = ""
var display_name : String = ""
var modifiers : Dictionary = {}

var world_texture : Texture2D = Texture2D.new()
var world_scale : float = 1.0

var cursor_texture : Texture2D = Texture2D.new()
var cursor_scale : float = 1.0

var modifier_exclude : Array

enum ItemModifiers {
	COOKED
}

const ITEM_MODIFIER_LABELS : Dictionary[ItemModifiers, String] = {
	ItemModifiers.COOKED : "cooked"
}

## All the items in the game and the data associated with them
const ITEMS : Dictionary[String, Dictionary] = {
	"cigs" : {
		"display_name" : "Marlinboros",
		
		"world_texture" : preload("res://Art/2D/Item/Marlinboros.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/Marlinboros.png"),
		"cursor_scale" : 3.0,
		"modifier_exclude" : [ItemModifiers.COOKED]
	},
	"energy" : {
		"display_name" : "Energy Drink",
		
		"world_texture" : preload("res://Art/2D/Item/energy.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/energy.png"),
		"cursor_scale" : 3.0,
		"modifier_exclude" : [ItemModifiers.COOKED]
	},
	"shake" : {
		"display_name" : "Shake",
		
		"world_texture" : preload("res://Art/2D/Item/shake.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/shake.png"),
		"cursor_scale" : 3.0,
		"modifier_exclude" : []
	}
}

func _init(_item_id : String, _modifiers : Dictionary = {}) -> void:
	item_id = _item_id
	for variable : String in ITEMS["cigs"].keys():
		if self.get(variable) != null:
			set(variable, ITEMS[_item_id][variable])
	
	for mod : ItemModifiers in ItemModifiers.values():
		modifiers[mod] = (not mod in ITEMS[_item_id]["modifier_exclude"]) and _modifiers.has(mod) and _modifiers[mod]
	

## check if this item object and another item object are essentially the same item
func equals(other_item : Item, check_mods : bool = true) -> bool:
	if other_item.item_id != item_id: return false
	if check_mods:
		for mod : ItemModifiers in ItemModifiers.values():
			if modifiers[mod] != other_item.modifiers[mod]:
				return false
	
	return true

## generates a new item request from the item pool, and runs the chances for each based on the chance dictionary
static func pick_random_item(chances : Dictionary, exclude : Array = [], weights : Dictionary = {}) -> Item:
	var item : String = ""
	var available_selections : Array = weights.keys()
	var total_weight : float = 0.0
	for key : String in weights.keys():
		total_weight += weights[key]
	
	while ((item in exclude or item == "") and not (available_selections.size() == 0 or Util.fzero(total_weight))):
		var selection : float = randf_range(0.0, total_weight)
		for key : String in available_selections:
			selection -= weights[key]
			if selection <= 0.0:
				item = key
				
				# here we prep for the next attempt if we need to do it
				available_selections.erase(key)
				total_weight -= weights[key]
				break
	
	var mods : Dictionary
	for modifier : ItemModifiers in chances.keys():
		mods[modifier] = randi_range(1, 100) <= chances[modifier]
		
	var out : Item = Item.new(item, mods)
	return out
