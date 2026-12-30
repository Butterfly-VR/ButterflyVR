extends RayCast3D
class_name Grabber


class GrabberInfo:
	var is_valid: bool = false
	var max_grab_distance: float
	var target: Node3D
	var snap_offset_position: Vector3
	var snap_offset_rotation: Vector3


@onready var grab_target: Node3D = get_child(0)

var grab_handler: PlayerGrabHandler = GlobalWorldHandler.current_world.player_grab_handler
var is_grabbing: bool = false
var wants_to_grab: bool = false
var grabbed_node: Node3D


func _ready() -> void:
	GlobalWorldHandler.current_world.player_grab_handler.player_grabbed.connect(on_confirmed_grab)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("player_grab"):
		wants_to_grab = true
	if event.is_action_released("player_grab"):
		is_grabbing = false
		wants_to_grab = false


func _physics_process(_delta: float) -> void:
	if wants_to_grab:
		wants_to_grab = false
		force_raycast_update()
		if is_colliding():
			var collider: CollisionObject3D = get_collider()

			var collider_info: GrabberInfo = collider.get_meta("grabbable_info", GrabberInfo.new())
			if collider_info.is_valid:
				if collider_info.max_grab_distance >= 0 and \
						pow(collider_info.max_grab_distance, 2) < \
								absf((get_collision_point() - global_position).length_squared()):
					return

				grab_handler.send_message(
					(GlobalAccountHandler.get_uuid_from_cache()).backing_storage,
					collider_info.target.get_path(),
				)
		return

	if is_grabbing:
		grabbed_node.global_position = grab_target.global_position
	else:
		if grabbed_node:
			if grabbed_node is RigidBody3D:
				(grabbed_node as RigidBody3D).freeze = false

			grabbed_node = null
			grab_target.position = Vector3.ZERO
			grab_handler.send_message(
				(GlobalAccountHandler.get_uuid_from_cache()).backing_storage,
				"",
			)


func on_confirmed_grab(player: PackedByteArray, target: Node) -> void:
	if !(player == (GlobalAccountHandler.get_uuid_from_cache()).backing_storage):
		return

	if is_instance_of(target, Node3D):
		is_grabbing = true
		grab_target.global_position = (target as Node3D).global_position
		grabbed_node = target
		if grabbed_node is RigidBody3D:
			(grabbed_node as RigidBody3D).freeze = true
