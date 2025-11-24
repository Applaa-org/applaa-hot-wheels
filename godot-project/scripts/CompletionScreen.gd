extends Control
class_name CompletionScreen

@onready var stars_container: HBoxContainer = $VBoxContainer/StarsContainer
@onready var coins_label: Label = $VBoxContainer/CoinsLabel
@onready var time_label: Label = $VBoxContainer/TimeLabel
@onready var next_level_button: Button = $VBoxContainer/NextLevelButton
@onready var retry_button: Button = $VBoxContainer/RetryButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

var stars_earned: int = 0
var coins_earned: int = 0
var time_taken: float = 0.0

func _ready():
	next_level_button.pressed.connect(_on_next_level_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func set_results(stars: int, coins: int, time: float):
	stars_earned = stars
	coins_earned = coins
	time_taken = time
	
	update_display()

func update_display():
	# Display stars
	for i in range(3):
		var star_label = Label.new()
		star_label.text = "⭐"
		star_label.add_theme_font_size_override("font_size", 48)
		
		if i < stars_earned:
			star_label.modulate = Color.YELLOW
		else:
			star_label.modulate = Color.GRAY
		
		stars_container.add_child(star_label)
	
	# Display stats
	coins_label.text = "Coins Collected: %d" % coins_earned
	time_label.text = "Time: %.1f seconds" % time_taken
	
	# Check if there's a next level
	var level_manager = get_node_or_null("/root/LevelManager")
	if level_manager and level_manager.current_level >= level_manager.max_levels:
		next_level_button.text = "GAME COMPLETE!"
		next_level_button.disabled = true

func _on_next_level_pressed():
	$ClickSound.play()
	var level_manager = get_node_or_null("/root/LevelManager")
	if level_manager:
		level_manager.current_level += 1
		level_manager.unlock_next_level()
	get_tree().reload_current_scene()

func _on_retry_pressed():
	$ClickSound.play()
	get_tree().reload_current_scene()

func _on_menu_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")