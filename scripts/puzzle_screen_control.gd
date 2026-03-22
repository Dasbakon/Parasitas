extends Control

@onready var slot_prefab: PackedScene = preload("res://scenes/LetterSlot.tscn")
@onready var hint = $Hint
@onready var letter_container = $LetterContainer
@onready var keyboard: AlphabetKeyboard = $Alphabet

var current_answer: Array = []
var cursor_index = 0
var target_answer = ""
var slots_array: Array = []
var keyboard_array = []
var current_slot: LetterSlot

func feedback_right():
	current_slot.set_correct(true)
	
func feedback_wrong():
	current_slot.set_correct(false)

func find_next_available_slot():
	for i in range(1, slots_array.size()-1):
		var next_index = (cursor_index + i) % slots_array.size()
		
		if slots_array[next_index] == null:
			continue
			
		if not slots_array[next_index].is_right:
			update_cursor(next_index)
			return

func setup(data: LevelData):
	current_answer = []
	cursor_index = 0
	target_answer = ""
	slots_array = []
	
	target_answer = data.answer.to_upper()
	hint.text = data.puzzle_hint
	current_answer.resize(target_answer.length())
	current_answer.fill("")
	
	for i in range(target_answer.length()):
		var target_answer_char = target_answer[i]
		
		# Se caractere eh espaco
		if target_answer_char == " ":
			var spacer = Control.new()
			spacer.custom_minimum_size = Vector2(40.0, 0)
			letter_container.add_child(spacer)
			
			slots_array.append(null)
			current_answer[i] = " "
			continue
		
		var slot: LetterSlot = slot_prefab.instantiate()
		letter_container.add_child(slot)
		slots_array.append(slot)
		slot.set_symbol(target_answer[i])
		slot.slot_index = i
		slot.clicked.connect(_on_slot_clicked)

	for key in keyboard.keyboard_array:
		if key is KeyboardSlot:
			key.clicked.connect(_on_key_clicked)
	update_cursor(0)
	
func update_cursor(new_index):
	if new_index >= current_answer.size():
		return
	
	var old_slot: LetterSlot = slots_array[cursor_index]
	old_slot.set_active(false)

	cursor_index = new_index
	
	current_slot = slots_array[cursor_index]
	current_slot.set_active(true)
	
func validate_letter(index):
	if current_answer[index] == target_answer[index]:
		feedback_right()
	else:
		feedback_wrong()

func validate_word():
	var string_current_answer = "".join(current_answer)
	
	if string_current_answer == target_answer:
		print("PALAVRA CORRETA")
		keyboard.set_process(false) 
		# Aguarda um pouco para o jogador ver o resultado e avança
		await get_tree().create_timer(1.0).timeout
		EventBus.emit_signal("level_completed")
		
		for slot in letter_container.get_children():
			slot.queue_free()
	else:
		find_next_available_slot()
		return
	
	# Bloqueia o teclado para não haver mais cliques
	
func _on_key_clicked(letter):
	current_slot.label.text = letter
	current_answer[cursor_index] = letter
	validate_letter(cursor_index)
	validate_word()

func _on_slot_clicked(index):
	update_cursor(index)
