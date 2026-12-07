extends Node2D
class_name CharacterCanvas
## Modular layered 2D character rig in 3/4 view facing right (toward the phone),
## assembled from 2048x2048 SVG-rendered PNG layers with dynamic quadratic-Bezier Line2D arms,
## floor-grounded seated legs with rounded black shoes, idle breathing, blinking, and Squash & Stretch.

const TEX_HEAD := preload("res://assets/characters/oldman_head.png")
const TEX_BODY := preload("res://assets/characters/oldman_body.png")
const TEX_HAND := preload("res://assets/characters/oldman_hand.png")
const TEX_EYES_OPEN := preload("res://assets/characters/eyes_open.png")
const TEX_EYES_HAPPY := preload("res://assets/characters/eyes_happy.png")
const TEX_EYES_CLOSED := preload("res://assets/characters/eyes_closed.png")
const TEX_EYES_SURPRISED := preload("res://assets/characters/eyes_surprised.png")
const TEX_MOUTH_SMILE := preload("res://assets/characters/mouth_smile.png")
const TEX_MOUTH_TALK := preload("res://assets/characters/mouth_talk_open.png")
const TEX_MOUTH_SAD := preload("res://assets/characters/mouth_sad.png")

const INK_COLOR := Color("#1a1618")
const TROUSER_COLOR := Color("#23262d")
const SHOE_COLOR := Color("#151316")

# Proportionally larger head & soft oval/teardrop torso
const BASE_BODY_SCALE := Vector2(0.186, 0.186)
const BASE_HEAD_SCALE := Vector2(0.206, 0.206)

# State driven by CharacterRig
var expression: String = "normal" # normal, happy, closed_happy, surprised, sad
var is_blinking: bool = false
var is_talking: bool = false
var seated_pose: bool = true
var holding_phone_pose: bool = false
var idle_hands_enabled: bool = true

# Organic physics channels driven by CharacterRig
var torso_breath_scale_y: float = 1.0 # Smoothly 1.0 -> 1.025
var head_breath_offset_y: float = 0.0 # Out-of-phase 0..2px drop
var expression_squash_scale: Vector2 = Vector2.ONE # Tweened Squash & Stretch

# Tweenable 3/4 arm & head pose properties
var left_shoulder_deg: float = 16.0
var left_elbow_deg: float = 44.0
var right_shoulder_deg: float = 68.0
var right_elbow_deg: float = 64.0
var head_tilt_deg: float = 5.5

# Scene child nodes
@onready var left_arm_line: Line2D = $LeftArmLine
@onready var left_hand_sprite: Sprite2D = $LeftHandSprite
@onready var back_leg_outline: Line2D = $BackLegOutline
@onready var back_leg_fill: Line2D = $BackLegFill
@onready var front_leg_outline: Line2D = $FrontLegOutline
@onready var front_leg_fill: Line2D = $FrontLegFill
@onready var back_shoe_line: Line2D = $BackShoeLine
@onready var front_shoe_line: Line2D = $FrontShoeLine
@onready var neck_line: Line2D = $NeckLine
@onready var body_sprite: Sprite2D = $BodySprite
@onready var head_pivot: Node2D = $HeadPivot
@onready var head_sprite: Sprite2D = $HeadPivot/HeadSprite
@onready var eyes_sprite: Sprite2D = $HeadPivot/EyesSprite
@onready var mouth_sprite: Sprite2D = $HeadPivot/MouthSprite
@onready var right_arm_line: Line2D = $RightArmLine
@onready var right_hand_sprite: Sprite2D = $RightHandSprite

var _time: float = 0.0
var _talk_phase: float = 0.0


func _ready() -> void:
	_configure_line(left_arm_line, 19.0, INK_COLOR)
	_configure_line(right_arm_line, 19.0, INK_COLOR)
	_configure_line(neck_line, 22.0, INK_COLOR)
	_configure_line(back_leg_outline, 32.0, INK_COLOR)
	_configure_line(back_leg_fill, 18.0, TROUSER_COLOR)
	_configure_line(front_leg_outline, 32.0, INK_COLOR)
	_configure_line(front_leg_fill, 18.0, TROUSER_COLOR)
	_configure_line(back_shoe_line, 34.0, SHOE_COLOR)
	_configure_line(front_shoe_line, 34.0, SHOE_COLOR)

	head_sprite.texture = TEX_HEAD
	body_sprite.texture = TEX_BODY
	left_hand_sprite.texture = TEX_HAND
	right_hand_sprite.texture = TEX_HAND

	_apply_expression_textures()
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
		_talk_phase += delta * 13.0
	else:
		_talk_phase = 0.0

	_apply_expression_textures()
	_update_pose()


