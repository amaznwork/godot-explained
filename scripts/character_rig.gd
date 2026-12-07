extends Node3D
class_name CharacterRig
## 3D wrapper for the 2D articulated character rendered via SubViewport + Sprite3D (Y-billboard, unshaded, transparent).
## Exposes animation methods: set_expression(tipo), talk(activo), wave_hand(), hold_phone(activo).

const CharacterCanvasScript = preload("res://scripts/character_canvas.gd")

@onready var viewport: SubViewport = $SubViewport
@onready var canvas: CharacterCanvasScript = $SubViewport/CharacterCanvas
@onready var sprite_3d: Sprite3D = $Sprite3D

var _arm_tween: Tween


func _ready() -> void:
	sprite_3d.texture = viewport.get_texture()
	sprite_3d.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite_3d.shaded = false
	sprite_3d.transparent = true
	sprite_3d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR


func set_expression(tipo: String) -> void:
	if canvas == null:
		return
	canvas.expression = tipo.to_lower()
	canvas.queue_redraw()


func talk(activo: bool) -> void:
	if canvas == null:
		return
	canvas.is_talking = activo
	canvas.queue_redraw()


func wave_hand() -> void:
	if canvas == null:
		return
	_kill_arm_tween()
	canvas.holding_phone_pose = false
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Raise right arm
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 125.0, 0.35)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 35.0, 0.35)
	# Gentle wave back and forth
	for _i in range(2):
		_arm_tween.tween_property(canvas, "right_elbow_deg", 65.0, 0.22)
		_arm_tween.tween_property(canvas, "right_elbow_deg", 18.0, 0.22)
	# Return smoothly to relaxed seated resting pose above table
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 44.0, 0.45)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 68.0, 0.45)


func hold_phone(activo: bool = true) -> void:
	if canvas == null:
		return
	_kill_arm_tween()
	canvas.holding_phone_pose = activo
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if activo:
		_arm_tween.tween_property(canvas, "right_shoulder_deg", 56.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 82.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 4.5, 0.45)
	else:
		_arm_tween.tween_property(canvas, "right_shoulder_deg", 44.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 68.0, 0.45)
		_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 2.0, 0.45)


func set_seated(is_seated: bool) -> void:
	if canvas != null:
		canvas.seated_pose = is_seated


func gentle_table_gesture() -> void:
	## Subtle seated hand motion while looking warmly at the phone on the table.
	if canvas == null:
		return
	_kill_arm_tween()
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 52.0, 0.9)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 78.0, 0.9)
	_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 4.0, 0.9)
	_arm_tween.tween_property(canvas, "right_shoulder_deg", 42.0, 1.1)
	_arm_tween.parallel().tween_property(canvas, "right_elbow_deg", 66.0, 1.1)
	_arm_tween.parallel().tween_property(canvas, "head_tilt_deg", 1.5, 1.1)


func _kill_arm_tween() -> void:
	if _arm_tween != null and _arm_tween.is_valid():
		_arm_tween.kill()
