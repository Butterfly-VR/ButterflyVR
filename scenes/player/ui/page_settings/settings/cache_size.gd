extends Setting


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.Num


func get_values() -> Array[Variant]:
	return [1, 10000, 1, "%s GB"]


func get_default_value() -> Variant:
	return GlobalPersistanceHandler.register_value("settings", "cache", "cache_size", 10)


func modify_description_scene(root: Control) -> void:
	(root as Label).text = "The maximum amount of storage space ButterflyVR can \
	use for caching objects and images. Caches are store inside your user directory \
	(%APPDATA%\\ButterflyVR\\ for windows, ~/.local/share/ButterflyVR/). Requires \
	a restart to take effect."


func get_setting_name() -> String:
	return "Cache Size"


func on_value_changed(value: Variant) -> void:
	GlobalPersistanceHandler.save_value("settings", "cache", "cache_size", value)
