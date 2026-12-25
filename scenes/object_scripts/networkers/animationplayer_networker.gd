extends NetworkedNode
class_name AnimationPlayerNetworker

@export var target: AnimationPlayer

# cant get owner_id in set_networked_values because of double borrow
var cached_owner_id:PackedByteArray

# used for sending values
var start_time:int
var last_animation:String

# used for setting values
var first_set:bool = true

func _ready() -> void:
	start_time = Time.get_ticks_msec()
	last_animation = target.current_animation

func _physics_process(_delta: float) -> void:
	cached_owner_id = owner_id
	if target.current_animation != last_animation:
		start_time = Time.get_ticks_msec()
		last_animation = target.current_animation

func _get_networked_values() -> Array:
	var values: Array = []
	values.push_back(target.active)
	values.push_back(target.speed_scale)
	values.push_back(target.current_animation as String)
	values.push_back(target.is_playing())
	values.push_back((Time.get_ticks_msec() - start_time) / 1000.0)
	return values


func _set_networked_values(values: Array) -> void:
	if cached_owner_id == (GlobalAccountHandler.get_uuid_from_cache()).backing_storage:
		# todo: apply server corrections when needed
		return
	
	target.active = values[0]
	target.speed_scale = values[1]
	
	var new_animation:bool = false
	if target.current_animation != values[2]:
		@warning_ignore("unsafe_cast")
		if (values[2] as String).is_empty():
			target.stop()
		else:
			@warning_ignore("unsafe_cast")
			target.play(values[2] as String)
		new_animation = true
	
	@warning_ignore("unsafe_cast")
	if (first_set or new_animation) and (values[3] as bool):
		match target.get_animation(target.current_animation).loop_mode:
			Animation.LoopMode.LOOP_NONE:
				@warning_ignore("unsafe_cast")
				target.seek(values[3] as float)
			Animation.LoopMode.LOOP_LINEAR:
				@warning_ignore("unsafe_cast")
				target.seek(wrapf(values[3] as float, 0, target.current_animation_length))
			Animation.LoopMode.LOOP_PINGPONG:
				@warning_ignore("unsafe_cast")
				target.seek(pingpong(values[3] as float, target.current_animation_length))
			_:
				push_warning("unexpected loop mode on animation")
	first_set = false


func _get_networked_value_type(idx: int) -> TypeHelper.NetworkedValueTypes:
	match idx:
		0:
			return TypeHelper.NetworkedValueTypes.Bool
		1:
			return TypeHelper.NetworkedValueTypes.Float32
		2:
			return TypeHelper.NetworkedValueTypes.String
		3:
			return TypeHelper.NetworkedValueTypes.Bool
		4:
			return TypeHelper.NetworkedValueTypes.Float32
	return TypeHelper.NetworkedValueTypes.End


func _get_server_priority(_clientid: PackedByteArray) -> int:
	if last_animation != target.current_animation:
		return 1000
	else:
		return 5


func _get_client_priority() -> int:
	if last_animation != target.current_animation:
		return 1000
	else:
		return 5
