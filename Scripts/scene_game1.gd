extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var spawn: Vector2 = player.position
@onready var camera: Camera2D = $Player/Camera2D


func _on_kill_zone_body_entered(body: Node2D) -> void:
	if body == player:
		player.position = spawn
		player.velocity = Vector2.ZERO
		player.reset_physics_interpolation()
		camera.reset_smoothing()
