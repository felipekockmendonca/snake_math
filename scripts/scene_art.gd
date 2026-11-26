class_name SceneArt
extends Node2D
# Cenas ilustradas desenhadas por código, usadas na história e no "Como jogar".

const W := 760.0
const H := 280.0
const CELL := 28.0
const EQUATIONS := [["4", "+", "2", "=", "6"], ["9", "−", "3", "=", "6"], ["3", "×", "2", "=", "6"]]
const WRONG_SIGNS := ["−", "+", "÷"]
const SIGNS_ALL := ["+", "−", "×", "÷"]

var kind := "story"
var index := 0
var t := 0.0
var font: Font
# Cena final: chuva de confetes dourados.
var festive := false

func _ready() -> void:
	font = ThemeDB.fallback_font

func show_scene(scene_kind: String, scene_index: int) -> void:
	kind = scene_kind
	index = scene_index
	t = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, W, H), Color("0e1b30"))
	if kind == "story" or kind == "chapter":
		# "Câmera" se afastando: a cena começa ampliada e abre aos poucos.
		var zoom := lerpf(1.6, 1.0, smoothstep(0.0, 6.0, t))
		# Leve deslocamento lateral junto com o zoom e tremor na cena do embaralhamento.
		var pan := Vector2(lerpf(-26.0, 0.0, smoothstep(0.0, 6.0, t)), 0)
		if kind == "story" and index == 1:
			var quake := 1.0 - smoothstep(0.3, 1.6, t)
			pan += Vector2(sin(t * 61.0), cos(t * 53.0)) * 7.0 * quake * float(t >= 0.3)
		draw_set_transform(Vector2(W, H) * 0.5 * (1.0 - zoom) + pan, 0.0, Vector2(zoom, zoom))
		grid()
		var tints := [UIFactory.ACCENT, UIFactory.DANGER, UIFactory.PRIMARY, UIFactory.GOLD]
		if kind == "chapter":
			tints = [UIFactory.PRIMARY, Color("b388ff"), UIFactory.ACCENT, UIFactory.DANGER]
		particles(tints[clampi(index, 0, 3)])
		if kind == "chapter":
			match index:
				0: chapter_valley()
				1: chapter_towers()
				2: chapter_bridge()
				_: chapter_core()
		else:
			match index:
				0: story_order()
				1: story_chaos()
				2: story_numi()
				_: story_mission()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if festive:
			confetti()
		vignette()
		# Cada cena surge do escuro.
		draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.04, 0.08, 1.0 - smoothstep(0.0, 0.9, t)))
	else:
		grid()
		match index:
			0: tutorial_move()
			1: tutorial_choose()
			2: tutorial_sign()
			3: tutorial_lives()
			_: tutorial_kingdom()

# ---------- peças de desenho ----------

func grid() -> void:
	var line := Color(0.18, 0.31, 0.45, 0.22)
	var x := 0.0
	while x <= W:
		draw_line(Vector2(x, 0), Vector2(x, H), line, 1)
		x += CELL
	var y := 0.0
	while y <= H:
		draw_line(Vector2(0, y), Vector2(W, y), line, 1)
		y += CELL

func particles(tint: Color) -> void:
	# Poeira luminosa subindo devagar, com brilho que pisca.
	for i in range(46):
		var x := noise(i + 0.5) * (W + 80.0) - 40.0 + sin(t * 0.6 + i) * 10.0
		var y := fposmod(noise(i + 20.5) * H - t * (8.0 + noise(i + 40.5) * 16.0), H + 20.0) - 10.0
		var twinkle := 0.25 + 0.35 * (0.5 + 0.5 * sin(t * (1.5 + noise(i + 60.5) * 2.5) + i))
		draw_circle(Vector2(x, y), 1.2 + noise(i + 80.5) * 1.8, Color(tint.r, tint.g, tint.b, twinkle))

