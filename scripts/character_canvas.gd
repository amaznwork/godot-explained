extends Node2D
class_name CharacterCanvas
## Modular layered 2D character rig assembled from 2048x2048 SVG-rendered PNG layers
## with dynamic quadratic-Bezier Line2D arms (tangentially rotated hands), legs,
## idle breathing, automatic blink switching, and elastic Squash & Stretch.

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
const TROUSER_COLOR := Color("#2f333b")
const SHOE_COLOR := Color("#3d2a1f")

const BASE_BODY_SCALE := Vector2(0.215, 0.215)
const BASE_HEAD_SCALE := Vector2(0.178, 0.178)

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

# Tweenable arm/head pose properties
var left_shoulder_deg: float = -22.0
var left_elbow_deg: float = 48.0
var right_shoulder_deg: float = 70.0
var right_elbow_deg: float = 70.0
var head_tilt_deg: float = 2.0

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
	_configure_line(left_arm_line, 20.0, INK_COLOR)
	_configure_line(right_arm_line, 20.0, INK_COLOR)
	_configure_line(neck_line, 22.0, INK_COLOR)
	_configure_line(back_leg_outline, 32.0, INK_COLOR)
	_configure_line(back_leg_fill, 18.0, TROUSER_COLOR)
	_configure_line(front_leg_outline, 32.0, INK_COLOR)
	_configure_line(front_leg_fill, 18.0, TROUSER_COLOR)
	_configure_line(back_shoe_line, 30.0, SHOE_COLOR)
	_configure_line(front_shoe_line, 30.0, SHOE_COLOR)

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

	if is_talking and sin(_talk_phase) > -0.15:
		mouth_sprite.texture = TEX_MOUTH_TALK
	elif expression == "sad":
		mouth_sprite.texture = TEX_MOUTH_SAD
	else:
		mouth_sprite.texture = TEX_MOUTH_SMILE


func _update_pose() -> void:
	if body_sprite == null or head_pivot == null:
		return

	var cx: float = 490.0
	var hand_sway_r: float = sin(_time * 2.2) * 5.0 if idle_hands_enabled else 0.0
	var hand_sway_l: float = cos(_time * 1.8 + 0.8) * 4.0 if idle_hands_enabled else 0.0

	# 1. Idle Breathing + Subtle Companion Squash on Torso (anchored near bottom hip)
	var body_squash := Vector2.ONE.lerp(expression_squash_scale, 0.35)
	var breath_sy: float = torso_breath_scale_y
	var breath_sx: float = 1.0 - (breath_sy - 1.0) * 0.35 # Volume preservation
	body_sprite.scale = Vector2(
		BASE_BODY_SCALE.x * breath_sx * body_squash.x,
		BASE_BODY_SCALE.y * breath_sy * body_squash.y
	)
	var body_lift: float = (breath_sy - 1.0) * 165.0
	var body_pos := Vector2(cx, 665.0 - body_lift)
	body_sprite.position = body_pos
	body_sprite.rotation_degrees = -1.5 + sin(_time * 1.4) * 0.7

	# 2. Out-of-phase 2px Head Breathing Offset + Elastic Squash & Stretch
	head_pivot.position = Vector2(cx + head_tilt_deg * 0.7, 342.0 + head_breath_offset_y)
	head_pivot.rotation_degrees = head_tilt_deg + sin(_time * 1.6) * 1.0
	head_pivot.scale = expression_squash_scale

	neck_line.points = PackedVector2Array([
		Vector2(cx, body_pos.y - 138.0),
		Vector2(head_pivot.position.x, head_pivot.position.y + 86.0),
	])

	# 3. Dynamic Quadratic-Bezier Arms with Arching Elbow Control Point & Tangent Hand Rotation
	var l_shoulder := Vector2(cx - 84.0, body_pos.y - 104.0)
	var l_hand_pos := _compute_hand_position(l_shoulder, left_shoulder_deg + hand_sway_l, left_elbow_deg + hand_sway_l * 0.7, 126.0, 112.0)
	var l_result := _update_quadratic_arm(left_arm_line, l_shoulder, l_hand_pos, -1.0, 238.0)
	left_hand_sprite.position = l_hand_pos
	left_hand_sprite.rotation = l_result.angle()

	var r_shoulder := Vector2(cx + 84.0, body_pos.y - 104.0)
	var r_hand_pos := _compute_hand_position(r_shoulder, right_shoulder_deg + hand_sway_r, right_elbow_deg + hand_sway_r * 0.6, 126.0, 118.0)
	var r_result := _update_quadratic_arm(right_arm_line, r_shoulder, r_hand_pos, 1.0, 244.0)
	right_hand_sprite.position = r_hand_pos
	right_hand_sprite.rotation = r_result.angle()

	# 4. Articulated Legs (seated or standing)
	var hip := Vector2(cx, 797.0)
	if seated_pose:
		var l_pts := PackedVector2Array([
			hip + Vector2(-24.0, -8.0),
			hip + Vector2(118.0, 4.0),
			hip + Vector2(134.0, 212.0),
		])
		var r_pts := PackedVector2Array([
			hip + Vector2(22.0, 0.0),
			hip + Vector2(132.0, 12.0),
			hip + Vector2(150.0, 216.0),
		])
		back_leg_outline.points = l_pts
		back_leg_fill.points = l_pts
		front_leg_outline.points = r_pts
		front_leg_fill.points = r_pts

		back_shoe_line.points = PackedVector2Array([l_pts[2] + Vector2(-6.0, 6.0), l_pts[2] + Vector2(44.0, 10.0)])
		front_shoe_line.points = PackedVector2Array([r_pts[2] + Vector2(-6.0, 6.0), r_pts[2] + Vector2(46.0, 10.0)])
	else:
		var l_pts := PackedVector2Array([
			hip + Vector2(-38.0, 0.0),
			hip + Vector2(-46.0, 140.0),
			hip + Vector2(-50.0, 280.0),
		])
		var r_pts := PackedVector2Array([
			hip + Vector2(38.0, 0.0),
			hip + Vector2(46.0, 140.0),
			hip + Vector2(50.0, 280.0),
		])
		back_leg_outline.points = l_pts
		back_leg_fill.points = l_pts
		front_leg_outline.points = r_pts
		front_leg_fill.points = r_pts

		back_shoe_line.points = PackedVector2Array([l_pts[2], l_pts[2] + Vector2(42.0, 4.0)])
		front_shoe_line.points = PackedVector2Array([r_pts[2], r_pts[2] + Vector2(42.0, 4.0)])


