extends Node
class_name DevModeHandler

var dev_mode: bool = false


func _enter_tree() -> void:
	dev_mode = OS.get_cmdline_args().has("--dev")


func is_in_dev_mode() -> bool:
	return dev_mode
