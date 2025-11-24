extends Node2D
class_name LevelManager

@export var current_level: int = 1
@export var max_levels: int = 12

var level_data: Dictionary = {}
var difficulty_multiplier: float = 1.0

func _ready():
	setup_levels()
	load_level(current_level)

func setup_levels():
	# Define all 12 levels with increasing difficulty
	level_data = {
		1: {
			"name": "Starter Circuit",
			"difficulty": "Easy",
			"track_length": 1500,
			"villains": 2,
			"villain_types": ["basic"],
			"coins": 15,
			"power_ups": 5,
			"obstacles": ["ramps", "platforms"],
			"background": "city",
			"required_coins": 50,
			"required_distance": 500
		},
		2: {
			"name": "Desert Dash",
			"difficulty": "Easy",
			"track_length": 1800,
			"villains": 3,
			"villain_types": ["basic", "fast"],
			"coins": 20,
			"power_ups": 6,
			"obstacles": ["ramps", "platforms", "boost_pads"],
			"background": "desert",
			"required_coins": 75,
			"required_distance": 700
		},
		3: {
			"name": "Ocean Loop",
			"difficulty": "Medium",
			"track_length": 2000,
			"villains": 4,
			"villain_types": ["basic", "fast"],
			"coins": 25,
			"power_ups": 7,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads"],
			"background": "ocean",
			"required_coins": 100,
			"required_distance": 900
		},
		4: {
			"name": "Volcano Rush",
			"difficulty": "Medium",
			"track_length": 2200,
			"villains": 5,
			"villain_types": ["basic", "fast", "heavy"],
			"coins": 30,
			"power_ups": 8,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "exploding_crates"],
			"background": "volcano",
			"required_coins": 125,
			"required_distance": 1100
		},
		5: {
			"name": "Neon Nights",
			"difficulty": "Medium",
			"track_length": 2400,
			"villains": 6,
			"villain_types": ["fast", "heavy"],
			"coins": 35,
			"power_ups": 9,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "bouncy_bridges"],
			"background": "neon",
			"required_coins": 150,
			"required_distance": 1300
		},
		6: {
			"name": "Ice Mountain",
			"difficulty": "Hard",
			"track_length": 2600,
			"villains": 7,
			"villain_types": ["fast", "heavy", "flying"],
			"coins": 40,
			"power_ups": 10,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "bouncy_bridges", "moving_platforms"],
			"background": "ice",
			"required_coins": 175,
			"required_distance": 1500
		},
		7: {
			"name": "Sky High",
			"difficulty": "Hard",
			"track_length": 2800,
			"villains": 8,
			"villain_types": ["fast", "flying"],
			"coins": 45,
			"power_ups": 11,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "gravity_drops"],
			"background": "sky",
			"required_coins": 200,
			"required_distance": 1700
		},
		8: {
			"name": "Storm Valley",
			"difficulty": "Hard",
			"track_length": 3000,
			"villains": 9,
			"villain_types": ["heavy", "flying"],
			"coins": 50,
			"power_ups": 12,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "exploding_crates", "gravity_drops"],
			"background": "storm",
			"required_coins": 225,
			"required_distance": 1900
		},
		9: {
			"name": "Space Station",
			"difficulty": "Expert",
			"track_length": 3200,
			"villains": 10,
			"villain_types": ["fast", "heavy", "flying"],
			"coins": 55,
			"power_ups": 13,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "bouncy_bridges", "moving_platforms", "gravity_drops"],
			"background": "space",
			"required_coins": 250,
			"required_distance": 2100
		},
		10: {
			"name": "Dragon's Lair",
			"difficulty": "Expert",
			"track_length": 3400,
			"villains": 11,
			"villain_types": ["heavy", "flying"],
			"coins": 60,
			"power_ups": 14,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "exploding_crates", "gravity_drops"],
			"background": "lava",
			"required_coins": 275,
			"required_distance": 2300
		},
		11: {
			"name": "Ultimate Challenge",
			"difficulty": "Expert",
			"track_length": 3600,
			"villains": 12,
			"villain_types": ["fast", "heavy", "flying"],
			"coins": 65,
			"power_ups": 15,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "bouncy_bridges", "moving_platforms", "exploding_crates", "gravity_drops"],
			"background": "chaos",
			"required_coins": 300,
			"required_distance": 2500
		},
		12: {
			"name": "Master Circuit",
			"difficulty": "Master",
			"track_length": 4000,
			"villains": 15,
			"villain_types": ["fast", "heavy", "flying"],
			"coins": 80,
			"power_ups": 20,
			"obstacles": ["loops", "ramps", "platforms", "boost_pads", "bouncy_bridges", "moving_platforms", "exploding_crates", "gravity_drops"],
			"background": "rainbow",
			"required_coins": 350,
			"required_distance": 3000
		}
	}

func load_level(level_number: int):
	if not level_data.has(level_number):
		return
	
	var level = level_data[level_number]
	current_level = level_number
	
	# Calculate difficulty multiplier
	difficulty_multiplier = 1.0 + (level_number - 1) * 0.15
	
	# Clear existing level
	clear_level()
	
	# Generate track based on level data
	generate_track(level)
	
	# Spawn villains
	spawn_villains(level)
	
	# Place collectibles
	place_collectibles(level)
	
	# Set background
	set_background(level.background)

