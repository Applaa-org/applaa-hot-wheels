extends CanvasLayer
class_name GameUI

@onready var speed_label: Label = $HUD/SpeedLabel
@onready var nitro_bar: ProgressBar = $HUD/NitroBar
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var fly_energy_bar: ProgressBar = $HUD/FlyEnergyBar
@onready var coin_label: Label = $HUD/CoinLabel
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var stars_label: Label = $HUD/StarsLabel
@onready var mobile_controls: Control = $MobileControls
@onready var pause_menu: Control = $PauseMenu
@onready var level_complete: Control = $LevelComplete
@onready var game_over: Control = $GameOver

var player: PlayerCar
var level_manager: LevelManager
var is_paused: bool = false

func _ready():
	# Hide mobile controls on desktop
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		mobile_controls.visible = false
	
	# Hide menus initially
	pause_menu.visible = false
	level_complete.visible = false
	game_over.visible = false

func set_player(p: PlayerCar):
	player = p

func set_level_manager(lm: LevelManager):
	level_manager = lm

func _process(_delta):
	if not player:
		return
	
	# Update HUD
	speed_label.text = "SPEED: %d" % int(abs(player.current_speed))
	nitro_bar.value = player.nitro_amount
	health_bar.value = player.health
	fly_energy_bar.value = player.fly_energy
	coin_label.text = "COINS: %d" % player.coins
	distance_label.text = "DIST: %.0fm" % player.distance
	level_label.text = "LEVEL %d" % level_manager.current_level
	stars_label.text = "STARS: %d" % player.stars_collected
	
	# Check for pause input
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func toggle_pause():
	is_paused = not is_paused
	pause_menu.visible = is_paused
	get_tree().paused = is_paused

func show_level_complete():
	level_complete.visible = true
	get_tree().paused = true

func show_game_over():
	game_over.visible = true
	get_tree().paused = true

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

func _on_jump_button_pressed():
	if player:
		Input.action_press("jump")

func _on_jump_button_released():
	if player:
		Input.action_release("jump")

func _on_fullscreen_button_pressed():
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _on_resume_button_pressed():
	toggle_pause()

func _on_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_main_menu_button_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")

func _on_next_level_button_pressed():
	get_tree().paused = false
	level_manager.next_level()
	level_complete.visible = false

func _on_retry_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()