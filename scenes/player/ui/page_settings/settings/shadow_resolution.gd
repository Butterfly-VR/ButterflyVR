extends EnumSetting

const SIZES: Array[int] = [512, 1024, 2048, 4096]
# very low uses the cheap soft filter as large texels already look blurry,
# high uses a wider filter so shadow edges stay smooth
const FILTER_QUALITIES: Array[int] = [1, 2, 2, 3]


func get_key() -> String:
	return "shadow_resolution"


func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Very Low", "Low", "Medium", "High"]


func get_default_option() -> String:
	return "Medium"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls the quality of shadows cast by light sources. Higher \
		qualities are sharper but more expensive and use more VRAM. \
		Requires a restart."
	)


func get_setting_name() -> String:
	return "Shadow Resolution"


func apply_option(index: int) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"lights_and_shadows/directional_shadow/size",
		SIZES[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"lights_and_shadows/positional_shadow/atlas_size",
		SIZES[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"lights_and_shadows/directional_shadow/soft_shadow_filter_quality",
		FILTER_QUALITIES[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"lights_and_shadows/positional_shadow/soft_shadow_filter_quality",
		FILTER_QUALITIES[index],
		true,
	)
