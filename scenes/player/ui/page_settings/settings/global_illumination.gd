extends EnumSetting

const HALF_RESOLUTION: Array[bool] = [true, true, false]
const VOXEL_GI_QUALITY: Array[int] = [0, 1, 1]
const SDFGI_FRAMES_TO_CONVERGE: Array[int] = [5, 4, 3]
const SDFGI_FRAMES_TO_UPDATE_LIGHTS: Array[int] = [3, 2, 1]
const SDFGI_PROBE_RAY_COUNT: Array[int] = [0, 1, 2]


func get_key() -> String:
	return "global_illumination"


func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Low", "Medium", "High"]


func get_default_option() -> String:
	return "Medium"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls the quality of real time global illumination, the indirect light \
		bounced between surfaces, used by worlds that enable VoxelGI or SDFGI. \
		Higher settings update lights faster and converge to a less noisy result. \
		Requires a restart."
	)


func get_setting_name() -> String:
	return "Global Illumination"


func apply_option(index: int) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"global_illumination/gi/use_half_resolution",
		HALF_RESOLUTION[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"global_illumination/voxel_gi/quality",
		VOXEL_GI_QUALITY[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"global_illumination/sdfgi/frames_to_converge",
		SDFGI_FRAMES_TO_CONVERGE[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"global_illumination/sdfgi/frames_to_update_lights",
		SDFGI_FRAMES_TO_UPDATE_LIGHTS[index],
		true,
	)
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"global_illumination/sdfgi/probe_ray_count",
		SDFGI_PROBE_RAY_COUNT[index],
		true,
	)
