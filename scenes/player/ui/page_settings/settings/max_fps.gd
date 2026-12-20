extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.CombinedBoolNumRange


func get_values() -> Array[Variant]:
	return [30, 240, 2]


func get_default_value() -> Variant:
	return [
		GlobalPersistanceHandler.register_value("settings", "graphics", "max_fps_enabled", false),
		GlobalPersistanceHandler.register_value("settings", "graphics", "max_fps", 60),
	]


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "Determines the maximum number of frames the game can \
			render when enabled. If VSync is enabled this setting will have no \
			effect when above your monitor's refresh rate. Lowering this setting \
			to slightly below your average fps can reduce your input lag in GPU \
			bound senarios by ensuring frames do not get stuck in the buffer between \
			the CPU and GPU. It can also improve battery life on portable devices."


func get_setting_name() -> String:
	return "Max FPS"


func on_value_changed(value: Variant) -> void:
	if value is float:
		GlobalPersistanceHandler.save_value("settings", "graphics", "max_fps", value as int)
		var max_fps: int = (
			(value as int)
			if GlobalPersistanceHandler.register_value(
				"settings",
				"graphics",
				"max_fps_enabled",
				false,
			)
			else 0
		)
		Engine.max_fps = max_fps
		GlobalProjectSettingsHandler.save_project_setting("application", "run/max_fps", max_fps)
	elif value is bool:
		GlobalPersistanceHandler.save_value(
			"settings",
			"graphics",
			"max_fps_enabled",
			value as bool,
		)
		var max_fps: int = (
			(GlobalPersistanceHandler.register_value("settings", "graphics", "max_fps", 60) as int)
			if value
			else 0
		)
		Engine.max_fps = max_fps
		GlobalProjectSettingsHandler.save_project_setting("application", "run/max_fps", max_fps)
	else:
		push_error("invalid value for max_fps setting")
