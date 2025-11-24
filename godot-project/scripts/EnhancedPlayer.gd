extends CharacterBody2D
class_name EnhancedPlayerCar

@export var car_type: String = "fire_car"
@export var base_max_speed: float = 600.0
@export var base_acceleration: float = 300.0
@export var base_brake_force: float = 400.0
@export var base_nitro_boost: float = 800.0
@export var base_gravity: float = 980.0
@export var base_jump_power: float = -500.0

var current_speed: float = 0.0
var nitro_amount: float = 100.0
var health: float = 100.0
var coins: int = 0
var distance: float = 0.0
var is_airborne: bool = false
var rotation_angle: float = 0.0
var is_nitro_active: bool = false
var shield_active: bool = false
var magnet_active: bool = false
var double_coins_active: bool = false
var turbo_wheels_active: bool = false
var super_jump_active: bool = false

# Difficulty-modified stats
var max_speed: float
var acceleration: float
var brake_force: float
var nitro_boost: float
var gravity: float
var jump_power: float
var nitro_duration: float
var damage_multiplier: float

# Car properties based on type
var car_colors = {
	"fire_car": Color.RED,
	"shark_car": Color.BLUE,
	"dragon_car": Color.ORANGE,
	"turbo_racer": Color.YELLOW,
	"ice_car": Color.CYAN,
	"police_boost": Color.WHITE
}

var car_bonuses = {
	"fire_car": {"speed": 1.1, "nitro": 1.2},
	"shark_car": {"grip": 1.2, "health": 1.1},
	"dragon_car": {"speed": 1.15, "jump": 1.3},
	"turbo_racer": {"speed": 1.2, "acceleration": 1.15},
	"ice_car": {"grip": 0.8, "handling": 1.3},
	"police_boost": {"nitro": 1.3, "shield": 1.2}
}

func _ready():
	# Set car appearance based on type
	$Sprite2D.modulate = car_colors.get(car_type, Color.RED)
	add_to_group("player")
	apply_difficulty_settings()

func apply_difficulty_settings():
	var level_manager = get_node_or_null("../LevelManager")
	if not level_manager:
		level_manager = get_node_or_null("/root/LevelManager")
	
	if level_manager:
		var difficulty = level_manager.current_difficulty
		var settings = level_manager.get_difficulty_settings()
		
		max_speed = base_max_speed * settings.speed_multiplier
		acceleration = base_acceleration * settings.speed_multiplier
		brake_force = base_brake_force * settings.speed_multiplier
		nitro_boost = base_nitro_boost * settings.speed_multiplier
		gravity = base_gravity
		jump_power = base_jump_power
		nitro_duration = settings.nitro_duration
		damage_multiplier = settings.damage_reduction
		
		# Apply car type bonuses
		var bonuses = car_bonuses.get(car_type, {})
		if bonuses.has("speed"):
			max_speed *= bonuses.speed
		if bonuses.has("acceleration"):
			acceleration *= bonuses.acceleration
		if bonuses.has("nitro"):
			nitro_boost *= bonuses.nitro
			nitro_duration *= bonuses.nitro
		if bonuses.has("jump"):
			jump_power *= bonuses.jump

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
		is_airborne = true
	else:
		is_airborne = false
		rotation_angle = 0.0
	
	# Handle input for desktop
	if Input.is_action_pressed("accelerate"):
		current_speed = min(current_speed + acceleration * delta, max_speed)
	elif Input.is_action_pressed("brake"):
		current_speed = max(current_speed - brake_force * delta, -200.0)
	else:
		current_speed = move_toward(current_speed, 0, 100 * delta)
	
	# Handle rotation/tilt
	if Input.is_action_pressed("tilt_left"):
		rotation_angle = max(rotation_angle - 3.0 * delta, -0.5)
	elif Input.is_action_pressed("tilt_right"):
		rotation_angle = min(rotation_angle + 3.0 * delta, 0.5)
	else:
		rotation_angle = move_toward(rotation_angle, 0, 2.0 * delta)
	
	# Handle nitro
	if Input.is_action_pressed("nitro") and nitro_amount > 0:
		is_nitro_active = true
		nitro_amount = max(0, nitro_amount - (100.0 / nitro_duration) * delta)
		current_speed = min(current_speed + nitro_boost * delta, max_speed * 1.5)
		$NitroFlame.visible = true
		$NitroSound.playing = true
	else:
		is_nitro_active = false
		$NitroFlame.visible = false
		$NitroSound.playing = false
		nitro_amount = min(100.0, nitro_amount + 10 * delta)
	
	# Apply turbo wheels bonus
	if turbo_wheels_active:
		current_speed *= 1.2
	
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
			var damage = (impact_force / 50) * damage_multiplier
			take_damage(damage)
			$Camera2D.shake(0.3, 10)
	
	was_airborne = is_airborne
	
	# Update engine sound based on speed
	if $EngineSound:
		$EngineSound.pitch_scale = 0.5 + (abs(current_speed) / max_speed) * 1.5

func collect_coin():
	var coin_value = 10
	if double_coins_active:
		coin_value *= 2
	coins += coin_value
	$CoinSound.play()

func take_damage(amount: float):
	if not shield_active:
		health -= amount
		$Camera2D.shake(0.2, 5)
		$DamageSound.play()
		
		if health <= 0:
			var level_manager = get_node_or_null("../LevelManager")
			if level_manager:
				level_manager.level_failed.emit()

func activate_shield():
	shield_active = true
	$Shield.visible = true
	$ShieldSound.play()
	await get_tree().create_timer(5.0).timeout
	shield_active = false
	$Shield.visible = false

func activate_magnet():
	magnet_active = true
	$MagnetField.visible = true
	$PowerUpSound.play()
	await get_tree().create_timer(8.0).timeout
	magnet_active = false
	$MagnetField.visible = false

func activate_double_coins():
	double_coins_active = true
	$PowerUpSound.play()
	await get_tree().create_timer(10.0).timeout
	double_coins_active = false

func activate_super_jump():
	super_jump_active = true
	$PowerUpSound.play()
	velocity.y = jump_power * 1.5
	await get_tree().create_timer(0.5).timeout
	super_jump_active = false

func activate_turbo_wheels():
	turbo_wheels_active = true
	$PowerUpSound.play()
	await get_tree().create_timer(7.0).timeout
	turbo_wheels_active = false

func reset_player():
	health = 100.0
	coins = 0
	distance = 0.0
	nitro_amount = 100.0
	current_speed = 0.0
	velocity = Vector2.ZERO
	position = Vector2(100, 300)