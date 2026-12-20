extends Setting
# todo: use the enum helper


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.Enum


func get_values() -> Array[Variant]:
	return ["None", "Low", "Medium", "High"]


func get_default_value() -> Variant:
	match GlobalPersistanceHandler.register_value("settings", "graphics", "contact_shadows", "None"):
		"None":
			return 0
		"Low":
			return 1
		"Medium":
			return 2
		"High":
			return 3
		_:
			push_warning("got unexpected contact_shadows setting")
			return 0


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "Controls the quality of screen space shadows. this \
	can add shadowing for small objects like individual blades of grass and can \
	help make a scene feel more grounded and add more depth. Requires that the \
	creator of an object enables contact shadows on their lights."


func get_setting_name() -> String:
	return "Contact Shadows"


func on_value_changed(value: Variant) -> void:
	match value:
		0:
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/enabled",
				false,
			)
			GlobalPersistanceHandler.save_value("settings", "graphics", "contact_shadows", "None")
		1:
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/enabled",
				true,
			)
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/shadow_length",
				0,
			)
			GlobalPersistanceHandler.save_value("settings", "graphics", "contact_shadows", "Low")
		2:
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/enabled",
				true,
			)
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/shadow_length",
				1,
			)
			GlobalPersistanceHandler.save_value("settings", "graphics", "contact_shadows", "Medium")
		3:
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/enabled",
				true,
			)
			GlobalProjectSettingsHandler.save_project_setting(
				"rendering",
				"lights_and_shadows/contact_shadow/shadow_length",
				2,
			)
			GlobalPersistanceHandler.save_value("settings", "graphics", "contact_shadows", "High")
		_:
			push_warning("got unexpected contact_shadows setting")
