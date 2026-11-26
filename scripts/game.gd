extends Control

const CELL_SIZE := 32
const COLUMNS := 30
const ROWS := 15
const BOARD_SIZE := Vector2(COLUMNS * CELL_SIZE, ROWS * CELL_SIZE)
const BOARD_POSITION := Vector2(160, 168)
const KINGDOM_GOAL := 30
const CHAPTER_SIZE := 10
# Capítulos da Aventura: nome e texto da cena de entrada.
const CHAPTERS := [
	["Vale da Soma", "Aqui os sinais de juntar e de tirar se confundiram.\nMostre a Numi qual é qual."],
	["Torres da Multiplicação", "As torres do reino se apagaram.\nCada conta de vezes acende uma janela."],
	["Ponte da Divisão", "A ponte se partiu em pedaços.\nDividir do jeito certo coloca cada tábua no lugar."],
	["Núcleo Infernal", "Foi aqui que os sinais se embaralharam. Agora as contas têm\nduas operações: a multiplicação vem primeiro!"],
]
const CHAPTER_BACKGROUNDS := [Color("0e1b30"), Color("161233"), Color("0a2230"), Color("230b14")]
const CHAPTER_LINES := [Color(0.18, 0.31, 0.45, 0.22), Color(0.42, 0.33, 0.75, 0.2), Color(0.2, 0.6, 0.62, 0.2), Color(1.0, 0.3, 0.35, 0.2)]
# Cor neon de Numi e do campo a cada 5 acertos seguidos sem perder vida.
const STREAK_COLORS := [Color("43d17c"), Color("54c8ff"), Color("b388ff"), Color("ff5fd2"), Color("ffd166")]
const KINGDOM_BONUS := 50
const BLUR_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * 5.0;
	vec3 sum = vec3(0.0);
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			sum += texture(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * px).rgb;
		}
	}
	COLOR = vec4(mix(sum / 49.0, vec3(0.02, 0.04, 0.08), 0.55), 1.0);
}
"""

var snake: Snake
var math := MathManager.new()
var answer_tokens: Array[AnswerToken] = []
var operation: Dictionary
var score := 0
var correct_count := 0
var error_count := 0
var lives := 3
var level := 1
var elapsed := 0.0
var step_interval := 0.22
var ended := false
var feedback_tween: Tween
var countdown_active := true
var freeze_time := 0.0
var banner_tween: Tween
var flash_tween: Tween

var countdown_label: Label
var banner_label: Label
var hint_label: Label
var flash: ColorRect
var lives_display: LivesDisplay
var shown_score := 0.0
var shown_progress := 0.0
var kingdom_label: Label
var kingdom_bar: ColorRect
var restored := false
var won := false
var infernal := false
var chapter := 1
var chapter_card_active := false
var chapter_card: ColorRect
var chapter_title: Label
var chapter_text: Label
var chapter_art: SceneArt
var chapter_shown_at := 0
var streak := 0
var board_style: StyleBoxFlat
# Versão de demonstração: no modo Aventura o jogo se joga sozinho.
var demo := false
var grid: BoardBackground
var first_countdown := true
var op_stats := {}

var score_label: Label
var stats_label: Label
var operation_label: Label
var feedback_label: Label
var pause_overlay: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	build_interface()
	start_game()

func build_interface() -> void:
	var bg := ColorRect.new()
	bg.color = UIFactory.BG
	UIFactory.set_full_rect(bg)
	add_child(bg)
	add_child(BackgroundFX.new())

	var header := PanelContainer.new()
	header.position = Vector2(32, 22)
	header.size = Vector2(1216, 122)
	header.add_theme_stylebox_override("panel", UIFactory.panel_glow(UIFactory.style(Color(0.075, 0.137, 0.24, 0.92), 18, Color("2f5d8f"), 2), UIFactory.ACCENT, 12))
	add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 26)
	header.add_child(header_row)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 215
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	header_row.add_child(left)
	left.add_child(UIFactory.label("SNAKE MATH", 24, UIFactory.PRIMARY))
	kingdom_label = UIFactory.label("", 16, UIFactory.GOLD)
	left.add_child(kingdom_label)
	var bar_bg := ColorRect.new()
	bar_bg.color = Color("24476d")
	bar_bg.custom_minimum_size = Vector2(170, 8)
	bar_bg.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(bar_bg)
	kingdom_bar = ColorRect.new()
	kingdom_bar.color = UIFactory.GOLD
	kingdom_bar.size = Vector2(0, 8)
	bar_bg.add_child(kingdom_bar)
	bar_bg.visible = GameState.mode == "aventura"
	operation_label = UIFactory.label("Resolva:", 37, UIFactory.TEXT)
	operation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	operation_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	operation_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(operation_label)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 310
	header_row.add_child(right)
	score_label = UIFactory.label("Pontuação: 0  •  Nível: 1", 20, UIFactory.GOLD)
	stats_label = UIFactory.label("Acertos: 0  •  Erros: 0", 17)
	right.add_child(score_label)
	right.add_child(stats_label)
	var lives_row := HBoxContainer.new()
	lives_row.add_theme_constant_override("separation", 8)
	lives_row.add_child(UIFactory.label("Vidas:", 17))
	lives_display = LivesDisplay.new()
	lives_display.custom_minimum_size = Vector2(90, 24)
	lives_row.add_child(lives_display)
	right.add_child(lives_row)

	var board_panel := PanelContainer.new()
	board_panel.position = BOARD_POSITION - Vector2(8, 8)
	board_panel.size = BOARD_SIZE + Vector2(16, 16)
	board_style = UIFactory.panel_glow(UIFactory.style(Color("0e1b30"), 14, Color("31597d"), 3), Color("43d17c"), 18)
	board_panel.add_theme_stylebox_override("panel", board_style)
	add_child(board_panel)
	grid = BoardBackground.new()
	grid.position = BOARD_POSITION
	grid.board_size = BOARD_SIZE
	grid.cell_size = CELL_SIZE
	add_child(grid)

	flash = ColorRect.new()
	flash.position = BOARD_POSITION
	flash.size = BOARD_SIZE
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.z_index = 5
	add_child(flash)

	feedback_label = UIFactory.label("", 24, UIFactory.PRIMARY)
	feedback_label.position = Vector2(40, 670)
	feedback_label.size = Vector2(1200, 40)
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(feedback_label)

	hint_label = UIFactory.label("WASD ou Setas: mover   •   ESC: pausar   •   M: som", 18, UIFactory.MUTED)
	hint_label.position = Vector2(40, 674)
	hint_label.size = Vector2(1200, 32)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint_label)

	banner_label = UIFactory.label("", 34, UIFactory.GOLD)
	banner_label.position = BOARD_POSITION + Vector2(0, 24)
	banner_label.size = Vector2(BOARD_SIZE.x, 48)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.z_index = 6
	banner_label.modulate.a = 0.0
	add_child(banner_label)

	countdown_label = UIFactory.label("", 120, UIFactory.TEXT)
	countdown_label.position = BOARD_POSITION
	countdown_label.size = BOARD_SIZE
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	countdown_label.z_index = 6
	add_child(countdown_label)
	build_pause_overlay()

func build_pause_overlay() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.color = Color(0.02, 0.04, 0.08, 0.9)
	# Fica acima da cobra e das respostas e desfoca tudo o que está atrás.
	pause_overlay.z_index = 20
	var blur := Shader.new()
	blur.code = BLUR_SHADER
	var blur_material := ShaderMaterial.new()
	blur_material.shader = blur
	pause_overlay.material = blur_material
	UIFactory.set_full_rect(pause_overlay)
	pause_overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_overlay.visible = false
	add_child(pause_overlay)
	var center := CenterContainer.new()
	UIFactory.set_full_rect(center)
	pause_overlay.add_child(center)
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 16)
	center.add_child(card)
	var title := UIFactory.label("JOGO PAUSADO", 42, UIFactory.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(title)
	var resume := UIFactory.button("CONTINUAR")
	resume.pressed.connect(toggle_pause)
	card.add_child(resume)
	var restart := UIFactory.button("REINICIAR")
	restart.pressed.connect(restart_game)
	card.add_child(restart)
	var menu := UIFactory.button("MENU PRINCIPAL")
	menu.pressed.connect(go_to_menu)
	card.add_child(menu)

func demo_steer() -> void:
	# Piloto automático: menor caminho até a resposta certa, desviando do corpo,
	# das paredes e da resposta errada; sem caminho, vai para o lado com mais espaço.
	var head := snake.cells[0]
	var target := Vector2i(-1, -1)
	var blocked := {}
	for cell in snake.cells:
		blocked[cell] = true
	for token in answer_tokens:
		var cell := Vector2i((token.position - BOARD_POSITION) / CELL_SIZE)
		if token.is_correct:
			target = cell
		else:
			blocked[cell] = true
	var best := snake.direction
	var best_space := -1
	var best_distance := 99999
	for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if step + snake.direction == Vector2i.ZERO:
			continue
		var next: Vector2i = head + step
		if not demo_free(next, blocked):
			continue
		var search := demo_search(next, target, blocked)
		# Só segue o caminho curto se sobrar espaço para o corpo passar.
		var enough: bool = search.space >= snake.cells.size() + 2
		var distance: int = search.distance if enough else 99999
		if distance < best_distance or (distance == best_distance and search.space > best_space):
			best_distance = distance
			best_space = search.space
			best = step
	snake.direction_queue.clear()
	snake.direction_queue.append(best)

func demo_free(cell: Vector2i, blocked: Dictionary) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < COLUMNS and cell.y < ROWS and not blocked.has(cell)

func demo_search(start: Vector2i, target: Vector2i, blocked: Dictionary) -> Dictionary:
	# Busca em largura: devolve a distância até o alvo e o tamanho da área alcançável.
	var distances := {start: 1}
	var queue: Array[Vector2i] = [start]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = cell + step
			if distances.has(next) or not demo_free(next, blocked):
				continue
			distances[next] = distances[cell] + 1
			queue.append(next)
	return {"distance": distances.get(target, 9999), "space": queue.size()}

func start_game() -> void:
	demo = OS.has_feature("demo") and GameState.mode == "aventura"
	snake = Snake.new()
	snake.position = BOARD_POSITION
	add_child(snake)
	snake.setup(COLUMNS, ROWS, CELL_SIZE)
	snake.stepped.connect(on_snake_stepped)
	snake.crashed.connect(on_crash)
	update_level()
	apply_theme()
	new_round()
	update_hud()
	if GameState.mode == "aventura":
		show_chapter_card()
	else:
		run_countdown()

func goal() -> int:
	# A Aventura tem 4 capítulos de 10 acertos; os treinos terminam em 30.
	return CHAPTER_SIZE * CHAPTERS.size() if GameState.mode == "aventura" else KINGDOM_GOAL

func build_chapter_card() -> void:
	chapter_card = ColorRect.new()
	chapter_card.color = Color(0.02, 0.04, 0.08, 0.9)
	chapter_card.z_index = 15
	UIFactory.set_full_rect(chapter_card)
	chapter_card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			close_chapter_card())
	add_child(chapter_card)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIFactory.set_full_rect(center)
	chapter_card.add_child(center)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 16)
	center.add_child(content)
	chapter_title = UIFactory.label("", 36, UIFactory.GOLD)
	chapter_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(chapter_title)
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", UIFactory.panel_glow(UIFactory.style(Color("0e1b30"), 14, UIFactory.GOLD, 3), UIFactory.GOLD, 14))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(frame)
	var window := Control.new()
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.custom_minimum_size = Vector2(SceneArt.W, SceneArt.H)
	window.clip_contents = true
	frame.add_child(window)
	chapter_art = SceneArt.new()
	window.add_child(chapter_art)
	chapter_text = UIFactory.label("", 22, UIFactory.TEXT)
	chapter_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(chapter_text)
	var hint := UIFactory.label("Enter ou clique: continuar", 15, UIFactory.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(hint)

func show_chapter_card() -> void:
	# Cena de entrada de cada capítulo: a partida espera até ela fechar.
	chapter_card_active = true
	if chapter_card == null:
		build_chapter_card()
	var data: Array = CHAPTERS[chapter - 1]
	chapter_title.text = "CAPÍTULO %d  •  %s" % [chapter, data[0]]
	chapter_text.text = data[1]
	chapter_art.show_scene("chapter", chapter - 1)
	chapter_card.visible = true
	chapter_card.modulate.a = 0.0
	create_tween().tween_property(chapter_card, "modulate:a", 1.0, 0.35)
	Sfx.play("level")
	chapter_shown_at = Time.get_ticks_msec()
	var shown_chapter := chapter
	await get_tree().create_timer(6.5, false).timeout
	if chapter_card_active and shown_chapter == chapter:
		close_chapter_card()

func close_chapter_card() -> void:
	# Ignora toques nos primeiros instantes, para ninguém pular a cena sem querer.
	if not chapter_card_active or Time.get_ticks_msec() - chapter_shown_at < 700:
		return
	chapter_card_active = false
	var tween := create_tween()
	tween.tween_property(chapter_card, "modulate:a", 0.0, 0.25)
	tween.tween_callback(func() -> void: chapter_card.visible = false)
	run_countdown()

func run_countdown() -> void:
	# Dá tempo de ler a primeira conta antes de a cobra andar.
	countdown_active = true
	var steps := ["3", "2", "1", "VAI!"] if first_countdown else ["2", "1", "VAI!"]
	for text in steps:
		countdown_label.text = text
		# Cada número entra grande e assenta.
		countdown_label.pivot_offset = countdown_label.size * 0.5
		countdown_label.scale = Vector2(1.5, 1.5)
		countdown_label.modulate.a = 0.0
		var pop := create_tween().set_parallel(true)
		pop.tween_property(countdown_label, "scale", Vector2.ONE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		pop.tween_property(countdown_label, "modulate:a", 1.0, 0.15)
		Sfx.play("go" if text == "VAI!" else "tick")
		await get_tree().create_timer(0.65, false).timeout
	countdown_label.text = ""
	countdown_active = false
	if not first_countdown:
		return
	first_countdown = false
	create_tween().tween_property(hint_label, "modulate:a", 0.0, 0.6).set_delay(4.0)

func _process(delta: float) -> void:
	if ended or get_tree().paused or countdown_active or chapter_card_active:
		return
	# A pontuação conta até o valor novo em vez de trocar de uma vez.
	if absf(shown_score - score) > 0.5:
		shown_score = lerpf(shown_score, float(score), minf(1.0, delta * 9.0))
		refresh_score()
	elif shown_score != float(score):
		shown_score = float(score)
		refresh_score()
	if freeze_time > 0.0:
		# Pausa curta depois de um erro, para dar tempo de ler a explicação.
		freeze_time -= delta
		return
	elapsed += delta
	if elapsed >= step_interval:
		elapsed -= step_interval
		if demo:
			demo_steer()
		snake.move_one_step()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not ended:
		toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if chapter_card_active:
		if event.is_action_pressed("ui_accept") and not get_tree().paused:
			close_chapter_card()
			get_viewport().set_input_as_handled()
		return
	if get_tree().paused or ended or demo:
		return
	if event.is_action_pressed("move_up"):
		snake.set_requested_direction(Vector2i.UP)
	elif event.is_action_pressed("move_down"):
		snake.set_requested_direction(Vector2i.DOWN)
	elif event.is_action_pressed("move_left"):
		snake.set_requested_direction(Vector2i.LEFT)
	elif event.is_action_pressed("move_right"):
		snake.set_requested_direction(Vector2i.RIGHT)

func on_snake_stepped(head_cell: Vector2i) -> void:
	for token in answer_tokens:
		if Vector2i((token.position - BOARD_POSITION) / CELL_SIZE) == head_cell:
			resolve_answer(token)
			return

func resolve_answer(token: AnswerToken) -> void:
	if not op_stats.has(operation.op):
		op_stats[operation.op] = [0, 0]
	op_stats[operation.op][0 if token.is_correct else 1] += 1
	streak = streak + 1 if token.is_correct else 0
	if token.is_correct:
		score += 10
		correct_count += 1
		snake.grow()
		show_feedback("CORRETO! +10   %s" % operation.solved, UIFactory.PRIMARY, 1.0)
		float_points(token.position, "+10")
		burst(token.position, UIFactory.GOLD, 26)
		flash_board(UIFactory.PRIMARY)
		Sfx.play("ok")
	else:
		error_count += 1
		lives -= 1
		var message := "Quase!  %s" % operation.solved
		if operation.wrong_source != "":
			message += "   •   %d seria %s" % [operation.wrong, operation.wrong_source]
		show_feedback(message, UIFactory.DANGER, 3.0)
		flash_board(UIFactory.DANGER)
		Sfx.play("wrong")
		burst(token.position, UIFactory.DANGER, 30)
		shake(9.0)
		snake.hurt = 0.6
		freeze_time = 0.9
	var previous_level := level
	update_level()
	var next_chapter := mini(1 + int(correct_count / CHAPTER_SIZE), CHAPTERS.size())
	if GameState.mode == "aventura" and next_chapter > chapter and correct_count < goal():
		# Novo capítulo: muda o campo, as contas e mostra a cena de entrada.
		chapter = next_chapter
		infernal = chapter == CHAPTERS.size()
		if infernal:
			# A trilha acelera junto com o desafio.
			Sfx.music.pitch_scale = 1.22
		apply_theme()
		update_hud()
		new_round()
		show_chapter_card()
		return
	if level > previous_level:
		announce_level()
	apply_theme()
	if correct_count >= goal():
		# Fim do jogo: a meta foi atingida.
		won = true
		restored = GameState.mode == "aventura"
		score += KINGDOM_BONUS
		update_hud()
		end_game("Você restaurou o Reino dos Números!" if restored else "Treino concluído: %d acertos!" % goal())
		return
	update_hud()
	if lives <= 0:
		end_game("Todas as vidas foram perdidas")
	else:
		new_round()

func update_level() -> void:
	level = 1 + int(correct_count / 5)
	step_interval = maxf(0.105, 0.22 - (level - 1) * 0.014) * GameState.SPEED_FACTORS[GameState.speed]

func new_round() -> void:
	for token in answer_tokens:
		token.collect()
	answer_tokens.clear()
	operation = math.generate(level, GameState.mode, infernal, chapter)
	operation_label.text = "Resolva:  %s" % operation.text
	# A conta nova "salta" para chamar o olhar.
	operation_label.pivot_offset = operation_label.size * 0.5
	operation_label.scale = Vector2(1.18, 1.18)
	create_tween().tween_property(operation_label, "scale", Vector2.ONE, 0.25).set_ease(Tween.EASE_OUT)
	var free_cells: Array[Vector2i] = []
	for y in range(ROWS):
		for x in range(COLUMNS):
			var cell := Vector2i(x, y)
			if not snake.occupies(cell):
				free_cells.append(cell)
	free_cells.shuffle()
	var head := snake.cells[0]
	var first := pick_cell(free_cells, head, Vector2i(-99, -99))
	free_cells.erase(first)
	var second := pick_cell(free_cells, head, first)
	spawn_answer(first, int(operation.correct), true)
	spawn_answer(second, int(operation.wrong), false)

func pick_cell(free_cells: Array[Vector2i], head: Vector2i, other: Vector2i) -> Vector2i:
	# Evita respostas coladas na cabeça da cobra, na parede ou uma na outra,
	# para que ninguém "escolha" uma resposta sem ter tempo de ler a conta.
	for cell in free_cells:
		var far_from_head := absi(cell.x - head.x) + absi(cell.y - head.y) >= 6
		var away_from_wall := cell.x >= 1 and cell.y >= 1 and cell.x < COLUMNS - 1 and cell.y < ROWS - 1
		var far_from_other := absi(cell.x - other.x) + absi(cell.y - other.y) >= 4
		if far_from_head and away_from_wall and far_from_other:
			return cell
	return free_cells[0]

func spawn_answer(cell: Vector2i, value: int, correct: bool) -> void:
	var token := AnswerToken.new()
	token.position = BOARD_POSITION + Vector2(cell * CELL_SIZE)
	add_child(token)
	token.configure(value, correct, CELL_SIZE)
	answer_tokens.append(token)

func update_hud() -> void:
	refresh_score()
	stats_label.text = "Acertos: %d  •  Erros: %d  •  Sequência: %d" % [correct_count, error_count, streak]
	lives_display.lives = lives
	lives_display.queue_redraw()
	if GameState.mode == "aventura":
		var progress := minf(1.0, float(correct_count) / goal())
		kingdom_label.text = "Reino restaurado!" if restored else "Cap. %d/%d  •  Reino: %d%%" % [chapter, CHAPTERS.size(), int(progress * 100.0)]
		create_tween().tween_property(kingdom_bar, "size:x", 170.0 * progress, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	else:
		kingdom_label.text = "%s  •  %d/%d" % [GameState.MODE_NAMES[GameState.mode], correct_count, goal()]

func announce_level() -> void:
	show_banner("NÍVEL %d  •  Mais rápido!" % level, 1.6)
	Sfx.play("level")

func refresh_score() -> void:
	score_label.text = "Pontuação: %d  •  Nível: %d  •  Recorde: %d" % [int(roundf(shown_score)), level, maxi(score, GameState.high_score)]

func show_banner(text: String, duration: float) -> void:
	banner_label.text = text
	banner_label.modulate.a = 1.0
	banner_label.pivot_offset = banner_label.size * 0.5
	banner_label.scale = Vector2(0.6, 0.6)
	if banner_tween and banner_tween.is_valid():
		banner_tween.kill()
	banner_tween = create_tween()
	banner_tween.tween_property(banner_label, "scale", Vector2.ONE, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	banner_tween.tween_interval(duration)
	banner_tween.tween_property(banner_label, "modulate:a", 0.0, 0.5)

func apply_theme() -> void:
	var color: Color = STREAK_COLORS[mini(int(streak / 5), STREAK_COLORS.size() - 1)]
	snake.base_color = color
	snake.queue_redraw()
	board_style.border_color = Color("ff4d5e") if infernal else color.darkened(0.2)
	board_style.shadow_color = Color(board_style.border_color.r, board_style.border_color.g, board_style.border_color.b, 0.4)
	# Cada capítulo tem a sua cor de campo.
	var palette := chapter - 1 if GameState.mode == "aventura" else 0
	board_style.bg_color = CHAPTER_BACKGROUNDS[palette]
	grid.background = board_style.bg_color
	grid.line_color = CHAPTER_LINES[palette]
	grid.queue_redraw()

func on_crash(reason: String) -> void:
	# Colisão custa uma vida em vez de encerrar a partida: Numi recomeça pequena.
	lives -= 1
	streak = 0
	Sfx.play("wrong")
	if lives <= 0:
		update_hud()
		end_game(reason)
		return
	flash_board(UIFactory.DANGER)
	burst(BOARD_POSITION + Vector2(snake.cells[0] * CELL_SIZE), UIFactory.DANGER, 36)
	shake(12.0)
	show_feedback("%s!  -1 vida  •  Numi voltou ao tamanho inicial" % reason, UIFactory.DANGER, 2.5)
	snake.setup(COLUMNS, ROWS, CELL_SIZE)
	elapsed = 0.0
	apply_theme()
	new_round()
	update_hud()
	run_countdown()

func float_points(at: Vector2, text: String) -> void:
	# Número que sobe e some no ponto onde a resposta foi coletada.
	var label := UIFactory.label(text, 26, UIFactory.GOLD)
	label.position = at + Vector2(-8, -10)
	label.z_index = 7
	add_child(label)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 46.0, 0.8).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.25)
	tween.chain().tween_callback(label.queue_free)

func burst(at: Vector2, color: Color, count: int) -> void:
	var effect := Burst.new()
	effect.position = at + Vector2(CELL_SIZE, CELL_SIZE) * 0.5
	add_child(effect)
	effect.start(color, count)

func shake(strength: float) -> void:
	# Tremor curto da tela em erros e colisões.
	var tween := create_tween()
	for i in range(6):
		var offset := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength * (1.0 - i / 6.0)
		tween.tween_property(self, "position", offset, 0.035)
	tween.tween_property(self, "position", Vector2.ZERO, 0.04)

func _notification(what: int) -> void:
	# Pausa sozinho quando a janela perde o foco (menos na versão de demonstração).
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and snake != null:
		if not ended and not demo and not get_tree().paused:
			toggle_pause()

func flash_board(color: Color) -> void:
	flash.color = Color(color.r, color.g, color.b, 0.16)
	if flash_tween and flash_tween.is_valid():
		flash_tween.kill()
	flash_tween = create_tween()
	flash_tween.tween_property(flash, "color:a", 0.0, 0.35)

func show_feedback(message: String, color: Color, duration: float = 1.0) -> void:
	hint_label.visible = false
	feedback_label.text = message
	# O aviso sobe de leve ao aparecer.
	feedback_label.position.y = 682
	create_tween().tween_property(feedback_label, "position:y", 670.0, 0.25).set_ease(Tween.EASE_OUT)
	feedback_label.modulate = color
	feedback_label.modulate.a = 1.0
	if feedback_tween and feedback_tween.is_valid():
		feedback_tween.kill()
	feedback_tween = create_tween()
	feedback_tween.tween_interval(duration)
	feedback_tween.tween_property(feedback_label, "modulate:a", 0.0, 0.45)

func toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	pause_overlay.visible = get_tree().paused

func restart_game() -> void:
	Sfx.music.pitch_scale = 1.0
	get_tree().paused = false
	get_tree().reload_current_scene()

func go_to_menu() -> void:
	Sfx.music.pitch_scale = 1.0
	get_tree().paused = false
	Sfx.go("res://scenes/MainMenu.tscn")

func end_game(reason: String) -> void:
	if ended:
		return
	ended = true
	if not won and GameState.mode == "aventura":
		reason = "%s  •  você chegou ao capítulo %d de %d" % [reason, chapter, CHAPTERS.size()]
	Sfx.music.pitch_scale = 1.0
	GameState.stars = lives if won else 0
	flash_board(UIFactory.GOLD if won else UIFactory.DANGER)
	GameState.save_result(score, correct_count, error_count, level, reason, restored, op_stats, won)
	await get_tree().create_timer(0.9 if won else 0.6).timeout
	Sfx.go("res://scenes/Ending.tscn" if restored else "res://scenes/GameOver.tscn")

class BoardBackground:
	extends Node2D
	var board_size := Vector2.ZERO
	var cell_size := 32
	var background := Color("0e1b30")
	var line_color := Color(0.18, 0.31, 0.45, 0.22)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, board_size), background)
		for x in range(0, int(board_size.x) + 1, cell_size):
			draw_line(Vector2(x, 0), Vector2(x, board_size.y), line_color, 1)
		for y in range(0, int(board_size.y) + 1, cell_size):
			draw_line(Vector2(0, y), Vector2(board_size.x, y), line_color, 1)

class LivesDisplay:
	extends Control
	# Corações desenhados por código: aparecem iguais no desktop e no navegador.
	var lives := 3
	func _draw() -> void:
		for i in range(3):
			var color := UIFactory.DANGER if i < lives else Color(0.35, 0.42, 0.55, 0.6)
			var c := Vector2(12 + i * 28, 11)
			draw_circle(c + Vector2(-4.5, -2), 5.2, color)
			draw_circle(c + Vector2(4.5, -2), 5.2, color)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-9.4, 0.4), c + Vector2(9.4, 0.4), c + Vector2(0, 10.5)]), color)
