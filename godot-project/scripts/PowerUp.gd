extends Area2D
class_name PowerUp

@export var power_type: String = "nitro"

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var power_colors = {
	"nitro": Color.ORANGE,
	"shield": Color.CYAN,
	"magnet": Color.MAGENTA,
	"double_coins": Color.YELLOW
}

func _ready():
	sprite.modulate = power_colors.get(power_type, Color.WHITE)
	body_entered.connect(_on_body_entered)
	$AnimationPlayer.play("float")

func _on_body_entered(body):
	if body is PlayerCar:
		match power_type:
			"nitro":
				body.nitro_amount = 100.0
			"shield":
				body.activate_shield()
			"magnet":
				body.activate_magnet()
			"double_coins":
				body.activate_double_coins()
		
		$CollectSound.play()
		$AnimationPlayer.play("collect")
		await $AnimationPlayer.animation_finished
		queue_free()