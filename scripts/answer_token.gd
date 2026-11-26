class_name AnswerToken
extends Node2D

var value := 0
var is_correct := false
var cell_size := 32
var pulse := 0.0
var collected := false

func configure(number: int, correct: bool, size: int) -> void:
	value = number
	is_correct = correct
	cell_size = size
	scale = Vector2(0.2, 0.2)
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3)
	queue_redraw()

func collect() -> void:
	# Some encolhendo em vez de desaparecer de uma vez.
	collected = true
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2(0.1, 0.1), 0.16)
	tween.tween_property(self, "modulate:a", 0.0, 0.16)
	tween.chain().tween_callback(queue_free)

func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()

func _draw() -> void:
	var center := Vector2(cell_size, cell_size) * 0.5 + Vector2(0, sin(pulse * 2.2 + position.x * 0.03) * 1.6)
	var radius := 15.0 + sin(pulse * 3.0) * 1.2
	# Halo neon, igual para as duas respostas: a cor não entrega qual é a certa.
	draw_circle(center, radius * 2.0, Color(0.33, 0.78, 1.0, 0.06))
	draw_circle(center, radius * 1.45, Color(0.33, 0.78, 1.0, 0.1))
	draw_circle(center, radius, Color("1c3557"))
	draw_circle(center + Vector2(-3, -4), radius * 0.62, Color(0.2, 0.36, 0.58, 0.9))
	draw_arc(center, radius, 0, TAU, 40, UIFactory.ACCENT, 2.4)
	draw_arc(center, radius + 3.5, pulse * 1.5, pulse * 1.5 + PI * 0.6, 16, Color(0.33, 0.78, 1.0, 0.55), 1.6)
	var font := ThemeDB.fallback_font
	var text := str(value)
	var font_size := 17 if text.length() <= 2 else 14
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, center - Vector2(text_size.x * 0.5, -text_size.y * 0.32), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, UIFactory.TEXT)
