class_name Item

var item_id : String = ""
var display_name : String = ""
var modifiers : Dictionary = {}

var world_texture : Texture2D = Texture2D.new()
var world_scale : float = 1.0

var cursor_texture : Texture2D = Texture2D.new()
var cursor_scale : float = 1.0

var modifier_include : Array
var color : Color

enum ItemModifiers {
	COOKED,
	FILLED,
	SPOILED,
	BURNT
}

const ITEM_MODIFIER_LABELS : Dictionary[ItemModifiers, Array] = {
	ItemModifiers.COOKED : ["-Frozen", "Cooked"],
	ItemModifiers.FILLED : ["-Empty"],
	ItemModifiers.SPOILED : ["-Cooked", "Spoiled"],
	ItemModifiers.BURNT : ["-Cooked", "Burnt"]
}

## All the items in the game and the data associated with them
const ITEMS : Dictionary[String, Dictionary] = {
	"cigs" : {
		"display_name" : "Marlinboro",
		
		"world_texture" : preload("res://Art/2D/Item/Coral_Cigarettes.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/Coral_Cigarettes.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	
	"bull_energy" : {
		"display_name" : "Bullshark",
		
		"world_texture" : preload("res://Art/2D/Item/BullShark.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/BullShark.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "energy"
	},
	"lev_energy" : {
		"display_name" : "Leviathan Energy",
		
		"world_texture" : preload("res://Art/2D/Item/LeviathanEnergy.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/LeviathanEnergy.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "energy"
	},
	"chips_blue" : {
		"display_name" : "Blue Clam Chips",
		
		"world_texture" : preload("res://Art/2D/Item/ClamChips_Blue.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/ClamChips_Blue.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"chips_purple" : {
		"display_name" : "Purple Clam Chips",
		
		"world_texture" : preload("res://Art/2D/Item/ClamChips_Purple.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/ClamChips_Purple.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"chips_red" : {
		"display_name" : "Red Clam Chips",
		
		"world_texture" : preload("res://Art/2D/Item/ClamChips_Red.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/ClamChips_Red.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"tacs" : {
		"display_name" : "Nemo Chews",
		
		"world_texture" : preload("res://Art/2D/Item/NemoChews.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/NemoChews.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"gummies" : {
		"display_name" : "Jellyfish Bites",
		
		"world_texture" : preload("res://Art/2D/Item/JellyfishBites.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/JellyfishBites.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"sour_gummies" : {
		"display_name" : "Seahorse Spawn",
		
		"world_texture" : preload("res://Art/2D/Item/SeahorseSpawn.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/SeahorseSpawn.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"feshener_sandalwood" : {
		"display_name" : "Sandalwood Sea Freshner",
		
		"world_texture" : preload("res://Art/2D/Item/SeaFreshener_Sandalwood.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/SeaFreshener_Sandalwood.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"feshener_beach_breeze" : {
		"display_name" : "Beach Breeze Sea Freshner",
		
		"world_texture" : preload("res://Art/2D/Item/SeaFreshener_BeachBreeze.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/SeaFreshener_BeachBreeze.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"freshener_sundrunk" : {
		"display_name" : "Sundrunk Sea Freshner",
		
		"world_texture" : preload("res://Art/2D/Item/SeaFreshener_Sundrunk.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/SeaFreshener_Sundrunk.png"),
		"cursor_scale" : 3.0,
		"modifier_include" : [],
		
		"text_color" : "item"
	},
	"soda" : {
		"display_name" : "Empty Eel Fizz",
		
		"world_texture" : preload("res://Art/2D/Item/EelFizz_empty.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/EelFizz_empty.png"),
		"cursor_scale" : 3.0,
		
		ItemModifiers.FILLED : preload("res://Art/2D/Item/EelFizz.png"),
		"modifier_include" : [ItemModifiers.FILLED],
		
		"text_color" : "drink"
	},
	"shake" : {
		"display_name" : "Empty Seafoam Shake",
		
		"world_texture" : preload("res://Art/2D/Item/SeafoamShake_Empty.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/SeafoamShake_Empty.png"),
		"cursor_scale" : 3.0,
		
		ItemModifiers.FILLED: preload("res://Art/2D/Item/SeafoamShake.png"),
		"modifier_include" : [ItemModifiers.FILLED],
		
		"text_color" : "drink"
	},
	"coffee" : {
		"display_name" : "Empty Flounder's Coffee",
		
		"world_texture" : preload("res://Art/2D/Item/Flounders_Empty.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/Flounders_Empty.png"),
		"cursor_scale" : 3.0,
		
		ItemModifiers.FILLED: preload("res://Art/2D/Item/Flounders.png"),
		"modifier_include" : [ItemModifiers.FILLED],
		
		"text_color" : "drink"
	},
	"fish_fillet" : {
		"display_name" : "Frozen Fish O' Fillet",
		
		"world_texture" : preload("res://Art/2D/Item/FishOfilet_Frozen.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/FishOfilet_Frozen.png"),
		"cursor_scale" : 3.0,
		
		ItemModifiers.COOKED : preload("res://Art/2D/Item/FishOfilet.png"),
		"modifier_include" : [ItemModifiers.COOKED],
		
		"text_color" : "energy"
	},
	"hotdog" : {
		"display_name" : "Frozen Lobster Dog",
		
		"world_texture" : preload("res://Art/2D/Item/LobsterDog_fr.png"),
		"world_scale" : 1.0,
		
		"cursor_texture" : preload("res://Art/2D/Item/LobsterDog_fr.png"),
		"cursor_scale" : 3.0,
		
		ItemModifiers.COOKED : preload("res://Art/2D/Item/LobsterDog_Cooked.png"),
		"modifier_include" : [ItemModifiers.COOKED],
		
		"text_color" : "energy"
	}
}

const SIMILAR_ITEMS : Array[Array] = [
	["feshener_sandalwood", "feshener_beach_breeze", "freshener_sundrunk"],
	["chips_blue", "chips_purple", "chips_red"]
]

var spoil_timer = -1.0
var cook_timer = -INF

func _init(_item_id : String, _modifiers : Dictionary = {}) -> void:
	item_id = _item_id
	for variable : String in ITEMS["cigs"].keys():
		match variable:
			"text_color":
				color = Global.COLORS[ITEMS[item_id]["text_color"]]
			
			_:
				if self.get(variable) != null:
					set(variable, ITEMS[_item_id][variable])
	
	for mod : ItemModifiers in ItemModifiers.values():
		modifiers[mod] = false
		if (mod in ITEMS[_item_id]["modifier_include"]) and _modifiers.has(mod) and _modifiers[mod]:
			apply_modifier(mod)
	

## check if this item object and another item object are essentially the same item
func equals(other_item : Item, strict : bool = true) -> bool:
	if other_item.item_id != item_id: 
		if not strict:
			for group : Array in SIMILAR_ITEMS:
				if item_id in group and other_item.item_id in group:
					return true
		
		return false
	
	if strict:
		for mod : ItemModifiers in ItemModifiers.values():
			if modifiers[mod] != other_item.modifiers[mod]:
				return false
	
	return true

func apply_modifier(mod : Item.ItemModifiers):
	modifiers[mod] = true
	if ITEMS[item_id].has(mod):
		world_texture = ITEMS[item_id][mod]
		cursor_texture = ITEMS[item_id][mod]
	
	
	for mod_instr : String in Item.ITEM_MODIFIER_LABELS[mod]:
		print(mod_instr)
		if mod_instr.begins_with("-"):
			#print("remove")
			mod_instr = mod_instr.replace("-","")
			#print(mod_instr, ", removing \"", mod_instr + " ", "\" from")
			display_name = display_name.replace(mod_instr + " ", "")
			#print(mod_instr)
		
		else:
			display_name = mod_instr + " " + display_name
	
	return display_name

func has_modifier(modifier : ItemModifiers) -> bool:
	return modifiers[modifier]

## generates a new item request from the item pool, and runs the chances for each based on the chance dictionary
static func pick_random_item(exclude : Array = [], weights : Dictionary = {}) -> Item:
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
	for modifier : ItemModifiers in ItemModifiers.values():
		mods[modifier] = modifier in ITEMS[item]["modifier_include"]
		#mods[modifier] = randi_range(1, 100) <= chances[modifier]
		
	var out : Item = Item.new(item, mods)
	return out
