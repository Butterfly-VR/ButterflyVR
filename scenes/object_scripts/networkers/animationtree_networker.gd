extends NetworkedNode
class_name AnimationTreeNetworker
# todo: redo once conditional encoding is supported

const MAX_BODY_LENGTH:int = 400

@export var target: AnimationTree

# cant get owner_id in set_networked_values because of double borrow
var cached_owner_id:PackedByteArray
var last_sent_parameters:Dictionary[String, PackedByteArray]


class AnimationNodeStateMachinePatch:
	var current_node:String
	var play_position:float
	var is_fading:bool


class DecoderState:
	var buffer:PackedByteArray
	var pointer:int

func encode_string(input:String) -> PackedByteArray:
	var result:PackedByteArray = PackedByteArray()
	var str_bytes:PackedByteArray = input.to_utf8_buffer()
	if str_bytes.size() < 255:
		result.push_back(0)
		result.push_back(str_bytes.size())
	else:
		result.push_back(1)
		# not sure if this is the cleanest way to do this
		result.append_array(PackedInt64Array([str_bytes.size()]).to_byte_array())
	result.append_array(str_bytes)
	return result

func decode_string(state:DecoderState) -> String:
	var length_hint:int = state.buffer.decode_u8(state.pointer)
	state.pointer += 1
	var length:int
	if length_hint == 0:
		length = state.buffer.decode_u8(state.pointer)
		state.pointer += 1
	else:
		length = state.buffer.decode_u64(state.pointer)
		state.pointer += 8

	var result:String = state.buffer.slice(state.pointer, state.pointer + length).get_string_from_utf8()
	state.pointer += length
	return result

func encode_variant(item:Variant) -> PackedByteArray:
	match typeof(item):
		TYPE_NIL:
			return PackedByteArray([0])
		TYPE_BOOL:
			var result:PackedByteArray = PackedByteArray()
			result.push_back(1)
			@warning_ignore("unsafe_cast")
			result.push_back(item as bool as int)
			return result
		TYPE_FLOAT:
			var result:PackedByteArray = PackedByteArray()
			result.push_back(2)
			@warning_ignore("unsafe_cast")
			result.append_array(PackedFloat64Array([item as float]).to_byte_array())
			return result
		TYPE_INT:
			var result:PackedByteArray = PackedByteArray()
			result.push_back(3)
			@warning_ignore("unsafe_cast")
			result.append_array(PackedInt64Array([item as int]).to_byte_array())
			return result
		TYPE_STRING:
			var result:PackedByteArray = PackedByteArray()
			result.push_back(4)
			@warning_ignore("unsafe_cast")
			result.append_array(encode_string(item as String))
			return result
		TYPE_VECTOR2:
			var result:PackedByteArray = PackedByteArray()
			@warning_ignore("unsafe_cast")
			var vec:Vector2 = item as Vector2
			result.push_back(5)
			result.append_array(PackedFloat32Array([vec.x, vec.y]).to_byte_array())
			return result

		TYPE_OBJECT:
			var object:Object = item
			match object.get_class():
				"AnimationNodeObserverBlendSpace":
					return PackedByteArray()
				"AnimationNodeObserverTransition":
					return PackedByteArray()
				"AnimationNodeObserverOneShot":
					return PackedByteArray()
				"AnimationNodeStateMachinePlayback":
					var result:PackedByteArray = PackedByteArray()
					result.push_back(6)
					@warning_ignore("unsafe_cast")
					var playback:AnimationNodeStateMachinePlayback = item
					result.append_array(encode_string(playback.get_current_node()))
					result.append_array(PackedFloat64Array([playback.get_current_play_position()]).to_byte_array())
					result.push_back(playback.get_fading_from_play_position() != 0)
					return result
				_:
					push_warning("tried to encode unknown class %s as parameter" % object.get_class())
					return PackedByteArray()

		_:
			push_warning("tried to encode parameter with unexpected type %s" % typeof(item))
			return PackedByteArray()

func decode_variant(state:DecoderState) -> Variant:
	var identifier:int = state.buffer.decode_u8(state.pointer)
	state.pointer += 1
	match identifier:
		0:
			return null
		1:
			var result:bool = state.buffer.decode_u8(state.pointer) as bool
			state.pointer += 1
			return result
		2:
			var result:float = state.buffer.decode_double(state.pointer)
			state.pointer += 8
			return result
		3:
			var result:float = state.buffer.decode_s64(state.pointer)
			state.pointer += 8
			return result
		4:
			return decode_string(state)
		5:
			var result:Vector2 = Vector2(state.buffer.decode_float(state.pointer), state.buffer.decode_float(state.pointer + 4))
			state.pointer += 8
			return result
		6:
			var result:AnimationNodeStateMachinePatch = AnimationNodeStateMachinePatch.new()
			result.current_node = decode_string(state)
			result.play_position = state.buffer.decode_s64(state.pointer)
			state.pointer += 8
			result.is_fading = state.buffer.decode_u8(state.pointer) as bool
			state.pointer += 1
			return result
		_:
			push_warning("tried to decode unknown variant identifier")
			return null

func _get_networked_values() -> Array:
	var value: PackedByteArray = PackedByteArray()

	for property_values:Dictionary[String, Variant] in target.get_property_list():
			@warning_ignore("unsafe_cast")
			var property_name:String = property_values.name as String
			if !(property_name).begins_with("parameters/"):
				continue

			var buffer:PackedByteArray = encode_variant(target[property_name])

			if buffer.is_empty():
				continue

			if value.size() + buffer.size() > MAX_BODY_LENGTH:
				break

			if last_sent_parameters.has(property_name) and \
					buffer == last_sent_parameters[property_name]:
				continue

			last_sent_parameters[property_name] = buffer

			value.append_array(encode_string(property_name))
			value.append_array(buffer)

	return [value]

func _physics_process(_delta: float) -> void:
	cached_owner_id = owner_id

func _set_networked_values(values: Array) -> void:
	if cached_owner_id == (GlobalAccountHandler.get_uuid_from_cache()).backing_storage:
		# todo: apply server corrections when needed
		return
	
	var state:DecoderState = DecoderState.new()
	state.buffer = values[0]
	while state.pointer < state.buffer.size():
		var target_property:String = decode_string(state)
		var value:Variant = decode_variant(state)
		
		if !target_property.begins_with("parameters/"):
			push_error("got bad property path for animation tree")
			return
		
		if value is AnimationNodeStateMachinePatch:
			var patch:AnimationNodeStateMachinePatch = value
			var target_node:AnimationNodeStateMachinePlayback = target[target_property]
			if target_node.get_current_node() != patch.current_node:
				if patch.is_fading:
					target_node.travel(patch.current_node)
				else:
					target_node.start(patch.current_node)
			if target_node.get_current_play_position() - patch.play_position > 3:
				target.advance(target_node.get_current_play_position() - patch.play_position)
		else:
			target.set(target_property, value)


func _get_networked_value_type(idx: int) -> TypeHelper.NetworkedValueTypes:
	match idx:
		0:
			return TypeHelper.NetworkedValueTypes.ByteArray
	return TypeHelper.NetworkedValueTypes.End


func _get_server_priority(_clientid: PackedByteArray) -> int:
	return 100


func _get_client_priority() -> int:
	return 100
