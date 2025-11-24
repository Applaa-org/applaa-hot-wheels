extends CharacterBody2D
class_name Villain

@export var villain_type: String = "basic"
@export var speed: float = 200.0
@export var health: float = 50.0
@export var damage: float = 20.0

var player: PlayerCar
var patrol_direction: int = 1
var attack_cooldown: float = 0.0
var is_chasing: bool = false
var detection_range: float = 300.0

var villain_properties = {
	"basic": {"speed": 200.0, "health": 50.0, "damage": 20.0, "color": Color.MAGENTA, "detection": 300.0},
	"fast": {"speed": 350.0, "health": 30.0, "damage": 15.0, "color": Color.HOT_PINK, "detection": 400.0},
	"heavy": {"speed": 150.0, "health": 100.0, "damage": 35.0, "color": Color.DARK_RED, "detection": 250.0},
	"flying": {"speed": 250.0, "health": 40.0, "damage": 25.0, "color": Color.BLUE, "detection": 350.0}
}

func _ready():
	# Set villain properties based on type
	var props = villain_properties.get(villain_type, villain_properties["basic"])
	speed = props.speed
	health = props.health
	damage = props.damage
	$Sprite2D.modulate = props.color
	detection_range = props.detection
	
	add_to_group("villains")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	if not player:
		return
	
	# Update attack cooldown
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	# Calculate distance to player
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if distance_to_player < detection_range:
		is_chasing = true
		# Chase player
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		
		# Special behavior for flying villains
		if villain_type == "flying":
			velocity.y += sin(Time.get_time_dict_from_system()["hour"] * 0.003) * 100
	else:
		is_chasing = false
		# Patrol behavior
		velocity.x = speed * patrol_direction
		velocity.y = 0
		
		# Change direction at boundaries
		if global_position.x > 1000 or global_position.x < 100:
			patrol_direction *= -1
	
	move_and_slide()
	
	# Check collision with player
	if attack_cooldown <= 0:
		var bodies = get_overlapping_bodies()
		for body in bodies:
			if body is PlayerCar:
				body.take_damage(damage)
				attack_cooldown = 2.0

func take_damage(amount: float):
	health -= amount
	$HitFlash.play("hit_flash")
	if health <= 0:
		# Villain defeated
		$DefeatSound.play()
		$DefeatParticles.emitting = true
		await get_tree().create_timer(0.5).timeout
		queue_free()