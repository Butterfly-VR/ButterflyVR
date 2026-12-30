extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.NumRange


func get_values() -> Array[Variant]:
	return [0.25, 2.0, 0.25]


func get_default_value() -> Variant:
	return GlobalPersistanceHandler.register_value("settings", "graphics", "resolution_scale", 1.0)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls the resolution 3D is rendered at relative to the size of the window. \
		Values below 1 render at a lower resolution than your display and improve \
		performance at the cost of sharpness. Values above 1 render at a higher \
		resolution than your display, which improves image quality at a large \
		performance cost (Anti Aliasing can provide a simillar effect while being \
		cheaper to run and can offset the loss of quality from a lower resolution \
		scale). The UI is not affected."
	)


func get_setting_name() -> String:
	return "Resolution Scale"


func on_value_changed(value: Variant) -> void:
	var new_scale: float = value as float
	GlobalPersistanceHandler.save_value("settings", "graphics", "resolution_scale", new_scale)
	GlobalProjectSettingsHandler.save_project_setting("rendering", "scaling_3d/scale", new_scale)
	get_tree().root.scaling_3d_scale = new_scale
