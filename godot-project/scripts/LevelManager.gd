extends Node2D
class_name LevelManager

signal level_completed(stars: int, coins: int)
signal level_failed

@export var current_level: int = 1
@export var max_levels: int = 12

var level_data: Dictionary = {}
var difficulty_settings: Dictionary = {
	"easy": {
		"speed_multiplier": 0.8,
		"coin_multiplier": 1.5,
		"nitro_duration": 8.0,
		"damage_reduction": 0.5
	},
	"normal": {
		"speed_multiplier": 1.0,
		"coin_multiplier": 1.0,
		"nitro_duration": 5.0,
		"damage_reduction": 1.0
	},
	"hard": {
		"speed_multiplier": 1.3,
		"coin_multiplier": 0.8,
		"nitro_duration": 3.0,
		"damage_reduction": 1.5
	},
	"extreme": {
		"speed_multiplier": 1.6,
		"coin_multiplier": 0.6,
		"nitro_duration": 2.0,
		"damage_reduction": 2.0
	}
}

var current_difficulty: String = "easy"

func _ready():
	initialize_levels()

func initialize_levels():
	# Level 1: Tutorial - Desert Highway
	level_data[1] = {
		"name": "Desert Highway",
		"theme": "desert",
		"background": "desert_bg",
		"length": 1500,
		"difficulty": "easy",
		"required_coins": 50,
		"required_distance": 1000,
		"star_thresholds": [100, 150, 200],
		"track_elements": ["straight", "ramp", "coins"],
		"obstacles": [],
		"power_ups": ["nitro", "double_coins"]
	}
	
	# Level 2: City Streets
	level_data[2] = {
		"name": "City Streets",
		"theme": "city",
		"background": "city_bg",
		"length": 1800,
		"difficulty": "easy",
		"required_coins": 75,
		"required_distance": 1200,
		"star_thresholds": [120, 180, 250],
		"track_elements": ["straight", "ramp", "loop", "coins"],
		"obstacles": ["barriers"],
		"power_ups": ["nitro", "shield", "double_coins"]
	}
	
	# Level 3: Volcano Run
	level_data[3] = {
		"name": "Volcano Run",
		"theme": "volcano",
		"background": "volcano_bg",
		"length": 2000,
		"difficulty": "normal",
		"required_coins": 100,
		"required_distance": 1500,
		"star_thresholds": [150, 225, 300],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "coins"],
		"obstacles": ["lava_pits", "barriers"],
		"power_ups": ["nitro", "shield", "magnet"]
	}
	
	# Level 4: Ice Mountain
	level_data[4] = {
		"name": "Ice Mountain",
		"theme": "ice",
		"background": "ice_bg",
		"length": 2200,
		"difficulty": "normal",
		"required_coins": 120,
		"required_distance": 1700,
		"star_thresholds": [180, 270, 360],
		"track_elements": ["straight", "ramp", "bouncy_bridge", "coins"],
		"obstacles": ["ice_patches", "barriers"],
		"power_ups": ["nitro", "shield", "double_coins"]
	}
	
	# Level 5: Neon City
	level_data[5] = {
		"name": "Neon City",
		"theme": "neon",
		"background": "neon_bg",
		"length": 2400,
		"difficulty": "normal",
		"required_coins": 140,
		"required_distance": 1900,
		"star_thresholds": [200, 300, 400],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "moving_platform", "coins"],
		"obstacles": ["barriers", "electric_fences"],
		"power_ups": ["nitro", "shield", "magnet", "double_coins"]
	}
	
	# Level 6: Ocean Rush
	level_data[6] = {
		"name": "Ocean Rush",
		"theme": "ocean",
		"background": "ocean_bg",
		"length": 2600,
		"difficulty": "hard",
		"required_coins": 160,
		"required_distance": 2100,
		"star_thresholds": [220, 330, 440],
		"track_elements": ["straight", "ramp", "loop", "bouncy_bridge", "coins"],
		"obstacles": ["water_hazards", "barriers", "exploding_crates"],
		"power_ups": ["nitro", "shield", "magnet"]
	}
	
	# Level 7: Sky High
	level_data[7] = {
		"name": "Sky High",
		"theme": "sky",
		"background": "sky_bg",
		"length": 2800,
		"difficulty": "hard",
		"required_coins": 180,
		"required_distance": 2300,
		"star_thresholds": [240, 360, 480],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "moving_platform", "gravity_drop", "coins"],
		"obstacles": ["barriers", "exploding_crates", "wind_zones"],
		"power_ups": ["nitro", "shield", "magnet", "double_coins"]
	}
	
	# Level 8: Jungle Adventure
	level_data[8] = {
		"name": "Jungle Adventure",
		"theme": "jungle",
		"background": "jungle_bg",
		"length": 3000,
		"difficulty": "hard",
		"required_coins": 200,
		"required_distance": 2500,
		"star_thresholds": [260, 390, 520],
		"track_elements": ["straight", "ramp", "loop", "bouncy_bridge", "moving_platform", "coins"],
		"obstacles": ["vines", "barriers", "exploding_crates", "mud_patches"],
		"power_ups": ["nitro", "shield", "magnet", "double_coins"]
	}
	
	# Level 9: Space Station
	level_data[9] = {
		"name": "Space Station",
		"theme": "space",
		"background": "space_bg",
		"length": 3200,
		"difficulty": "extreme",
		"required_coins": 220,
		"required_distance": 2700,
		"star_thresholds": [280, 420, 560],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "moving_platform", "gravity_drop", "coins"],
		"obstacles": ["barriers", "exploding_crates", "electric_fences", "zero_gravity_zones"],
		"power_ups": ["nitro", "shield", "magnet"]
	}
	
	# Level 10: Dragon's Lair
	level_data[10] = {
		"name": "Dragon's Lair",
		"theme": "dragon",
		"background": "dragon_bg",
		"length": 3400,
		"difficulty": "extreme",
		"required_coins": 240,
		"required_distance": 2900,
		"star_thresholds": [300, 450, 600],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "moving_platform", "gravity_drop", "coins"],
		"obstacles": ["fire_breath", "barriers", "exploding_crates", "lava_pits"],
		"power_ups": ["nitro", "shield", "magnet", "double_coins"]
	}
	
	# Level 11: Ultimate Challenge
	level_data[11] = {
		"name": "Ultimate Challenge",
		"theme": "ultimate",
		"background": "ultimate_bg",
		"length": 3600,
		"difficulty": "extreme",
		"required_coins": 260,
		"required_distance": 3100,
		"star_thresholds": [320, 480, 640],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "bouncy_bridge", "moving_platform", "gravity_drop", "coins"],
		"obstacles": ["barriers", "exploding_crates", "electric_fences", "wind_zones", "zero_gravity_zones"],
		"power_ups": ["nitro", "shield", "magnet", "double_coins"]
	}
	
	# Level 12: Master Track
	level_data[12] = {
		"name": "Master Track",
		"theme": "master",
		"background": "master_bg",
		"length": 4000,
		"difficulty": "extreme",
		"required_coins": 300,
		"required_distance": 3500,
		"star_thresholds": [350, 525, 700],
		"track_elements": ["straight", "ramp", "loop", "boost_pad", "bouncy_bridge", "moving_platform", "gravity_drop", "coins"],
		"obstacles": ["barriers", "exploding_crates", "electric_fences", "wind_zones", "zero_gravity_zones", "lava_pits"],
		"power_ups": ["nitro", "shield", "magnet", "double_coins"]
	}

