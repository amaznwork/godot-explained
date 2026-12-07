extends Node3D
class_name WifeRig
## 3D wrapper for the 2D Wife character (sunny flashback) with idle breathing,
## random blinking, elastic Squash & Stretch, talking lip-sync, and cheerful waving.

const WifeCanvasScript = preload("res://scripts/wife_canvas.gd")

@onready var viewport: SubViewport = $SubViewport
@onready var canvas: WifeCanvasScript = $SubViewport/WifeCanvas
@onready var sprite_3d: Sprite3D = $Sprite3D

var _wave_tween: Tween
var _squash_tween: Tween
var _breath_phase: float = 0.0
var _blink_timer: float = 2.6
var _blink_remaining: float = 0.0
var _current_expression: String = "normal"


func _ready() -> void:
	sprite_3d.texture = viewport.get_texture()
	sprite_3d.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite_3d.shaded = false
	sprite_3d.transparent = true
	sprite_3d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	sprite_3d.modulate = Color(1.0, 0.98, 0.94, 1.0)


func _process(delta: float) -> void:
	if canvas == null:
		return
	_breath_phase += delta * 2.3
	canvas.torso_breath_scale_y = lerpf(1.0, 1.025, 0.5 + 0.5 * sin(_breath_phase))
	canvas.head_breath_offset_y = (0.5 + 0.5 * sin(_breath_phase - PI * 0.55)) * 2.0

	if _blink_remaining > 0.0:
		_blink_remaining -= delta
		canvas.is_blinking = (_blink_remaining > 0.0)
	else:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_remaining = 0.12
			_blink_timer = randf_range(2.5, 4.2)
			canvas.is_blinking = true
		else:
			canvas.is_blinking = false


func set_expression(tipo: String) -> void:
	if canvas == null:
		return
	var norm: String = tipo.to_lower()
	var changed: bool = (norm != _current_expression)
	_current_expression = norm
	canvas.expression = norm
	if changed:
		if _squash_tween != null and _squash_tween.is_valid():
			_squash_tween.kill()
		_squash_tween = create_tween()
		_squash_tween.tween_property(canvas, "expression_squash_scale", Vector2(1.08, 0.90), 0.08)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_squash_tween.tween_property(canvas, "expression_squash_scale", Vector2(1.0, 1.0), 0.45)\
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func talk(activo: bool) -> void:
	if canvas != null:
		canvas.is_talking = activo


func wave_cheerfully() -> void:
	if canvas == null:
		return
	if _wave_tween != null and _wave_tween.is_valid():
		_wave_tween.kill()
	_wave_tween = create_tween()
	_wave_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_wave_tween.tween_property(canvas, "wave_arm_deg", -104.0, 0.32)
	_wave_tween.parallel().tween_property(canvas, "wave_elbow_deg", -46.0, 0.32)
	for _i in range(3):
		_wave_tween.tween_property(canvas, "wave_elbow_deg", -18.0, 0.28)
		_wave_tween.tween_property(canvas, "wave_elbow_deg", -64.0, 0.28)
	_wave_tween.tween_property(canvas, "wave_arm_deg", -28.0, 0.45)
	_wave_tween.parallel().tween_property(canvas, "wave_elbow_deg", -14.0, 0.45)
