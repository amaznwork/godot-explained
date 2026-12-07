extends Control
class_name ClockFace2D
## Procedural 2D illustration of a round wall clock set to 6:00 with a subtle ticking second hand.

@export var hour: int = 6
@export var minute: int = 0
@export var animate_second_hand: bool = true

var _elapsed: float = 0.0
var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font
	queue_redraw()


func _process(delta: float) -> void:
	if animate_second_hand:
		_elapsed += delta
		queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.46
	var outline_col := Color(0.10, 0.10, 0.12, 1.0)
	var dial_col := Color(0.98, 0.96, 0.91, 1.0)
	var rim_col := Color(0.42, 0.28, 0.18, 1.0)
	var accent_red := Color(0.78, 0.22, 0.20, 1.0)

	# Outer wooden rim + crisp black outline
	draw_circle(center, radius, rim_col)
	draw_arc(center, radius, 0.0, TAU, 96, outline_col, 7.0, true)

	# Inner ivory dial + outline
	var inner_r: float = radius * 0.87
	draw_circle(center, inner_r, dial_col)
	draw_arc(center, inner_r, 0.0, TAU, 96, outline_col, 4.5, true)

	# 12 hour markers
	for i in range(12):
		var angle: float = deg_to_rad(i * 30.0 - 90.0)
		var dir := Vector2(cos(angle), sin(angle))
		var is_major: bool = (i % 3 == 0)
		var tick_len: float = inner_r * (0.15 if is_major else 0.09)
		var tick_w: float = 6.0 if is_major else 3.5
		var p_outer: Vector2 = center + dir * (inner_r * 0.90)
		var p_inner: Vector2 = center + dir * (inner_r * 0.90 - tick_len)
		draw_line(p_inner, p_outer, outline_col, tick_w, true)

	# Key numerals (12, 3, 6, 9)
	if _font != null:
		var labels := {
			"12": Vector2(0.0, -inner_r * 0.60),
			"3": Vector2(inner_r * 0.62, 0.0),
			"6": Vector2(0.0, inner_r * 0.64),
			"9": Vector2(-inner_r * 0.62, 0.0),
		}
		var font_size: int = int(radius * 0.20)
		for text in labels.keys():
			var txt_size: Vector2 = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
			var pos: Vector2 = center + labels[text] - Vector2(txt_size.x * 0.5, -txt_size.y * 0.30)
			draw_string(_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline_col)

	# Hour hand (pointing straight down at 6:00)
	var hour_angle: float = deg_to_rad((float(hour % 12) + float(minute) / 60.0) * 30.0 - 90.0)
	var hour_dir := Vector2(cos(hour_angle), sin(hour_angle))
	draw_line(center - hour_dir * (inner_r * 0.12), center + hour_dir * (inner_r * 0.48), outline_col, 10.0, true)

	# Minute hand (pointing straight up at 12)
	var min_angle: float = deg_to_rad(float(minute) * 6.0 - 90.0)
	var min_dir := Vector2(cos(min_angle), sin(min_angle))
	draw_line(center - min_dir * (inner_r * 0.14), center + min_dir * (inner_r * 0.72), outline_col, 7.0, true)

	# Subtle ticking second hand
	var sec_tick: float = floor(_elapsed)
	var sec_angle: float = deg_to_rad(sec_tick * 6.0 - 90.0)
	var sec_dir := Vector2(cos(sec_angle), sin(sec_angle))
	draw_line(center - sec_dir * (inner_r * 0.18), center + sec_dir * (inner_r * 0.78), accent_red, 3.0, true)

	# Center pin
	draw_circle(center, radius * 0.055, outline_col)
	draw_circle(center, radius * 0.025, accent_red)
