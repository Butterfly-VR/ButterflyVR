extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.Enum


func get_values() -> Array[Variant]:
	return ["Disabled", "Enabled", "Adaptive"]


func get_default_value() -> Variant:
	return ProjectSettings.get_setting("display/window/vsync/vsync_mode", 1)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "Determines how the frame rate of the game interacts with your monitor's \
			refresh rate. When Disabled frames are drawn as fast as your computer allows or up to the \
			limit set by Max FPS, this can cause visible tearing and higher latency when GPU bound. \
			When Enabled a new frame is shown only once the monitor has finished displaying the \
			previous frame, this eliminates tearing but can cause frame drops if the frame rate is \
			below the refresh rate as your computer will 'miss' the timing for the next refresh and \
			will need to wait for the next one. When set to Adaptive it will behave like Enabled but \
			will automatically reduce your monitor's refresh rate to match the frame rate when your \
			computer can't keep up, but requires a supported monitor."


func get_setting_name() -> String:
	return "V-Sync Mode"


func on_value_changed(value: Variant) -> void:
	match value:
		0:
			GlobalProjectSettingsHandler.save_project_setting(
				"display",
				"window/vsync/vsync_mode",
				0,
			)
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		1:
			GlobalProjectSettingsHandler.save_project_setting(
				"display",
				"window/vsync/vsync_mode",
				1,
			)
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		2:
			GlobalProjectSettingsHandler.save_project_setting(
				"display",
				"window/vsync/vsync_mode",
				2,
			)
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ADAPTIVE)
		_:
			push_warning("got unexpected vsync setting")
