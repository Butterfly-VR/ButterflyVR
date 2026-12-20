@abstract
extends Setting
class_name EnumSetting
## Convenience base for dropdown settings. 
## Persisted by name under settings/%s/%s % [get_persist_catagory(), get_persist_key()].


@abstract
func get_key() -> String


@abstract
func get_catagory() -> String


@abstract
func get_options() -> Array[String]


@abstract
func get_default_option() -> String


@abstract
func apply_option(index: int) -> void


func get_description_scene() -> PackedScene:
	return preload(
		"res://scenes/player/ui/page_settings/settings_descriptions/generic_text_only.tscn"
	)


func get_value_type() -> SettingsUI.ValueType:
	return SettingsUI.ValueType.Enum


func get_values() -> Array[Variant]:
	var values: Array[Variant] = []
	values.assign(get_options())
	return values


func get_default_value() -> Variant:
	var options: Array[String] = get_options()
	var saved: Variant = GlobalPersistanceHandler.register_value(
		"settings",
		get_catagory(),
		get_key(),
		get_default_option(),
	)
	var index: int = options.find(saved as String)
	if index == -1:
		push_warning("got unexpected %s setting" % get_key())
		return maxi(options.find(get_default_option()), 0)
	return index


func on_value_changed(value: Variant) -> void:
	var options: Array[String] = get_options()
	var index: int = value as int
	if index < 0 or index >= options.size():
		push_warning("got unexpected %s setting" % get_key())
		return
	GlobalPersistanceHandler.save_value("settings", "graphics", get_key(), options[index])
	apply_option(index)
