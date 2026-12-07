extends Node3D
class_name CharacterRig
## 3D wrapper for the modular 2D character rendered via SubViewport + Sprite3D (Y-billboard, unshaded, transparent).
## Implements organic animation physics:
## - Continuous idle breathing (torso Y scale 1.0 -> 1.025 + out-of-phase 2px head drop)
## - Random automatic blinking every 2.5s - 4.5s (closed eyes for 0.12s)
## - Elastic Squash & Stretch on expression changes (0.08s squash to (1.08, 0.90) -> TRANS_ELASTIC rebound to 1.0)
## - Dynamic quadratic-Bezier arm animation methods: set_expression(tipo), talk(activo), wave_hand(), hold_phone(activo).

const CharacterCanvasScript = preload("res://scripts/character_canvas.gd")

const BREATH_SPEED: float = 2.15
const BREATH_TORSO_MAX_Y: float = 1.025
const BREATH_HEAD_DROP_PX: float = 2.0
const BLINK_MIN_INTERVAL: float = 2.5
const BLINK_MAX_INTERVAL: float = 4.5
const BLINK_DURATION: float = 0.12

@onready var viewport: SubViewport = $SubViewport
@onready var canvas: CharacterCanvasScript = $SubViewport/CharacterCanvas
@onready var sprite_3d: Sprite3D = $Sprite3D

var _arm_tween: Tween
var _squash_tween: Tween
var _breath_phase: float = 0.0
var _blink_timer: float = 2.8
var _blink_remaining: float = 0.0
var _current_expression: String = "normal"


func _ready() -> void:
	sprite_3d.texture = viewport.get_texture()
	sprite_3d.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite_3d.shaded = false
	sprite_3d.transparent = true
	sprite_3d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	# Subtle warm rim-highlight tint so character catches WorldEnvironment bloom harmoniously
	sprite_3d.modulate = Color(1.02, 1.00, 0.98, 1.0)

	_blink_timer = randf_range(BLINK_MIN_INTERVAL, BLINK_MAX_INTERVAL)


func _process(delta: float) -> void:
	if canvas == null:
		return

	# 1. Continuous Idle Breathing (torso Y scale 1.0..1.025 + out-of-phase 2px head dip)
	_breath_phase += delta * BREATH_SPEED
	var torso_wave: float = 0.5 + 0.5 * sin(_breath_phase)
	var head_lag_wave: float = 0.5 + 0.5 * sin(_breath_phase - PI * 0.55)
	canvas.torso_breath_scale_y = lerpf(1.0, BREATH_TORSO_MAX_Y, torso_wave)
	canvas.head_breath_offset_y = head_lag_wave * BREATH_HEAD_DROP_PX

	# 2. Automatic Random Blinking every 2.5s - 4.5s (0.12s closed eyes)
	if _blink_remaining > 0.0:
		_blink_remaining -= delta
		canvas.is_blinking = (_blink_remaining > 0.0)
	else:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_remaining = BLINK_DURATION
			_blink_timer = randf_range(BLINK_MIN_INTERVAL, BLINK_MAX_INTERVAL)
			canvas.is_blinking = true
		else:
			canvas.is_blinking = false


func set_expression(tipo: String) -> void:
	if canvas == null:
		return
	var normalized: String = tipo.to_lower()
	var changed: bool = (normalized != _current_expression)
	_current_expression = normalized
	canvas.expression = normalized
	if changed:
		_trigger_squash_and_stretch()


func _trigger_squash_and_stretch() -> void:
	## Compresses Y to 0.90 and stretches X to 1.08 over 0.08s, then rebounds elastically to 1.0.
	if canvas == null:
		return
	if _squash_tween != null and _squash_tween.is_valid():
		_squash_tween.kill()

	_squash_tween = create_tween()
	_squash_tween.tween_property(canvas, "expression_squash_scale", Vector2(1.08, 0.90), 0.08)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_squash_tween.tween_property(canvas, "expression_squash_scale", Vector2(1.0, 1.0), 0.48)\
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func talk(activo: bool) -> void:
	if canvas == null:
		return
	canvas.is_talking = activo


func wave_hand() -> void:
	if canvas == null:
		return
	_kill_arm_tween()
	canvas.holding_phone_pose = false
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 125.0, 0.35)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 35.0, 0.35)
	for _i in range(2):
		_arm_tween.tween_property(canvas, "right_elbow_deg", 65.0, 0.22)
		_arm_tween.tween_property(canvas, "right_elbow_deg", 18.0, 0.22)
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 70.0, 0.45)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 70.0, 0.45)


func hold_phone(activo: bool = true) -> void:
	if canvas == null:
		return
	_kill_arm_tween()
	canvas.holding_phone_pose = activo
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if activo:
		_arm_tween.tween_property(canvas, "right_shoulder_deg", 82.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 82.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 4.5, 0.45)
	else:
		_arm_tween.tween_property(canvas, "right_shoulder_deg", 70.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 70.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 2.0, 0.45)


func set_seated(is_seated: bool) -> void:
	if canvas != null:
		canvas.seated_pose = is_seated


func gentle_table_gesture() -> void:
	## Subtle seated hand motion above the table while looking warmly at the phone.
	if canvas == null:
		return
	_kill_arm_tween()
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 82.0, 0.85)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 78.0, 0.85)
	_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 4.0, 0.85)
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 68.0, 1.05)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 66.0, 1.05)
	_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 1.5, 1.05)


func _kill_arm_tween() -> void:
	if _arm_tween != null and _arm_tween.is_valid():
		_arm_tween.kill()
