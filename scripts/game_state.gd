extends Node

const SAVE_PATH := "user://snakemath.cfg"

var final_score := 0
var final_correct := 0
var final_errors := 0
var final_level := 1
var game_over_reason := ""
var high_score := 0
var is_new_record := false
var intro_seen := false
# Configuração escolhida na tela de modos.
const SPEED_NAMES := ["CALMA", "NORMAL", "RÁPIDA"]
const SPEED_FACTORS := [1.35, 1.0, 0.8]
const MODE_NAMES := {"aventura": "Aventura", "soma": "Treino + −", "mult": "Treino × ÷"}
var mode := "aventura"
var speed := 1
var kingdom_restored := false
var victory := false
# Estrelas da vitória: uma por vida que sobrou.
var stars := 0
# Por operação: [acertos, erros]
var op_stats := {}

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		high_score = int(config.get_value("progresso", "recorde", 0))
		intro_seen = bool(config.get_value("progresso", "intro_vista", false))

func save_result(score: int, correct: int, errors: int, level: int, reason: String, restored: bool = false, stats: Dictionary = {}, won: bool = false) -> void:
	victory = won
	kingdom_restored = restored
	op_stats = stats
	final_score = score
	final_correct = correct
	final_errors = errors
	final_level = level
	game_over_reason = reason
	# O recorde vale apenas para o modo Aventura.
	is_new_record = mode == "aventura" and score > high_score
	if is_new_record:
		high_score = score
		persist()

func mark_intro_seen() -> void:
	if not intro_seen:
		intro_seen = true
		persist()

func persist() -> void:
	var config := ConfigFile.new()
	config.set_value("progresso", "recorde", high_score)
	config.set_value("progresso", "intro_vista", intro_seen)
	config.save(SAVE_PATH)
