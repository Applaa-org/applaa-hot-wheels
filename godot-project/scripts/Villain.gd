extends CharacterBody2D
class_name Villain

@export var villain_type: String = "basic"
@export var speed: float = 200.0
@export var health: float = 50.0
@export var damage: float = 20.0
@export var detection_range: float = 300.0

var player: PlayerCar
var patrol_direction: int = 1
var attack_cooldown: float = 0.0
var is_attacking: bool = false

var villain_colors = {
	"basic": Color.PURPLE,
	"fast": Color.MAGENTA,
	"heavy": Color.DARK_RED,
	"flying": Color.DARK_BLUE
}

func _ready():
	player = get_tree().get_first_node_in_group("player")
	$Sprite2D.modulate = villain_colors.get(villain_type, Color.PURPLE)
	add_to_group("villains")

func _physics_process(delta):
	if not player:
		return
	
	# Update attack cooldown
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	# AI behavior based on type
	match villain_type:
		"basic":
			basic_ai_behavior(delta)
		"fast":
			fast_ai_behavior(delta)
		"heavy":
			heavy_ai_behavior(delta)
		"flying":
			flying_ai_behavior(delta)
	
	# Move and slide
	move_and_slide()
	
	# Check collision with player
	if get_slide_collision_count() > 0:
		var collision = get_slide_collision(0)
		if collision.get_collider() is PlayerCar:
			if attack_cooldown <= 0:
				player.take_damage(damage)
				attack_cooldown = 2.0
				$AttackSound.play()

func basic_ai_behavior(delta):
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player < detection_range:
		# Chase player
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
	else:
		# Patrol
		velocity.x = speed * patrol_direction
		if global_position.x > 1000 or global_position.x < 100:
			patrol_direction *= -1

func fast_ai_behavior(delta):
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player < detection_range * 1.5:
		# Fast chase with zigzag
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed * 1.5
		velocity.y += sin(Time.get_time_dict_from_system().get("second") * 5) * 100
	else:
		# Fast patrol
		velocity.x = speed * 1.5 * patrol_direction
		if global_position.x > 1200 or global_position.x < 50:
			patrol_direction *= -1

func heavy_ai_behavior(delta):
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player < detection_range:
		# Slow but powerful chase
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed * 0.7
	else:
		# Heavy patrol
		velocity.x = speed * 0.7 * patrol_direction
		if global_position.x > 900 or global_position.x < 150:
			patrol_direction *= -1

func flying_ai_behavior(delta):
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player < detection_range * 2:
		# Flying attack
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		velocity.y -= 50  # Fly upward
	else:
		# Flying patrol
		velocity.x = speed * patrol_direction
		velocity.y = sin(Time.get_time_dict_from_system().get("second") * 2) * 100
		if global_position.x > 1100 or global_position.x < 80:
			patrol_direction *= -1

func take_damage(amount: float):
	health -= amount
	$HitSound.play()
	if health <= 0:
		destroy()

func destroy():
	$ExplosionEffect.visible = true
	$ExplosionSound.play()
	$CollisionShape2D.disabled = true
	$Sprite2D.visible = false
	await get_tree().create_timer(1.0).timeout
	queue_free()