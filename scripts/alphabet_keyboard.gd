extends PanelContainer

class_name AlphabetKeyboard

@onready var hflow = $HFlow
@onready var keyboard_slot = preload("res://scenes/KeyboardSlot.tscn")

var keyboard_array = [KeyboardSlot]

func _ready() -> void:
	for i in range(26):
		var letter_index = ord("A") + i
		
		var slot: KeyboardSlot = keyboard_slot.instantiate()
		var current_letter = char(letter_index)
		hflow.add_child(slot)
		slot.set_letter(current_letter)
		slot.set_symbol(current_letter)
		slot.slot_index = i
		keyboard_array.append(slot)
