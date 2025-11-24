extends Area2D
class_name Star

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var collected: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	$AnimationPlayer.play("rotate")

func _on_body_entered(body):
	if body is PlayerCar and not collected:
		collected = true
		body.collect_star()
		$CollectSound.play()
		$AnimationPlayer.play("collect")
		await $AnimationPlayer.animation_finished
		queue_free()