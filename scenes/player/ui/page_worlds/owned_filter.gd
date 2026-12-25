extends Button

@export var world_list: WorldList


func _pressed() -> void:
	await world_list.get_and_show_worlds(
		"",
		{ "creator": (GlobalAccountHandler.get_uuid_from_cache()).to_string() },
	)
