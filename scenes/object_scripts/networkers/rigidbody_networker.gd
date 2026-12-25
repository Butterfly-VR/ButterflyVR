extends NetworkedNode
class_name RigidBodyNetworker

# todo: support client side prediction / simulation of ridigbodies, 
# store position history, and check for matches before correcting 
# (kinda like in local player movement)

@export var target: RigidBody3D

# cant get owner_id in set_networked_values because of double borrow
var cached_owner_id:PackedByteArray

func _ready() -> void:
	target.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	cached_owner_id = owner_id

func _physics_process(_delta: float) -> void:
	cached_owner_id = owner_id

func _get_networked_values() -> Array:
	var values: Array = []
	values.push_back(target.position)
	values.push_back(target.rotation)
	return values


func _set_networked_values(values: Array) -> void:
	if cached_owner_id == (GlobalAccountHandler.get_uuid_from_cache()).backing_storage:
		# todo: apply server corrections when needed
		return
	
	target.freeze = true
	
	target.position = values[0]
	target.rotation = values[1]


func _get_networked_value_type(idx: int) -> TypeHelper.NetworkedValueTypes:
	match idx:
		0:
			return TypeHelper.NetworkedValueTypes.Vector3
		1:
			return TypeHelper.NetworkedValueTypes.Vector3
	return TypeHelper.NetworkedValueTypes.End


func _get_server_priority(_clientid: PackedByteArray) -> int:
	return 10


func _get_client_priority() -> int:
	return 10
