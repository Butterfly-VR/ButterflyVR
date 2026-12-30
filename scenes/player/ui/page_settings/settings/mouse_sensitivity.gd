extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.NumRange


func get_values() -> Array[Variant]:
	return [0.05, 2, 0.05]


func get_default_value() -> Variant:
	return GlobalPersistanceHandler.register_value("settings", "controls", "mouse_sensitivity", 1.0)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "Controls how quickly the camera moves when you move your mouse."


func get_setting_name() -> String:
	return "Mouse Sensitivity"


func on_value_changed(value: Variant) -> void:
	GlobalPersistanceHandler.save_value("settings", "controls", "mouse_sensitivity", value)
