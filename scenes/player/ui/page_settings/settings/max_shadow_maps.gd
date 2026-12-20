extends EnumSetting


func get_key() -> String:
	return "max_shadow_maps"

func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["16", "64", "256"]


func get_default_option() -> String:
	return "64"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls how many point and spot light shadow maps can be stored in the shadow \
		atlas, based on the Shadow Prioritization setting. Lights beyond the limit will \
		not cast shadows. Higher values allow more lights but affects the quality of \
		ALL shadows, even when fewer are visible. Requires a restart."
	)


func get_setting_name() -> String:
	return "Max Shadow Maps"


func apply_option(_index: int) -> void:
	var prioritization: String = (
		GlobalPersistanceHandler.register_value(
			"settings",
			"graphics",
			"shadow_prioritization",
			"Normal",
		) as String
	)
	var max_shadow_maps: int = (
		(
			GlobalPersistanceHandler.register_value(
				"settings",
				"graphics",
				"max_shadow_maps",
				"64",
			) as String
		).to_int()
	)

	var base: int = roundi(log(max_shadow_maps) / log(4.0)) + 1

	var offsets: Array[int]
	match prioritization:
		"Aggressive":
			offsets = [-3, -3, -2, 0]
		"Normal":
			offsets = [-2, -2, -1, 0]
		"Disabled":
			offsets = [-1, -1, -1, -1]
		_:
			push_warning("got unexpected shadow_prioritization setting")
			offsets = [-2, -2, -1, 0]

	for quadrant: int in 4:
		GlobalProjectSettingsHandler.save_project_setting(
			"rendering",
			"lights_and_shadows/positional_shadow/atlas_quadrant_%d_subdiv" % quadrant,
			clampi(base + offsets[quadrant], 1, 6),
			true,
		)
