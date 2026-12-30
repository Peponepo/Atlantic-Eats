extends ItemStore
class_name ItemCook

@onready var progress: TextureProgressBar = %Progress

const COOK_EMPTY = "Cook items here"
const COOK_FILLABLE = "Cook [item]"
const COOK_TAKEABLE = "Pick up [item]"
const COOK_SWAP = "Swap for [item]"
const CANT_COOK = "Can't cook [item]"

const COOK_TIMES : Dictionary = {
	"fish_fillet" : 10.0,
	"hotdog" : 180.0
}

const BURN_TIMES : Dictionary = {
	"fish_fillet" : 10.0,
	"hotdog" : 180.0
}

@export var burn_gradient : Gradient
@export var cook_gradient : Gradient

var mod_color : Color = Color.WHITE

func _ready() -> void:
	spoil_active = false
	super()

func _process(delta: float) -> void:
	if held_item and Item.ItemModifiers.COOKED in Item.ITEMS[held_item.item_id]["modifier_include"] and not held_item.has_modifier(Item.ItemModifiers.BURNT):
		start_cook(held_item)
		held_item.cook_timer -= delta
		if held_item.cook_timer < -BURN_TIMES[held_item.item_id]:
			if not held_item.has_modifier(Item.ItemModifiers.BURNT):
				held_item.apply_modifier(Item.ItemModifiers.BURNT)
				sprite.modulate = burn_gradient.sample(1.0)
		
		elif held_item.cook_timer < 0.0:
			prints(held_item.cook_timer, -BURN_TIMES[held_item.item_id])
			if not held_item.has_modifier(Item.ItemModifiers.COOKED):
				held_item.apply_modifier(Item.ItemModifiers.COOKED)
			
			var burn_color : Color = burn_gradient.sample(-held_item.cook_timer / BURN_TIMES[held_item.item_id])
			burn_color.a = clamp(-held_item.cook_timer * 2.0 / BURN_TIMES[held_item.item_id], 0.0, 1.0)
			sprite.modulate = mod_color.blend(burn_color)
		
		progress.value = (clamp(held_item.cook_timer / BURN_TIMES[held_item.item_id], 0.0, 1.0) - 0.5) * 2.0
		progress.tint_under = cook_gradient.sample(clamp(1.0 - held_item.cook_timer / BURN_TIMES[held_item.item_id], 0.0, 1.0))
	
	
	super(delta)

func start_cook(item : Item):
	if item.item_id in COOK_TIMES.keys() and held_item.cook_timer == -INF:
		print("start cook")
		held_item.cook_timer = COOK_TIMES[item.item_id]

func _on_interact(obj : Interactable):
	if not Global.player.held_item or Item.ItemModifiers.COOKED in Item.ITEMS[Global.player.held_item.item_id]["modifier_include"]:
		super(obj)
	else:
		update_tag()
	
	if held_item:
		mod_color = spoil_gradient.sample(1.0 - held_item.spoil_timer / SPOIL_TIMES[held_item.item_id])
		sprite.modulate = mod_color

func _on_hover() -> void:
	super()

func set_held_item(to : Item):
	held_item = to
	if held_item:
		progress.texture_under = Item.ITEMS[held_item.item_id][Item.ItemModifiers.COOKED]
		progress.texture_progress = held_item.world_texture
		sprite.scale = Vector3.ONE * held_item.world_scale * DEFAULT_SCALE
		start_spoil(held_item)
	
	else:
		progress.texture_under = null
		progress.texture_progress = null

func update_tag():
	var player_item : Item = Global.player.held_item
	if player_item:
		if not(Item.ItemModifiers.COOKED in Item.ITEMS[player_item.item_id]["modifier_include"]):
			set_tag(CANT_COOK.replace("[item]", "[color=" + player_item.color.to_html(false) + "]" + player_item.display_name))
		
		elif held_item:
			set_tag(COOK_SWAP.replace("[item]", "[color=" + held_item.color.to_html(false) + "]" + held_item.display_name))
		else:
			set_tag(COOK_FILLABLE.replace("[item]", "[color=" + player_item.color.to_html(false) + "]" + player_item.display_name))
	else:
		if held_item:
			set_tag(COOK_TAKEABLE.replace("[item]", "[color=" + held_item.color.to_html(false) + "]" + held_item.display_name))
		else:
			set_tag(COOK_EMPTY)
