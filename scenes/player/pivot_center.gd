extends Node3D

@export var player_access: PlayerAccess
var player: Player


func _ready() -> void:
	player = player_access.player
	player.interactor_origin = self


func _physics_process(_delta: float) -> void:
	if player and player.head_ik_target:
		rotation = player.head_ik_target.rotation