func clear_level():
	# Clear all track elements
	for child in get_children():
		if child.is_in_group("track_element"):
			child.queue_free()
	
	# Clear all villains
	for villain in get_tree().get_nodes_in_group("villains"):
		villain.queue_free()
	
	# Clear all collectibles
	for collectible in get_tree().get_nodes_in_group("collectibles"):
		collectible.queue_free()

func generate_track(level: Dictionary):
	var current_x = 0
	var track_length = level.track_length
	
	while current_x < track_length:
		var obstacle_types = level.obstacles
		var selected_obstacle = obstacle_types[randi() % obstacle_types.size()]
		
		match selected_obstacle:
			"platforms":
				create_platform(current_x)
			"ramps":
				create_ramp(current_x)
			"loops":
				create_loop(current_x)
			"boost_pads":
				create_boost_pad(current_x)
			"bouncy_bridges":
				create_bouncy_bridge(current_x)
			"moving_platforms":
				create_moving_platform(current_x)
			"exploding_crates":
				create_exploding_crates(current_x)
			"gravity_drops":
				create_gravity_drop(current_x)
		
		current_x += randi_range(80, 150)

func spawn_villains(level: Dictionary):
	for i in range(level.villains):
		var villain_type = level.villain_types[randi() % level.villain_types.size()]
		var villain = preload("res://scenes/Villain.tscn").instantiate()
		villain.villain_type = villain_type
		villain.position = Vector2(
			randf_range(200, level.track_length - 200),
			randf_range(200, 400)
		)
		add_child(villain)

func place_collectibles(level: Dictionary):
	# Place coins
	for i in range(level.coins):
		var coin = preload("res://scenes/Coin.tscn").instantiate()
		coin.position = Vector2(
			randf_range(100, level.track_length - 100),
			randf_range(150, 350)
		)
		add_child(coin)
	
	# Place power-ups
	for i in range(level.power_ups):
		var power_up = preload("res://scenes/PowerUp.tscn").instantiate()
		power_up.position = Vector2(
			randf_range(150, level.track_length - 150),
			randf_range(100, 300)
		)
		add_child(power_up)

func create_platform(x_pos: float):
	var platform = preload("res://scenes/Platform.tscn").instantiate()
	platform.position = Vector2(x_pos, 400)
	add_child(platform)

func create_ramp(x_pos: float):
	var ramp = preload("res://scenes/Ramp.tscn").instantiate()
	ramp.position = Vector2(x_pos, 350)
	add_child(ramp)

func create_loop(x_pos: float):
	var loop = preload("res://scenes/Loop.tscn").instantiate()
	loop.position = Vector2(x_pos, 300)
	add_child(loop)

func create_boost_pad(x_pos: float):
	var boost_pad = preload("res://scenes/BoostPad.tscn").instantiate()
	boost_pad.position = Vector2(x_pos, 450)
	add_child(boost_pad)

func create_bouncy_bridge(x_pos: float):
	var bridge = preload("res://scenes/BouncyBridge.tscn").instantiate()
	bridge.position = Vector2(x_pos, 400)
	add_child(bridge)

func create_moving_platform(x_pos: float):
	var platform = preload("res://scenes/MovingPlatform.tscn").instantiate()
	platform.position = Vector2(x_pos, 350)
	add_child(platform)

func create_exploding_crates(x_pos: float):
	for i in range(3):
		var crate = preload("res://scenes/ExplodingCrate.tscn").instantiate()
		crate.position = Vector2(x_pos + i * 30, 380)
		add_child(crate)

func create_gravity_drop(x_pos: float):
	var drop_zone = preload("res://scenes/GravityDrop.tscn").instantiate()
	drop_zone.position = Vector2(x_pos, 200)
	add_child(drop_zone)

func set_background(background_type: String):
	# Set parallax background based on type
	var background = $ParallaxBackground/BackgroundLayer/Background
	match background_type:
		"city":
			background.modulate = Color.GRAY
		"desert":
			background.modulate = Color.YELLOW
		"ocean":
			background.modulate = Color.BLUE
		"volcano":
			background.modulate = Color.RED
		"neon":
			background.modulate = Color.MAGENTA
		"ice":
			background.modulate = Color.CYAN
		"sky":
			background.modulate = Color.SKY_BLUE
		"storm":
			background.modulate = Color.DARK_GRAY
		"space":
			background.modulate = Color.BLACK
		"lava":
			background.modulate = Color.ORANGE_RED
		"chaos":
			background.modulate = Color.PURPLE
		"rainbow":
			# Rainbow effect would need animation
			background.modulate = Color.WHITE

func check_level_completion(player: PlayerCar) -> bool:
	var level = level_data[current_level]
	return player.coins >= level.required_coins and player.distance >= level.required_distance

func next_level():
	if current_level < max_levels:
		current_level += 1
		load_level(current_level)
		return true
	else:
		# Game completed!
		return false

func get_level_stars(player: PlayerCar) -> int:
	var level = level_data[current_level]
	var stars = 0
	
	if player.coins >= level.required_coins * 1.5:
		stars += 1
	if player.distance >= level.required_distance * 1.3:
		stars += 1
	if player.health > 50:
		stars += 1
	
	return stars