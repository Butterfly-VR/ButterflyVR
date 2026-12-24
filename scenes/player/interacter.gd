extends RayCast3D

var interactable_handler: InteractableHandler = GlobalWorldHandler.current_world.interactable_handler
var wants_to_interact: bool = false
var is_interacting: bool = false
var last_target_path:String
var last_target_networked:bool = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("player_interact"):
		wants_to_interact = true
	if event.is_action_released("player_interact"):
		wants_to_interact = false
		is_interacting = false


func _physics_process(_delta: float) -> void:
	if wants_to_interact:
		wants_to_interact = false
		force_raycast_update()
		if is_colliding():
			var collider: CollisionObject3D = get_collider()
	
			var collider_info: Dictionary[String, Variant] = collider.get_meta("interactable_info", {})
			if collider_info.get("secret", PackedByteArray()) != GlobalSecretHandler.get_trusted_key():
				push_warning("got grabbale_info without valid key")
				return
				
			if !collider_info.is_empty():
				@warning_ignore("unsafe_cast")
				if collider_info["max_click_distance"] >= 0 and \
						pow(collider_info["max_click_distance"] as float, 2) < \
								absf((get_collision_point() - global_position).length_squared()):
					return
				
				@warning_ignore("unsafe_cast")
				var path:String = (collider_info["target"] as Node3D).get_path()
				
				if collider_info["holdable"]:
					last_target_path = path
					last_target_networked = collider_info["networked"]
				
				if collider_info["networked"]:
					interactable_handler.send_message(
						(await GlobalAccountHandler.get_uuid()).backing_storage,
						path,
					)
				else:
					interactable_handler.player_interacted.emit((await GlobalAccountHandler.get_uuid()).backing_storage,
						get_node(path))
		return

	if !(is_interacting) and !(last_target_path.is_empty()):
		last_target_path = ""
		if last_target_networked:
			interactable_handler.send_message(
				(await GlobalAccountHandler.get_uuid()).backing_storage,
				last_target_path,
			)
		else:
			interactable_handler.player_interacted.emit((await GlobalAccountHandler.get_uuid()).backing_storage,
						get_node(last_target_path))
