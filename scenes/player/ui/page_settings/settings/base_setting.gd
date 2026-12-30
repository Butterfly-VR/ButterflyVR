@abstract
extends Node
class_name Setting


func activate(target: SettingsUI) -> void:
	var scene: Control = get_description_scene().instantiate() as Control
	modify_description_scene(scene)
	target.set_description(scene)

	target.set_setting_name(get_setting_name())
	target.set_value_type(get_value_type(), get_values(), get_default_value())

	target.value_changed.connect(on_value_changed)


@abstract
func get_description_scene() -> PackedScene


@abstract
func get_value_type() -> SettingsUI.ValueType


@abstract
func get_values() -> Array[Variant]


@abstract
func get_default_value() -> Variant


@abstract
func get_setting_name() -> String


@abstract
func modify_description_scene(root: Control) -> void


@abstract
func on_value_changed(value: Variant) -> void
