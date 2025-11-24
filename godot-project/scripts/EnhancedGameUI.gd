extends CanvasLayer
class_name EnhancedGameUI

@onready var speed_label: Label = $HUD/SpeedLabel
@onready var nitro_bar: ProgressBar = $HUD/NitroBar
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var coin_label: Label = $HUD/CoinLabel
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var time_label: Label = $HUD/TimeLabel
@onready var mobile_controls: Control = $MobileControls
@onready var pause_button: Button = $HUD/PauseButton
@onready var fullscreen_button: Button = $HUD/FullscreenButton
@onready var pause_menu: Control = $PauseMenu
@onready var resume_button: Button = $PauseMenu/VBoxContainer/ResumeButton
@onready var restart_button: Button = $PauseMenu/VBoxContainer/RestartButton
@onready var quit_button: Button = $PauseMenu/VBoxContainer/QuitButton

var player: EnhancedPlayerCar
var level_manager: LevelManager
var game_time: float = 0.0
var is_paused: bool = false

func _ready():
	# Hide mobile controls on desktop
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		mobile_controls.visible = false
	
	# Connect pause menu signals
	pause_button.pressed.connect(_on_pause_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	
	pause_menu.visible = false

func set_player(p: EnhancedPlayerCar):
	player = p

func set_level_manager(lm: LevelManager):
	level_manager = lm
	if level_manager:
		var level_data = level_manager.load_level(level_manager.current_level)
		if level_data:
			level_label.text = "LEVEL %d: %s" % [level_manager.current_level, level_data.name]

func _process(delta):
	if not player or is_paused:
		return
	
	# Update game time
	game_time += delta
	
	# Update HUD
	speed_label.text = "SPEED: %d" % int(abs(player.current_speed))
	nitro_bar.value = player.nitro_amount
	health_bar.value = player.health
	coin_label.text = "COINS: %d" % player.coins
	distance_label.text = "DIST: %.0fm" % player.distance
	time_label.text = "TIME: %.1fs" % game_time
	
	# Check for level completion
	if level_manager:
		var level_data = level_manager.load_level(level_manager.current_level)
		if level_data and player.distance >= level_data.required_distance:
			complete_level()

func complete_level():
	if not level_manager:
		return
	
	var level_data = level_manager.load_level(level_manager.current_level)
	if not level_data:
		return
	
	var stars = level_manager.calculate_stars(player.coins, int(player.distance), game_time)
	level_manager.level_completed.emit(stars, player.coins)
	
	# Show completion screen
	show_completion_screen(stars, player.coins, game_time)

func show_completion_screen(stars: int, coins: int, time: float):
	var completion_screen = preload("res://scenes/CompletionScreen.tscn").instantiate()
	add_child(completion_screen)
	completion_screen.set_results(stars, coins, time)

func _on_pause_pressed():
	is_paused = not is_paused
	pause_menu.visible = is_paused
	get_tree().paused = is_paused

func _on_resume_pressed():
	is_paused = false
	pause_menu.visible = false
	get_tree().paused = false

func _on_restart_pressed():
	is_paused = false
	pause_menu.visible = false
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed():
	is_paused = false
	pause_menu.visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")

func _on_fullscreen_pressed():
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		fullscreen_button.text = "⛶"
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		fullscreen_button.text = "⛶"

# Mobile control functions
func _on_tilt_left_button_pressed():
	if player:
		Input.action_press("tilt_left")

func _on_tilt_left_button_released():
	if player:
		Input.action_release("tilt_left")

func _on_tilt_right_button_pressed():
	if player:
		Input.action_press("tilt_right")

func _on_tilt_right_button_released():
	if player:
		Input.action_release("tilt_right")

func _on_accelerate_button_pressed():
	if player:
		Input.action_press("accelerate")

func _on_accelerate_button_released():
	if player:
		Input.action_release("accelerate")

func _on_brake_button_pressed():
	if player:
		Input.action_press("brake")

func _on_brake_button_released():
	if player:
		Input.action_release("brake")

func _on_nitro_button_pressed():
	if player:
		Input.action_press("nitro")

func _on_nitro_button_released():
	if player:
		Input.action_release("nitro")