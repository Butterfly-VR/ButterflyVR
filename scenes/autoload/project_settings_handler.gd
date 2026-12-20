extends Node
class_name ProjectSettingsHandler

const PROJECT_SETTINGS_OVERRIDE: String = "user://config.cfg"

var config: ConfigFile = ConfigFile.new()
var restart_needed: bool = false


func save_project_setting(
	catagory: String,
	key: String,
	value: Variant,
	restart_needed: bool = false,
) -> void:
	ProjectSettings.set_setting(catagory + "/" + key, value)
	config.set_value(catagory, key, value)
	config.save(PROJECT_SETTINGS_OVERRIDE)
	self.restart_needed = self.restart_needed or restart_needed


func _ready() -> void:
	if FileAccess.file_exists(PROJECT_SETTINGS_OVERRIDE):
		config.load(PROJECT_SETTINGS_OVERRIDE)
