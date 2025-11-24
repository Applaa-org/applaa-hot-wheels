extends CanvasLayer
class_name GameUI

@onready var speed_label: Label = $HUD/SpeedLabel
@onready var nitro_bar: ProgressBar = $HUD/NitroBar
@onready var fly_bar: ProgressBar = $HUD/FlyBar
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var coin_label: Label = $HUD/CoinLabel
@onready var star_label: Label = $HUD/StarLabel
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var mobile_controls: Control = $MobileControls
@onready var fullscreen_btn: Button = $HUD/FullscreenBtn

var player: PlayerCar
var level_manager: LevelManager

func _ready():
	# Hide mobile controls on desktop
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		mobile_controls.visible = false
	
	# Connect fullscreen button
	fullscreen_btn.pressed.connect(_on_fullscreen_pressed)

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
	fly_bar.value = player.fly_energy
	health_bar.value = player.health
	coin_label.text = "COINS: %d" % player.coins
	star_label.text = "STARS: %d" % player.stars
	distance_label.text = "DIST: %.0fm" % player.distance
	
	if level_manager:
		level_label.text = "LEVEL %d" % level_manager.current_level

func _on_fullscreen_pressed():
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		fullscreen_btn.text = "⛶"
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		fullscreen_btn.text = "⛶"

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