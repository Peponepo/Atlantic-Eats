extends Interactable
class_name ItemStore

const TAG_EMPTY = "Store items here"
const TAG_FILLABLE = "Store [item]"
const TAG_TAKEABLE = "Pick up [item]"
const TAG_SWAP = "Swap for [item]"

const SPOIL_TIMES : Dictionary = {
	"fish_fillet" : 10.0,
	"hotdog" : 180.0
}

@export var spoil_gradient : Gradient

@onready var sprite: Sprite3D = %Sprite
@onready var flies: CPUParticles3D = $Flies

var held_item : Item = null
var spoil_active : bool = true

func _ready() -> void:
	set_tag(TAG_EMPTY)
	flies.emitting = false

func _process(delta: float) -> void:
	if spoil_active and held_item and held_item.spoil_timer > 0:
		held_item.spoil_timer -= delta
		sprite.modulate = spoil_gradient.sample(1.0 - held_item.spoil_timer / SPOIL_TIMES[held_item.item_id])
		if held_item.spoil_timer < 0.0:
			held_item.spoil_timer = -1.0
			if held_item:
				held_item.apply_modifier(Item.ItemModifiers.SPOILED)
	
	if held_item and held_item.modifiers[Item.ItemModifiers.SPOILED]:
		sprite.modulate = spoil_gradient.sample(1.0)
		flies.emitting = true
	
	else:
		flies.emitting = false
	
	super(delta)

func _on_interact(_obj : Interactable):
	var player_item : Item = Global.player.held_item
	if player_item:
		Global.player.held_item = held_item
		set_held_item(player_item)
	
	elif held_item:
		Global.player.held_item = held_item
		set_held_item(null)
	
	update_tag()

func _on_hover() -> void:
	update_tag()

func set_held_item(to : Item):
	held_item = to
	if held_item:
		sprite.texture = held_item.world_texture
		sprite.scale = Vector3.ONE * held_item.world_scale * DEFAULT_SCALE
		start_spoil(held_item)
	
	else:
		sprite.texture = null

func start_spoil(item : Item):
	if item.item_id in SPOIL_TIMES.keys() and held_item.spoil_timer < 0:
		print("start spoil")
		held_item.spoil_timer = SPOIL_TIMES[item.item_id]

func update_tag():
	var player_item : Item = Global.player.held_item
	if player_item:
		if held_item:
			set_tag(TAG_SWAP.replace("[item]", "[color=" + held_item.color.to_html(false) + "]" + held_item.display_name))
		else:
			set_tag(TAG_FILLABLE.replace("[item]", "[color=" + player_item.color.to_html(false) + "]" + player_item.display_name))
	else:
		if held_item:
			set_tag(TAG_TAKEABLE.replace("[item]", "[color=" + held_item.color.to_html(false) + "]" + held_item.display_name))
		else:
			set_tag(TAG_EMPTY)
