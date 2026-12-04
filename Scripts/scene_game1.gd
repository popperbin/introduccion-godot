extends Node2D

const Player = preload("res://Scripts/node_2d.gd")

@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var health_label: Label = $HUD/HealthPanel/HealthLabel


func _ready() -> void:
	player.health_changed.connect(_update_health)
	player.respawned.connect(camera.reset_smoothing)
	_update_health(player.health, player.max_health)


func _on_kill_zone_body_entered(body: Node2D) -> void:
	if body == player:
		player.fall.call_deferred()


func _update_health(current: int, maximum: int) -> void:
	health_label.text = "Vida: %d / %d" % [current, maximum]
