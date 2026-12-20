extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.NumRange


func get_values() -> Array[Variant]:
	return [512, 8192, 512]


func get_default_value() -> Variant:
	return ProjectSettings.get_setting("rendering/textures/streaming/memory_budget_mb", 2048)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "Controls the maximum amount of VRAM the game can \
			allocate for streamed textures. Actual VRAM usage will also include \
			VRAM used by shadows and various buffers."


func get_setting_name() -> String:
	return "VRAM Limit"


func on_value_changed(value: Variant) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"textures/streaming/memory_budget_mb",
		value,
		true,
	)
