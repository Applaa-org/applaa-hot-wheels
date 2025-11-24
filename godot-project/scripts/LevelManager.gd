extends Node
class_name LevelManager

@export var current_level: int = 1
@export var max_levels: int = 12

var level_data = {
	1: {"name": "Beginner's Ramp", "difficulty": "Easy", "villains": 2, "coins": 15, "stars": 3},
	2: {"name": "First Loop", "difficulty": "Easy", "villains": 3, "coins": 20, "stars": 4},
	3: {"name": "Boost Madness", "difficulty": "Medium", "villains": 4, "coins": 25, "stars": 5},
	4: {"name": "Bouncy Bridge", "difficulty": "Medium", "villains": 4, "coins": 30, "stars": 6},
	5: {"name": "Flying Start", "difficulty": "Medium", "villains": 5, "coins": 35, "stars": 7},
	6: {"name": "Villain Attack", "difficulty": "Hard", "villains": 6, "coins": 40, "stars": 8},
	7: {"name": "Nitro Rush", "difficulty": "Hard", "villains": 7, "coins": 45, "stars": 9},
	8: {"name": "Gravity Drop", "difficulty": "Hard", "villains": 7, "coins": 50, "stars": 10},
	9: {"name": "Expert Loop", "difficulty": "Expert", "villains": 8, "coins": 55, "stars": 11},
	10: {"name": "Flying Madness", "difficulty": "Expert", "villains": 9, "coins": 60, "stars": 12},
	11: {"name": "Ultimate Challenge", "difficulty": "Expert", "villains": 10, "coins": 65, "stars": 13},
	12: {"name": "Master Racer", "difficulty": "Insane", "villains": 12, "coins": 75, "stars": 15}
}

signal level_completed(level: int, stars_earned: int)
signal level_failed(level: int)

func get_current_level_data():
	return level_data.get(current_level, level_data[1])

func get_difficulty_multiplier():
	var difficulty = get_current_level_data()["difficulty"]
	match difficulty:
		"Easy": return 1.0
		"Medium": return 1.3
		"Hard": return 1.6
		"Expert": return 2.0
		"Insane": return 2.5
		_: return 1.0

func complete_level(stars_earned: int):
	level_completed.emit(current_level, stars_earned)
	if current_level < max_levels:
		current_level += 1

func fail_level():
	level_failed.emit(current_level)

func restart_level():
	# Reset current level
	pass

func get_villain_types_for_level():
	var available_types = ["basic"]
	if current_level >= 3:
		available_types.append("fast")
	if current_level >= 5:
		available_types.append("heavy")
	if current_level >= 8:
		available_types.append("flying")
	return available_types