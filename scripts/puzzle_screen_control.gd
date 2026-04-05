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
		#await get_tree().create_timer(1.0).timeout
		await win_effect()
		EventBus.emit_signal("level_completed")
		
		for slot in letter_container.get_children():
			slot.queue_free()
	else:
		find_next_available_slot()
		return

func win_effect():
	# Criar 8 explosões em sequência
	for i in range(8):
		# Posição aleatória na tela (ajuste os valores conforme o tamanho do seu jogo)
		var random_pos = Vector2(
			randf_range(200, 1000), 
			randf_range(100, 500)
		)
		_create_explosion(random_pos)
		
		# Pequeno atraso entre uma explosão e outra para não disparar tudo junto
		await get_tree().create_timer(0.3).timeout

func _create_explosion(pos: Vector2):
	var colors = [Color.YELLOW, Color.CYAN, Color.MAGENTA, Color.LIME_GREEN, Color.ORANGE_RED]
	var explosion_color = colors.pick_random()
	
	for j in range(20):
		var particle = ColorRect.new()
		particle.custom_minimum_size = Vector2(8, 8)
		particle.color = explosion_color
		particle.position = pos
		particle.pivot_offset = Vector2(4, 4)
		
		add_child(particle)
		
		var angle = randf_range(0, TAU)
		var distance = randf_range(100, 300)
		var target_pos = pos + Vector2(cos(angle), sin(angle)) * distance
		
		var tween = create_tween()
		tween.set_parallel(true)
		
		# --- CORREÇÃO AQUI ---
		# Usamos TRANS_QUAD (ou TRANS_SINE) e EASE_OUT
		tween.tween_property(particle, "position", target_pos, 1.0)\
			.set_trans(Tween.TRANS_QUAD)\
			.set_ease(Tween.EASE_OUT)
		
		tween.tween_property(particle, "modulate:a", 0.0, 1.0)
		tween.tween_property(particle, "rotation_degrees", randf_range(-180, 180), 1.0)
		
		# Efeito de queda (gravidade)
		tween.set_parallel(false)
		tween.tween_property(particle, "position:y", target_pos.y + 100, 1.0)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN)
		
		tween.tween_callback(particle.queue_free)
	
func _on_key_clicked(letter):
	current_slot.label.text = letter
	current_answer[cursor_index] = letter
	validate_letter(cursor_index)
	validate_word()

func _on_slot_clicked(index):
	update_cursor(index)
