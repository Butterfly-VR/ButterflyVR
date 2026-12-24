extends Node
class_name SecretHandler
# proves that a given value was generated at runtime to stop an object from
# being uploaded with metadata that gets trusted and parsed
# todo: should probably just use a custom class to store this data

var trusted_key:PackedByteArray

func _init() -> void:
	trusted_key = Crypto.new().generate_random_bytes(32)

func get_trusted_key() -> PackedByteArray:
	return trusted_key
