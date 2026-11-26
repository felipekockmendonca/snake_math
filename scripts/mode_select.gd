extends Control
# Escolha do modo de jogo e da velocidade antes da partida.

const MODES := [
	["aventura", "AVENTURA", "4 capítulos, do Vale da Soma ao Núcleo Infernal. 40 acertos restauram o reino!"],
	["soma", "TREINO  +  −", "Só adição e subtração. Termina com 30 acertos."],
	["mult", "TREINO  ×  ÷", "Só multiplicação e divisão. Termina com 30 acertos."],
]

var speed_button: Button

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = UIFactory.BG
	UIFactory.set_full_rect(bg)
	add_child(bg)
	add_child(BackgroundFX.new())
	var center := CenterContainer.new()
	UIFactory.set_full_rect(center)
	add_child(center)
	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(620, 0)
	content.add_theme_constant_override("separation", 10)
	center.add_child(content)
	var title := UIFactory.label("ESCOLHA O MODO", 40, UIFactory.PRIMARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var first: Button
	for mode in MODES:
		var button := UIFactory.button(mode[1], 420)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(start.bind(mode[0]))
		content.add_child(button)
		var description := UIFactory.label(mode[2], 16, UIFactory.MUTED)
		description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(description)
		if first == null:
			first = button
	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	content.add_child(gap)
	speed_button = UIFactory.button("", 420)
	speed_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	speed_button.add_theme_stylebox_override("normal", UIFactory.style(UIFactory.ACCENT, 12))
	speed_button.add_theme_stylebox_override("hover", UIFactory.style(Color("7fd8ff"), 12))
	speed_button.add_theme_stylebox_override("focus", UIFactory.style(Color("7fd8ff"), 12, UIFactory.TEXT, 2))
	speed_button.pressed.connect(cycle_speed)
	content.add_child(speed_button)
	refresh_speed()
	var hint := UIFactory.label("Clique na velocidade para trocar   •   ESC: voltar ao menu", 15, UIFactory.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(hint)
	first.grab_focus()
	UIFactory.stagger(content)

func cycle_speed() -> void:
	GameState.speed = (GameState.speed + 1) % GameState.SPEED_NAMES.size()
	refresh_speed()

func refresh_speed() -> void:
	speed_button.text = "VELOCIDADE: %s" % GameState.SPEED_NAMES[GameState.speed]

func start(mode: String) -> void:
	GameState.mode = mode
	Sfx.go("res://scenes/Game.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Sfx.go("res://scenes/MainMenu.tscn")