func confetti() -> void:
	var colors := [UIFactory.GOLD, UIFactory.PRIMARY, UIFactory.ACCENT, Color("ff5fd2")]
	for i in range(70):
		var x := noise(i + 3.3) * W + sin(t * 2.0 + i) * 14.0
		var y := fposmod(noise(i + 9.9) * H + t * (40.0 + noise(i + 5.5) * 60.0), H + 20.0) - 10.0
		var c: Color = colors[i % colors.size()]
		draw_rect(Rect2(x, y, 5, 8), Color(c.r, c.g, c.b, 0.85))

func vignette() -> void:
	for i in range(8):
		var inset := i * 9.0
		draw_rect(Rect2(inset, inset, W - inset * 2.0, H - inset * 2.0), Color(0.02, 0.04, 0.08, 0.34 - i * 0.04), false, 10.0)

func pulse_ring(center: Vector2, radius: float, color: Color, width: float = 2.0) -> void:
	if radius > 1.0 and color.a > 0.01:
		draw_arc(center, radius, 0, TAU, 48, color, width)

func text_c(center: Vector2, text: String, size: int, color: Color) -> void:
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	draw_string(font, center - Vector2(text_size.x * 0.5, -text_size.y * 0.32), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func orb(center: Vector2, text: String, ring: Color = UIFactory.ACCENT, radius: float = 14.0, alpha: float = 1.0) -> void:
	var r := radius + sin(t * 3.0 + center.x * 0.05) * 1.0
	if kind != "tutorial":
		# Halo neon em volta de cada orbe.
		draw_circle(center, r * 1.9, Color(ring.r, ring.g, ring.b, 0.07 * alpha))
		draw_circle(center, r * 1.4, Color(ring.r, ring.g, ring.b, 0.1 * alpha))
	draw_circle(center, r, Color(0.13, 0.25, 0.4, alpha))
	draw_arc(center, r, 0, TAU, 32, Color(ring.r, ring.g, ring.b, alpha), 2.0)
	text_c(center, text, int(radius * 1.15), Color(0.95, 0.97, 1.0, alpha))

func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL

func tube(points: Array, alpha: float = 1.0, color: Color = Color("43d17c")) -> void:
	# Mesmo desenho de Numi usado na partida: blocos bem arredondados e cabeça com olhos.
	var count := points.size()
	if count < 2:
		return
	for i in range(count - 1, 0, -1):
		var shade := color.darkened(0.12) if i % 2 == 0 else color.darkened(0.22)
		shade.a = alpha
		var half := 9.0 if i == count - 1 else 11.0
		draw_style_box(UIFactory.style(shade, int(half) if i == count - 1 else 10), Rect2(points[i] - Vector2(half, half), Vector2(half, half) * 2.0))
	var facing: Vector2 = (points[0] - points[1]).normalized()
	var side := Vector2(facing.y, -facing.x)
	var head_color := color.lightened(0.18)
	head_color.a = alpha
	draw_circle(points[0], 17.0, Color(color.r, color.g, color.b, 0.1 * alpha))
	draw_style_box(UIFactory.style(head_color, 12), Rect2(points[0] - Vector2(12, 12), Vector2(24, 24)))
	for sign_value in [-1.0, 1.0]:
		var eye: Vector2 = points[0] + facing * 3.0 + side * 5.0 * sign_value
		draw_circle(eye, 3.4, Color(0.95, 0.97, 1.0, alpha))
		draw_circle(eye + facing * 1.3, 1.7, Color(0.03, 0.08, 0.05, alpha))

func along_row(head_x: float, row: int, length: float) -> Array:
	# Blocos do corpo em uma linha reta, um por célula.
	var points: Array = []
	var offset := 0.0
	while offset <= length:
		points.append(Vector2(floorf(head_x) - offset + 0.5, row + 0.5) * CELL)
		offset += 1.0
	return points

func along_loop(corners: Array, distance: float, length: float) -> Array:
	# Blocos do corpo ao longo de um circuito fechado de cantos, um por célula.
	var total := 0.0
	for i in range(corners.size()):
		total += (corners[(i + 1) % corners.size()] - corners[i]).length()
	var points: Array = []
	var offset := 0.0
	while offset <= length:
		var d := fposmod(floorf(distance) - offset, total)
		for i in range(corners.size()):
			var from: Vector2 = corners[i]
			var to: Vector2 = corners[(i + 1) % corners.size()]
			var segment := (to - from).length()
			if d <= segment:
				points.append((from.lerp(to, d / segment) + Vector2(0.5, 0.5)) * CELL)
				break
			d -= segment
		offset += 1.0
	return points

func heart(center: Vector2, color: Color) -> void:
	draw_circle(center + Vector2(-4.5, -2), 5.2, color)
	draw_circle(center + Vector2(4.5, -2), 5.2, color)
	draw_colored_polygon(PackedVector2Array([center + Vector2(-9.4, 0.4), center + Vector2(9.4, 0.4), center + Vector2(0, 10.5)]), color)

func noise(seed_value: float) -> float:
	var v := sin(seed_value * 12.9898) * 43758.5453
	return v - floorf(v)

# ---------- história ----------

func story_order() -> void:
	for row in range(EQUATIONS.size()):
		for col in range(5):
			var symbol: String = EQUATIONS[row][col]
			var is_sign := col == 1 or col == 3
			var appear := smoothstep(0.0, 0.5, t - 0.4 - (row * 5 + col) * 0.07)
			var center := Vector2(220 + col * 80, 62 + row * 78)
			orb(center, symbol, UIFactory.GOLD if is_sign else UIFactory.ACCENT, 18.0, appear)
			if col < 4 and appear > 0.9:
				draw_line(center + Vector2(24, 0), center + Vector2(56, 0), Color(0.33, 0.78, 1.0, 0.25 + 0.2 * sin(t * 3.0 - col)), 2.0)

func story_chaos() -> void:
	var amount := smoothstep(0.3, 2.2, t)
	for row in range(EQUATIONS.size()):
		for col in range(5):
			var id := float(row * 5 + col)
			var offset := Vector2(noise(id + 1.0) - 0.5, noise(id + 7.0) - 0.5) * Vector2(190, 110) * amount
			var shake := Vector2(sin(t * 22.0 + id), cos(t * 19.0 + id * 2.0)) * 1.6 * amount
			var symbol: String = EQUATIONS[row][col]
			var ring := UIFactory.ACCENT
			if col == 1:
				# O sinal trocado é o centro do conflito.
				if amount > 0.5:
					symbol = WRONG_SIGNS[row]
				ring = UIFactory.DANGER.lerp(UIFactory.GOLD, 1.0 - amount)
			orb(Vector2(220 + col * 80, 62 + row * 78) + offset + shake, symbol, ring, 18.0)
	draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.2, 0.25, 0.07 * amount))
	# Onda de choque e clarão no instante em que os sinais se embaralham.
	var wave := clampf((t - 0.3) / 1.3, 0.0, 1.0)
	pulse_ring(Vector2(W, H) * 0.5, wave * 460.0, Color(1.0, 0.38, 0.45, (1.0 - wave) * 0.8 * float(t >= 0.3)), 5.0)
	pulse_ring(Vector2(W, H) * 0.5, wave * 320.0, Color(1.0, 0.82, 0.4, (1.0 - wave) * 0.5 * float(t >= 0.3)), 3.0)
	draw_rect(Rect2(-60, -60, W + 120, H + 120), Color(1, 1, 1, 0.5 * (1.0 - smoothstep(0.3, 0.75, t)) * float(t >= 0.3)))

