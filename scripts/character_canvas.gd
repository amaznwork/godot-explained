extends Control
class_name CharacterCanvas
## Procedural 2D articulated elderly man character drawn via _draw() in high resolution.
## Style: minimalist white round head, clean black outlines, expressive face, vest/suspenders/bow tie,
## and stickman-style articulated arms and legs controllable via Tweens.

const OUTLINE_COLOR := Color(0.08, 0.08, 0.10, 1.0)
const WHITE_SKIN := Color(1.0, 1.0, 1.0, 1.0)
const HAIR_GREY := Color(0.64, 0.67, 0.71, 1.0)
const EYEBROW_WHITE := Color(0.95, 0.95, 0.96, 1.0)
const SHIRT_WHITE := Color(0.98, 0.97, 0.94, 1.0)
const VEST_GREY := Color(0.45, 0.48, 0.52, 1.0)
const SUSPENDER_COLOR := Color(0.32, 0.25, 0.21, 1.0)
const BOWTIE_RED := Color(0.80, 0.19, 0.19, 1.0)
const TROUSER_DARK := Color(0.24, 0.26, 0.30, 1.0)
const SHOE_BROWN := Color(0.26, 0.18, 0.13, 1.0)

# Animated rig properties (tweenable directly from CharacterRig)
var expression: String = "normal" # normal, happy, closed_happy, surprised, sad
var is_talking: bool = false
var seated_pose: bool = true
var holding_phone_pose: bool = false
var idle_hands_enabled: bool = true
var look_offset: Vector2 = Vector2(10.0, 4.0) # Subtle gaze direction toward table/phone

# Joint angles in degrees (0 deg = straight down; positive = counter-clockwise / forward-right)
var left_shoulder_deg: float = -22.0
var left_elbow_deg: float = 48.0
var right_shoulder_deg: float = 34.0
var right_elbow_deg: float = 42.0
var head_tilt_deg: float = 2.5

# Internal animation state
var _time: float = 0.0
var _blink_timer: float = 2.1
var _blink_amount: float = 0.0
var _talk_open: float = 0.0


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta

	# Natural periodic blinking
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(2.4, 4.2)
	if _blink_timer < 0.16:
		var t: float = _blink_timer / 0.16
		_blink_amount = sin(t * PI)
	else:
		_blink_amount = 0.0

	# Smooth procedural mouth animation when talking
	if is_talking:
		var target_open: float = clampf(
			0.35 + 0.65 * absf(sin(_time * 13.5)) * (0.6 + 0.4 * sin(_time * 5.2)),
			0.05,
			1.0
		)
		_talk_open = lerpf(_talk_open, target_open, clampf(delta * 18.0, 0.0, 1.0))
	else:
		_talk_open = lerpf(_talk_open, 0.0, clampf(delta * 14.0, 0.0, 1.0))

	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var cx: float = w * 0.48
	var stroke: float = 7.5
	var limb_w: float = 13.0

	# Gentle breathing motion
	var breath_y: float = sin(_time * 2.1) * 4.5
	var hand_sway: float = sin(_time * 2.4) * 5.5 if idle_hands_enabled else 0.0
	var hand_sway_l: float = cos(_time * 1.9 + 0.8) * 4.5 if idle_hands_enabled else 0.0

	var hip_pos := Vector2(cx, h * 0.63 + breath_y * 0.3)
	var shoulder_y: float = h * 0.40 + breath_y
	var neck_pos := Vector2(cx, h * 0.365 + breath_y)
	var head_center := Vector2(cx + head_tilt_deg * 0.8, h * 0.225 + breath_y * 1.15)
	var head_r: float = w * 0.165

	# 1. Back / Left Arm (behind torso)
	var l_shoulder := Vector2(cx - w * 0.105, shoulder_y + 10.0)
	_draw_articulated_arm(
		l_shoulder,
		left_shoulder_deg + hand_sway_l,
		left_elbow_deg + hand_sway_l * 0.8,
		118.0,
		106.0,
		limb_w,
		stroke,
		false
	)

	# 2. Articulated Legs (seated or standing)
	_draw_legs(hip_pos, limb_w, stroke)

	# 3. Torso (white shirt, grey vest, suspenders, red bow tie)
	_draw_torso(cx, shoulder_y, hip_pos.y, w, stroke)

	# 4. Neck (clean seamless connection between head and shirt collar)
	draw_line(Vector2(cx, shoulder_y + 16.0), Vector2(head_center.x, head_center.y + head_r * 0.78), OUTLINE_COLOR, 16.0, true)

	# 5. Head, side grey hair, white eyebrows, expressive eyes & mouth
	_draw_head(head_center, head_r, stroke)

	# 6. Front / Right Arm (in front of torso)
	var r_shoulder := Vector2(cx + w * 0.105, shoulder_y + 10.0)
	_draw_articulated_arm(
		r_shoulder,
		right_shoulder_deg + hand_sway,
		right_elbow_deg + hand_sway * 0.6,
		118.0,
		108.0,
		limb_w,
		stroke,
		holding_phone_pose
	)


func _draw_legs(hip: Vector2, limb_w: float, stroke: float) -> void:
	if seated_pose:
		# Seated legs facing slightly right toward the table
		var l_hip := hip + Vector2(-18.0, -4.0)
		var l_knee := l_hip + Vector2(114.0, 4.0)
		var l_ankle := l_knee + Vector2(12.0, 178.0)

		var r_hip := hip + Vector2(22.0, 0.0)
		var r_knee := r_hip + Vector2(124.0, 10.0)
		var r_ankle := r_knee + Vector2(16.0, 174.0)

		# Back leg
		_draw_leg_segment(l_hip, l_knee, l_ankle, limb_w, stroke)
		# Front leg
		_draw_leg_segment(r_hip, r_knee, r_ankle, limb_w, stroke)
	else:
		var l_hip := hip + Vector2(-34.0, 10.0)
		var l_knee := l_hip + Vector2(-10.0, 125.0)
		var l_ankle := l_knee + Vector2(-6.0, 130.0)

		var r_hip := hip + Vector2(34.0, 10.0)
		var r_knee := r_hip + Vector2(10.0, 125.0)
		var r_ankle := r_knee + Vector2(6.0, 130.0)

		_draw_leg_segment(l_hip, l_knee, l_ankle, limb_w, stroke)
		_draw_leg_segment(r_hip, r_knee, r_ankle, limb_w, stroke)


func _draw_leg_segment(hip: Vector2, knee: Vector2, ankle: Vector2, limb_w: float, stroke: float) -> void:
	draw_line(hip, knee, OUTLINE_COLOR, limb_w + 5.0, true)
	draw_line(hip, knee, TROUSER_DARK, limb_w - 2.0, true)
	draw_circle(knee, (limb_w + 4.0) * 0.5, OUTLINE_COLOR)
	draw_line(knee, ankle, OUTLINE_COLOR, limb_w + 4.0, true)
	draw_line(knee, ankle, TROUSER_DARK, limb_w - 3.0, true)

	# Rounded shoe at ankle
	var shoe_pts := PackedVector2Array([
		ankle + Vector2(-14.0, -6.0),
		ankle + Vector2(38.0, 2.0),
		ankle + Vector2(42.0, 18.0),
		ankle + Vector2(-16.0, 18.0),
	])
	draw_colored_polygon(shoe_pts, SHOE_BROWN)
	draw_polyline(shoe_pts, OUTLINE_COLOR, stroke * 0.8, true)
	draw_line(shoe_pts[3], shoe_pts[0], OUTLINE_COLOR, stroke * 0.8, true)


