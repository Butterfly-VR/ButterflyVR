extends CCKMarker
class_name InteractableTriggerMarker


func setup(
	values: Dictionary[String, Variant],
	target: Node,
	state: SetupHelpers.SetupState,
	root: Node,
) -> void:
	@warning_ignore("unsafe_cast")
	if !PathHelper.is_path_good(target, root, values["hitbox"] as String):
		return
	
	@warning_ignore("unsafe_cast")
	var hitbox: CollisionObject3D = target.get_node(values["hitbox"] as String)
	hitbox.collision_layer = hitbox.collision_layer | 4

	var collider_values: Dictionary[String, Variant] = { }
	@warning_ignore("unsafe_cast")
	collider_values["max_click_distance"] = values["max_click_distance"] as float
	collider_values["target"] = target
	@warning_ignore("unsafe_cast")
	collider_values["networked"] = values["networked"] as bool
	@warning_ignore("unsafe_cast")
	collider_values["holdable"] = values["holdable"] as bool
	collider_values["secret"] = GlobalSecretHandler.get_trusted_key()

	@warning_ignore("unsafe_cast")
	if values.has("highlight_mesh"):
		@warning_ignore("unsafe_cast")
		if !PathHelper.is_path_good(target, root, values["highlight_mesh"] as String):
			return

		@warning_ignore("unsafe_cast")
		var highlight_mesh: MeshInstance3D = target.get_node(values["highlight_mesh"] as String)

		var new_node: Highlighter = Highlighter.new()
		highlight_mesh.add_child(new_node)
		new_node.geometry = highlight_mesh
		new_node.setup()

		hitbox.set_meta("highlighter", new_node)

	hitbox.set_meta("interactable_info", collider_values)
	
	var handler: ObjectEventHandler = state.state["event_handler"]
	@warning_ignore("unsafe_cast")
	handler.register_trigger(
		ObjectEventHandler
		.InteractableTrigger
		.create(
			hitbox,
			values["active"] as bool,
			values["custom_parameters"] as Array,
			values["targets"] as Array[PackedByteArray],
		)
	)


func perform_migrations(values: Dictionary[String, Variant]) -> Dictionary[String, Variant]:
	var current_version: String = get_current_version_string()
	match values["version"]:
		current_version:
			return values
		_:
			@warning_ignore("unsafe_cast")
			push_error(
				"had no valid migration for %s version %s. content may be broken" \
						% [get_name(), values["version"] as String]
			)
			return values


func get_current_version_string() -> String:
	return "1"


func get_name() -> String:
	return "InteractableTrigger"


func supports_multiple_copies() -> bool:
	return true


func is_allowed_on(_object_type: TypeHelper.ObjectType) -> bool:
	return true
