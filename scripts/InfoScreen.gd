extends Control

@export var tempo_para_continuar: float

@onready var images_container: HBoxContainer = $ImagesContainer
@onready var info_text: RichTextLabel = $InfoText
@onready var next_button: Button = $NextButton

var read_timer: Timer
var active_tween: Tween # Guardamos o tween para poder pará-lo se o setup for chamado de novo

func _ready() -> void:
	images_container.alignment = BoxContainer.ALIGNMENT_CENTER
	# Criamos o timer uma única vez
	read_timer = Timer.new()
	add_child(read_timer)

func setup(data: LevelData):
	# Escondemos o botão e tiramos a opacidade
	next_button.hide()
	next_button.modulate.a = 0.0
	# 1. RESET DE ESTADO (Limpeza)
	# Interrompe qualquer animação de fade que esteja acontecendo
	if active_tween:
		active_tween.kill()
	
	# Reinicia o botão (escondido e transparente)
	read_timer.stop() 
	next_button.hide()
	next_button.modulate.a = 0.0
	
	# Limpa as imagens anteriores
	for child in images_container.get_children():
		child.queue_free()

	# 2. POPULAR DADOS (Seu código original de imagens)
	var images: Array[TopImage] = data.images
	for img in images:
		var vbox = VBoxContainer.new()
		var title_label = Label.new()
		var image_texture = TextureRect.new()
		var subtitle_label = Label.new()
		
		
		images_container.add_child(vbox)
		vbox.add_child(title_label)
		vbox.add_child(image_texture)
		
		if img.subtitle:
			subtitle_label.text = img.subtitle
			subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			subtitle_label.add_theme_color_override("font_color", Color.BLACK)
			vbox.add_child(subtitle_label)
			
		title_label.text = img.image_title
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.add_theme_color_override("font_color", Color.BLACK)
		
		image_texture.texture = img.image
		image_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image_texture.custom_minimum_size = Vector2(150.0, 150.0)
	
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
	info_text.text = data.description
	info_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		
	# 3. LÓGICA DO TIMER E FADE IN
	read_timer.start(tempo_para_continuar)
	await read_timer.timeout 
	
	# Mostramos o botão (ainda transparente) e fazemos o fade
	next_button.show()
	active_tween = create_tween()
	# Leva o alfa de 0.0 para 1.0 em 1 segundo (ajuste o tempo como preferir)
	active_tween.tween_property(next_button, "modulate:a", 1.0, 1.0)
