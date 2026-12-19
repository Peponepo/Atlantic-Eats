extends Node

const DEFAULT_SETTINGS : Dictionary = {
	"Accessability" : {
		"motion_sickness" : true
	}
}

var settings : Dictionary
var remembered_settings : Dictionary

func _ready() -> void:
	settings = File.load_var("settings", DEFAULT_SETTINGS.duplicate(true))
	load_settings()

func load_settings():
	pass # do settings init stuff here

func remember_settings():
	remembered_settings = settings.duplicate(true)

func recall_settings():
	settings = remembered_settings.duplicate(true)
	File.save_var("settings", settings)

## returns true if the setting was already set to that value
func set_setting(option : String, to : Variant) -> bool:
	var set_already : bool = false
	for key : String in settings.keys():
		if settings[key].has(option):
			set_already = settings[key][option] == to
			settings[key][option] = to
	
	File.save_var("settings", settings)
	return set_already

func get_setting(option : String) -> Variant:
	for key : String in settings.keys():
		if settings[key].has(option):
			return settings[key][option]
	
	return null
