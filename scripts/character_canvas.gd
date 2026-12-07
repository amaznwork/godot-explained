extends Node2D
class_name CharacterCanvas
## Modular layered 2D Elderly Man rig matching reference video 1:1:
## Oversized warm-cream round head resting directly on plump bean torso (white button shirt,
## big crimson bow tie, brown suspenders, high-waisted grey trousers), curved stickman arms
## with solid black round hands held eagerly up, and black stickman legs.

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

const INK_COLOR := Color("#1e1718")

const BASE_BODY_SCALE := Vector2(0.205, 0.205)
const BASE_HEAD_SCALE := Vector2(0.242, 0.242)

# State driven by CharacterRig
var expression: String = "normal" # normal, happy, closed_happy, surprised, sad
var is_blinking: bool = false
var is_talking: bool = false
var seated_pose: bool = true
var holding_phone_pose: bool = false
var idle_hands_enabled: bool = true

# Organic physics channels driven by CharacterRig
var torso_breath_scale_y: float = 1.0
var head_breath_offset_y: float = 0.0
var expression_squash_scale: Vector2 = Vector2.ONE

# Eager waiting pose matching reference sec_01 (both black hands raised near chest/bow tie)
var left_shoulder_deg: float = 18.0
var left_elbow_deg: float = 132.0
var right_shoulder_deg: float = 44.0
var right_elbow_deg: float = 118.0
var head_tilt_deg: float = 3.5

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
	_configure_line(left_arm_line, 26.0, INK_COLOR)
	_configure_line(right_arm_line, 26.0, INK_COLOR)
	_configure_line(neck_line, 20.0, INK_COLOR)
	_configure_line(back_leg_outline, 28.0, INK_COLOR)
	_configure_line(back_leg_fill, 10.0, INK_COLOR)
	_configure_line(front_leg_outline, 28.0, INK_COLOR)
	_configure_line(front_leg_fill, 10.0, INK_COLOR)
	_configure_line(back_shoe_line, 26.0, INK_COLOR)
	_configure_line(front_shoe_line, 26.0, INK_COLOR)

	neck_line.visible = false # Head sits directly atop plump bean collar (zero gap)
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

	# Canvas 1024x1280: bottom y=1280 sits at floor y=0.0m, chair seat ~ y=897px
	var cx: float = 472.0
	var hand_bob_r: float = sin(_time * 2.6) * 6.0 if idle_hands_enabled else 0.0
	var hand_bob_l: float = cos(_time * 2.3 + 0.6) * 5.0 if idle_hands_enabled else 0.0

	# 1. Plump Bean Torso seated right on the chair cushion (y=897px bottom of bean)
	var body_squash := Vector2.ONE.lerp(expression_squash_scale, 0.35)
	var breath_sy: float = torso_breath_scale_y
	var breath_sx: float = 1.0 - (breath_sy - 1.0) * 0.35
	body_sprite.scale = Vector2(
		BASE_BODY_SCALE.x * breath_sx * body_squash.x,
		BASE_BODY_SCALE.y * breath_sy * body_squash.y
	)
	var body_lift: float = (breath_sy - 1.0) * 145.0
	var body_pos := Vector2(cx, 738.0 - body_lift)
	body_sprite.position = body_pos
	body_sprite.rotation_degrees = 2.0 + sin(_time * 1.5) * 0.6

	# 2. Oversized Round Head Resting Directly on Top of the Bean Collar
	head_pivot.position = Vector2(cx + 8.0 + head_tilt_deg * 0.5, 424.0 + head_breath_offset_y)
	head_pivot.rotation_degrees = head_tilt_deg + sin(_time * 1.6) * 1.0
	head_pivot.scale = expression_squash_scale

	# 3. Dynamic Quadratic-Bezier Stickman Arms with Solid Black Round Hands (exact sec_01 pose!)
	# Far/Right arm (peeking out on viewer's right side of torso, raised eagerly toward phone)
	var far_shoulder := Vector2(body_pos.x + 86.0, body_pos.y - 78.0)
	var far_hand := _compute_hand_position(far_shoulder, right_shoulder_deg + hand_bob_r, right_elbow_deg + hand_bob_r * 0.5, 108.0, 96.0)
	var far_tangent := _update_quadratic_arm(left_arm_line, far_shoulder, far_hand, 1.0, 204.0)
	left_hand_sprite.position = far_hand
	left_hand_sprite.rotation = far_tangent.angle()

	# Near/Left arm (curving cleanly in front of his bow tie / chest with solid black round hand)
	var near_shoulder := Vector2(body_pos.x - 92.0, body_pos.y - 74.0)
	var near_hand := _compute_hand_position(near_shoulder, left_shoulder_deg + hand_bob_l, left_elbow_deg + hand_bob_l * 0.5, 114.0, 108.0)
	var near_tangent := _update_quadratic_arm(right_arm_line, near_shoulder, near_hand, 1.0, 222.0)
	right_hand_sprite.position = near_hand
	right_hand_sprite.rotation = near_tangent.angle()

	# 4. Stickman Legs Reaching Forward from Seated Grey-Trouser Bottom Down Toward Floor
	var hip := Vector2(cx + 12.0, 886.0)
	if seated_pose:
		var back_hip := hip + Vector2(36.0, -4.0)
		var back_knee := back_hip + Vector2(150.0, 24.0)
		var back_ankle := Vector2(back_knee.x + 12.0, 1252.0)
		var l_pts := PackedVector2Array([back_hip, back_knee, back_ankle])

		var front_hip := hip + Vector2(-4.0, 6.0)
		var front_knee := front_hip + Vector2(142.0, 32.0)
		var front_ankle := Vector2(front_knee.x + 10.0, 1256.0)
		var r_pts := PackedVector2Array([front_hip, front_knee, front_ankle])

		back_leg_outline.points = l_pts
		back_leg_fill.points = l_pts
		front_leg_outline.points = r_pts
		front_leg_fill.points = r_pts

		back_shoe_line.points = PackedVector2Array([back_ankle, back_ankle + Vector2(44.0, 2.0)])
		front_shoe_line.points = PackedVector2Array([front_ankle, front_ankle + Vector2(46.0, 2.0)])
	else:
		var l_pts := PackedVector2Array([hip + Vector2(-28.0, 0.0), Vector2(hip.x - 28.0, 1254.0)])
		var r_pts := PackedVector2Array([hip + Vector2(28.0, 0.0), Vector2(hip.x + 28.0, 1254.0)])
		back_leg_outline.points = l_pts
		back_leg_fill.points = l_pts
		front_leg_outline.points = r_pts
		front_leg_fill.points = r_pts
		back_shoe_line.points = PackedVector2Array([l_pts[1], l_pts[1] + Vector2(40.0, 4.0)])
		front_shoe_line.points = PackedVector2Array([r_pts[1], r_pts[1] + Vector2(40.0, 4.0)])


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
	if perp.y < 0.15:
		perp = Vector2(perp.x * 0.45, 0.90).normalized()

	var bend_slack: float = clampf(max_reach - dist, 0.0, max_reach)
	var arch_strength: float = clampf(48.0 + bend_slack * 0.65, 42.0, 138.0)
	var ctrl_elbow: Vector2 = mid + perp * arch_strength + Vector2(0.0, 26.0)

	var pts := PackedVector2Array()
	var steps: int = 16
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var omt: float = 1.0 - t
		var p: Vector2 = (omt * omt) * shoulder + (2.0 * omt * t) * ctrl_elbow + (t * t) * hand
		pts.append(p)
	line.points = pts

	return (hand - ctrl_elbow).normalized()