func _draw_torso(cx: float, top_y: float, bot_y: float, w: float, stroke: float) -> void:
	var half_top: float = w * 0.125
	var half_bot: float = w * 0.145
	var body_pts := PackedVector2Array([
		Vector2(cx - half_top, top_y),
		Vector2(cx + half_top, top_y),
		Vector2(cx + half_bot, bot_y),
		Vector2(cx - half_bot, bot_y),
	])

	# Base white shirt
	draw_colored_polygon(body_pts, SHIRT_WHITE)

	# Grey vest (with V-neck opening at top)
	var vest_v_y: float = lerpf(top_y, bot_y, 0.36)
	var vest_pts := PackedVector2Array([
		Vector2(cx - half_top, top_y + 4.0),
		Vector2(cx - half_top * 0.38, top_y + 4.0),
		Vector2(cx, vest_v_y),
		Vector2(cx + half_top * 0.38, top_y + 4.0),
		Vector2(cx + half_top, top_y + 4.0),
		Vector2(cx + half_bot, bot_y),
		Vector2(cx - half_bot, bot_y),
	])
	draw_colored_polygon(vest_pts, VEST_GREY)
	draw_polyline(vest_pts, OUTLINE_COLOR, stroke * 0.75, true)

	# Suspenders (tirantes) with brass clips
	var susp_w: float = 14.0
	var lx_top: float = cx - half_top * 0.62
	var lx_bot: float = cx - half_bot * 0.56
	var rx_top: float = cx + half_top * 0.62
	var rx_bot: float = cx + half_bot * 0.56

	draw_line(Vector2(lx_top, top_y + 2.0), Vector2(lx_bot, bot_y - 4.0), OUTLINE_COLOR, susp_w + 6.0, true)
	draw_line(Vector2(lx_top, top_y + 2.0), Vector2(lx_bot, bot_y - 4.0), SUSPENDER_COLOR, susp_w, true)
	draw_line(Vector2(rx_top, top_y + 2.0), Vector2(rx_bot, bot_y - 4.0), OUTLINE_COLOR, susp_w + 6.0, true)
	draw_line(Vector2(rx_top, top_y + 2.0), Vector2(rx_bot, bot_y - 4.0), SUSPENDER_COLOR, susp_w, true)

	# Brass suspender clips
	var brass := Color(0.86, 0.72, 0.30, 1.0)
	draw_rect(Rect2(lx_bot - 9.0, bot_y - 26.0, 18.0, 16.0), brass)
	draw_rect(Rect2(lx_bot - 9.0, bot_y - 26.0, 18.0, 16.0), OUTLINE_COLOR, false, 3.5)
	draw_rect(Rect2(rx_bot - 9.0, bot_y - 26.0, 18.0, 16.0), brass)
	draw_rect(Rect2(rx_bot - 9.0, bot_y - 26.0, 18.0, 16.0), OUTLINE_COLOR, false, 3.5)

	# Vest center seam & buttons
	draw_line(Vector2(cx, vest_v_y), Vector2(cx, bot_y), OUTLINE_COLOR, 4.5, true)
	for i in range(3):
		var by: float = lerpf(vest_v_y + 24.0, bot_y - 24.0, float(i) / 2.0)
		draw_circle(Vector2(cx, by), 6.5, OUTLINE_COLOR)

	# Outer crisp torso outline
	draw_polyline(body_pts, OUTLINE_COLOR, stroke, true)
	draw_line(body_pts[3], body_pts[0], OUTLINE_COLOR, stroke, true)

	# Shirt collar triangles
	var l_collar := PackedVector2Array([
		Vector2(cx - 34.0, top_y - 2.0),
		Vector2(cx, top_y + 18.0),
		Vector2(cx - 26.0, top_y + 30.0),
	])
	var r_collar := PackedVector2Array([
		Vector2(cx + 34.0, top_y - 2.0),
		Vector2(cx, top_y + 18.0),
		Vector2(cx + 26.0, top_y + 30.0),
	])
	draw_colored_polygon(l_collar, SHIRT_WHITE)
	draw_polyline(l_collar, OUTLINE_COLOR, 4.5, true)
	draw_colored_polygon(r_collar, SHIRT_WHITE)
	draw_polyline(r_collar, OUTLINE_COLOR, 4.5, true)

	# Red bow tie (corbatín rojo)
	var bt_c := Vector2(cx, top_y + 18.0)
	var bt_left := PackedVector2Array([
		bt_c,
		bt_c + Vector2(-34.0, -16.0),
		bt_c + Vector2(-34.0, 16.0),
	])
	var bt_right := PackedVector2Array([
		bt_c,
		bt_c + Vector2(34.0, -16.0),
		bt_c + Vector2(34.0, 16.0),
	])
	draw_colored_polygon(bt_left, BOWTIE_RED)
	draw_polyline(bt_left, OUTLINE_COLOR, 5.0, true)
	draw_line(bt_left[2], bt_left[0], OUTLINE_COLOR, 5.0, true)

	draw_colored_polygon(bt_right, BOWTIE_RED)
	draw_polyline(bt_right, OUTLINE_COLOR, 5.0, true)
	draw_line(bt_right[2], bt_right[0], OUTLINE_COLOR, 5.0, true)

	draw_circle(bt_c, 10.5, BOWTIE_RED)
	draw_arc(bt_c, 10.5, 0.0, TAU, 24, OUTLINE_COLOR, 5.0, true)


