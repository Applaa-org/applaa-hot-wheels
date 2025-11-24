extends CharacterBody2D
class_name PlayerCar

@export var car_type: String = "fire_car"
@export var max_speed: float = 600.0
@export var acceleration: float = 300.0
@export var brake_force: float = 400.0
@export var nitro_boost: float = 800.0
@export var fly_power: float = 800.0
@export var rotation_speed: float = 3.0
@export var gravity: float = 980.0
@export var jump_power: float = -500.0

var current_speed: float = 0.0
var nitro_amount: float = 100.0
var fly_energy: float = 100.0
var health: float = 100.0
var coins: int = 0
var distance: float = 0.0
var is_airborne: bool = false
var is_flying: bool = false
var rotation_angle: float = 0.0
var is_nitro_active: bool = false
var shield_active: bool = false
var magnet_active: bool = false
var double_coins_active: bool = false
var invincible_active: bool = false

# Car properties based on type
var car_colors = {
	"fire_car": Color.RED,
	"shark_car": Color.BLUE,
	"dragon_car": Color.ORANGE,
	"turbo_racer": Color.YELLOW,
	"ice_car": Color.CYAN,
	"police_boost": Color.WHITE
}

var was_airborne: bool = false

func _ready():
	# Set car appearance based on type
	$Sprite2D.modulate = car_colors.get(car_type, Color.RED)
	add_to_group("player")

func _physics_process(delta):
	# Apply gravity (reduced when flying)
	if not is_on_floor():
		if is_flying and fly_energy > 0:
			velocity.y += gravity * delta * 0.3  # Reduced gravity when flying
		else:
			velocity.y += gravity * delta
		is_airborne = true
	else:
		is_airborne = false
		is_flying = false
		rotation_angle = 0.0
		# Regenerate fly energy when on ground
		fly_energy = min(100.0, fly_energy + 20.0 * delta)
	
	# Handle input for desktop
	if Input.is_action_pressed("accelerate"):
		current_speed = min(current_speed + acceleration * delta, max_speed)
	elif Input.is_action_pressed("brake"):
		current_speed = max(current_speed - brake_force * delta, -200.0)
	else:
		current_speed = move_toward(current_speed, 0, 100 * delta)
	
	# Handle rotation/tilt
	if Input.is_action_pressed("tilt_left"):
		rotation_angle = max(rotation_angle - rotation_speed * delta, -0.8)
	elif Input.is_action_pressed("tilt_right"):
		rotation_angle = min(rotation_angle + rotation_speed * delta, 0.8)
	else:
		rotation_angle = move_toward(rotation_angle, 0, 2.0 * delta)
	
	# Handle jump and flying
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			# Normal jump
			velocity.y = jump_power
			is_airborne = true
		elif not is_on_floor() and fly_energy > 30:
			# Start flying
			is_flying = true
			velocity.y = fly_power
			fly_energy -= 30
	
	# Continue flying if holding jump and have energy
	if Input.is_action_pressed("jump") and is_flying and fly_energy > 0:
		velocity.y = fly_power
		fly_energy -= 50.0 * delta
	elif not Input.is_action_pressed("jump"):
		is_flying = false
	
	# Handle nitro
	if Input.is_action_pressed("nitro") and nitro_amount > 0:
		is_nitro_active = true
		nitro_amount = max(0, nitro_amount - 50 * delta)
		current_speed = min(current_speed + nitro_boost * delta, max_speed * 1.5)
		$NitroFlame.visible = true
	else:
		is_nitro_active = false
		$NitroFlame.visible = false
		nitro_amount = min(100.0, nitro_amount + 10 * delta)
	
	# Apply movement
	velocity.x = current_speed
	move_and_slide()
	
	# Update distance
	distance += abs(current_speed) * delta / 100.0
	
	# Update visual rotation
	$Sprite2D.rotation = rotation_angle
	
	# Handle landing damage
	if is_on_floor() and was_airborne:
		var impact_force = abs(velocity.y)
		if impact_force > 800:
			health -= impact_force / 50
			$Camera2D.shake(0.3, 10)
	
	# Check if player fell off the map
	if global_position.y > 1000:
		respawn_player()
	
	was_airborne = is_airborne

func respawn_player():
	var player_start = get_node_or_null("../LevelManager")
	if player_start:
		global_position = player_start.player_start_position
	else:
		global_position = Vector2(100, 300)
	
	velocity = Vector2.ZERO
	health -= 25
	$Camera2D.shake(0.5, 15)

func collect_coin():
	var coin_value = 10
	if double_coins_active:
		coin_value *= 2
	coins += coin_value

func take_damage(amount: float):
	if not shield_active and not invincible_active:
		health -= amount
		$Camera2D.shake(0.2, 5)
		
		# Flash red when damaged
		$Sprite2D.modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		$Sprite2D.modulate = car_colors.get(car_type, Color.RED)

func activate_shield():
	shield_active = true
	$Shield.visible = true
	await get_tree().create_timer(5.0).timeout
	shield_active = false
	$Shield.visible = false

func activate_magnet():
	magnet_active = true
	$MagnetField.visible = true
	await get_tree().create_timer(8.0).timeout
	magnet_active = false
	$MagnetField.visible = false

func activate_double_coins():
	double_coins_active = true
	await get_tree().create_timer(10.0).timeout
	double_coins_active = false

func activate_invincibility():
	invincible_active = true
	$InvincibilityAura.visible = true
	await get_tree().create_timer(7.0).timeout
	invincible_active = false
	$InvincibilityAura.visible = false

func activate_super_jump():
	jump_power = -800.0
	await get_tree().create_timer(12.0).timeout
	jump_power = -500.0

func activate_turbo_wheels():
	max_speed = 900.0
	acceleration = 450.0
	await get_tree().create_timer(15.0).timeout
	max_speed = 600.0
	acceleration = 300.0