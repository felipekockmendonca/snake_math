extends Node
# Sons gerados por código: o projeto continua sem assets externos.
# Tecla M liga/desliga o som em qualquer tela; F11 alterna tela cheia no desktop.

const RATE := 22050
const POOL_SIZE := 4

var streams := {}
var players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var muted := false
var next_player := 0
var fade: ColorRect
var last_scene_id := 0
var changing := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	streams["click"] = make_tones([[520.0, 0.05]], 0.25)
	streams["ok"] = make_tones([[660.0, 0.07], [880.0, 0.07], [1320.0, 0.14]], 0.32)
	streams["wrong"] = make_tones([[220.0, 0.14], [165.0, 0.24]], 0.38, true)
	streams["level"] = make_tones([[523.0, 0.09], [659.0, 0.09], [784.0, 0.09], [1047.0, 0.22]], 0.3)
	streams["tick"] = make_tones([[440.0, 0.09]], 0.28)
	streams["go"] = make_tones([[880.0, 0.22]], 0.3)
	streams["over"] = make_tones([[392.0, 0.18], [330.0, 0.18], [262.0, 0.18], [196.0, 0.4]], 0.34, true)
	streams["record"] = make_tones([[784.0, 0.1], [988.0, 0.1], [1175.0, 0.1], [1568.0, 0.3]], 0.3)
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	# Transição: cada tela nova surge do escuro.
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color(0.02, 0.04, 0.08, 0.0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fade)
	music = AudioStreamPlayer.new()
	music.stream = make_music()
	music.volume_db = -20.0
	add_child(music)
	music.play()

func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	if scene != null and scene.get_instance_id() != last_scene_id:
		last_scene_id = scene.get_instance_id()
		fade.color.a = 1.0
		create_tween().tween_property(fade, "color:a", 0.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func go(path: String) -> void:
	# Troca de tela com saída suave: escurece, troca e a tela nova surge do escuro.
	if changing:
		return
	changing = true
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.16)
	await tween.finished
	changing = false
	get_tree().change_scene_to_file(path)

func play(sound: String) -> void:
	if muted or not streams.has(sound):
		return
	var p := players[next_player]
	next_player = (next_player + 1) % POOL_SIZE
	p.stream = streams[sound]
	p.play()

func toggle_mute() -> void:
	muted = not muted
	music.stream_paused = muted

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M:
		toggle_mute()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11 and not OS.has_feature("web"):
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func make_tones(notes: Array, volume: float, square := false) -> AudioStreamWAV:
	var total := 0
	for note in notes:
		total += int(float(note[1]) * RATE)
	var data := PackedByteArray()
	data.resize(total * 2)
	var offset := 0
	for note in notes:
		var freq := float(note[0])
		var count := int(float(note[1]) * RATE)
		for i in range(count):
			var t := float(i) / RATE
			var sample := sin(TAU * freq * t)
			if square:
				sample = 0.6 if sample >= 0.0 else -0.6
			var attack := minf(1.0, float(i) / (0.004 * RATE))
			var release := 1.0 - float(i) / count
			data.encode_s16(offset, int(clampf(sample * attack * release * volume, -1.0, 1.0) * 32767.0))
			offset += 2
	return wav(data)

func make_music() -> AudioStreamWAV:
	# Loop calmo de 8 s em lá menor: baixo + arpejo.
	var step := 0.25
	var arp := [220.0, 261.6, 329.6, 392.0, 329.6, 261.6, 220.0, 261.6,
		174.6, 220.0, 261.6, 349.2, 261.6, 220.0, 174.6, 220.0,
		196.0, 246.9, 293.7, 392.0, 293.7, 246.9, 196.0, 246.9,
		164.8, 207.7, 246.9, 329.6, 246.9, 207.7, 164.8, 207.7]
	var bass := [110.0, 87.3, 98.0, 82.4]
	var step_samples := int(step * RATE)
	var total := step_samples * arp.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in range(total):
		var note_index := int(i / step_samples)
		var local := i % step_samples
		var t := float(local) / RATE
		var env := minf(1.0, float(local) / (0.01 * RATE)) * pow(1.0 - float(local) / step_samples, 1.5)
		var value := sin(TAU * float(arp[note_index]) * t) * env * 0.3
		var bass_local := i % (step_samples * 8)
		var bass_env := minf(1.0, float(bass_local) / (0.02 * RATE)) * (1.0 - float(bass_local) / (step_samples * 8))
		value += sin(TAU * float(bass[int(note_index / 8)]) * float(bass_local) / RATE) * bass_env * 0.28
		data.encode_s16(i * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	var stream := wav(data)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = total
	return stream

func wav(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream
