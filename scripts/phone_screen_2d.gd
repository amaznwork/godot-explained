extends Control
class_name PhoneScreen2D
## Vector-illustrated 2D smartphone call & voicemail interface built from SVG-rendered PNGs
## (phone_screen_calling.png + circular-clipped wife_portrait.png) and animated UI equalizer bars.
## Zero _draw() calls.

const TEX_PHONE_BG := preload("res://assets/textures/phone_screen_calling.png")
const TEX_WIFE := preload("res://assets/characters/wife_portrait.png")

@export_enum("calling", "voicemail") var screen_mode: String = "calling"

var elapsed_time: float = 0.0
var voicemail_time: float = 0.0
var voice_energy: float = 0.0

var _bg_rect: TextureRect
var _status_badge: PanelContainer
var _status_label: Label
var _caller_label: Label
var _timer_label: Label
var _eq_bars: Array[Panel] = []
var _eq_center_y: float = 626.0
var _eq_max_h: float = 128.0


func _ready() -> void:
	_build_ui()
	_refresh_mode_labels()


func _build_ui() -> void:
	# 1. High-res SVG-rendered phone interface background
	_bg_rect = TextureRect.new()
	_bg_rect.texture = TEX_PHONE_BG
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg_rect)

	var bold_font := FontVariation.new()
	bold_font.base_font = ThemeDB.fallback_font
	bold_font.variation_embolden = 0.65

	# 2. Header status pill ("Calling..." vs "VOICEMAIL GREETING")
	_status_badge = PanelContainer.new()
	_status_badge.position = Vector2(46.0, 108.0)
	_status_badge.size = Vector2(448.0, 56.0)
	add_child(_status_badge)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var status_ls := LabelSettings.new()
	status_ls.font = bold_font
	status_ls.font_size = 28
	status_ls.font_color = Color(0.98, 0.84, 0.32, 1.0)
	_status_label.label_settings = status_ls
	_status_badge.add_child(_status_label)

	# 3. Bold "MY WIFE" title
	_caller_label = Label.new()
	_caller_label.text = "MY WIFE"
	_caller_label.position = Vector2(20.0, 172.0)
	_caller_label.size = Vector2(500.0, 72.0)
	_caller_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caller_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var caller_ls := LabelSettings.new()
	caller_ls.font = bold_font
	caller_ls.font_size = 56
	caller_ls.font_color = Color(1.0, 1.0, 1.0, 1.0)
	_caller_label.label_settings = caller_ls
	add_child(_caller_label)

	# 4. Circular-clipped Wife Portrait inside the SVG golden ring (ring center in 540x960 = (270, 395), radius ~118)
	var avatar_clip := Panel.new()
	var av_d: float = 236.0
	avatar_clip.position = Vector2(270.0 - av_d * 0.5, 395.0 - av_d * 0.5)
	avatar_clip.size = Vector2(av_d, av_d)
	avatar_clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var clip_style := StyleBoxFlat.new()
	clip_style.bg_color = Color(1.0, 1.0, 1.0, 1.0)
	clip_style.set_corner_radius_all(int(av_d * 0.5))
	avatar_clip.add_theme_stylebox_override("panel", clip_style)
	add_child(avatar_clip)

	var wife_tex := TextureRect.new()
	wife_tex.texture = TEX_WIFE
	wife_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wife_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	wife_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	avatar_clip.add_child(wife_tex)

	# 5. Animated yellow audio equalizer bars (15 rounded capsule Panels)
	var bar_count: int = 15
	var total_w: float = 416.0
	var spacing: float = total_w / float(bar_count)
	var bar_w: float = spacing * 0.56
	var start_x: float = 270.0 - total_w * 0.5

	for i in range(bar_count):
		var bar := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.98, 0.81, 0.22, 1.0)
		sb.set_corner_radius_all(int(bar_w * 0.5))
		bar.add_theme_stylebox_override("panel", sb)
		var bx: float = start_x + spacing * (float(i) + 0.5) - bar_w * 0.5
		bar.position = Vector2(bx, _eq_center_y - 12.0)
		bar.size = Vector2(bar_w, 24.0)
		add_child(bar)
		_eq_bars.append(bar)

	# 6. Voicemail timer label
	_timer_label = Label.new()
	_timer_label.text = "0:00"
	_timer_label.position = Vector2(120.0, 704.0)
	_timer_label.size = Vector2(300.0, 44.0)
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var timer_ls := LabelSettings.new()
	timer_ls.font = ThemeDB.fallback_font
	timer_ls.font_size = 28
	timer_ls.font_color = Color(0.86, 0.88, 0.92, 0.88)
	_timer_label.label_settings = timer_ls
	add_child(_timer_label)


