extends Control
class_name LevelSelect

@onready var level_grid: GridContainer = $ScrollContainer/VBoxContainer/LevelGrid
@onready var back_button: Button = $BackButton
@onready var coins_label: Label = $Header/CoinsLabel

var level_buttons: Array[Button] = []
var level_manager: LevelManager

func _ready():
	level_manager = LevelManager.new()
	add_child(level_manager)
	
	create_level_buttons()
	update_coins_display()
	
	back_button.pressed.connect(_on_back_pressed)

func create_level_buttons():
	for i in range(1, 13):
		var button = Button.new()
		button.custom_minimum_size = Vector2(100, 100)
		button.text = str(i)
		
		# Check if level is unlocked
		var is_unlocked = i == 1 or is_level_unlocked(i)
		
		if is_unlocked:
			button.modulate = Color.WHITE
			button.pressed.connect(_on_level_selected.bind(i))
		else:
			button.modulate = Color.GRAY
			button.disabled = true
			button.text = "🔒"
		
		# Add stars display
		var stars_label = Label.new()
		stars_label.text = get_star_display(i)
		stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stars_label.add_theme_font_size_override("font_size", 16)
		
		var vbox = VBoxContainer.new()
		vbox.add_child(button)
		vbox.add_child(stars_label)
		
		level_grid.add_child(vbox)
		level_buttons.append(button)

func is_level_unlocked(level_num: int) -> bool:
	# Check save data for unlocked levels
	var save_file = FileAccess.open("user://savegame.dat", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			var unlocked_levels = data.get("unlocked_levels", [1])
			return level_num in unlocked_levels
	return level_num == 1

func get_star_display(level_num: int) -> String:
	var save_file = FileAccess.open("user://savegame.dat", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			var level_stars = data.get("level_stars", {})
			var stars = level_stars.get(str(level_num), 0)
			return "⭐".repeat(stars)
	return ""

func update_coins_display():
	var save_file = FileAccess.open("user://savegame.dat", FileAccess.READ)
	if save_file:
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			var total_coins = data.get("coins", 0)
			coins_label.text = "COINS: %d" % total_coins

func _on_level_selected(level_num: int):
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")
	# Pass level number to game scene
	var game_scene = preload("res://scenes/Game.tscn").instantiate()
	game_scene.get_node("LevelManager").current_level = level_num

func _on_back_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")