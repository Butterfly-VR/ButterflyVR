extends EnumSetting

const QUALITY: Array[int] = [1, 2, 3]
const HALF_SIZE: Array[bool] = [true, true, false]
const BLUR_PASSES: Array[int] = [2, 4, 4]
const FADEOUT_FROM: Array[float] = [20.0, 50.0, 100.0]
const FADEOUT_TO: Array[float] = [100.0, 300.0, 500.0]


func get_key() -> String:
	return "ssil"


func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Low", "Medium", "High"]


func get_default_option() -> String:
	return "Medium"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls the quality of screen space indirect lighting, which approximates \
		light bouncing off of nearby visible surfaces. Higher settings are less \
		noisy and apply the effect at a greater distance. Only has an effect in \
		worlds that enable SSIL. Requires a restart."
	)


func get_setting_name() -> String:
	return "SSIL"


func apply_option(index: int) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssil/quality",
		QUALITY[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssil/half_size",
		HALF_SIZE[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssil/blur_passes",
		BLUR_PASSES[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssil/fadeout_from",
		FADEOUT_FROM[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssil/fadeout_to",
		FADEOUT_TO[index],
		true,
	)
