extends CharacterBody2D
class_name Villain

@export var villain_type: String = "basic"
@export var speed: float = 200.0
@export var health: float = 50.0
@export var damage: float = 20.0
@export var patrol_range: float = 300.0

var player: PlayerCar
var patrol_start_position: Vector2
var patrol_direction: int = 1
var attack_cooldown: float = 0.0
var is_chasing: bool = false
var detection_range: float = 400.0

# Villain properties based on type
var villain_colors = {
	"basic": Color.PURPLE,
	"fast": Color.MAGENTA,
	"heavy": Color.DARK_RED,
	"flying": Color.BLUE
}

var villain_stats = {
	"basic": {"speed": 200, "health": 50, "damage": 20, "detection": 400},
	"fast": {"speed": 350, "health": 30, "damage": 15, "detection": 500},
	"heavy": {"speed": 150, "health": 100, "damage": 35, "detection": 300},
	"flying": {"speed": 250, "health": 40, "damage": 25, "detection": 450}
}

func _ready():
	# Set villain appearance based on type
	$Sprite2D.modulate = villain_colors.get(villain_type, Color.PURPLE)
	
	# Apply stats based on type
	var stats = villain_stats.get(villain_type, villain_stats["basic"])
	speed = stats.speed
	health = stats.health
	damage = stats.damage
	detection_range = stats.detection
	
	patrol_start_position = global_position
	add_to_group("villains")

func _physics_process(delta):
	if not player:
		player = get_tree().get_first_node_in_group("player")
		return
	
	# Update attack cooldown
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	# Calculate distance to player
	var distance_to_player = global_position.distance_to(player.global_position)
	
	# AI behavior
	if distance_to_player < detection_range:
		is_chasing = true
		chase_player(delta)
	else:
		is_chasing = false
		patrol(delta)
	
	# Special behavior for flying villains
	if villain_type == "flying":
		velocity.y = sin(Time.get_time_dict_from_system().get("seconds") * 2) * 100
	
	move_and_slide()

func chase_player(delta):
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	
	# Attack if close enough
	if global_position.distance_to(player.global_position) < 50 and attack_cooldown <= 0:
		attack_player()

func patrol(delta):
	# Move back and forth
	if abs(global_position.x - patrol_start_position.x) > patrol_range:
		patrol_direction *= -1
	
	velocity.x = speed * patrol_direction
	velocity.y = 0

func attack_player():
	if player and not player.invincible_active and not player.shield_active:
		player.take_damage(damage)
		attack_cooldown = 2.0
		
		# Knockback
		var knockback_direction = (player.global_position - global_position).normalized()
		player.velocity += knockback_direction * 300

func take_damage(amount: float):
	health -= amount
	$HitSound.play()
	
	# Flash effect
	$Sprite2D.modulate = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	$Sprite2D.modulate = villain_colors.get(villain_type, Color.PURPLE)
	
	if health <= 0:
		defeat()

func defeat():
	# Drop coins or power-ups
	if randf() < 0.7:
		drop_coin()
	
	# Play defeat animation
	$AnimationPlayer.play("defeat")
	await $AnimationPlayer.animation_finished
	queue_free()

func drop_coin():
	var coin = preload("res://scenes/Coin.tscn").instantiate()
	get_parent().add_child(coin)
	coin.global_position = global_position