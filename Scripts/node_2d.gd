extends CharacterBody2D


const SPEED = 130.0
const JUMP_VELOCITY = -300.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * SPEED
	move_and_slide()
	
#controlar la direccion hacia donde mira el personaje
	if direction != 0.0:
		sprite.flip_h = direction < 0.0

#Llamar las animaciones de salto y movimiento
	if not is_on_floor():
		sprite.play("roll")
	elif is_on_floor() and not is_zero_approx(get_real_velocity().x):
		sprite.play("walk")
	else: 
		sprite.play("idle")
		
	
		
