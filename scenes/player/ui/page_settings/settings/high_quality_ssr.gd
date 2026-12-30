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
	return GlobalPersistanceHandler.register_value(
		"settings",
		"graphics",
		"high_quality_ssr",
		false,
	)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Renders screen space reflections at full resolution instead of half resolution. \
		Reflections will look sharper and have less flickering but are more expensive. \
		Only has an effect in worlds that enable screen space reflections. Requires a \
		restart."
	)


func get_setting_name() -> String:
	return "High Quality SSR"


func on_value_changed(value: Variant) -> void:
	GlobalPersistanceHandler.save_value("settings", "graphics", "high_quality_ssr", value as bool)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/screen_space_reflection/half_size",
		!(value as bool),
		true,
	)
