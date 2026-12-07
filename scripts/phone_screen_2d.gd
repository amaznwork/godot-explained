extends Control
class_name PhoneScreen2D
## Procedural 2D smartphone call & voicemail screen rendered into a SubViewport.
## Supports "calling" ("Calling MY WIFE") and "voicemail" ("VOICEMAIL GREETING") modes.

@export_enum("calling", "voicemail") var screen_mode: String = "calling"

var elapsed_time: float = 0.0
var voicemail_time: float = 0.0
var voice_energy: float = 0.0

var _font_regular: Font
var _font_bold: FontVariation


func _ready() -> void:
	_font_regular = ThemeDB.fallback_font
	_font_bold = FontVariation.new()
	_font_bold.base_font = _font_regular
	_font_bold.variation_embolden = 0.65
	queue_redraw()


func _process(delta: float) -> void:
	elapsed_time += delta
	if screen_mode == "voicemail":
		voicemail_time += delta
		# Simulated warm speech cadence with natural syllable bursts and brief pauses
		var phrase_gate: float = 1.0 if fmod(voicemail_time, 2.35) < 1.85 else 0.14
		var syll_a: float = absf(sin(voicemail_time * 9.5))
		var syll_b: float = absf(sin(voicemail_time * 15.2 + 1.1))
		var syll_c: float = 0.5 + 0.5 * sin(voicemail_time * 4.3)
		var target_energy: float = clampf((0.28 + 0.72 * (syll_a * 0.55 + syll_b * 0.45) * syll_c) * phrase_gate, 0.08, 1.0)
		voice_energy = lerpf(voice_energy, target_energy, clampf(delta * 14.0, 0.0, 1.0))
	else:
		voice_energy = lerpf(voice_energy, 0.35 + 0.25 * sin(elapsed_time * 3.2), clampf(delta * 8.0, 0.0, 1.0))
	queue_redraw()


func set_mode(new_mode: String) -> void:
	if screen_mode != new_mode:
		screen_mode = new_mode
		if screen_mode == "voicemail":
			voicemail_time = 0.0
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var cx: float = w * 0.5

	# Deep warm-slate smartphone background
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.11, 0.15, 1.0))

	# Soft warm radial ambient glow behind avatar
	var glow_center := Vector2(cx, h * 0.40)
	draw_circle(glow_center, w * 0.52, Color(0.22, 0.20, 0.16, 0.35))
	draw_circle(glow_center, w * 0.36, Color(0.32, 0.27, 0.16, 0.28))

	# Top status bar
	_draw_status_bar(w)

	# Header text depending on mode
	if screen_mode == "calling":
		_draw_centered_text("Calling...", Vector2(cx, h * 0.155), 34, Color(0.82, 0.85, 0.90, 0.92), _font_regular)
		_draw_centered_text("MY WIFE", Vector2(cx, h * 0.225), 62, Color(1.0, 1.0, 1.0, 1.0), _font_bold)
	else:
		# Voicemail pill badge
		var pill_w: float = w * 0.82
		var pill_h: float = 56.0
		var pill_rect := Rect2(cx - pill_w * 0.5, h * 0.115, pill_w, pill_h)
		draw_rect(pill_rect, Color(0.96, 0.78, 0.22, 0.20))
		draw_rect(pill_rect, Color(0.96, 0.78, 0.22, 0.90), false, 3.0)
		_draw_centered_text("VOICEMAIL GREETING", Vector2(cx, h * 0.153), 30, Color(0.98, 0.84, 0.32, 1.0), _font_bold)
		_draw_centered_text("MY WIFE", Vector2(cx, h * 0.225), 56, Color(1.0, 1.0, 1.0, 1.0), _font_bold)

	# Circular avatar + pulsing rings
	var avatar_center := Vector2(cx, h * 0.42)
	var avatar_r: float = w * 0.23

	# Animated yellow concentric wave rings around avatar
	var ring_count: int = 3
	for i in range(ring_count):
		var phase: float = fmod(elapsed_time * 0.75 + float(i) / float(ring_count), 1.0)
		var ring_r: float = avatar_r * (1.06 + phase * 0.55)
		var ring_alpha: float = (1.0 - phase) * (0.65 if screen_mode == "voicemail" else 0.45)
		draw_arc(avatar_center, ring_r, 0.0, TAU, 72, Color(0.97, 0.80, 0.24, ring_alpha), 5.0, true)

	_draw_wife_avatar(avatar_center, avatar_r)

	# Yellow audio equalizer bars
	var eq_y: float = h * 0.655
	_draw_audio_waves(Vector2(cx, eq_y), w * 0.76, h * 0.13)

	# Timer text in voicemail mode
	if screen_mode == "voicemail":
		var secs: int = int(voicemail_time)
		var timer_str := "0:%02d" % secs
		_draw_centered_text(timer_str, Vector2(cx, h * 0.755), 30, Color(0.84, 0.86, 0.90, 0.85), _font_regular)

	# Red hang-up button
	_draw_hangup_button(Vector2(cx, h * 0.86), w * 0.13)


