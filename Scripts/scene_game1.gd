extends Node2D

const FALL_LIMIT := 300.0

@onready var player: CharacterBody2D = $Player
@onready var spawn: Vector2 = player.position
@onready var camera: Camera2D = $Player/Camera2D


func _physics_process(_delta: float) -> void:
	if player.position.y > FALL_LIMIT:
		player.position = spawn
		player.velocity = Vector2.ZERO
		player.reset_physics_interpolation()
		camera.reset_smoothing()
