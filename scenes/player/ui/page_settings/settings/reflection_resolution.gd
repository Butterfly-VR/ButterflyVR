extends EnumSetting

const SIZES: Array[int] = [128, 256, 512, 1024]


func get_key() -> String:
	return "reflection_resolution"


func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Low", "Medium", "High", "Very High"]


func get_default_option() -> String:
	return "Medium"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls the resolution of the cubemaps used by reflection probes. \
		Higher values give sharper reflections but use more VRAM. Requires a restart."
	)


func get_setting_name() -> String:
	return "Reflection Resolution"


func apply_option(index: int) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"reflections/reflection_atlas/reflection_size",
		SIZES[index],
		true,
	)
