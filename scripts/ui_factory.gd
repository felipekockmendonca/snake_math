class_name UIFactory
extends RefCounted

const BG := Color("0b1324")
const PANEL := Color("13233d")
const PANEL_LIGHT := Color("1b3152")
const PRIMARY := Color("43d17c")
const PRIMARY_HOVER := Color("5bea91")
const ACCENT := Color("54c8ff")
const TEXT := Color("f2f7ff")
const MUTED := Color("a9bad2")
const DANGER := Color("ff6174")
const GOLD := Color("ffd166")

static func style(color: Color, radius: int = 12, border_color: Color = Color.TRANSPARENT, border_width: int = 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.corner_radius_top_left = radius
	box.corner_radius_top_right = radius
	box.corner_radius_bottom_left = radius
	box.corner_radius_bottom_right = radius
	box.border_color = border_color
	box.border_width_left = border_width
	box.border_width_right = border_width
	box.border_width_top = border_width
	box.border_width_bottom = border_width
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box

static func button(text_value: String, width: float = 280.0) -> Button:
	var b := Button.new()
	b.text = text_value
	b.custom_minimum_size = Vector2(width, 54)
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", Color("07131a"))
	b.add_theme_color_override("font_hover_color", Color("07131a"))
	b.add_theme_stylebox_override("normal", style(PRIMARY, 12))
	b.add_theme_stylebox_override("hover", style(PRIMARY_HOVER, 12))
	b.add_theme_stylebox_override("pressed", style(Color("32ae66"), 12))
	b.add_theme_stylebox_override("focus", style(PRIMARY_HOVER, 12, ACCENT, 2))
	# Brilho neon em volta do botão, mais forte ao passar o mouse ou focar.
	for state in ["normal", "hover", "pressed", "focus"]:
		var box: StyleBoxFlat = b.get_theme_stylebox(state)
		box.shadow_color = Color(PRIMARY.r, PRIMARY.g, PRIMARY.b, 0.22 if state == "normal" else 0.45)
		box.shadow_size = 8 if state == "normal" else 16
	# Cresce de leve ao passar o mouse ou receber foco.
	var grow := func(target: float) -> void:
		b.pivot_offset = b.size * 0.5
		b.create_tween().tween_property(b, "scale", Vector2(target, target), 0.12).set_ease(Tween.EASE_OUT)
	b.mouse_entered.connect(grow.bind(1.05))
	b.mouse_exited.connect(grow.bind(1.0))
	b.focus_entered.connect(grow.bind(1.05))
	b.focus_exited.connect(grow.bind(1.0))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(func(): Sfx.play("click"))
	return b

static func label(text_value: String, size: int, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text_value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if size >= 30:
		glow(l, color)
	return l

static func glow(l: Label, color: Color) -> void:
	# Títulos com halo neon da própria cor.
	if color == TEXT:
		color = ACCENT
	l.add_theme_color_override("font_shadow_color", Color(color.r, color.g, color.b, 0.22))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_constant_override("shadow_outline_size", 10)

static func panel_glow(box: StyleBoxFlat, color: Color, size: int = 14) -> StyleBoxFlat:
	box.shadow_color = Color(color.r, color.g, color.b, 0.3)
	box.shadow_size = size
	return box

static func stagger(container: Control, delay: float = 0.06) -> void:
	# Os itens de uma tela aparecem um depois do outro.
	var index := 0
	for child in container.get_children():
		if child is Control:
			child.modulate.a = 0.0
			child.create_tween().tween_property(child, "modulate:a", 1.0, 0.35).set_delay(0.1 + index * delay)
			index += 1

static func set_full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
