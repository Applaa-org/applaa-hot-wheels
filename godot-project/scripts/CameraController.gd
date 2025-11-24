extends Camera2D
class_name CameraController

@export var follow_target: Node2D
@export var smoothing_speed: float = 5.0
@export var shake_strength: float = 0.0
@export var shake_duration: float = 0.0

var original_position: Vector2
var shake_time: float = 0.0

func _ready():
	original_position = position

func _process(delta):
	# Follow target
	if follow_target:
		var target_pos = follow_target.global_position
		global_position = global_position.lerp(target_pos, smoothing_speed * delta)
	
	# Handle camera shake
	if shake_time > 0:
		shake_time -= delta
		var shake_offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
		position = original_position + shake_offset
	else:
		position = original_position

func shake(duration: float, strength: float):
	shake_time = duration
	shake_strength = strength