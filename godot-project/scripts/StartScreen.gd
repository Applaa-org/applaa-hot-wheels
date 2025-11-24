extends Control
class_name StartScreen

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var level_select_button: Button = $VBoxContainer/LevelSelectButton
@onready var garage_button: Button = $VBoxContainer/GarageButton
@onready var settings_button: Button = $VBoxContainer/SettingsButton

var game_titles = [
	"TURBO STUNT MASTERS",
	"EXTREME TOY RACERS",
	"BLAZING WHEELS ADVENTURE",
	"NITRO FURY RACING",
	"STUNT LEGENDS UNLEASHED",
	"TOY CAR CHAMPIONSHIP",
	"FLAME WHEEL RALLY",
	"SPEED DEMONS RACING",
	"BOOST BLAST MASTERS",
	"STUNT WARRIOR ELITE"
]

func _ready():
	# Set random game title
	title_label.text = game_titles[randi() % game_titles.size()]
	
	# Connect button signals
	start_button.pressed.connect(_on_start_pressed)
	level_select_button.pressed.connect(_on_level_select_pressed)
	garage_button.pressed.connect(_on_garage_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

func _on_start_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_level_select_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_garage_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/Garage.tscn")

func _on_settings_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://scenes/Settings.tscn")