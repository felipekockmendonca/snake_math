class_name MathManager
extends RefCounted

var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()

func generate(level: int, mode: String = "aventura", infernal: bool = false, chapter: int = 1) -> Dictionary:
	if infernal:
		return combined()
	var operations: Array[String] = ["+", "-"]
	if mode == "mult":
		operations = ["×", "÷"]
	elif mode == "aventura":
		# Cada capítulo da Aventura destaca a operação que ele apresenta.
		if chapter == 2:
			operations = ["+", "-", "×", "×"]
		elif chapter >= 3:
			operations = ["+", "-", "×", "÷", "÷"]
	var op := operations[rng.randi_range(0, operations.size() - 1)]
	var a: int
	var b: int
	var answer: int
	var maximum := mini(15 + level * 5, 60)
	match op:
		"+":
			a = rng.randi_range(2, maximum)
			b = rng.randi_range(2, maximum)
			answer = a + b
		"-":
			a = rng.randi_range(4, maximum)
			b = rng.randi_range(1, a)
			answer = a - b
		"×":
			var factor_max := mini(7 + level, 15)
			a = rng.randi_range(2, factor_max)
			b = rng.randi_range(2, factor_max)
			answer = a * b
		"÷":
			b = rng.randi_range(2, mini(5 + level, 12))
			answer = rng.randi_range(2, mini(6 + level, 15))
			a = b * answer
	# Variedade: parte das contas pede o termo que falta (ex.: 8 + ? = 14).
	# Na Aventura isso começa no capítulo 3; nos treinos, no nível 4.
	var allow_missing := chapter >= 3 if mode == "aventura" else level >= 4
	if allow_missing and rng.randf() < 0.35:
		return missing_term(a, b, answer, op, level)

	var wrong := pedagogical_wrong(a, b, answer, op)
	# Números mais próximos conforme o jogador evolui: do nível 3 em diante, uma parte
	# crescente das alternativas erradas passa a ser um valor vizinho da resposta.
	var near_chance := clampf((level - 2) * 0.25, 0.0, 0.75)
	if rng.randf() < near_chance:
		wrong = {"value": near_miss(answer, op, a, b), "source": ""}
	return {
		"text": "%d %s %d = ?" % [a, op, b],
		"solved": "%d %s %d = %d" % [a, op, b, answer],
		"op": op,
		"correct": answer,
		"wrong": wrong.value,
		# Explica de qual conta veio a alternativa errada (vazio quando é só um número próximo).
		"wrong_source": wrong.source,
	}


func combined() -> Dictionary:
	# Modo Infernal: duas operações na mesma conta. A alternativa errada é o resultado
	# de quem ignora a ordem das operações (multiplicação antes de soma e subtração).
	var a := rng.randi_range(2, 9)
	var b := rng.randi_range(2, 9)
	var c := rng.randi_range(2, 9)
	var text := ""
	var answer := 0
	var wrong := 0
	var source := ""
	match rng.randi_range(0, 2):
		0:
			text = "%d + %d × %d" % [a, b, c]
			answer = a + b * c
			wrong = (a + b) * c
			source = "(%d + %d) × %d" % [a, b, c]
		1:
			text = "%d × %d + %d" % [a, b, c]
			answer = a * b + c
			wrong = a * (b + c)
			source = "%d × (%d + %d)" % [a, b, c]
		_:
			if c >= b:
				c = rng.randi_range(1, b - 1)
			text = "%d × %d - %d" % [a, b, c]
			answer = a * b - c
			wrong = a * (b - c)
			source = "%d × (%d - %d)" % [a, b, c]
	if wrong == answer or wrong < 0:
		wrong = near_miss(answer, "×", a, b)
		source = ""
	return {
		"text": "%s = ?" % text,
		"solved": "%s = %d" % [text, answer],
		"op": "mistas",
		"correct": answer,
		"wrong": wrong,
		"wrong_source": source,
	}


func missing_term(a: int, b: int, answer: int, op: String, level: int) -> Dictionary:
	# A resposta passa a ser o segundo termo; a alternativa clássica de erro é
	# operar os dois números visíveis com o mesmo sinal.
	var wrong := {"value": near_miss(b, op, a, answer), "source": ""}
	if level < 6 or rng.randf() < 0.5:
		var trap := -1
		var trap_text := ""
		match op:
			"+":
				trap = a + answer
				trap_text = "%d + %d" % [a, answer]
			"-":
				trap = a + answer
				trap_text = "%d + %d" % [a, answer]
			"×":
				trap = a + answer
				trap_text = "%d + %d" % [a, answer]
			"÷":
				trap = a - answer
				trap_text = "%d - %d" % [a, answer]
		if trap >= 0 and trap != b:
			wrong = {"value": trap, "source": trap_text}
	return {
		"text": "%d %s ? = %d" % [a, op, answer],
		"solved": "%d %s %d = %d" % [a, op, b, answer],
		"op": op,
		"correct": b,
		"wrong": wrong.value,
		"wrong_source": wrong.source,
	}


func near_miss(answer: int, op: String, a: int, b: int) -> int:
	# Erros típicos de cálculo: vizinhos imediatos, dezena errada, tabuada vizinha e dígitos invertidos.
	var candidates: Array[int] = [answer - 1, answer + 1, answer - 2, answer + 2]
	if answer >= 10:
		candidates.append_array([answer - 10, answer + 10])
		var swapped := (answer % 10) * 10 + int(answer / 10)
		if answer < 100 and swapped >= 10:
			candidates.append(swapped)
	if op == "×":
		candidates.append_array([answer - a, answer + a, answer - b, answer + b])
	candidates.shuffle()
	for value in candidates:
		if value >= 0 and value != answer:
			return value
	return answer + 1


func pedagogical_wrong(a: int, b: int, answer: int, op: String) -> Dictionary:
	# Cada candidato é [valor, conta que gera esse valor].
	var candidates: Array = []
	match op:
		"+":
			# Prioriza a operação oposta sem introduzir resultados negativos.
			candidates = [[a - b, "%d - %d" % [a, b]], [b - a, "%d - %d" % [b, a]]]
		"-":
			candidates = [[a + b, "%d + %d" % [a, b]]]
		"×":
			# Uma divisão alternativa só é válida quando o resultado é inteiro.
			if b != 0 and a % b == 0:
				candidates.append([int(a / b), "%d ÷ %d" % [a, b]])
			if a != 0 and b % a == 0:
				candidates.append([int(b / a), "%d ÷ %d" % [b, a]])
			candidates.append([a + b, "%d + %d" % [a, b]])
			candidates.append([a - b, "%d - %d" % [a, b]])
		"÷":
			candidates = [[a * b, "%d × %d" % [a, b]], [a + b, "%d + %d" % [a, b]], [a - b, "%d - %d" % [a, b]]]

	for candidate in candidates:
		var value := int(candidate[0])
		if value >= 0 and value != answer:
			return {"value": value, "source": str(candidate[1])}

	# Mantém a geração anterior somente como último recurso.
	return {"value": plausible_wrong(answer, op, b), "source": ""}


func plausible_wrong(answer: int, op: String, operand: int) -> int:
	var candidates: Array[int] = []
	if op == "×":
		candidates = [answer - operand, answer + operand, answer - 1, answer + 1]
	else:
		var spread := maxi(2, int(abs(answer) * 0.15))
		candidates = [answer - spread, answer + spread, answer - 1, answer + 1]
	candidates.shuffle()
	for value in candidates:
		if value >= 0 and value != answer:
			return value
	return answer + 1