func _draw_head(hc: Vector2, r: float, stroke: float) -> void:
	# Side grey hair tufts (behind & beside round head)
	_draw_hair_tuft(hc + Vector2(-r * 0.94, -r * 0.06), r * 0.34, -1.0, stroke)
	_draw_hair_tuft(hc + Vector2(r * 0.94, -r * 0.06), r * 0.34, 1.0, stroke)

	# Crisp minimalist white round head
	draw_circle(hc, r, WHITE_SKIN)
	draw_arc(hc, r, 0.0, TAU, 84, OUTLINE_COLOR, stroke * 1.1, true)

	# Subtle warm cheek blush
	var blush := Color(0.95, 0.72, 0.68, 0.35)
	draw_circle(hc + look_offset + Vector2(-r * 0.46, r * 0.18), r * 0.13, blush)
	draw_circle(hc + look_offset + Vector2(r * 0.46, r * 0.18), r * 0.13, blush)

	# Face features offset slightly toward gaze direction
	var fc: Vector2 = hc + look_offset
	var eye_y: float = fc.y - r * 0.04
	var eye_dx: float = r * 0.31

	# White bushy eyebrows (with crisp dark outline so they pop on the white head)
	var brow_y: float = eye_y - r * 0.24
	var brow_tilt: float = 0.0
	if expression == "surprised":
		brow_y -= r * 0.10
	elif expression == "sad":
		brow_tilt = 14.0
	elif expression == "happy" or expression == "closed_happy":
		brow_y -= r * 0.04

	_draw_eyebrow(Vector2(fc.x - eye_dx, brow_y), r * 0.24, -brow_tilt, stroke * 0.55)
	_draw_eyebrow(Vector2(fc.x + eye_dx, brow_y), r * 0.24, brow_tilt, stroke * 0.55)

	# Eyes
	var is_closed_happy: bool = (expression == "happy" or expression == "closed_happy")
	if is_closed_happy:
		draw_arc(Vector2(fc.x - eye_dx, eye_y + 10.0), r * 0.15, deg_to_rad(200.0), deg_to_rad(340.0), 24, OUTLINE_COLOR, stroke * 0.95, true)
		draw_arc(Vector2(fc.x + eye_dx, eye_y + 10.0), r * 0.15, deg_to_rad(200.0), deg_to_rad(340.0), 24, OUTLINE_COLOR, stroke * 0.95, true)
	elif _blink_amount > 0.65:
		# Mid-blink clean horizontal line
		draw_line(Vector2(fc.x - eye_dx - 14.0, eye_y), Vector2(fc.x - eye_dx + 14.0, eye_y), OUTLINE_COLOR, stroke * 0.9, true)
		draw_line(Vector2(fc.x + eye_dx - 14.0, eye_y), Vector2(fc.x + eye_dx + 14.0, eye_y), OUTLINE_COLOR, stroke * 0.9, true)
	else:
		var eye_rx: float = r * (0.115 if expression == "surprised" else 0.088)
		var eye_ry: float = r * (0.145 if expression == "surprised" else 0.115) * (1.0 - _blink_amount * 0.75)
		_draw_filled_ellipse(Vector2(fc.x - eye_dx, eye_y), Vector2(eye_rx, eye_ry), OUTLINE_COLOR)
		_draw_filled_ellipse(Vector2(fc.x + eye_dx, eye_y), Vector2(eye_rx, eye_ry), OUTLINE_COLOR)
		# Tiny lively highlight glint
		draw_circle(Vector2(fc.x - eye_dx - eye_rx * 0.25, eye_y - eye_ry * 0.30), eye_rx * 0.28, WHITE_SKIN)
		draw_circle(Vector2(fc.x + eye_dx - eye_rx * 0.25, eye_y - eye_ry * 0.30), eye_rx * 0.28, WHITE_SKIN)

	# Mouth (talking, surprised, smiling, sad, or gentle closed)
	var mouth_c := Vector2(fc.x, fc.y + r * 0.32)
	if _talk_open > 0.08:
		var mw: float = r * 0.19
		var mh: float = r * (0.06 + 0.16 * _talk_open)
		_draw_filled_ellipse(mouth_c, Vector2(mw, mh), Color(0.22, 0.10, 0.12, 1.0))
		_draw_ellipse_outline(mouth_c, Vector2(mw, mh), OUTLINE_COLOR, stroke * 0.85)
	elif expression == "surprised":
		draw_circle(mouth_c + Vector2(0.0, 4.0), r * 0.11, Color(0.22, 0.10, 0.12, 1.0))
		draw_arc(mouth_c + Vector2(0.0, 4.0), r * 0.11, 0.0, TAU, 32, OUTLINE_COLOR, stroke * 0.85, true)
	elif expression == "happy" or expression == "closed_happy" or expression == "smiling":
		draw_arc(mouth_c - Vector2(0.0, r * 0.08), r * 0.26, deg_to_rad(25.0), deg_to_rad(155.0), 32, OUTLINE_COLOR, stroke * 0.95, true)
	elif expression == "sad":
		draw_arc(mouth_c + Vector2(0.0, r * 0.14), r * 0.20, deg_to_rad(215.0), deg_to_rad(325.0), 24, OUTLINE_COLOR, stroke * 0.85, true)
	else:
		# Warm nostalgic slight smile
		draw_arc(mouth_c - Vector2(0.0, r * 0.12), r * 0.22, deg_to_rad(42.0), deg_to_rad(138.0), 24, OUTLINE_COLOR, stroke * 0.9, true)


