extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var spawn: Vector2 = player.position
@onready var coins: Node2D = $Coins
@onready var total_coins: int = coins.get_child_count()
@onready var counter: Label = $HUD/Counter
@onready var win_panel: Panel = $HUD/WinPanel
@onready var restart_button: Button = $HUD/WinPanel/Restart
@onready var coin_sound: AudioStreamPlayer = $CoinSound
@onready var victory_sound: AudioStreamPlayer = $VictorySound

var collected := 0


func _ready() -> void:
	for coin: Area2D in coins.get_children():
		coin.body_entered.connect(_collect_coin.bind(coin))
	restart_button.pressed.connect(_restart)
	_update_counter()


func _physics_process(_delta: float) -> void:
	if player.position.y > 290.0:
		player.position = spawn
		player.velocity = Vector2.ZERO
		player.reset_physics_interpolation()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart") and not event.is_echo():
		_restart()


func _collect_coin(body: Node2D, coin: Area2D) -> void:
	if body != player or not coin.visible:
		return
	coin.hide()
	coin.queue_free()
	collected += 1
	_update_counter()

	if collected == total_coins:
		player.set_physics_process(false)
		player.get_node("AnimatedSprite2D").play("idle")
		victory_sound.play()
		win_panel.show()
		restart_button.grab_focus()
	else:
		coin_sound.play()


func _update_counter() -> void:
	counter.text = "%02d / %02d" % [collected, total_coins]


func _restart() -> void:
	get_tree().reload_current_scene()
