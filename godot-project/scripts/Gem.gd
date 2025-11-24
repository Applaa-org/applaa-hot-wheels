extends Area2D
class_name Gem

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var collected: bool = false
var gem_value: int = 100

func _ready():
	body_entered.connect(_on_body_entered)
	$AnimationPlayer.play("glow")

func _on_body_entered(body):
	if body is PlayerCar and not collected:
		collected = true
		body.coins += gem_value
		$CollectSound.play()
		$AnimationPlayer.play("collect")
		await $AnimationPlayer.animation_finished
		queue_free()