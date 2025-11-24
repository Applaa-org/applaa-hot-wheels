extends Node2D
class_name TrackManager

@export var track_length: int = 2000
@export var segment_size: int = 100

var track_segments: Array[Node2D] = []
var coins: Array[Node2D] = []
var power_ups: Array[Node2D] = []
var obstacles: Array[Node2D] = []

func _ready():
	generate_track()

func generate_track():
	var current_x = 0
	
	while current_x < track_length:
		var segment_type = randi() % 8
		
		match segment_type:
			0: # Straight road
				create_straight_segment(current_x)
			1: # Ramp
				create_ramp(current_x)
			2: # Loop
				create_loop(current_x)
			3: # Gap with boost pad
				create_gap_with_boost(current_x)
			4: # Bouncy bridge
				create_bouncy_bridge(current_x)
			5: # Moving platform
				create_moving_platform(current_x)
			6: # Exploding crates
				create_exploding_crates(current_x)
			7: # Gravity drop
				create_gravity_drop(current_x)
		
		# Add coins and power-ups
		if randf() < 0.7:
			place_coins(current_x)
		if randf() < 0.3:
			place_power_up(current_x)
		
		current_x += segment_size

func create_straight_segment(x_pos: float):
	var segment = preload("res://scenes/TrackSegment.tscn").instantiate()
	segment.position = Vector2(x_pos, 400)
	add_child(segment)
	track_segments.append(segment)

func create_ramp(x_pos: float):
	var ramp = preload("res://scenes/Ramp.tscn").instantiate()
	ramp.position = Vector2(x_pos, 350)
	add_child(ramp)
	track_segments.append(ramp)

func create_loop(x_pos: float):
	var loop = preload("res://scenes/Loop.tscn").instantiate()
	loop.position = Vector2(x_pos, 300)
	add_child(loop)
	track_segments.append(loop)

func create_gap_with_boost(x_pos: float):
	var boost_pad = preload("res://scenes/BoostPad.tscn").instantiate()
	boost_pad.position = Vector2(x_pos + 50, 450)
	add_child(boost_pad)
	track_segments.append(boost_pad)

func create_bouncy_bridge(x_pos: float):
	var bridge = preload("res://scenes/BouncyBridge.tscn").instantiate()
	bridge.position = Vector2(x_pos, 400)
	add_child(bridge)
	track_segments.append(bridge)

func create_moving_platform(x_pos: float):
	var platform = preload("res://scenes/MovingPlatform.tscn").instantiate()
	platform.position = Vector2(x_pos, 350)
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

func place_coins(x_pos: float):
	for i in range(5):
		var coin = preload("res://scenes/Coin.tscn").instantiate()
		coin.position = Vector2(x_pos + i * 20, 300 + sin(i) * 50)
		add_child(coin)
		coins.append(coin)

func place_power_up(x_pos: float):
	var power_up_types = ["nitro", "shield", "magnet", "double_coins"]
	var selected_type = power_up_types[randi() % power_up_types.size()]
	
	var power_up = preload("res://scenes/PowerUp.tscn").instantiate()
	power_up.position = Vector2(x_pos, 250)
	power_up.power_type = selected_type
	add_child(power_up)
	power_ups.append(power_up)