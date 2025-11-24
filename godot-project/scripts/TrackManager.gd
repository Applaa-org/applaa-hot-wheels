extends Node2D
class_name TrackManager

@export var track_length: int = 2000
@export var segment_size: int = 100
@export var current_theme: String = "city"

var track_segments: Array[Node2D] = []
var coins: Array[Node2D] = []
var power_ups: Array[Node2D] = []
var obstacles: Array[Node2D] = []

var theme_colors = {
	"city": {"platform": Color.GRAY, "boost": Color.YELLOW, "background": Color.SKY_BLUE},
	"desert": {"platform": Color.SANDY_BROWN, "boost": Color.ORANGE, "background": Color.DARK_GOLDENROD},
	"volcano": {"platform": Color.DARK_RED, "boost": Color.RED, "background": Color.FIREBRICK},
	"ocean": {"platform": Color.BLUE, "boost": Color.CYAN, "background": Color.DARK_BLUE},
	"neon": {"platform": Color.MAGENTA, "boost": Color.PINK, "background": Color.PURPLE},
	"ice": {"platform": Color.LIGHT_BLUE, "boost": Color.WHITE, "background": Color.SNOW},
	"jungle": {"platform": Color.DARK_GREEN, "boost": Color.GREEN, "background": Color.FOREST_GREEN},
	"space": {"platform": Color.DARK_GRAY, "boost": Color.YELLOW, "background": Color.BLACK}
}

func _ready():
	generate_track()

func generate_track_with_theme(theme: String, complexity: float):
	current_theme = theme
	clear_track()
	generate_track_with_complexity(complexity)

func clear_track():
	for segment in track_segments:
		segment.queue_free()
	track_segments.clear()
	
	for coin in coins:
		coin.queue_free()
	coins.clear()
	
	for power_up in power_ups:
		power_up.queue_free()
	power_ups.clear()
	
	for obstacle in obstacles:
		obstacle.queue_free()
	obstacles.clear()

func generate_track_with_complexity(complexity: float):
	var current_x = 0
	
	while current_x < track_length:
		var segment_type = choose_segment_type(complexity)
		
		match segment_type:
			0: # Straight road
				create_straight_segment(current_x)
			1: # Ramp
				create_ramp(current_x)
			2: # Loop
				if complexity > 0.4:
					create_loop(current_x)
			3: # Gap with boost pad
				create_gap_with_boost(current_x)
			4: # Bouncy bridge
				if complexity > 0.3:
					create_bouncy_bridge(current_x)
			5: # Moving platform
				if complexity > 0.5:
					create_moving_platform(current_x)
			6: # Exploding crates
				if complexity > 0.6:
					create_exploding_crates(current_x)
			7: # Gravity drop
				if complexity > 0.7:
					create_gravity_drop(current_x)
			8: # Double ramp
				if complexity > 0.4:
					create_double_ramp(current_x)
			9: # Spiral ramp
				if complexity > 0.8:
					create_spiral_ramp(current_x)
		
		current_x += segment_size

func choose_segment_type(complexity: float) -> int:
	var weights = [30, 20, 10, 15, 10, 8, 5, 2, 5, 3]  # Base weights
	
	# Adjust weights based on complexity
	if complexity > 0.5:
		weights[2] += 10  # More loops
		weights[5] += 5   # More moving platforms
		weights[7] += 3   # More gravity drops
		weights[9] += 2   # More spiral ramps
	
	var total_weight = 0
	for weight in weights:
		total_weight += weight
	
	var random_value = randi() % total_weight
	var current_weight = 0
	
	for i in range(weights.size()):
		current_weight += weights[i]
		if random_value < current_weight:
			return i
	
	return 0

func create_straight_segment(x_pos: float):
	var segment = preload("res://scenes/TrackSegment.tscn").instantiate()
	segment.position = Vector2(x_pos, 400)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	segment.modulate = colors.platform
	add_child(segment)
	track_segments.append(segment)

func create_ramp(x_pos: float):
	var ramp = preload("res://scenes/Ramp.tscn").instantiate()
	ramp.position = Vector2(x_pos, 350)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	ramp.modulate = colors.platform
	add_child(ramp)
	track_segments.append(ramp)

func create_loop(x_pos: float):
	var loop = preload("res://scenes/Loop.tscn").instantiate()
	loop.position = Vector2(x_pos, 300)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	loop.modulate = colors.platform
	add_child(loop)
	track_segments.append(loop)

func create_gap_with_boost(x_pos: float):
	var boost_pad = preload("res://scenes/BoostPad.tscn").instantiate()
	boost_pad.position = Vector2(x_pos + 50, 450)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	boost_pad.modulate = colors.boost
	add_child(boost_pad)
	track_segments.append(boost_pad)

func create_bouncy_bridge(x_pos: float):
	var bridge = preload("res://scenes/BouncyBridge.tscn").instantiate()
	bridge.position = Vector2(x_pos, 400)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	bridge.modulate = colors.platform
	add_child(bridge)
	track_segments.append(bridge)

func create_moving_platform(x_pos: float):
	var platform = preload("res://scenes/MovingPlatform.tscn").instantiate()
	platform.position = Vector2(x_pos, 350)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	platform.modulate = colors.platform
	add_child(platform)
	track_segments.append(platform)

func create_exploding_crates(x_pos: float):
	for i in range(3):
		var crate = preload("res://scenes/ExplodingCrate.tscn").instantiate()
		crate.position = Vector2(x_pos + i * 30, 380)
		add_child(crate)
		obstacles.append(crate)

func create_gravity_drop(x_pos: float):
	var drop_zone = preload("res://scenes/GravityDrop.tscn").instantiate()
	drop_zone.position = Vector2(x_pos, 200)
	add_child(drop_zone)
	track_segments.append(drop_zone)

func create_double_ramp(x_pos: float):
	var ramp1 = preload("res://scenes/Ramp.tscn").instantiate()
	ramp1.position = Vector2(x_pos, 350)
	var ramp2 = preload("res://scenes/Ramp.tscn").instantiate()
	ramp2.position = Vector2(x_pos + 80, 250)
	
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	ramp1.modulate = colors.platform
	ramp2.modulate = colors.platform
	
	add_child(ramp1)
	add_child(ramp2)
	track_segments.append(ramp1)
	track_segments.append(ramp2)

func create_spiral_ramp(x_pos: float):
	var spiral = preload("res://scenes/SpiralRamp.tscn").instantiate()
	spiral.position = Vector2(x_pos, 300)
	var colors = theme_colors.get(current_theme, theme_colors["city"])
	spiral.modulate = colors.platform
	add_child(spiral)
	track_segments.append(spiral)

func spawn_coins_for_level(coin_count: int):
	for i in range(coin_count):
		var coin = preload("res://scenes/Coin.tscn").instantiate()
		coin.position = Vector2(150 + i * 80, 300 + sin(i) * 50)
		add_child(coin)
		coins.append(coin)

func spawn_power_ups_for_level(power_up_count: int):
	var power_up_types = ["nitro", "shield", "magnet", "double_coins", "invincibility", "super_jump", "turbo_wheels"]
	
	for i in range(power_up_count):
		var selected_type = power_up_types[randi() % power_up_types.size()]
		var power_up = preload("res://scenes/PowerUp.tscn").instantiate()
		power_up.position = Vector2(200 + i * 150, 250 + randi() * 100)
		power_up.power_type = selected_type
		add_child(power_up)
		power_ups.append(power_up)