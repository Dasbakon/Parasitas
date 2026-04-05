extends Node2D

@export var levels: Array[LevelData]

@onready var info_screen: Control = $UICanvasLayer/InfoScreenControl
@onready var puzzle_screen: Control = $UICanvasLayer/PuzzleScreenControl
@onready var next_button: Button = $UICanvasLayer/InfoScreenControl/NextButton
@onready var credits_screen: Control = $UICanvasLayer/CreditsScreenControl
@onready var title_screen: Control = $UICanvasLayer/TitleScreenControl

var current_level_index: int = 0
var number_of_levels: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	number_of_levels = levels.size()
	EventBus.game_started.connect(_on_game_started)
	$UICanvasLayer/TitleScreenControl/PlayButton.pressed.connect(_on_play_button_pressed)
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

func _on_game_started():
	load_level(current_level_index)
	title_screen.hide()

func _on_level_completed():
	var data = levels[current_level_index]
	print("Prõxima fase...")
	puzzle_screen.hide()
	info_screen.setup(data)
	info_screen.show()
	
	if current_level_index == number_of_levels-1:
		$UICanvasLayer/InfoScreenControl/NextButton.text = "FIM DO JOGO"
	pass

func _on_next_button_pressed():
	current_level_index += 1
	
	if current_level_index == number_of_levels:
		EventBus.game_ended.emit()
		return
		 
	load_level(current_level_index)

func _on_play_button_pressed():
	EventBus.game_started.emit()
