class_name Burst
extends Node2D
# Estouro de partículas usado em acertos, erros e colisões.

var color := Color.WHITE
var life := 0.0
var duration := 0.7
var particles: Array = []

func start(burst_color: Color, count: int = 22, power: float = 190.0) -> void:
	color = burst_color
	z_index = 8
	for i in range(count):
		var angle := randf() * TAU
		var speed := power * (0.35 + randf() * 0.65)
		particles.append([Vector2.ZERO, Vector2(cos(angle), sin(angle)) * speed, 2.0 + randf() * 3.0])

func _process(delta: float) -> void:
	life += delta
	if life >= duration:
		queue_free()
		return
	for particle in particles:
		particle[0] += particle[1] * delta
		particle[1] *= 1.0 - 3.2 * delta
	queue_redraw()

func _draw() -> void:
	var fade := 1.0 - life / duration
	for particle in particles:
		draw_circle(particle[0], particle[2] * fade + 0.6, Color(color.r, color.g, color.b, fade))
	draw_arc(Vector2.ZERO, 10.0 + life * 70.0, 0, TAU, 40, Color(color.r, color.g, color.b, fade * 0.5), 2.0)