func story_numi() -> void:
	for i in range(12):
		var p := Vector2(noise(i + 3.0) * W, noise(i + 11.0) * H)
		orb(p, "?", UIFactory.DANGER, 13.0, 0.3)
	var appear := smoothstep(0.4, 1.8, t)
	var center := cell_center(Vector2i(13, 5))
	draw_circle(center, 70.0 + sin(t * 2.0) * 6.0, Color(0.26, 0.82, 0.49, 0.14 * appear))
	draw_circle(center, 40.0, Color(0.26, 0.82, 0.49, 0.12 * appear))
	# Pulsos de luz que saem de Numi e afastam a desordem.
	for k in range(3):
		var phase := fposmod(t * 0.55 + k / 3.0, 1.0)
		pulse_ring(center, 30.0 + phase * 260.0, Color(0.26, 0.82, 0.49, (1.0 - phase) * 0.55 * appear), 3.0)
	tube(along_row(15.0, 5, 3.0), appear)

func story_mission() -> void:
	var head_x := minf(4.0 + t * 3.0, 17.0)
	for x in range(1, int(head_x) - 3):
		draw_rect(Rect2(Vector2(x, 5) * CELL + Vector2(1, 1), Vector2(CELL - 2, CELL - 2)), Color(0.26, 0.82, 0.49, 0.2))
	# Por onde Numi passa, as contas voltam ao lugar.
	for x in range(2, int(head_x) - 2, 3):
		var back := smoothstep(0.0, 1.0, (head_x - 2 - x) * 0.4)
		orb(cell_center(Vector2i(x, 8)), ["4", "+", "2", "=", "6"][int(x / 3) % 5], UIFactory.GOLD, 11.0, back)
		draw_circle(cell_center(Vector2i(x, 5)) + Vector2(sin(t * 5.0 + x) * 6.0, cos(t * 4.0 + x) * 6.0), 2.0, Color(1.0, 0.82, 0.4, 0.8))
	tube(along_row(head_x, 5, 3.0))
	text_c(Vector2(W * 0.5, 30), "8 − 6 = ?", 24, UIFactory.TEXT)
	orb(cell_center(Vector2i(21, 5)), "2", UIFactory.GOLD, 16.0)
	orb(cell_center(Vector2i(21, 2)), "14", UIFactory.ACCENT, 16.0)

