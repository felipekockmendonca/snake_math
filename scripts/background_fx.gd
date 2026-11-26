class_name BackgroundFX
extends Node2D
# Fundo animado de todas as telas: manchas de luz, poeira neon e os quatro sinais flutuando.

const SIGNS := ["+", "−", "×", "÷"]
var time := 0.0
var font: Font

func _ready() -> void:
	font = ThemeDB.fallback_font

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func noise(seed_value: float) -> float:
	var v := sin(seed_value * 12.9898) * 43758.5453
	return v - floorf(v)

func _draw() -> void:
	var size := get_viewport_rect().size
	# Manchas de luz que se movem devagar.
	for i in range(3):
		var center := Vector2(size.x * (0.2 + 0.3 * i) + sin(time * 0.17 + i * 2.1) * 160.0, size.y * (0.35 + 0.2 * (i % 2)) + cos(time * 0.13 + i) * 90.0)
		var tint: Color = [Color("43d17c"), Color("54c8ff"), Color("b388ff")][i]
		for ring in range(6):
			draw_circle(center, 300.0 - ring * 44.0, Color(tint.r, tint.g, tint.b, 0.012))
	# Sinais grandes, bem apagados, subindo e girando.
	for i in range(12):
		var x := noise(i + 1.7) * size.x
		var y := fposmod(noise(i + 9.1) * size.y - time * (6.0 + noise(i + 4.4) * 10.0), size.y + 160.0) - 80.0
		var font_size := 54 + int(noise(i + 2.2) * 70.0)
		draw_set_transform(Vector2(x, y), sin(time * 0.2 + i) * 0.5, Vector2.ONE)
		draw_string(font, Vector2(-font_size * 0.3, font_size * 0.3), SIGNS[i % 4], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.33, 0.78, 1.0, 0.045 + noise(i + 6.6) * 0.035))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Poeira neon.
	for i in range(70):
		var px := noise(i + 0.3) * size.x + sin(time * 0.5 + i) * 12.0
		var py := fposmod(noise(i + 13.3) * size.y - time * (5.0 + noise(i + 31.0) * 14.0), size.y + 20.0) - 10.0
		var twinkle := 0.12 + 0.28 * (0.5 + 0.5 * sin(time * (1.0 + noise(i + 50.0) * 2.0) + i))
		draw_circle(Vector2(px, py), 1.0 + noise(i + 70.0) * 1.6, Color(0.5, 0.85, 1.0, twinkle))
