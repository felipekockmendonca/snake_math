extends Control
# "Como jogar" ilustrado: cada passo tem uma cena animada e uma explicação curta.

const STEPS := [
	["1. MOVA NUMI", "Use WASD ou as setas. Numi anda sozinha: você só escolhe a direção.\nESC pausa o jogo e M liga ou desliga o som."],
	["2. LEVE NUMI ATÉ A RESPOSTA", "Leia a conta no topo e passe por cima da resposta certa.\nCada acerto vale 10 pontos e faz Numi crescer."],
	["3. OLHE O SINAL!", "As duas respostas usam os mesmos números.\nUma segue o sinal da conta; a outra é o resultado do sinal trocado."],
	["4. VOCÊ TEM 3 VIDAS", "Resposta errada custa uma vida, e o jogo mostra de qual conta veio aquele número.\nBater na parede ou no próprio corpo também custa uma vida."],
	["5. RESTAURE O REINO", "A Aventura tem 4 capítulos de 10 acertos, cada um com um sinal novo.\nA cada 5 acertos Numi acelera. Complete os 40 para restaurar o reino e vencer!"],
]

var current := 0
var art: SceneArt
var step_title: Label
var step_text: Label
var counter: Label
var previous_button: Button
var next_button: Button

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
	content.add_theme_constant_override("separation", 12)
	center.add_child(content)
	var title := UIFactory.label("COMO JOGAR", 38, UIFactory.PRIMARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)

	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UIFactory.style(Color("0e1b30"), 14, Color("31597d"), 3))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(frame)
	var window := Control.new()
	window.custom_minimum_size = Vector2(SceneArt.W, SceneArt.H)
	window.clip_contents = true
	frame.add_child(window)
	art = SceneArt.new()
	window.add_child(art)

	step_title = UIFactory.label("", 26, UIFactory.ACCENT)
	step_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(step_title)
	step_text = UIFactory.label("", 19, UIFactory.TEXT)
	step_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	step_text.custom_minimum_size = Vector2(900, 58)
	content.add_child(step_text)

	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 24)
	content.add_child(nav)
	previous_button = UIFactory.button("ANTERIOR", 200)
	previous_button.pressed.connect(func(): show_step(current - 1))
	nav.add_child(previous_button)
	counter = UIFactory.label("", 20, UIFactory.MUTED)
	counter.custom_minimum_size.x = 80
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nav.add_child(counter)
	next_button = UIFactory.button("PRÓXIMO", 200)
	next_button.pressed.connect(next_step)
	nav.add_child(next_button)
	var hint := UIFactory.label("Enter: próximo passo   •   ESC: voltar ao menu", 15, UIFactory.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(hint)
	next_button.grab_focus()
	show_step(0)

func show_step(step: int) -> void:
	current = clampi(step, 0, STEPS.size() - 1)
	art.show_scene("tutorial", current)
	step_title.text = STEPS[current][0]
	step_text.text = STEPS[current][1]
	counter.text = "%d / %d" % [current + 1, STEPS.size()]
	previous_button.disabled = current == 0
	next_button.text = "JOGAR" if current == STEPS.size() - 1 else "PRÓXIMO"

func next_step() -> void:
	if current == STEPS.size() - 1:
		Sfx.go("res://scenes/ModeSelect.tscn")
	else:
		show_step(current + 1)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Sfx.go("res://scenes/MainMenu.tscn")