func _apply_expression_textures() -> void:
	if eyes_sprite == null or mouth_sprite == null:
		return

	if is_blinking and expression != "happy" and expression != "closed_happy":
		eyes_sprite.texture = TEX_EYES_CLOSED
	else:
		match expression:
			"happy", "closed_happy":
				eyes_sprite.texture = TEX_EYES_HAPPY
			"surprised":
				eyes_sprite.texture = TEX_EYES_SURPRISED
			_:
				eyes_sprite.texture = TEX_EYES_OPEN

	eyes_sprite.scale = BASE_HEAD_SCALE
	head_sprite.scale = BASE_HEAD_SCALE
	mouth_sprite.scale = BASE_HEAD_SCALE

	if is_talking and sin(_talk_phase) > -0.15:
		mouth_sprite.texture = TEX_MOUTH_TALK
	elif expression == "sad":
		mouth_sprite.texture = TEX_MOUTH_SAD
	else:
		mouth_sprite.texture = TEX_MOUTH_SMILE


func _update_pose() -> void:
	if body_sprite == null or head_pivot == null:
		return

	# Canvas is 1024x1280; bottom (y=1280) aligns with floor y=0.0m, chair seat ~ y=897px
	var cx: float = 438.0
	var hand_sway_r: float = sin(_time * 2.1) * 4.5 if idle_hands_enabled else 0.0
	var hand_sway_l: float = cos(_time * 1.8 + 0.8) * 3.5 if idle_hands_enabled else 0.0

	# 1. Idle Breathing + Subtle Companion Squash on Teardrop 3/4 Torso
	var body_squash := Vector2.ONE.lerp(expression_squash_scale, 0.35)
	var breath_sy: float = torso_breath_scale_y
	var breath_sx: float = 1.0 - (breath_sy - 1.0) * 0.35
	body_sprite.scale = Vector2(
		BASE_BODY_SCALE.x * breath_sx * body_squash.x,
		BASE_BODY_SCALE.y * breath_sy * body_squash.y
	)
	var body_lift: float = (breath_sy - 1.0) * 150.0
	var body_pos := Vector2(cx + 8.0, 748.0 - body_lift)
	body_sprite.position = body_pos
	body_sprite.rotation_degrees = 4.5 + sin(_time * 1.4) * 0.6

	# 2. Proportionally Larger 3/4 Head Tilted Naturally Forward-Right + 2px Out-of-Phase Breath Dip
	head_pivot.position = Vector2(cx + 22.0 + head_tilt_deg * 0.6, 444.0 + head_breath_offset_y)
	head_pivot.rotation_degrees = head_tilt_deg + sin(_time * 1.5) * 0.9
	head_pivot.scale = expression_squash_scale

	neck_line.points = PackedVector2Array([
		Vector2(body_pos.x + 8.0, body_pos.y - 124.0),
		Vector2(head_pivot.position.x - 4.0, head_pivot.position.y + 114.0),
	])

	# 3. Dynamic Quadratic-Bezier Arms in 3/4 Perspective (far/left arm behind torso, near/right arm in front)
	var far_shoulder := Vector2(body_pos.x + 62.0, body_pos.y - 78.0)
	var far_hand := _compute_hand_position(far_shoulder, left_shoulder_deg + hand_sway_l, left_elbow_deg + hand_sway_l * 0.6, 118.0, 108.0)
	var far_tangent := _update_quadratic_arm(left_arm_line, far_shoulder, far_hand, 1.0, 226.0)
	left_hand_sprite.position = far_hand
	left_hand_sprite.rotation = far_tangent.angle()

	var near_shoulder := Vector2(body_pos.x - 32.0, body_pos.y - 68.0)
	var near_hand := _compute_hand_position(near_shoulder, right_shoulder_deg + hand_sway_r, right_elbow_deg + hand_sway_r * 0.6, 134.0, 128.0)
	var near_tangent := _update_quadratic_arm(right_arm_line, near_shoulder, near_hand, 1.0, 262.0)
	right_hand_sprite.position = near_hand
	right_hand_sprite.rotation = near_tangent.angle()

	# 4. Floor-Grounded 3/4 Seated Legs with Rounded Black Shoes Reaching Floor (y=1261px -> y=0.00m)
	var hip := Vector2(cx + 12.0, 886.0)
	if seated_pose:
		# Far (right-side) seated leg reaching all the way to the floor in front of the chair
		var back_hip := hip + Vector2(28.0, -4.0)
		var back_knee := back_hip + Vector2(154.0, 12.0)
		var back_ankle := Vector2(back_knee.x + 26.0, 1258.0)
		var l_pts := PackedVector2Array([back_hip, back_knee, back_ankle])

		# Near (left-side) seated leg reaching all the way to the floor
		var front_hip := hip + Vector2(-12.0, 6.0)
		var front_knee := front_hip + Vector2(142.0, 18.0)
		var front_ankle := Vector2(front_knee.x + 18.0, 1261.0)
		var r_pts := PackedVector2Array([front_hip, front_knee, front_ankle])

		back_leg_outline.points = l_pts
		back_leg_fill.points = l_pts
		front_leg_outline.points = r_pts
		front_leg_fill.points = r_pts

		# Rounded black shoes planted solidly on the floor
		back_shoe_line.points = PackedVector2Array([
			back_ankle + Vector2(-4.0, 0.0),
			back_ankle + Vector2(54.0, 0.0),
		])
		front_shoe_line.points = PackedVector2Array([
			front_ankle + Vector2(-4.0, 0.0),
			front_ankle + Vector2(56.0, 0.0),
		])
	else:
		var l_pts := PackedVector2Array([
			hip + Vector2(-26.0, 0.0),
			hip + Vector2(-18.0, 188.0),
			Vector2(hip.x - 14.0, 1258.0),
		])
		var r_pts := PackedVector2Array([
			hip + Vector2(28.0, 0.0),
			hip + Vector2(36.0, 188.0),
			Vector2(hip.x + 42.0, 1261.0),
		])
		back_leg_outline.points = l_pts
		back_leg_fill.points = l_pts
		front_leg_outline.points = r_pts
		front_leg_fill.points = r_pts

		back_shoe_line.points = PackedVector2Array([l_pts[2], l_pts[2] + Vector2(50.0, 0.0)])
		front_shoe_line.points = PackedVector2Array([r_pts[2], r_pts[2] + Vector2(50.0, 0.0)])


