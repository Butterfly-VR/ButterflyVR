extends EnumSetting

const QUALITY: Array[int] = [1, 2, 3]
const HALF_SIZE: Array[bool] = [true, true, false]
const BLUR_PASSES: Array[int] = [1, 2, 2]
const FADEOUT_FROM: Array[float] = [20.0, 50.0, 100.0]
const FADEOUT_TO: Array[float] = [100.0, 300.0, 500.0]


func get_key() -> String:
	return "ssao"


func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Low", "Medium", "High"]


func get_default_option() -> String:
	return "Medium"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls the quality of screen space ambient occlusion, which darkens creases \
		and corners where ambient light would have trouble reaching. Higher settings \
		are less noisy and apply the effect at a greater distance. Only has an \
		effect in worlds that enable SSAO. Requires a restart."
	)


func get_setting_name() -> String:
	return "SSAO"


func apply_option(index: int) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssao/quality",
		QUALITY[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssao/half_size",
		HALF_SIZE[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssao/blur_passes",
		BLUR_PASSES[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssao/fadeout_from",
		FADEOUT_FROM[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"environment/ssao/fadeout_to",
		FADEOUT_TO[index],
		true,
	)
