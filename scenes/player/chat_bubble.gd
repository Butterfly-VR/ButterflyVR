extends Label3D

const BASE_MESSAGE_SCALING: float = 0.002

var fading: bool = false


func _ready() -> void:
	@warning_ignore("unsafe_property_access", "unsafe_method_access")
	GlobalWorldHandler.current_world.chat_box_manager.new_message_sent.connect(on_message)


func on_message(message: ChatBoxManager.Message) -> void:
	@warning_ignore("unsafe_property_access")
	if message.player == get_parent().id:
		var contents: String = message.text
		if contents.length() > 103:
			contents = contents.left(100)
			contents += "..."
		text = contents
		pixel_size = BASE_MESSAGE_SCALING * GlobalPersistanceHandler.register_value(
			"settings",
			"ui",
			"3d_chatbox_ui_scale",
			1.0,
		)
		transparency = 0
		await get_tree().create_timer(3).timeout
		fading = true


func _process(delta: float) -> void:
	if fading:
		transparency += 0.5 * delta
		if transparency > 0.99:
			transparency = 1
			fading = false
