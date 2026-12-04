extends Area2D

var collected := false

@onready var pickup_sound: AudioStreamPlayer = $PickupSound


func _on_body_entered(_body: Node2D) -> void:
	if collected:
		return

	collected = true
	hide()
	set_deferred("monitoring", false)
	pickup_sound.play()
	await pickup_sound.finished
	queue_free()
