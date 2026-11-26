extends Control
# Abertura em cenas: apresenta o universo, a personagem e o conflito antes da primeira partida.

const SCENES := [
	"No Reino dos Números, cada conta tinha a sua resposta.",
	"Até o dia em que os sinais se embaralharam:\nsomar virou tirar, multiplicar virou repartir.",
	"Numi, a pequena cobra, ainda lembra o que cada sinal significa.",
	"Guie Numi até a resposta certa e devolva a ordem ao reino!",
]
const SCENE_TIME := 7.0
# Um som marca a entrada de cada cena.
const SCENE_SOUNDS := ["tick", "wrong", "level", "ok"]

var current := 0
var timer := 0.0
var art: SceneArt
var caption: Label
var counter: Label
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
	content.add_theme_constant_override("separation", 16)
	center.add_child(content)
	var title := UIFactory.label("A HISTÓRIA DE NUMI", 38, UIFactory.PRIMARY)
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

	caption = UIFactory.label("", 24, UIFactory.TEXT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.custom_minimum_size = Vector2(900, 76)
	content.add_child(caption)

	next_button = UIFactory.button("CONTINUAR")
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_button.pressed.connect(advance)
	content.add_child(next_button)
	counter = UIFactory.label("", 15, UIFactory.MUTED)
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(counter)
	next_button.grab_focus()
	show_scene(0)

func show_scene(scene_index: int) -> void:
	current = scene_index
	timer = 0.0
	art.show_scene("story", current)
	var last := current == SCENES.size() - 1
	caption.text = SCENES[current]
	caption.add_theme_color_override("font_color", UIFactory.GOLD if last else UIFactory.TEXT)
	# A legenda é "digitada" letra por letra.
	caption.visible_ratio = 0.0
	create_tween().tween_property(caption, "visible_ratio", 1.0, 1.8).set_delay(0.5)
	Sfx.play(SCENE_SOUNDS[current])
	next_button.text = "COMEÇAR" if last else "CONTINUAR"
	counter.text = "Cena %d de %d   •   Enter: avançar   •   ESC: voltar ao menu" % [current + 1, SCENES.size()]

func _process(delta: float) -> void:
	# As cenas avançam sozinhas; a última espera o jogador.
	timer += delta
	if current < SCENES.size() - 1 and timer >= SCENE_TIME:
		show_scene(current + 1)

func advance() -> void:
	if current < SCENES.size() - 1:
		show_scene(current + 1)
		return
	# Na primeira vez, a história leva ao "Como jogar" ilustrado.
	var first_time := not GameState.intro_seen
	GameState.mark_intro_seen()
	Sfx.go("res://scenes/Tutorial.tscn" if first_time else "res://scenes/ModeSelect.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Sfx.go("res://scenes/MainMenu.tscn")
