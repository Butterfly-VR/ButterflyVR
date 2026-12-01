extends VBoxContainer
class_name AvatarPreview

const OBJECT_INFO_ENDPOINT: String = "/api/v0/%s/%s"

@export var previewer: Previewer
@export var avatar_name: Label
@export var avatar_publicity: Label
@export var avatar_author: Label
@export var flag_list: FlagList
@export var details_button: Button
@export var equip_button: Button
@export var details_page: AvatarDetailsPage

var avatar: Dictionary[String, Variant]


func preview_avatar(avatar: Dictionary[String, Variant]) -> void:
	var response: Array[Variant] = await GlobalAPIHandler.make_request(
		HTTPClient.METHOD_GET,
		OBJECT_INFO_ENDPOINT % ["Avatar", avatar["id"]],
		PackedStringArray([GlobalAccountHandler.get_token_header()]),
	)
	@warning_ignore("unsafe_call_argument")
	var result: Array[Variant] = GlobalAPIHandler.handle_response(
		response[0],
		response[2],
		[200],
		[
			"id",
			"name",
			"description",
			"flags",
			"updated_at",
			"created_at",
			"object_size",
			"creator",
			"publicity",
			"license",
			"tags",
		],
	)

	if !result[0]:
		@warning_ignore("unsafe_cast")
		MiscHelpers.log_request_error(
			"error when getting avatar details",
			result[1] as int,
			result[2] as String,
			result[3] as String,
		)
		return

	avatar = result[4]

	self.avatar = avatar
	@warning_ignore("unsafe_cast")
	await previewer.create_preview(UUID.from_String(avatar["id"] as String))
	avatar_name.text = avatar["name"]
	@warning_ignore("unsafe_cast")
	avatar_publicity.text = "publicity: %s" % avatar["publicity"] as String
	@warning_ignore("unsafe_cast")
	avatar_author.text = "created by: %s" % await APIHelper.get_username(
		UUID.from_String(avatar["creator"] as String)
	)
	@warning_ignore("unsafe_cast")
	flag_list.create_list(avatar["flags"] as Array)


func on_avatar_details() -> void:
	if !details_page.visible:
		details_page.show_details(avatar)
	else:
		details_page.visible = false


func on_avatar_equip() -> void:
	@warning_ignore("unsafe_cast")
	var new_avatar:UUID = UUID.from_String(avatar["id"] as String)
	
	GlobalPersistanceHandler.save_value("cache", "preload_objects", "cached_avatar", new_avatar)
	
	var avatar_handler: AvatarChangeHandler = GlobalWorldHandler.current_world.avatar_change_handler
	avatar_handler.send_message(
		(await GlobalAccountHandler.get_uuid()).backing_storage,
		new_avatar,
	)
