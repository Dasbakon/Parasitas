extends PanelContainer

class_name LetterSlot

@onready var label = $VBoxContainer/PanelContainer/LetterLabel
@onready var icon = $VBoxContainer/SymbolIcon
@onready var label_panel: PanelContainer = $VBoxContainer/PanelContainer

signal clicked(index)

var slot_index = 0
var style_ativo: StyleBoxFlat
var validated = false
var is_right = false
var old_color = Color(1,1,1)

func _ready() -> void:
	label_panel.gui_input.connect(_on_gui_input)
	label.text = ""
	style_ativo = label_panel.get_theme_stylebox("panel").duplicate()
	label_panel.add_theme_stylebox_override("panel", style_ativo)

func set_correct(is_correct: bool):
	if is_correct:
		set_green()
		is_right = true
	else:
		set_red()
		is_right = false

func set_green():
	label_panel.modulate = Color(0.0, 1.0, 0.0, 1.0)
	old_color = label_panel.modulate
func set_red():
	label_panel.modulate = Color(0.8, 0.0, 0.0, 1.0)
	old_color = label_panel.modulate

func set_symbol(letter):
	icon.texture = AlphabetMap.mapa.get(letter)
	
func set_letter(letter):
	label.text = letter

func set_active(is_active: bool):
	if is_active:
		label_panel.modulate = Color(1.5, 1.5, 1)
		style_ativo.border_width_bottom = 5
		style_ativo.border_width_left = 5
		style_ativo.border_width_right = 5
		style_ativo.border_width_top = 5
	else:
		label_panel.modulate = old_color
		style_ativo.border_width_bottom = 3
		style_ativo.border_width_left = 3
		style_ativo.border_width_right = 3
		style_ativo.border_width_top = 3

func _on_gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit(slot_index)
	
