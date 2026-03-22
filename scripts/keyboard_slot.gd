extends PanelContainer

class_name KeyboardSlot

@onready var label: Label = $VBoxContainer/PanelContainer/LetterLabel
@onready var icon: TextureRect = $VBoxContainer/SymbolIcon
@onready var label_panel : PanelContainer = $VBoxContainer/PanelContainer

signal clicked(letter)

var slot_index = 0
var style_ativo: StyleBoxFlat

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)
	label.text = ""
	style_ativo = get_theme_stylebox("panel").duplicate()
	add_theme_stylebox_override("panel", style_ativo)
	
	modulate = Color(1, 1, 1)
	style_ativo.border_width_bottom = 3
	style_ativo.border_width_left = 3
	style_ativo.border_width_right = 3
	style_ativo.border_width_top = 3

func set_symbol(letter):
	icon.texture = AlphabetMap.mapa.get(letter)
	
func set_letter(letter):
	label.text = letter

func set_active(is_active: bool):
	if is_active:
		modulate = Color(1.5, 1.5, 1)
		style_ativo.border_width_bottom = 5
		style_ativo.border_width_left = 5
		style_ativo.border_width_right = 5
		style_ativo.border_width_top = 5
	else:
		modulate = Color(1, 1, 1)
		style_ativo.border_width_bottom = 3
		style_ativo.border_width_left = 3
		style_ativo.border_width_right = 3
		style_ativo.border_width_top = 3

func _on_gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit(label.text)

func _on_mouse_entered():
	set_active(true)

func _on_mouse_exited():
	set_active(false)
