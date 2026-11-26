extends Control

func _ready() -> void:
	build_interface()

func build_interface() -> void:
	var bg := ColorRect.new()
	bg.color = UIFactory.BG
	UIFactory.set_full_rect(bg)
	add_child(bg)
	add_child(BackgroundFX.new())

	var center := CenterContainer.new()
	UIFactory.set_full_rect(center)
	add_child(center)
	var card := VBoxContainer.new()
	card.custom_minimum_size = Vector2(520, 600)
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_theme_constant_override("separation", 14)
	center.add_child(card)

	var icon := UIFactory.label("+   −   ×   ÷", 28, UIFactory.ACCENT)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(icon)
	var title := UIFactory.label("SNAKE MATH", 60, UIFactory.PRIMARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(title)
	var subtitle := UIFactory.label("Aprenda matemática enquanto joga!", 22, UIFactory.MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(subtitle)
	var record := UIFactory.label("Recorde: %d" % GameState.high_score, 20, UIFactory.GOLD)
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(record)
	card.add_child(spacer(6))
	var play := UIFactory.button("JOGAR")
	# Na primeira vez, a história aparece antes da partida.
	play.pressed.connect(func(): Sfx.go("res://scenes/ModeSelect.tscn" if GameState.intro_seen else "res://scenes/Intro.tscn"))
	card.add_child(play)
	var story := UIFactory.button("HISTÓRIA")
	story.pressed.connect(func(): Sfx.go("res://scenes/Intro.tscn"))
	card.add_child(story)
	var tutorial := UIFactory.button("COMO JOGAR")
	tutorial.pressed.connect(func(): Sfx.go("res://scenes/Tutorial.tscn"))
	card.add_child(tutorial)
	# No navegador não existe "sair": o botão só aparece na versão desktop.
	if not OS.has_feature("web"):
		var exit := UIFactory.button("SAIR")
		exit.pressed.connect(func(): get_tree().quit())
		card.add_child(exit)
	var sound_hint := UIFactory.label("M: ligar/desligar o som   •   F11: tela cheia", 14, UIFactory.MUTED)
	sound_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(sound_hint)
	var team := UIFactory.label("Felipe Kock Mendonça  •  Guilherme Peiter  •  Matheus Tonolli Cordeiro", 14, UIFactory.MUTED)
	team.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(team)
	play.grab_focus()
	UIFactory.stagger(card)

func spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = height
	return c

