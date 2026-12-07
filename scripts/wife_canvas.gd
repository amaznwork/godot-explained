extends Node2D
class_name WifeCanvas
## Modular layered 2D Wife rig matching the sunny flashback in reference video (sec_08/10/11):
## Curly silver-grey hair halo, purple blouse + ribbed yellow knit open cardigan with pockets,
## standing black stickman legs on the rug, cheerful waving right arm, and left arm holding
## the yellow-bordered VOICEMAIL GREETING smartphone with animated yellow audio bars.

const TEX_HEAD := preload("res://assets/characters/wife_head.png")
const TEX_BODY := preload("res://assets/characters/wife_body.png")
const TEX_HAND := preload("res://assets/characters/oldman_hand.png")
const TEX_EYES_OPEN := preload("res://assets/characters/wife_eyes_open.png")
const TEX_EYES_HAPPY := preload("res://assets/characters/wife_eyes_happy.png")
const TEX_EYES_CLOSED := preload("res://assets/characters/wife_eyes_closed.png")
const TEX_MOUTH_SMILE := preload("res://assets/characters/wife_mouth_smile.png")
const TEX_MOUTH_TALK := preload("res://assets/characters/wife_mouth_talk.png")
const TEX_PHONE_VM := preload("res://assets/textures/phone_screen_voicemail.png")

const INK_COLOR := Color("#1e1718")
const BASE_BODY_SCALE := Vector2(0.215, 0.215)
const BASE_HEAD_SCALE := Vector2(0.242, 0.242)

var expression: String = "normal" # normal, happy
var is_blinking: bool = false
var is_talking: bool = true

var torso_breath_scale_y: float = 1.0
var head_breath_offset_y: float = 0.0
var expression_squash_scale: Vector2 = Vector2.ONE

# Viewer-left arm (her right arm) waves enthusiastically; viewer-right arm holds voicemail phone
var wave_arm_deg: float = -28.0
var wave_elbow_deg: float = -18.0
var head_tilt_deg: float = 0.0

@onready var left_leg_line: Line2D = $LeftLegLine
@onready var right_leg_line: Line2D = $RightLegLine
@onready var wave_arm_line: Line2D = $WaveArmLine
@onready var wave_hand_sprite: Sprite2D = $WaveHandSprite
@onready var phone_arm_line: Line2D = $PhoneArmLine
@onready var phone_hand_sprite: Sprite2D = $PhoneHandSprite
@onready var mini_phone_pivot: Node2D = $MiniPhonePivot
@onready var mini_phone_sprite: Sprite2D = $MiniPhonePivot/PhoneSprite
@onready var body_sprite: Sprite2D = $BodySprite
@onready var head_pivot: Node2D = $HeadPivot
@onready var head_sprite: Sprite2D = $HeadPivot/HeadSprite
@onready var eyes_sprite: Sprite2D = $HeadPivot/EyesSprite
@onready var mouth_sprite: Sprite2D = $HeadPivot/MouthSprite

var _time: float = 0.0
var _talk_phase: float = 0.0
var _mini_bars: Array[ColorRect] = []


func _ready() -> void:
	_configure_line(left_leg_line, 24.0, INK_COLOR)
	_configure_line(right_leg_line, 24.0, INK_COLOR)
	_configure_line(wave_arm_line, 22.0, INK_COLOR)
	_configure_line(phone_arm_line, 22.0, INK_COLOR)

	head_sprite.texture = TEX_HEAD
	body_sprite.texture = TEX_BODY
	wave_hand_sprite.texture = TEX_HAND
	phone_hand_sprite.texture = TEX_HAND
	mini_phone_sprite.texture = TEX_PHONE_VM

	# Build 9 tiny animated yellow waveform bars on the handheld voicemail phone
	var bar_count: int = 9
	var bar_w: float = 7.0
	var spacing: float = 11.5
	var start_x: float = -float(bar_count - 1) * 0.5 * spacing - bar_w * 0.5
	for i in range(bar_count):
		var r := ColorRect.new()
		r.color = Color("#f5cb38")
		r.size = Vector2(bar_w, 28.0)
		r.position = Vector2(start_x + float(i) * spacing, -14.0)
		mini_phone_pivot.add_child(r)
		_mini_bars.append(r)

	_apply_expression()
	_update_pose()


func _configure_line(line: Line2D, w: float, col: Color) -> void:
	line.width = w
	line.default_color = col
	line.antialiased = true
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND


func _process(delta: float) -> void:
	_time += delta
	if is_talking:
		_talk_phase += delta * 14.5
	else:
		_talk_phase = 0.0

	_apply_expression()
	_update_pose()
	_animate_mini_bars()


