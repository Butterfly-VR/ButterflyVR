extends HBoxContainer
class_name SettingsUI

enum ValueType {
	Bool,
	Num,
	NumRange,
	Enum,
	CombinedBoolNum,
	CombinedBoolNumRange,
}

signal value_changed(value: Variant)

@export var setting: Setting
@export var description_container: Control
@export var setting_name: Label

var description: Control


func _ready() -> void:
	mouse_entered.connect(on_hover)
	setting.activate(self)


func set_description(description: Control) -> void:
	self.description = description


func set_setting_name(new_name: String) -> void:
	setting_name.text = new_name


func set_value_type(value_type: ValueType, values: Array[Variant], starting_value: Variant) -> void:
	match value_type:
		ValueType.Bool:
			var checkbox: CheckButton = CheckButton.new()
			checkbox.mouse_filter = Control.MOUSE_FILTER_PASS

			checkbox.set_pressed_no_signal(starting_value as bool)
			checkbox.toggled.connect(value_changed.emit)
			add_child(checkbox)

		ValueType.Num:
			var box: SpinBox = SpinBox.new()
			box.mouse_filter = Control.MOUSE_FILTER_PASS
			box.min_value = values[0]
			box.max_value = values[1]
			box.step = values[2]
			box.format = values[3]

			box.set_value_no_signal(starting_value as float)
			box.value_changed.connect(value_changed.emit)
			add_child(box)

		ValueType.NumRange:
			var box: HSlider = HSlider.new()
			box.mouse_filter = Control.MOUSE_FILTER_PASS
			box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			box.size_flags_vertical = Control.SIZE_FILL
			box.min_value = values[0]
			box.max_value = values[1]
			box.step = values[2]

			box.set_value_no_signal(starting_value as float)
			box.value_changed.connect(value_changed.emit)
			add_child(box)

			var display: Label = Label.new()
			display.mouse_filter = Control.MOUSE_FILTER_PASS
			display.custom_minimum_size = Vector2(96, 0)
			display.clip_text = true
			display.resize_font_to_fit = true
			display.size_flags_vertical = Control.SIZE_FILL
			display.text = format_number(box.value, box.step)
			box.value_changed.connect(
				func(x: float) -> void:
					display.text = format_number(x, box.step),
			)
			add_child(display)

		ValueType.Enum:
			var options: OptionButton = OptionButton.new()
			options.mouse_filter = Control.MOUSE_FILTER_PASS
			for item: String in values:
				options.get_popup().add_item(item)

			options.select(starting_value as int)
			options.item_selected.connect(value_changed.emit)
			options.add_theme_font_size_override("font_size", 32)
			add_child(options)

		ValueType.CombinedBoolNum:
			var checkbox: CheckButton = CheckButton.new()
			checkbox.mouse_filter = Control.MOUSE_FILTER_PASS

			checkbox.set_pressed_no_signal(starting_value[0] as bool)
			checkbox.toggled.connect(value_changed.emit)
			add_child(checkbox)

			var box: SpinBox = SpinBox.new()
			box.mouse_filter = Control.MOUSE_FILTER_PASS

			box.visible = starting_value[0] as bool
			box.format = values[3]
			box.min_value = values[0]
			box.max_value = values[1]
			box.step = values[2]

			box.set_value_no_signal(starting_value[1] as float)
			box.value_changed.connect(value_changed.emit)
			add_child(box)

			checkbox.toggled.connect(
				func(enabled: bool) -> void:
					box.visible = enabled,
			)

		ValueType.CombinedBoolNumRange:
			var checkbox: CheckButton = CheckButton.new()
			checkbox.mouse_filter = Control.MOUSE_FILTER_PASS

			checkbox.set_pressed_no_signal(starting_value[0] as bool)
			checkbox.toggled.connect(value_changed.emit)
			add_child(checkbox)

			var box: HSlider = HSlider.new()
			box.mouse_filter = Control.MOUSE_FILTER_PASS

			box.visible = starting_value[0] as bool
			box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			box.size_flags_vertical = Control.SIZE_FILL
			box.min_value = values[0]
			box.max_value = values[1]
			box.step = values[2]

			box.set_value_no_signal(starting_value[1] as float)
			box.value_changed.connect(value_changed.emit)
			add_child(box)

			var display: Label = Label.new()
			display.mouse_filter = Control.MOUSE_FILTER_PASS
			display.visible = starting_value[0] as bool
			display.custom_minimum_size = Vector2(96, 0)
			display.clip_text = true
			display.resize_font_to_fit = true
			display.size_flags_vertical = Control.SIZE_FILL
			display.text = format_number(box.value, box.step)
			box.value_changed.connect(
				func(x: float) -> void:
					display.text = format_number(x, box.step),
			)
			add_child(display)

			checkbox.toggled.connect(
				func(enabled: bool) -> void:
					box.visible = enabled
					display.visible = enabled,
			)


## formats a slider value with as many decimals as its step needs (so 0.25 steps show 0.25 not 0)
static func format_number(value: float, step: float) -> String:
	return String.num(value, step_decimals(step) + 1)


func on_hover() -> void:
	description_container.modulate = Color.WHITE
	for child: Node in description_container.get_children():
		description_container.remove_child(child)
	description_container.add_child(description)
