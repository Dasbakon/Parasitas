extends Node2D

@export var levels: Array[LevelData]

@onready var info_screen: Control = $UICanvasLayer/InfoScreenControl
@onready var puzzle_screen: Control = $UICanvasLayer/PuzzleScreenControl
@onready var next_button: Button = $UICanvasLayer/InfoScreenControl/NextButton
@onready var credits_screen: Control = $UICanvasLayer/CreditsScreenControl
var current_level_index: int = 6
var number_of_levels: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	number_of_levels = levels.size()
	load_level(current_level_index)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.game_ended.connect(_on_game_ended)
	next_button.pressed.connect(_on_next_button_pressed)
	credits_screen.hide()
	pass # Replace with function body.

func load_level(index):
	var data = levels[index]
	puzzle_screen.setup(data)
	
	puzzle_screen.show()
	info_screen.hide() 

func _on_game_ended():
	info_screen.hide()
	credits_screen.show()

func _on_level_completed():
	var data = levels[current_level_index]
	print("Prõxima fase...")
	puzzle_screen.hide()
	info_screen.setup(data)
	info_screen.show()
	pass

func _on_next_button_pressed():
	current_level_index += 1
	load_level(current_level_index)