func _apply_expression() -> void:
	if eyes_sprite == null or mouth_sprite == null:
		return
	if is_blinking and expression != "happy":
		eyes_sprite.texture = TEX_EYES_CLOSED
	elif expression == "happy":
		eyes_sprite.texture = TEX_EYES_HAPPY
	else:
		eyes_sprite.texture = TEX_EYES_OPEN

	head_sprite.scale = BASE_HEAD_SCALE
	eyes_sprite.scale = BASE_HEAD_SCALE
	mouth_sprite.scale = BASE_HEAD_SCALE

	if is_talking and sin(_talk_phase) > -0.20:
		mouth_sprite.texture = TEX_MOUTH_TALK
	else:
		mouth_sprite.texture = TEX_MOUTH_SMILE


func _update_pose() -> void:
	if body_sprite == null or head_pivot == null:
		return

	var cx: float = 512.0
	var body_squash := Vector2.ONE.lerp(expression_squash_scale, 0.35)
	var breath_sy: float = torso_breath_scale_y
	var breath_sx: float = 1.0 - (breath_sy - 1.0) * 0.35

	body_sprite.scale = Vector2(
		BASE_BODY_SCALE.x * breath_sx * body_squash.x,
		BASE_BODY_SCALE.y * breath_sy * body_squash.y
	)
	var body_lift: float = (breath_sy - 1.0) * 140.0
	var body_pos := Vector2(cx, 720.0 - body_lift)
	body_sprite.position = body_pos

	head_pivot.position = Vector2(cx, 412.0 + head_breath_offset_y)
	head_pivot.rotation_degrees = head_tilt_deg + sin(_time * 2.2) * 1.6
	head_pivot.scale = expression_squash_scale

	# Straight black stickman legs with cute angled feet planted at y=1256px (floor y=0.0m)
	left_leg_line.points = PackedVector2Array([
		Vector2(cx - 54.0, 868.0),
		Vector2(cx - 64.0, 1236.0),
		Vector2(cx - 102.0, 1258.0),
	])
	right_leg_line.points = PackedVector2Array([
		Vector2(cx + 54.0, 868.0),
		Vector2(cx + 64.0, 1236.0),
		Vector2(cx + 102.0, 1258.0),
	])

	# Viewer-left arm (her right arm) with quadratic curve waving cheerfully
	var w_shoulder := Vector2(cx - 104.0, body_pos.y - 76.0)
	var a1: float = deg_to_rad(wave_arm_deg)
	var w_elbow_ref: Vector2 = w_shoulder + Vector2(sin(a1), cos(a1)) * 124.0
	var a2: float = deg_to_rad(wave_arm_deg + wave_elbow_deg)
	var w_hand: Vector2 = w_elbow_ref + Vector2(sin(a2), cos(a2)) * 116.0
	_set_quadratic_curve(wave_arm_line, w_shoulder, w_elbow_ref, w_hand)
	wave_hand_sprite.position = w_hand

	# Viewer-right arm (her left arm) holding up the yellow-bordered VOICEMAIL GREETING phone
	var p_shoulder := Vector2(cx + 104.0, body_pos.y - 68.0)
	var phone_bob: float = sin(_time * 2.4) * 5.0
	var p_hand := Vector2(cx + 266.0, body_pos.y - 6.0 + phone_bob)
	var p_ctrl := Vector2(cx + 186.0, body_pos.y + 38.0 + phone_bob * 0.5)
	_set_quadratic_curve(phone_arm_line, p_shoulder, p_ctrl, p_hand)
	phone_hand_sprite.position = p_hand
	mini_phone_pivot.position = p_hand + Vector2(6.0, -106.0)
	mini_phone_pivot.rotation_degrees = sin(_time * 2.0) * 2.0


func _set_quadratic_curve(line: Line2D, p0: Vector2, p1: Vector2, p2: Vector2) -> void:
	var pts := PackedVector2Array()
	var steps: int = 14
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var omt: float = 1.0 - t
		pts.append((omt * omt) * p0 + (2.0 * omt * t) * p1 + (t * t) * p2)
	line.points = pts


func _animate_mini_bars() -> void:
	var n: int = _mini_bars.size()
	for i in range(n):
		var norm: float = (float(i) / float(n - 1)) * 2.0 - 1.0
		var env: float = clampf(1.0 - norm * norm * 0.65, 0.25, 1.0)
		var wave: float = 0.5 + 0.5 * sin(_time * (12.0 + float(i) * 1.4) + float(i))
		var h: float = maxf(10.0, 56.0 * (0.25 + 0.75 * wave) * env)
		var r: ColorRect = _mini_bars[i]
		r.size.y = h
		r.position.y = 6.0 - h * 0.5
