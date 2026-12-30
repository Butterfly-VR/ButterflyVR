extends Camera3D
class_name DesktopCamera

const VERTICAL_LIMIT_MAX: float = deg_to_rad(90)
const VERTICAL_LIMIT_MIN: float = deg_to_rad(-80)

const MAX_HEAD_Y_ROTATION_DEGREES: float = 70
const MAX_HEAD_Y_ROTATION: float = deg_to_rad(MAX_HEAD_Y_ROTATION_DEGREES)

const BASE_SENSITIVTY: float = 0.0025
const VERTICAL_SENSITIVITY_MULTIPLIER: float = 0.75

@export var player_access: PlayerAccess
@export var raycaster: Node3D
@export var movement_handler: MovementHandler
@export var rotation_center: Node3D

var head_target_ready: bool = false

var horizontal_sensitivity: float
var vertical_sensitivity: float


func _ready() -> void:
	make_current()

	var sensitivity_multiplier: float = GlobalPersistanceHandler.register_value(
		"settings",
		"controls",
		"mouse_sensitivity",
		1.0,
	)
	horizontal_sensitivity = BASE_SENSITIVTY * sensitivity_multiplier
	vertical_sensitivity = BASE_SENSITIVTY * sensitivity_multiplier * VERTICAL_SENSITIVITY_MULTIPLIER

	GlobalPersistanceHandler.listen_for_entry("settings", "controls", "mouse_sensitivity").connect(
		on_sensitivity_changed
	)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player_access.player.interactor_origin = raycaster
	player_access.player.avatar_changed.connect(on_avatar_changed)


func on_sensitivity_changed(new: float) -> void:
	horizontal_sensitivity = BASE_SENSITIVTY * new
	vertical_sensitivity = BASE_SENSITIVTY * new * VERTICAL_SENSITIVITY_MULTIPLIER


func on_avatar_changed() -> void:
	if player_access.player.head_ik_target:
		rotation_center.global_position = player_access.player.head_ik_target.global_position
	else:
		rotation_center.position.y = 1
	position = player_access.player.head_view_offset
	if movement_handler.player_state == MovementHandler.Player_states.CROUCHED:
		movement_handler.player_state = MovementHandler.Player_states.NONE
	movement_handler.camera_height = rotation_center.position.y
	head_target_ready = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		move_cam(
			(event as InputEventMouseMotion).relative.x,
			(event as InputEventMouseMotion).relative.y,
		)


func move_cam(xrot: float, yrot: float) -> void:
	rotation_center.rotate_y(-xrot * horizontal_sensitivity)
	rotation_center.rotation.x = clamp(
		rotation_center.rotation.x - (yrot * vertical_sensitivity),
		VERTICAL_LIMIT_MIN,
		VERTICAL_LIMIT_MAX,
	)


func _physics_process(delta: float) -> void:
	if !current:
		make_current()

	if head_target_ready and player_access.player.head_ik_target:
		var movement: Vector2 = Vector2(
			player_access.player.velocity.x,
			player_access.player.velocity.z,
		)
		if movement != Vector2.ZERO:
			var diff: float = rotation_center.rotation.y
			player_access.player.rotation.y = move_toward(
				player_access.player.rotation.y,
				player_access.player.rotation.y + diff,
				delta * absf(diff) * 9,
			)
			rotation_center.rotation.y = move_toward(
				rotation_center.rotation.y,
				rotation_center.rotation.y - diff,
				delta * absf(diff) * 9,
			)
			return

		if rotation_center.rotation.y > MAX_HEAD_Y_ROTATION:
			var diff: float = rotation_center.rotation.y - MAX_HEAD_Y_ROTATION
			player_access.player.rotation.y += diff
			rotation_center.rotation.y -= diff
		if rotation_center.rotation.y < -MAX_HEAD_Y_ROTATION:
			var diff: float = rotation_center.rotation.y + MAX_HEAD_Y_ROTATION
			player_access.player.rotation.y += diff
			rotation_center.rotation.y -= diff
		player_access.player.head_ik_target.rotation = rotation_center.rotation
