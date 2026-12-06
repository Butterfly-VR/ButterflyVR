extends VBoxContainer
class_name LoadingMenu

@export var greeter: GreeterMenu
@export var loading_text: Label

@export var root: Node

var canceled: bool = false


func _ready() -> void:
	if OS.get_cmdline_args().has("--server"):
		print("starting in server mode")
		var tree: SceneTree = get_tree()
		await root.ready
		root.remove_child(self)
		root.queue_free()
		await tree.physics_frame
		print("server starting up")
		await ServerLoader.start()
		queue_free()
		return

	if await GlobalAccountHandler.check_token_valid():
		loading_text.text = "Logging in with saved account..."
		await start()
	else:
		greeter.visible = true


func start() -> void:
	visible = true
	loading_text.text = "Loading homeworld..."

	var t1: int = Time.get_ticks_msec()
	if GlobalPersistanceHandler.has_value("preload_cache", "preload_objects", "cached_homeworld"):
		@warning_ignore("unsafe_cast")
		var homeworld: UUID = UUID.from_String(
			GlobalPersistanceHandler.get_value(
				"preload_cache",
				"preload_objects",
				"cached_homeworld",
			)
			as String
		)
		# preload would just guarentee object is in cache, this loads the resource pack too
		# todo: method for loading resource pack (split resourceloader call to own function?)
		await GlobalDownloadHandler.get_object(homeworld, TypeHelper.ObjectType.world)
	var wait_length: float = maxf(0, 1000 - (Time.get_ticks_msec() - t1)) / 1000

	await get_tree().create_timer(wait_length).timeout # give user a chance to cancel load
	if canceled:
		canceled = false
		@warning_ignore("unsafe_property_access")
		greeter.visible = true
	else:
		await GlobalWorldHandler.load_homeworld()


func _on_button_pressed() -> void:
	canceled = true
