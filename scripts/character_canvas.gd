extends Node2D
class_name CharacterCanvas
## Modular layered 2D character rig assembled from 2048x2048 SVG-rendered PNG layers
## with smooth curved Line2D arms/legs (antialiased, round joints & caps) and expressive circular hands.
## Zero _draw() calls: all character artwork comes from res://assets/characters/*.png.

const TEX_HEAD := preload("res://assets/characters/oldman_head.png")
const TEX_BODY := preload("res://assets/characters/oldman_body.png")
const TEX_HAND := preload("res://assets/characters/oldman_hand.png")
const TEX_EYES_OPEN := preload("res://assets/characters/eyes_open.png")
const TEX_EYES_HAPPY := preload("res://assets/characters/eyes_happy.png")
const TEX_EYES_SURPRISED := preload("res://assets/characters/eyes_surprised.png")
const TEX_MOUTH_SMILE := preload("res://assets/characters/mouth_smile.png")
const TEX_MOUTH_TALK := preload("res://assets/characters/mouth_talk_open.png")
const TEX_MOUTH_SAD := preload("res://assets/characters/mouth_sad.png")

const INK_COLOR := Color("#1a1618")
const TROUSER_COLOR := Color("#2f333b")
const SHOE_COLOR := Color("#3d2a1f")

# Tweenable rig properties
var expression: String = "normal" # normal, happy, closed_happy, surprised, sad
var is_talking: bool = false
var seated_pose: bool = true
var holding_phone_pose: bool = false
var idle_hands_enabled: bool = true

var left_shoulder_deg: float = -24.0
var left_elbow_deg: float = 46.0
var right_shoulder_deg: float = 44.0
var right_elbow_deg: float = 68.0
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
var _blink_timer: float = 2.1
var _blink_scale_y: float = 1.0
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

	# Natural blinking via smooth vertical scale on EyesSprite
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(2.4, 4.2)
	if _blink_timer < 0.16 and expression != "happy" and expression != "closed_happy":
		var u: float = _blink_timer / 0.16
		_blink_scale_y = maxf(0.10, 1.0 - sin(u * PI) * 0.90)
	else:
		_blink_scale_y = 1.0

	if is_talking:
		_talk_phase += delta * 13.0
	else:
		_talk_phase = 0.0

	_apply_expression_textures()
	_update_pose()


func _apply_expression_textures() -> void:
	if eyes_sprite == null or mouth_sprite == null:
		return

	match expression:
		"happy", "closed_happy":
			eyes_sprite.texture = TEX_EYES_HAPPY
		"surprised":
			eyes_sprite.texture = TEX_EYES_SURPRISED
		_:
			eyes_sprite.texture = TEX_EYES_OPEN

	eyes_sprite.scale = Vector2(0.178, 0.178 * _blink_scale_y)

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
	var breath_y: float = sin(_time * 2.1) * 5.0
	var hand_sway: float = sin(_time * 2.4) * 5.5 if idle_hands_enabled else 0.0
	var hand_sway_l: float = cos(_time * 1.9 + 0.8) * 4.5 if idle_hands_enabled else 0.0

	# Torso & head positions inside 1024x1280 SubViewport
	var body_pos := Vector2(cx, 665.0 + breath_y * 0.6)
	body_sprite.position = body_pos
	body_sprite.rotation_degrees = -1.5 + sin(_time * 1.4) * 0.8

	head_pivot.position = Vector2(cx + head_tilt_deg * 0.7, 342.0 + breath_y * 1.15)
	head_pivot.rotation_degrees = head_tilt_deg + sin(_time * 1.6) * 1.1

	neck_line.points = PackedVector2Array([
		Vector2(cx, body_pos.y - 140.0),
		Vector2(head_pivot.position.x, head_pivot.position.y + 88.0),
	])

	# Smooth curved articulated arms (Line2D with quadratic Bezier sampling)
	var l_shoulder := Vector2(cx - 86.0, body_pos.y - 108.0)
	var l_hand := _set_curved_arm(left_arm_line, l_shoulder, left_shoulder_deg + hand_sway_l, left_elbow_deg + hand_sway_l * 0.7, 132.0, 118.0)
	left_hand_sprite.position = l_hand

	var r_shoulder := Vector2(cx + 86.0, body_pos.y - 108.0)
	var r_hand := _set_curved_arm(right_arm_line, r_shoulder, right_shoulder_deg + hand_sway, right_elbow_deg + hand_sway * 0.6, 134.0, 122.0)
	right_hand_sprite.position = r_hand

	# Articulated legs (seated or standing)
	var hip := Vector2(cx, body_pos.y + 132.0)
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


func _set_curved_arm(line: Line2D, shoulder: Vector2, shoulder_deg: float, elbow_deg: float, upper_len: float, lower_len: float) -> Vector2:
	var a1: float = deg_to_rad(shoulder_deg)
	var elbow: Vector2 = shoulder + Vector2(sin(a1), cos(a1)) * upper_len
	var a2: float = deg_to_rad(shoulder_deg + elbow_deg)
	var hand: Vector2 = elbow + Vector2(sin(a2), cos(a2)) * lower_len

	# Sample smooth quadratic curve from shoulder -> elbow -> hand
	var pts := PackedVector2Array()
	var steps: int = 8
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var q1: Vector2 = shoulder.lerp(elbow, t)
		var q2: Vector2 = elbow.lerp(hand, t)
		pts.append(q1.lerp(q2, t))
	line.points = pts
	return hand