# ---------- capítulos da Aventura ----------

func chapter_valley() -> void:
	# Vale da Soma: colinas em camadas, com os sinais de juntar e tirar no céu.
	var greens := [Color("123a3a"), Color("0f4a3c"), Color("14603f")]
	for layer in range(3):
		var points := PackedVector2Array()
		var base := 150.0 + layer * 38.0
		var x := 0.0
		while x <= W + 20.0:
			points.append(Vector2(x, base + sin(x * 0.012 + layer * 1.7 + t * 0.15 * (layer + 1)) * 22.0))
			x += 20.0
		points.append(Vector2(W + 20.0, H + 10.0))
		points.append(Vector2(0, H + 10.0))
		draw_colored_polygon(points, greens[layer])
	for i in range(6):
		orb(Vector2(110 + i * 110, 66 + sin(t * 1.2 + i) * 12.0), "+" if i % 2 == 0 else "−", UIFactory.GOLD if i % 2 == 0 else UIFactory.ACCENT, 17.0)
	tube(along_row(minf(3.0 + t * 2.5, 14.0), 8, 3.0))

func chapter_towers() -> void:
	# Torres da Multiplicação: as janelas se acendem aos poucos.
	var heights := [120.0, 170.0, 95.0, 205.0, 140.0, 110.0, 160.0]
	var lit_amount := smoothstep(0.4, 5.0, t)
	for i in range(heights.size()):
		var left := 92.0 + i * 86.0
		var height: float = heights[i]
		draw_rect(Rect2(left, H - height, 56, height), Color("1b2147"))
		draw_rect(Rect2(left, H - height, 56, height), Color("5a4bc0"), false, 2.0)
		var rows := int(height / 28.0)
		for row in range(rows):
			for col in range(2):
				var lit := noise(i * 10.0 + row * 3.0 + col + 0.7) < lit_amount * 0.9
				var window := Rect2(left + 10 + col * 22, H - height + 12 + row * 28, 14, 16)
				draw_rect(window, Color(1.0, 0.82, 0.4, 0.95) if lit else Color(0.1, 0.12, 0.26))
	orb(Vector2(92.0 + 3 * 86.0 + 28.0, H - 205.0 - 28.0), "×", UIFactory.GOLD, 18.0)
	tube(along_row(2.0, 8, 2.0))

