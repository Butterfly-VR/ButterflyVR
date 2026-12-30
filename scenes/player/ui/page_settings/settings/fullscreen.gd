extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.Bool


func get_values() -> Array[Variant]:
	return []


func get_default_value() -> Variant:
	return ProjectSettings.get_setting(
		"display/windows/size/mode",
		DisplayServer.WINDOW_MODE_FULLSCREEN,
	)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "Determines if the game runs in a window or as a borderless fullscreen \
			application. Enabling this can slightly improve performance by avoiding overhead from \
			the desktop compositor. Resolution cannot be modified directly, instead change the \
			Rendering Scale setting."


func get_setting_name() -> String:
	return "Fullscreen"


func on_value_changed(value: Variant) -> void:
	var display_mode: int = DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_MAXIMIZED
	GlobalProjectSettingsHandler.save_project_setting("display", "windows/size/mode", display_mode)
	DisplayServer.window_set_mode(display_mode)
	# borderless is set true when fullscreen so need to reset when leaving fullscreen
	if !value:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
