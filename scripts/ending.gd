extends Control
# Cena final: mostrada quando o jogador restaura o reino no modo Aventura.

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
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	center.add_child(content)
	var title := UIFactory.label("REINO RESTAURADO!", 44, UIFactory.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UIFactory.style(Color("0e1b30"), 14, UIFactory.GOLD, 3))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(frame)
	var window := Control.new()
	window.custom_minimum_size = Vector2(SceneArt.W, SceneArt.H)
	window.clip_contents = true
	frame.add_child(window)
	var art := SceneArt.new()
	window.add_child(art)
	art.festive = true
	art.show_scene("story", 0)
	var caption := UIFactory.label("Os sinais voltaram ao lugar e cada conta tem de novo a sua resposta.\nO Reino dos Números está em ordem, graças a Numi e a você!", 23, UIFactory.TEXT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.modulate.a = 0.0
	content.add_child(caption)
	create_tween().tween_property(caption, "modulate:a", 1.0, 1.2).set_delay(0.6)
	var next := UIFactory.button("VER RESULTADO")
	next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next.pressed.connect(func(): Sfx.go("res://scenes/GameOver.tscn"))
	content.add_child(next)
	next.grab_focus()
	Sfx.play("record")