func set_mode(new_mode: String) -> void:
	if screen_mode != new_mode:
		screen_mode = new_mode
		if screen_mode == "voicemail":
			voicemail_time = 0.0
		_refresh_mode_labels()


func _refresh_mode_labels() -> void:
	if _status_label == null or _status_badge == null:
		return
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(12)
	if screen_mode == "voicemail":
		_status_label.text = "VOICEMAIL GREETING"
		_status_label.label_settings.font_color = Color(0.99, 0.85, 0.32, 1.0)
		sb.bg_color = Color(0.96, 0.78, 0.22, 0.18)
		sb.border_color = Color(0.96, 0.78, 0.22, 0.88)
		sb.set_border_width_all(3)
		_timer_label.visible = true
	else:
		_status_label.text = "Calling..."
		_status_label.label_settings.font_color = Color(0.84, 0.87, 0.92, 0.94)
		sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		sb.set_border_width_all(0)
		_timer_label.visible = false
	_status_badge.add_theme_stylebox_override("panel", sb)


func _process(delta: float) -> void:
	elapsed_time += delta
	if screen_mode == "voicemail":
		voicemail_time += delta
		var phrase_gate: float = 1.0 if fmod(voicemail_time, 2.35) < 1.85 else 0.14
		var syll_a: float = absf(sin(voicemail_time * 9.5))
		var syll_b: float = absf(sin(voicemail_time * 15.2 + 1.1))
		var syll_c: float = 0.5 + 0.5 * sin(voicemail_time * 4.3)
		var target_energy: float = clampf((0.28 + 0.72 * (syll_a * 0.55 + syll_b * 0.45) * syll_c) * phrase_gate, 0.08, 1.0)
		voice_energy = lerpf(voice_energy, target_energy, clampf(delta * 14.0, 0.0, 1.0))
		if _timer_label != null:
			_timer_label.text = "0:%02d" % int(voicemail_time)
	else:
		voice_energy = lerpf(voice_energy, 0.35 + 0.25 * sin(elapsed_time * 3.2), clampf(delta * 8.0, 0.0, 1.0))

	_animate_eq_bars()


func _animate_eq_bars() -> void:
	var n: int = _eq_bars.size()
	for i in range(n):
		var bar: Panel = _eq_bars[i]
		var norm_x: float = (float(i) / float(n - 1)) * 2.0 - 1.0
		var bell_env: float = clampf(1.0 - norm_x * norm_x * 0.72, 0.22, 1.0)
		var amp: float
		if screen_mode == "voicemail":
			var h1: float = 0.5 + 0.5 * sin(elapsed_time * (11.0 + float(i) * 1.35) + float(i) * 0.9)
			var h2: float = 0.5 + 0.5 * cos(elapsed_time * (6.5 + float(n - i) * 0.8))
			amp = clampf((0.15 + 0.85 * voice_energy * (h1 * 0.65 + h2 * 0.35)) * bell_env, 0.10, 1.0)
		else:
			var wave: float = 0.5 + 0.5 * sin(elapsed_time * 4.5 - float(i) * 0.45)
			amp = clampf((0.18 + 0.48 * wave) * bell_env, 0.12, 0.72)

		var bh: float = maxf(16.0, _eq_max_h * amp)
		bar.size.y = bh
		bar.position.y = _eq_center_y - bh * 0.5