func chapter_bridge() -> void:
	# Ponte da Divisão: as tábuas voltam ao lugar, uma a uma, em partes iguais.
	draw_rect(Rect2(0, 170, 150, H - 170), Color("17324a"))
	draw_rect(Rect2(W - 150, 170, 150, H - 170), Color("17324a"))
	for i in range(4):
		var water := PackedVector2Array()
		var x := 150.0
		while x <= W - 150.0:
			water.append(Vector2(x, 232.0 + i * 12.0 + sin(x * 0.05 + t * 1.6 + i) * 3.0))
			x += 10.0
		draw_polyline(water, Color(0.33, 0.78, 1.0, 0.3 - i * 0.05), 2.0)
	var planks := 8
	var width := (W - 300.0) / planks
	for i in range(planks):
		var placed := smoothstep(0.0, 0.5, t - 0.6 - i * 0.45)
		var rise := (1.0 - placed) * (-46.0 + sin(t * 2.0 + i) * 6.0)
		var rect := Rect2(150.0 + i * width + 3, 163.0 + rise, width - 6, 14)
		draw_style_box(UIFactory.style(Color(0.79, 0.64, 0.35, 0.3 + 0.7 * placed), 4), rect)
	orb(Vector2(W * 0.5, 64), "÷", UIFactory.GOLD, 20.0)
	tube(along_row(3.0, 5, 2.0))

func chapter_core() -> void:
	# Núcleo Infernal: o ponto onde os sinais se embaralharam.
	draw_rect(Rect2(-80, -80, W + 160, H + 160), Color(0.3, 0.03, 0.07, 0.4))
	var center := Vector2(W * 0.5, H * 0.5)
	for k in range(5):
		draw_circle(center, 74.0 - k * 13.0 + sin(t * 3.0 + k) * 4.0, Color(1.0, 0.25 + 0.1 * k, 0.3, 0.1 + 0.05 * k))
	for k in range(3):
		var phase := fposmod(t * 0.5 + k / 3.0, 1.0)
		pulse_ring(center, 40.0 + phase * 240.0, Color(1.0, 0.38, 0.45, (1.0 - phase) * 0.5), 3.0)
	for i in range(8):
		var angle := t * 0.8 + i * TAU / 8.0
		var radius := 108.0 + sin(t * 2.0 + i) * 10.0
		orb(center + Vector2(cos(angle), sin(angle) * 0.62) * radius, SIGNS_ALL[i % 4], UIFactory.DANGER, 15.0)
	tube(along_row(4.0, 5, 3.0))

# ---------- como jogar ----------

func keycap(center: Vector2, label: String, active: bool) -> void:
	var rect := Rect2(center - Vector2(17, 17), Vector2(34, 34))
	draw_style_box(UIFactory.style(UIFactory.PRIMARY if active else Color("1b3152"), 7, UIFactory.ACCENT, 1), rect)
	text_c(center, label, 17, Color("07131a") if active else UIFactory.TEXT)

func tutorial_move() -> void:
	var corners := [Vector2(12, 2), Vector2(24, 2), Vector2(24, 7), Vector2(12, 7)]
	var points := along_loop(corners, t * 7.0, 4.0)
	tube(points)
	var heading: Vector2 = points[0] - points[1]
	var direction := Vector2i(signi(int(roundf(heading.x))), 0) if absf(heading.x) > absf(heading.y) else Vector2i(0, signi(int(roundf(heading.y))))
	keycap(Vector2(150, 96), "W", direction == Vector2i.UP)
	keycap(Vector2(112, 134), "A", direction == Vector2i.LEFT)
	keycap(Vector2(150, 134), "S", direction == Vector2i.DOWN)
	keycap(Vector2(188, 134), "D", direction == Vector2i.RIGHT)
	text_c(Vector2(150, 182), "ou as Setas", 16, UIFactory.MUTED)

