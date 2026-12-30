extends Node3D
class_name NamePlate

const BASE_MESSAGE_SCALING: float = 0.002

@export var player_access: PlayerAccess
var id: PackedByteArray


func _ready() -> void:
	id = player_access.networker.owner_id

	GlobalPersistanceHandler.register_value("settings", "ui", "3d_nameplate_scale", 1.0)
	GlobalPersistanceHandler.listen_for_entry("settings", "ui", "3d_nameplate_scale").connect(
		on_scale_change
	)

	set_player_name(await APIHelper.get_username(UUID.from_bytes(id)))


func on_scale_change(new_scale: float) -> void:
	@warning_ignore("unsafe_property_access")
	get_child(0).pixel_size = BASE_MESSAGE_SCALING * new_scale


func set_player_name(player_name: String) -> void:
	@warning_ignore("unsafe_property_access")
	get_child(0).text = player_name
