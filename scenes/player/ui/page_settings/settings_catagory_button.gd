extends Button

@export var target: TabContainer
@export var description_display: Control
@export var catagory: int


func _pressed() -> void:
	description_display.modulate = Color(0, 0, 0, 0)
	target.current_tab = catagory
