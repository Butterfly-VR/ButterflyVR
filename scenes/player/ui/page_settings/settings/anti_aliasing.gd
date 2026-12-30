extends EnumSetting


func get_key() -> String:
	return "anti_aliasing"


func get_catagory() -> String:
	return "graphics"


func get_options() -> Array[String]:
	return ["Disabled", "MSAA 2x", "MSAA 4x", "MSAA 8x"]


func get_default_option() -> String:
	return "Disabled"


func modify_description_scene(root: Control) -> void:
	(root as Label).text = (
		"Controls multisample anti aliasing, which smooths the jagged edges of 3D \
		geometry. Higher values look better but can be significantly slower, \
		especially on integrated graphics. Does not affect aliasing inside of textures \
		or shaders."
	)


func get_setting_name() -> String:
	return "Anti Aliasing"


func apply_option(index: int) -> void:
	GlobalProjectSettingsHandler.save_project_setting(
		"rendering",
		"anti_aliasing/quality/msaa_3d",
		index,
	)
	get_tree().root.msaa_3d = index as Viewport.MSAA