func _compute_hand_position(shoulder: Vector2, shoulder_deg: float, elbow_deg: float, upper_len: float, lower_len: float) -> Vector2:
	var a1: float = deg_to_rad(shoulder_deg)
	var elbow_ref: Vector2 = shoulder + Vector2(sin(a1), cos(a1)) * upper_len
	var a2: float = deg_to_rad(shoulder_deg + elbow_deg)
	return elbow_ref + Vector2(sin(a2), cos(a2)) * lower_len


func _update_quadratic_arm(line: Line2D, shoulder: Vector2, hand: Vector2, side_sign: float, max_reach: float) -> Vector2:
	## Computes a dynamic arching elbow control point based on hand position relative to shoulder,
	## samples a 16-segment quadratic Bezier curve into Line2D, and returns the exact end tangent.
	var chord: Vector2 = hand - shoulder
	var dist: float = maxf(chord.length(), 1.0)
	var dir: Vector2 = chord / dist
	var mid: Vector2 = (shoulder + hand) * 0.5

	# Outward perpendicular vector bowing naturally toward the anatomical elbow side
	var perp := Vector2(-dir.y * side_sign, dir.x * side_sign)
	# Ensure elbow tends to bow gracefully downward/outward rather than inverting upward
	if perp.y < -0.25:
		perp = Vector2(perp.x, absf(perp.y) * 0.65).normalized()

	var bend_slack: float = clampf(max_reach - dist, 0.0, max_reach)
	var arch_strength: float = clampf(38.0 + bend_slack * 0.72, 34.0, 145.0)
	var gravity_droop := Vector2(0.0, clampf(18.0 + bend_slack * 0.16, 12.0, 48.0))
	var ctrl_elbow: Vector2 = mid + perp * arch_strength + gravity_droop

	var pts := PackedVector2Array()
	var steps: int = 16
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var omt: float = 1.0 - t
		var p: Vector2 = (omt * omt) * shoulder + (2.0 * omt * t) * ctrl_elbow + (t * t) * hand
		pts.append(p)
	line.points = pts

	# Analytical Bezier derivative at t = 1.0 is proportional to (hand - ctrl_elbow)
	var end_tangent: Vector2 = (hand - ctrl_elbow).normalized()
	return end_tangent