func tutorial_choose() -> void:
	var loop := fmod(t, 5.5)
	var head_x := minf(4.0 + loop * 6.0, 20.0)
	var arrived := head_x >= 20.0
	text_c(Vector2(W * 0.5, 30), "Resolva:  8 − 6 = ?", 26, UIFactory.TEXT)
	orb(cell_center(Vector2i(20, 3)), "14", UIFactory.ACCENT, 15.0)
	if not arrived:
		orb(cell_center(Vector2i(20, 6)), "2", UIFactory.ACCENT, 15.0)
	tube(along_row(head_x, 6, 4.0 if arrived else 3.0))
	if arrived:
		draw_rect(Rect2(0, 0, W, H), Color(0.26, 0.82, 0.49, 0.1))
		text_c(Vector2(W * 0.5, H - 26), "CORRETO! +10  •  Numi cresceu", 22, UIFactory.PRIMARY)

func tutorial_sign() -> void:
	text_c(Vector2(W * 0.5, 36), "8 − 6 = ?", 30, UIFactory.TEXT)
	text_c(Vector2(230, 96), "8 − 6", 22, UIFactory.PRIMARY)
	orb(Vector2(230, 152), "2", UIFactory.PRIMARY, 30.0)
	text_c(Vector2(230, 214), "sinal certo", 19, UIFactory.PRIMARY)
	text_c(Vector2(530, 96), "8 + 6", 22, UIFactory.DANGER)
	orb(Vector2(530, 152), "14", UIFactory.DANGER, 30.0)
	text_c(Vector2(530, 214), "sinal trocado", 19, UIFactory.DANGER)

func tutorial_lives() -> void:
	var loop := fmod(t, 6.0)
	var head_x := minf(4.0 + loop * 6.0, 20.0)
	var arrived := head_x >= 20.0
	text_c(Vector2(W * 0.5, 30), "Resolva:  8 − 6 = ?", 26, UIFactory.TEXT)
	orb(cell_center(Vector2i(20, 6)), "2", UIFactory.ACCENT, 15.0)
	if not arrived:
		orb(cell_center(Vector2i(20, 3)), "14", UIFactory.ACCENT, 15.0)
	tube(along_row(head_x, 3, 3.0))
	for i in range(3):
		var lost := arrived and i == 2
		heart(Vector2(W - 100 + i * 28, 28), Color(0.35, 0.42, 0.55, 0.6) if lost else UIFactory.DANGER)
	if arrived:
		draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.38, 0.45, 0.1))
		text_c(Vector2(W * 0.5, H - 26), "Quase!  8 − 6 = 2  •  14 seria 8 + 6", 22, UIFactory.DANGER)

func tutorial_kingdom() -> void:
	var progress := clampf(fmod(t, 7.0) / 4.5, 0.0, 1.0)
	text_c(Vector2(W * 0.5, 40), "Reino: %d%%" % int(progress * 100.0), 24, UIFactory.GOLD)
	draw_rect(Rect2(130, 62, 500, 14), Color("24476d"))
	draw_rect(Rect2(130, 62, 500 * progress, 14), UIFactory.GOLD)
	var signs := ["+", "−", "×", "÷", "×+"]
	var unlock := [0.0, 0.0, 0.25, 0.5, 0.75]
	var labels := ["Cap. 1", "Cap. 1", "Cap. 2", "Cap. 3", "Cap. 4"]
	for i in range(5):
		var on: bool = progress >= unlock[i]
		var center := Vector2(160 + i * 110, 146)
		var ring := UIFactory.DANGER if i == 4 else UIFactory.PRIMARY
		orb(center, signs[i], ring if on else Color("31597d"), 26.0 if i < 4 else 24.0, 1.0 if on else 0.4)
		text_c(center + Vector2(0, 48), labels[i], 16, UIFactory.TEXT if on else UIFactory.MUTED)
	if progress >= 1.0:
		text_c(Vector2(W * 0.5, H - 24), "REINO RESTAURADO!  +50", 24, UIFactory.GOLD)