func _compute_hand_position(shoulder: Vector2, shoulder_deg: float, elbow_deg: float, upper_len: float, lower_len: float) -> Vector2:
	var a1: float = deg_to_rad(shoulder_deg)
	var elbow_ref: Vector2 = shoulder + Vector2(sin(a1), cos(a1)) * upper_len
	var a2: float = deg_to_rad(shoulder_deg + elbow_deg)
	return elbow_ref + Vector2(sin(a2), cos(a2)) * lower_len


func _update_quadratic_arm(line: Line2D, shoulder: Vector2, hand: Vector2, side_sign: float, max_reach: float) -> Vector2:
	var chord: Vector2 = hand - shoulder
	var dist: float = maxf(chord.length(), 1.0)
	var dir: Vector2 = chord / dist
	var mid: Vector2 = (shoulder + hand) * 0.5

	var perp := Vector2(-dir.y * side_sign, dir.x * side_sign)
	if perp.y < -0.2:
		perp = Vector2(perp.x, absf(perp.y) * 0.65).normalized()

	var bend_slack: float = clampf(max_reach - dist, 0.0, max_reach)
	var arch_strength: float = clampf(40.0 + bend_slack * 0.72, 34.0, 140.0)
	var gravity_droop := Vector2(0.0, clampf(22.0 + bend_slack * 0.18, 16.0, 52.0))
	var ctrl_elbow: Vector2 = mid + perp * arch_strength + gravity_droop

	var pts := PackedVector2Array()
	var steps: int = 16
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var omt: float = 1.0 - t
		var p: Vector2 = (omt * omt) * shoulder + (2.0 * omt * t) * ctrl_elbow + (t * t) * hand
		pts.append(p)
	line.points = pts

	return (hand - ctrl_elbow).normalized()