func _draw_hair_tuft(pos: Vector2, r: float, side_sign: float, stroke: float) -> void:
	draw_circle(pos + Vector2(0.0, -r * 0.35), r * 0.78, HAIR_GREY)
	draw_arc(pos + Vector2(0.0, -r * 0.35), r * 0.78, 0.0, TAU, 36, OUTLINE_COLOR, stroke * 0.85, true)
	draw_circle(pos + Vector2(side_sign * r * 0.20, r * 0.22), r * 0.65, HAIR_GREY)
	draw_arc(pos + Vector2(side_sign * r * 0.20, r * 0.22), r * 0.65, 0.0, TAU, 36, OUTLINE_COLOR, stroke * 0.85, true)


func _draw_eyebrow(pos: Vector2, half_w: float, tilt_deg: float, outline_w: float) -> void:
	var rad: float = deg_to_rad(tilt_deg)
	var dir := Vector2(cos(rad), sin(rad))
	var perp := Vector2(-dir.y, dir.x)
	var h: float = 10.5
	var pts := PackedVector2Array([
		pos - dir * half_w - perp * h,
		pos + dir * half_w - perp * h,
		pos + dir * half_w + perp * h,
		pos - dir * half_w + perp * h,
	])
	draw_colored_polygon(pts, EYEBROW_WHITE)
	draw_polyline(pts, OUTLINE_COLOR, outline_w, true)
	draw_line(pts[3], pts[0], OUTLINE_COLOR, outline_w, true)


func _draw_articulated_arm(
	shoulder: Vector2,
	shoulder_deg: float,
	elbow_deg: float,
	upper_len: float,
	lower_len: float,
	limb_w: float,
	stroke: float,
	draw_mini_phone: bool
) -> void:
	var a1: float = deg_to_rad(shoulder_deg)
	var elbow: Vector2 = shoulder + Vector2(sin(a1), cos(a1)) * upper_len
	var a2: float = deg_to_rad(shoulder_deg + elbow_deg)
	var hand: Vector2 = elbow + Vector2(sin(a2), cos(a2)) * lower_len

	# Stickman articulated arm lines
	draw_line(shoulder, elbow, OUTLINE_COLOR, limb_w, true)
	draw_circle(elbow, limb_w * 0.5, OUTLINE_COLOR)
	draw_line(elbow, hand, OUTLINE_COLOR, limb_w * 0.92, true)

	# Optional small phone silhouette when hold_phone() is triggered in full-body view
	if draw_mini_phone:
		var p_rect := Rect2(hand + Vector2(-14.0, -48.0), Vector2(34.0, 62.0))
		draw_rect(p_rect, Color(0.14, 0.16, 0.20, 1.0))
		draw_rect(p_rect, OUTLINE_COLOR, false, 4.5)
		draw_rect(Rect2(p_rect.position + Vector2(5.0, 8.0), Vector2(24.0, 44.0)), Color(0.95, 0.80, 0.30, 0.90))

	# Clean white circular illustrated hand
	draw_circle(hand, 20.0, WHITE_SKIN)
	draw_arc(hand, 20.0, 0.0, TAU, 36, OUTLINE_COLOR, stroke * 0.85, true)


func _draw_filled_ellipse(center: Vector2, radii: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	var steps: int = 24
	for i in range(steps):
		var a: float = float(i) * TAU / float(steps)
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, col)


func _draw_ellipse_outline(center: Vector2, radii: Vector2, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	var steps: int = 24
	for i in range(steps + 1):
		var a: float = float(i) * TAU / float(steps)
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_polyline(pts, col, width, true)
