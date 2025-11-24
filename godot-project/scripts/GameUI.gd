extends CanvasLayer
class_name GameUI

@onready var speed_label: Label = $HUD/SpeedLabel
@onready var nitro_bar: ProgressBar = $HUD/NitroBar
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var coin_label: Label = $HUD/CoinLabel
@onready var distance_label: Label = $HUD/DistanceLabel
@onready var mobile_controls: Control = $MobileControls

var player: PlayerCar

func _ready():
	# Hide mobile controls on desktop
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		mobile_controls.visible = false

func set_player(p: PlayerCar):
	player = p

func _process(_delta):
	if not player:
		return
	
	# Update HUD
	speed_label.text = "SPEED: %d" % int(abs(player.current_speed))
	nitro_bar.value = player.nitro_amount
	health_bar.value = player.health
	coin_label.text = "COINS: %d" % player.coins
	distance_label.text = "DIST: %.0fm" % player.distance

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