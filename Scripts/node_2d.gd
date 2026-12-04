extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal respawned

const Slime = preload("res://Scripts/character_body_2d.gd")
const SPEED = 130.0
const JUMP_VELOCITY = -300.0

@export_range(1, 20, 1, "or_greater") var max_health: int = 3
@export_range(1, 20, 1, "or_greater") var attack_damage: int = 1

var health: int
var spawn_position: Vector2

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var attack_ray: RayCast2D = $AttackRay
@onready var attack_flash: Line2D = $AttackRay/AttackFlash
@onready var attack_cooldown: Timer = $AttackCooldown
@onready var hurtbox: Area2D = $Hurtbox
@onready var damage_cooldown: Timer = $DamageCooldown


func _ready() -> void:
	health = max_health
	spawn_position = global_position
	attack_cooldown.timeout.connect(attack_flash.hide)
	damage_cooldown.timeout.connect(_on_damage_cooldown_timeout)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	var jump_pressed := Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("ui_accept")
	if is_on_floor() and jump_pressed:
		velocity.y = JUMP_VELOCITY
		jump_sound.play()

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * SPEED
	if direction != 0.0:
		sprite.flip_h = direction < 0.0

	move_and_slide()

	if not is_on_floor():
		sprite.play("roll")
	elif not is_zero_approx(get_real_velocity().x):
		sprite.play("walk")
	else:
		sprite.play("idle")

	if Input.is_action_just_pressed("attack") and attack_cooldown.is_stopped():
		_attack()

	if damage_cooldown.is_stopped():
		for body in hurtbox.get_overlapping_bodies():
			var slime := body as Slime
			if slime != null and not slime.is_queued_for_deletion():
				take_damage(slime.contact_damage)
				break


func take_damage(amount: int) -> void:
	if not damage_cooldown.is_stopped():
		return

	_lose_health(amount)
	if health == 0:
		_respawn()


func fall() -> void:
	_lose_health(1)
	_respawn()


func _lose_health(amount: int) -> void:
	health = maxi(0, health - amount)
	sprite.modulate = Color(1, 0.55, 0.55)
	damage_cooldown.start()
	health_changed.emit(health, max_health)


func _respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	reset_physics_interpolation()
	if health == 0:
		health = max_health
		health_changed.emit(health, max_health)
	respawned.emit()


func _attack() -> void:
	var reach := absf(attack_ray.target_position.x)
	attack_ray.target_position.x = -reach if sprite.flip_h else reach
	attack_ray.force_raycast_update()

	var end := attack_ray.target_position
	if attack_ray.is_colliding():
		end = attack_ray.to_local(attack_ray.get_collision_point())
		var slime := attack_ray.get_collider() as Slime
		if slime != null:
			slime.take_damage(attack_damage)

	attack_flash.set_point_position(0, Vector2(signf(attack_ray.target_position.x) * 4.0, 0))
	attack_flash.set_point_position(1, end)
	attack_flash.show()
	attack_cooldown.start()


func _on_damage_cooldown_timeout() -> void:
	sprite.modulate = Color.WHITE
