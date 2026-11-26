extends Control

func _ready() -> void:
	get_tree().paused = false
	var bg := ColorRect.new()
	bg.color = UIFactory.BG
	UIFactory.set_full_rect(bg)
	add_child(bg)
	add_child(BackgroundFX.new())
	var center := CenterContainer.new()
	UIFactory.set_full_rect(center)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 600)
	panel.add_theme_stylebox_override("panel", UIFactory.style(UIFactory.PANEL, 22, Color("55334b"), 2))
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var title := UIFactory.label("GAME OVER", 52, UIFactory.DANGER)
	if GameState.victory:
		title = UIFactory.label("VITÓRIA!", 52, UIFactory.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	if GameState.victory:
		var stars := StarsDisplay.new()
		stars.earned = GameState.stars
		stars.custom_minimum_size = Vector2(200, 56)
		stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		content.add_child(stars)
		var stars_text := UIFactory.label("%d de 3 estrelas: uma por vida que sobrou" % GameState.stars, 16, UIFactory.MUTED)
		stars_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(stars_text)
	var reason := UIFactory.label(GameState.game_over_reason, 18, UIFactory.MUTED)
	reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(reason)
	var stats := UIFactory.label("Pontuação final: %d\nAcertos: %d   •   Erros: %d   •   Nível: %d" % [GameState.final_score, GameState.final_correct, GameState.final_errors, GameState.final_level], 21)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(stats)
	# Desempenho por operação: mostra onde o jogador mais errou.
	var parts: Array[String] = []
	var worst := ""
	var worst_errors := 0
	for op in ["+", "-", "×", "÷", "mistas"]:
		if GameState.op_stats.has(op):
			var pair: Array = GameState.op_stats[op]
			parts.append("%s  %d/%d" % [op, pair[0], pair[0] + pair[1]])
			if pair[1] > worst_errors:
				worst_errors = pair[1]
				worst = op
	if not parts.is_empty():
		var per_op := UIFactory.label("Acertos por sinal:   " + "     ".join(parts), 19, UIFactory.ACCENT)
		per_op.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(per_op)
	if worst != "":
		var tip := UIFactory.label(("Dica: treine mais as contas com o sinal  %s" % worst) if worst != "mistas" else "Dica: nas contas mistas, faça a multiplicação primeiro", 17, UIFactory.MUTED)
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content.add_child(tip)
	var record_text := "NOVO RECORDE!" if GameState.is_new_record else "Recorde: %d" % GameState.high_score
	if GameState.mode != "aventura":
		record_text = "Modo: %s (o recorde vale no modo Aventura)" % GameState.MODE_NAMES[GameState.mode]
	var record := UIFactory.label(record_text, 22, UIFactory.GOLD)
	record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(record)
	Sfx.play("record" if GameState.is_new_record or GameState.victory else "over")
	var again := UIFactory.button("JOGAR NOVAMENTE")
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(func(): Sfx.go("res://scenes/Game.tscn"))
	content.add_child(again)
	var modes := UIFactory.button("TROCAR MODO")
	modes.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	modes.pressed.connect(func(): Sfx.go("res://scenes/ModeSelect.tscn"))
	content.add_child(modes)
	var menu := UIFactory.button("MENU PRINCIPAL")
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu.pressed.connect(func(): Sfx.go("res://scenes/MainMenu.tscn"))
	content.add_child(menu)
	again.grab_focus()
	UIFactory.stagger(content, 0.08)


class StarsDisplay:
	extends Control
	# Estrelas desenhadas por código: aparecem iguais no desktop e no navegador.
	var earned := 0
	func _draw() -> void:
		for i in range(3):
			var center := Vector2(36 + i * 64, 28)
			var points := PackedVector2Array()
			for k in range(10):
				var radius := 24.0 if k % 2 == 0 else 10.5
				var angle := -PI / 2.0 + k * PI / 5.0
				points.append(center + Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(points, UIFactory.GOLD if i < earned else Color(0.3, 0.38, 0.52, 0.55))