func _draw_status_bar(w: float) -> void:
	var bar_y: float = 42.0
	var fg := Color(0.92, 0.93, 0.96, 0.90)
	draw_string(_font_bold, Vector2(34.0, bar_y), "6:00", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, fg)

	# Signal bars
	for i in range(4):
		var bh: float = 8.0 + float(i) * 4.5
		var bx: float = w - 135.0 + float(i) * 10.0
		draw_rect(Rect2(bx, bar_y - bh, 6.0, bh), fg)

	# Battery outline + fill
	var bat_rect := Rect2(w - 82.0, bar_y - 20.0, 44.0, 20.0)
	draw_rect(bat_rect, fg, false, 2.5)
	draw_rect(Rect2(bat_rect.position + Vector2(4.0, 4.0), Vector2(30.0, 12.0)), Color(0.45, 0.86, 0.50, 0.95))
	draw_rect(Rect2(bat_rect.end.x, bar_y - 14.0, 4.0, 8.0), fg)


func _draw_wife_avatar(center: Vector2, r: float) -> void:
	var outline := Color(0.08, 0.08, 0.10, 1.0)

	# Warm pastel circle background
	draw_circle(center, r, Color(0.95, 0.88, 0.76, 1.0))

	# Yellow cardigan shoulders clipped visually inside lower circle
	var sh_pts := PackedVector2Array([
		center + Vector2(-r * 0.66, r * 0.72),
		center + Vector2(-r * 0.45, r * 0.42),
		center + Vector2(r * 0.45, r * 0.42),
		center + Vector2(r * 0.66, r * 0.72),
		center + Vector2(0.0, r * 0.96),
	])
	draw_colored_polygon(sh_pts, Color(0.90, 0.72, 0.24, 1.0))
	draw_polyline(sh_pts, outline, 4.0, true)

	# Silver hair bun + side puffs
	var hair_col := Color(0.84, 0.86, 0.89, 1.0)
	var hc := center + Vector2(0.0, -r * 0.06)
	var hr: float = r * 0.46
	draw_circle(hc + Vector2(0.0, -hr * 1.0), hr * 0.42, hair_col)
	draw_arc(hc + Vector2(0.0, -hr * 1.0), hr * 0.42, 0.0, TAU, 36, outline, 4.0, true)
	draw_circle(hc + Vector2(-hr * 0.76, -hr * 0.06), hr * 0.40, hair_col)
	draw_arc(hc + Vector2(-hr * 0.76, -hr * 0.06), hr * 0.40, 0.0, TAU, 36, outline, 4.0, true)
	draw_circle(hc + Vector2(hr * 0.76, -hr * 0.06), hr * 0.40, hair_col)
	draw_arc(hc + Vector2(hr * 0.76, -hr * 0.06), hr * 0.40, 0.0, TAU, 36, outline, 4.0, true)

	# White round head + black outline
	draw_circle(hc, hr, Color(1.0, 1.0, 1.0, 1.0))
	draw_arc(hc, hr, 0.0, TAU, 56, outline, 4.5, true)

	# Rosy cheeks
	draw_circle(hc + Vector2(-hr * 0.46, hr * 0.14), hr * 0.14, Color(0.95, 0.65, 0.65, 0.55))
	draw_circle(hc + Vector2(hr * 0.46, hr * 0.14), hr * 0.14, Color(0.95, 0.65, 0.65, 0.55))

	# Happy smiling curved eyes
	var ey: float = hc.y - hr * 0.02
	var edx: float = hr * 0.34
	var er: float = hr * 0.16
	draw_arc(Vector2(hc.x - edx, ey + er * 0.35), er, deg_to_rad(205.0), deg_to_rad(335.0), 18, outline, 4.0, true)
	draw_arc(Vector2(hc.x + edx, ey + er * 0.35), er, deg_to_rad(205.0), deg_to_rad(335.0), 18, outline, 4.0, true)

	# Gentle smile
	draw_arc(hc + Vector2(0.0, hr * 0.16), hr * 0.28, deg_to_rad(25.0), deg_to_rad(155.0), 24, outline, 4.0, true)

	# Outer crisp gold/white circular frame
	draw_arc(center, r, 0.0, TAU, 72, Color(0.97, 0.80, 0.24, 0.95), 7.0, true)
	draw_arc(center, r + 4.0, 0.0, TAU, 72, outline, 3.0, true)


