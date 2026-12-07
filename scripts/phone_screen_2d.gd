extends Control
class_name PhoneScreen2D
## Dual-mode vector smartphone UI matching reference video 1:1:
## - "calling": Dark screen "Calling... MY WIFE" + circular white-ringed wife portrait + red button.
## - "voicemail": Thick yellow-bordered phone "VOICEMAIL GREETING" + 11 chunky vibrating yellow bars + red-white button.

const TEX_CALLING := preload("res://assets/textures/phone_screen_calling.png")
const TEX_VOICEMAIL := preload("res://assets/textures/phone_screen_voicemail.png")
const TEX_WIFE := preload("res://assets/characters/wife_portrait.png")

@export_enum("calling", "voicemail") var screen_mode: String = "calling"

var elapsed_time: float = 0.0
var voicemail_time: float = 0.0
var voice_energy: float = 0.0

var _bg_rect: TextureRect
var _avatar_clip: Panel
var _eq_bars: Array[Panel] = []
var _eq_center_y: float = 528.0
var _eq_max_h: float = 250.0


func _ready() -> void:
	_build_ui()
	_refresh_mode()


func _build_ui() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.texture = TEX_CALLING
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg_rect)

	# Circular-clipped Wife Portrait inside the white ring for "calling" mode
	# Ring center in 1080x1920 = (540, 1120), radius 232 -> in 540x960 = (270, 560), d = 232
	_avatar_clip = Panel.new()
	var av_d: float = 232.0
	_avatar_clip.position = Vector2(270.0 - av_d * 0.5, 560.0 - av_d * 0.5)
	_avatar_clip.size = Vector2(av_d, av_d)
	_avatar_clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var clip_style := StyleBoxFlat.new()
	clip_style.bg_color = Color(1.0, 1.0, 1.0, 1.0)
	clip_style.set_corner_radius_all(int(av_d * 0.5))
	_avatar_clip.add_theme_stylebox_override("panel", clip_style)
	add_child(_avatar_clip)

	var wife_tex := TextureRect.new()
	wife_tex.texture = TEX_WIFE
	wife_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wife_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	wife_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_avatar_clip.add_child(wife_tex)

	# 11 chunky bright-yellow rounded audio waveform bars for "voicemail" mode (exact sec_06 match!)
	var bar_count: int = 11
	var total_w: float = 368.0
	var spacing: float = total_w / float(bar_count)
	var bar_w: float = spacing * 0.56
	var start_x: float = 270.0 - total_w * 0.5

	for i in range(bar_count):
		var bar := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#f5c938")
		sb.set_corner_radius_all(int(bar_w * 0.5))
		bar.add_theme_stylebox_override("panel", sb)
		var bx: float = start_x + spacing * (float(i) + 0.5) - bar_w * 0.5
		bar.position = Vector2(bx, _eq_center_y - 24.0)
		bar.size = Vector2(bar_w, 48.0)
		add_child(bar)
		_eq_bars.append(bar)


func set_mode(new_mode: String) -> void:
	if screen_mode != new_mode:
		screen_mode = new_mode
		if screen_mode == "voicemail":
			voicemail_time = 0.0
		_refresh_mode()


func _refresh_mode() -> void:
	if _bg_rect == null:
		return
	var is_vm: bool = (screen_mode == "voicemail")
	_bg_rect.texture = TEX_VOICEMAIL if is_vm else TEX_CALLING
	_avatar_clip.visible = not is_vm
	for bar in _eq_bars:
		bar.visible = is_vm


func _process(delta: float) -> void:
	elapsed_time += delta
	if screen_mode == "voicemail":
		voicemail_time += delta
		var phrase_gate: float = 1.0 if fmod(voicemail_time, 2.2) < 1.85 else 0.25
		var s1: float = absf(sin(voicemail_time * 10.5))
		var s2: float = absf(sin(voicemail_time * 16.0 + 0.9))
		var target_e: float = clampf((0.36 + 0.64 * (s1 * 0.55 + s2 * 0.45)) * phrase_gate, 0.16, 1.0)
		voice_energy = lerpf(voice_energy, target_e, clampf(delta * 15.0, 0.0, 1.0))
		_animate_eq_bars()


func _animate_eq_bars() -> void:
	var n: int = _eq_bars.size()
	for i in range(n):
		var bar: Panel = _eq_bars[i]
		var norm_x: float = (float(i) / float(n - 1)) * 2.0 - 1.0
		var bell: float = clampf(1.0 - norm_x * norm_x * 0.68, 0.24, 1.0)
		var h1: float = 0.5 + 0.5 * sin(elapsed_time * (12.0 + float(i) * 1.45) + float(i) * 1.1)
		var h2: float = 0.5 + 0.5 * cos(elapsed_time * (7.2 + float(n - i) * 0.85))
		var amp: float = clampf((0.22 + 0.78 * voice_energy * (h1 * 0.65 + h2 * 0.35)) * bell, 0.14, 1.0)
		var bh: float = maxf(26.0, _eq_max_h * amp)
		bar.size.y = bh
		bar.position.y = _eq_center_y - bh * 0.5
