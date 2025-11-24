extends Node

signal game_won
signal game_lost

var current_level: int = 1
var total_coins: int = 0
var unlocked_cars: Array[String] = ["fire_car"]
var current_car: String = "fire_car"
var car_upgrades: Dictionary = {}

func _ready():
	load_game_data()

func load_game_data():
	# Load saved game data
	var save_file = FileAccess.open("user://savegame.dat", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			current_level = data.get("level", 1)
			total_coins = data.get("coins", 0)
			unlocked_cars = data.get("unlocked_cars", ["fire_car"])
			current_car = data.get("current_car", "fire_car")
			car_upgrades = data.get("car_upgrades", {})

func save_game_data():
	var data = {
		"level": current_level,
		"coins": total_coins,
		"unlocked_cars": unlocked_cars,
		"current_car": current_car,
		"car_upgrades": car_upgrades
	}
	
	var save_file = FileAccess.open("user://savegame.dat", FileAccess.WRITE)
	if save_file:
		save_file.store_string(JSON.stringify(data))
		save_file.close()

func unlock_car(car_name: String):
	if car_name not in unlocked_cars:
		unlocked_cars.append(car_name)
		save_game_data()

func upgrade_car(car_name: String, upgrade_type: String, value: float):
	if not car_upgrades.has(car_name):
		car_upgrades[car_name] = {}
	car_upgrades[car_name][upgrade_type] = value
	save_game_data()

func complete_level(stars: int, coins_earned: int):
	total_coins += coins_earned
	current_level += 1
	save_game_data()
	game_won.emit()

func fail_level():
	game_lost.emit()