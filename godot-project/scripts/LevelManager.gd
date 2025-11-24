extends Node
class_name LevelManager

signal level_completed(level_number: int, stars: int)
signal game_over

@export var current_level: int = 1
@export var max_levels: int = 12
@export var difficulty_multiplier: float = 1.0

var level_data: Dictionary = {}
var player_start_position: Vector2 = Vector2(100, 300)
var level_coins_required: int = 50
var level_distance_required: float = 500.0

func _ready():
	generate_level_data()
	load_level(current_level)

func generate_level_data():
	for i in range(1, max_levels + 1):
		level_data[i] = {
			"name": "Level %d" % i,
			"theme": get_level_theme(i),
			"difficulty": get_difficulty_for_level(i),
			"coins_required": 50 + (i * 20),
			"distance_required": 500.0 + (i * 100),
			"villain_count": min(2 + i, 8),
			"villain_types": get_villain_types_for_level(i),
			"power_up_count": 5 + i,
			"track_complexity": min(0.3 + (i * 0.05), 0.8)
		}

func get_level_theme(level: int) -> String:
	var themes = ["city", "desert", "volcano", "ocean", "neon", "ice", "jungle", "space"]
	return themes[(level - 1) % themes.size()]

func get_difficulty_for_level(level: int) -> float:
	return 1.0 + (level - 1) * 0.15

func get_villain_types_for_level(level: int) -> Array[String]:
	var types = ["basic"]
	if level >= 3:
		types.append("fast")
	if level >= 5:
		types.append("heavy")
	if level >= 8:
		types.append("flying")
	return types

func load_level(level_number: int):
	if level_number > max_levels:
		# Game completed!
		game_completed()
		return
	
	current_level = level_number
	var data = level_data[level_number]
	
	# Update level requirements
	level_coins_required = data.coins_required
	level_distance_required = data.distance_required
	difficulty_multiplier = data.difficulty
	
	# Clear existing level
	clear_level()
	
	# Generate new level
	generate_level_track(data)
	spawn_villains(data)
	spawn_collectibles(data)
	
	print("Loaded %s - Difficulty: %.1f" % [data.name, data.difficulty])

func clear_level():
	# Clear existing track elements
	for child in get_tree().get_nodes_in_group("track_elements"):
		child.queue_free()
	
	# Clear existing villains
	for child in get_tree().get_nodes_in_group("villains"):
		child.queue_free()
	
	# Clear existing collectibles
	for child in get_tree().get_nodes_in_group("collectibles"):
		child.queue_free()

func generate_level_track(data: Dictionary):
	var track_manager = get_node_or_null("../TrackManager")
	if track_manager:
		track_manager.generate_track_with_theme(data.theme, data.track_complexity)

func spawn_villains(data: Dictionary):
	for i in range(data.villain_count):
		var villain_type = data.villain_types[randi() % data.villain_types.size()]
		var villain = preload("res://scenes/Villain.tscn").instantiate()
		villain.villain_type = villain_type
		villain.global_position = Vector2(300 + i * 200, 200 + randi() % 200)
		get_parent().add_child(villain)

func spawn_collectibles(data: Dictionary):
	var track_manager = get_node_or_null("../TrackManager")
	if track_manager:
		track_manager.spawn_coins_for_level(data.coins_required / 10)
		track_manager.spawn_power_ups_for_level(data.power_up_count)

func check_level_completion(player_coins: int, player_distance: float) -> bool:
	return player_coins >= level_coins_required and player_distance >= level_distance_required

func calculate_stars(player_coins: int, player_distance: float, player_health: float) -> int:
	var stars = 1
	
	# Star 2: Collect extra coins
	if player_coins >= level_coins_required * 1.5:
		stars += 1
	
	# Star 3: Complete with high health
	if player_health >= 70:
		stars += 1
	
	return min(stars, 3)

func complete_level(player_coins: int, player_distance: float, player_health: float):
	var stars = calculate_stars(player_coins, player_distance, player_health)
	level_completed.emit(current_level, stars)
	
	# Save progress
	var game_manager = get_node_or_null("../GameManager")
	if game_manager:
		game_manager.complete_level(stars, player_coins)

func game_completed():
	print("🎉 Congratulations! You've completed all %d levels!" % max_levels)
	# Show victory screen
	get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")

func restart_level():
	load_level(current_level)