func load_level(level_num: int):
	if level_num > max_levels:
		return null
	
	current_level = level_num
	var level = level_data[level_num]
	if level:
		current_difficulty = level.difficulty
		return level
	return null

func get_difficulty_settings():
	return difficulty_settings[current_difficulty]

func calculate_stars(coins_collected: int, distance_traveled: int, time_taken: float) -> int:
	var level = level_data[current_level]
	if not level:
		return 0
	
	var stars = 0
	
	# Coin stars
	if coins_collected >= level.star_thresholds[2]:
		stars += 3
	elif coins_collected >= level.star_thresholds[1]:
		stars += 2
	elif coins_collected >= level.star_thresholds[0]:
		stars += 1
	
	# Distance stars
	if distance_traveled >= level.required_distance:
		stars += 1
	
	# Time bonus (complete within time limit)
	var time_limit = level.length / 200.0  # Average speed needed
	if time_taken <= time_limit:
		stars += 1
	
	return min(stars, 3)

func unlock_next_level():
	if current_level < max_levels:
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager:
			game_manager.unlock_level(current_level + 1)

func get_level_progress() -> Dictionary:
	var progress = {}
	for i in range(1, max_levels + 1):
		progress[i] = {
			"unlocked": i == 1 or (i <= current_level),
			"completed": false,
			"stars": 0,
			"best_time": 0.0,
			"best_coins": 0
		}
	return progress