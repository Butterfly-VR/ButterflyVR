extends EnumSetting


func get_key() -> String:
	return "shadow_prioritization"

func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Aggressive", "Normal", "Disabled"]


func get_default_option() -> String:
	return "Normal"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Most lights are rendered to a shared shadow map, which is split into \
		smaller chunks of various size. Then each shadow casting light is given \
		a priority based on how visible it is on your screen, higher priority \
		lights get larger chunks of the shadow map. This setting decides how the \
		shared shadow map gets split. Aggressive gives a few high resolution \
		chunks and many tiny ones. normal gives several mid resolution chunks \
		and the rest are tiny. And Disabled splits it evenly between every \
		light. Requires a restart."
	)


func get_setting_name() -> String:
	return "Shadow Prioritization"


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
