class_name Snake
extends Node2D

signal stepped(head_cell: Vector2i)
signal crashed(reason: String)

var cells: Array[Vector2i] = []
var direction := Vector2i.RIGHT
var direction_queue: Array[Vector2i] = []
var pending_growth := 0
var cell_size := 32
var columns := 30
var rows := 16
var active := true
# Cor base: muda com a sequência de acertos.
var base_color := Color("43d17c")
var time := 0.0
var hurt := 0.0

func setup(grid_columns: int, grid_rows: int, size: int) -> void:
	columns = grid_columns
	rows = grid_rows
	cell_size = size
	cells = [Vector2i(7, 8), Vector2i(6, 8), Vector2i(5, 8), Vector2i(4, 8)]
	direction = Vector2i.RIGHT
	direction_queue.clear()
	pending_growth = 0
	active = true
	queue_redraw()

func _process(delta: float) -> void:
	time += delta
	hurt = maxf(0.0, hurt - delta)
	queue_redraw()

func set_requested_direction(next_direction: Vector2i) -> void:
	# Fila curta de comandos: duas teclas rápidas (ex.: cima + esquerda) não se perdem.
	var last: Vector2i = direction if direction_queue.is_empty() else direction_queue.back()
	if next_direction == last or next_direction + last == Vector2i.ZERO:
		return
	if direction_queue.size() < 2:
		direction_queue.append(next_direction)

func grow() -> void:
	pending_growth += 1

func move_one_step() -> void:
	if not active:
		return
	if not direction_queue.is_empty():
		direction = direction_queue.pop_front()
	var new_head := cells[0] + direction
	if new_head.x < 0 or new_head.y < 0 or new_head.x >= columns or new_head.y >= rows:
		active = false
		hurt = 0.6
		crashed.emit("Colisão com a parede")
		return
	var collision_body := cells
	if pending_growth == 0:
		collision_body = cells.slice(0, cells.size() - 1)
	if new_head in collision_body:
		active = false
		hurt = 0.6
		crashed.emit("Colisão com o próprio corpo")
		return
	cells.push_front(new_head)
	if pending_growth > 0:
		pending_growth -= 1
	else:
		cells.pop_back()
	queue_redraw()
	stepped.emit(new_head)

func occupies(cell: Vector2i) -> bool:
	return cell in cells

func _draw() -> void:
	# Numi em blocos bem arredondados, andando de célula em célula.
	var count := cells.size()
	if count == 0:
		return
	var color := base_color
	if hurt > 0.0 and int(hurt * 16.0) % 2 == 0:
		color = Color("ff6174")
	var half := Vector2(cell_size, cell_size) * 0.5
	# Brilho neon discreto em volta de cada bloco.
	for i in range(count):
		draw_circle(Vector2(cells[i] * cell_size) + half, 18.0, Color(color.r, color.g, color.b, 0.06))
	for i in range(count - 1, 0, -1):
		var shade := color.darkened(0.12) if i % 2 == 0 else color.darkened(0.22)
		# A ponta da cauda é um pouco menor e totalmente redonda.
		var inset := 5.0 if i == count - 1 else 3.0
		var rect := Rect2(Vector2(cells[i] * cell_size) + Vector2(inset, inset), Vector2(cell_size - inset * 2.0, cell_size - inset * 2.0))
		draw_style_box(UIFactory.style(shade, int(rect.size.x * 0.5) if i == count - 1 else 11), rect)
		draw_circle(rect.get_center() + Vector2(-3, -3), 3.2, Color(1, 1, 1, 0.1))
	# Cabeça redonda, com olhos voltados para onde Numi vai.
	var head := Vector2(cells[0] * cell_size) + half
	draw_circle(head, 20.0 + sin(time * 4.0) * 1.5, Color(color.r, color.g, color.b, 0.1))
	draw_style_box(UIFactory.style(color.lightened(0.18), 14), Rect2(head - Vector2(14, 14), Vector2(28, 28)))
	var facing := Vector2(direction)
	var side := Vector2(facing.y, -facing.x)
	for sign_value in [-1.0, 1.0]:
		var eye: Vector2 = head + facing * 3.5 + side * 5.6 * sign_value
		draw_circle(eye, 3.9, Color("f2f7ff"))
		draw_circle(eye + facing * 1.5, 2.0, Color("08150e"))