func _draw_audio_waves(center: Vector2, total_w: float, max_h: float) -> void:
	var bar_count: int = 15
	var spacing: float = total_w / float(bar_count)
	var bar_w: float = spacing * 0.54
	var yellow := Color(0.98, 0.81, 0.22, 1.0)
	var yellow_hi := Color(1.0, 0.91, 0.48, 1.0)

	for i in range(bar_count):
		var norm_x: float = (float(i) / float(bar_count - 1)) * 2.0 - 1.0
		var bell_env: float = clampf(1.0 - norm_x * norm_x * 0.72, 0.22, 1.0)
		var bar_amp: float
		if screen_mode == "voicemail":
			var harmonic: float = 0.5 + 0.5 * sin(elapsed_time * (11.0 + float(i) * 1.35) + float(i) * 0.9)
			var harmonic2: float = 0.5 + 0.5 * cos(elapsed_time * (6.5 + float(bar_count - i) * 0.8))
			bar_amp = clampf((0.15 + 0.85 * voice_energy * (harmonic * 0.65 + harmonic2 * 0.35)) * bell_env, 0.10, 1.0)
		else:
			# Gentle calling pulse wave
			var wave: float = 0.5 + 0.5 * sin(elapsed_time * 4.5 - float(i) * 0.45)
			bar_amp = clampf((0.18 + 0.48 * wave) * bell_env, 0.12, 0.72)

		var bh: float = maxf(14.0, max_h * bar_amp)
		var bx: float = center.x - total_w * 0.5 + spacing * (float(i) + 0.5) - bar_w * 0.5
		var by: float = center.y - bh * 0.5

		# Rounded capsule bar (rect + top/bottom circles)
		var col: Color = yellow.lerp(yellow_hi, bar_amp * 0.45)
		var cap_r: float = bar_w * 0.5
		draw_rect(Rect2(bx, by + cap_r, bar_w, maxf(0.0, bh - bar_w)), col)
		draw_circle(Vector2(bx + cap_r, by + cap_r), cap_r, col)
		draw_circle(Vector2(bx + cap_r, by + bh - cap_r), cap_r, col)


func _draw_hangup_button(center: Vector2, r: float) -> void:
	var red := Color(0.88, 0.22, 0.22, 1.0)
	var dark_red := Color(0.62, 0.12, 0.12, 1.0)
	draw_circle(center + Vector2(0.0, 5.0), r, dark_red)
	draw_circle(center, r, red)
	draw_arc(center, r, 0.0, TAU, 56, Color(0.08, 0.08, 0.10, 0.85), 4.0, true)

	# Crisp white downward phone handset icon
	var white := Color(1.0, 1.0, 1.0, 1.0)
	draw_arc(center + Vector2(0.0, r * 0.28), r * 0.48, deg_to_rad(210.0), deg_to_rad(330.0), 24, white, 12.0, true)
	draw_circle(center + Vector2(-r * 0.40, r * 0.04), r * 0.15, white)
	draw_circle(center + Vector2(r * 0.40, r * 0.04), r * 0.15, white)


func _draw_centered_text(text: String, pos: Vector2, font_size: int, col: Color, font: Font) -> void:
	if font == null:
		return
	var txt_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(font, Vector2(pos.x - txt_size.x * 0.5, pos.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)
