extends CharacterBody2D

const SPEED = 28.0
const GROUND_CHECK_OFFSET = 6.0

@export_range(1, 20, 1, "or_greater") var max_health: int = 2
@export_range(1, 20, 1, "or_greater") var contact_damage: int = 1
@export_range(0.0, 128.0, 1.0, "or_greater") var patrol_distance: float = 24.0

var health: int
var patrol_direction := 1.0

@onready var patrol_origin := position.x
@onready var ground_ray: RayCast2D = $GroundRay
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	health = max_health


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif patrol_distance > 0.0:
		ground_ray.position.x = GROUND_CHECK_OFFSET * patrol_direction
		ground_ray.force_raycast_update()
		var distance := (position.x - patrol_origin) * patrol_direction
		if distance >= patrol_distance or is_on_wall() or not ground_ray.is_colliding():
			patrol_direction *= -1.0

	velocity.x = SPEED * patrol_direction if patrol_distance > 0.0 else 0.0
	move_and_slide()


func take_damage(amount: int) -> void:
	if is_queued_for_deletion():
		return

	health = maxi(0, health - amount)
	if health == 0:
		queue_free()
		return

	sprite.modulate = Color(2, 1, 1)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.15)
