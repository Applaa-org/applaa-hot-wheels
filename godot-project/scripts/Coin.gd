extends Area2D
class_name Coin

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var collected: bool = false
var magnet_range: float = 150.0

func _ready():
	body_entered.connect(_on_body_entered)

func _process(_delta):
	# Magnet effect when player has magnet power-up
	var player = get_tree().get_first_node_in_group("player")
	if player and player.magnet_active:
		var distance = global_position.distance_to(player.global_position)
		if distance < magnet_range:
			var direction = (player.global_position - global_position).normalized()
			global_position += direction * 10.0

func _on_body_entered(body):
	if body is PlayerCar and not collected:
		collected = true
		body.collect_coin()
		$CollectSound.play()
		$AnimationPlayer.play("collect")
		await $AnimationPlayer.animation_finished
		queue_free()