extends Control
class_name WifePortrait2D
## Procedural 2D minimalist illustrated portrait of the elderly man's wife.
## Used inside the framed portrait on the living room shelf (and matches the phone avatar style).

func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var cx: float = w * 0.5
	var outline := Color(0.08, 0.08, 0.10, 1.0)
	var stroke: float = maxf(w, h) * 0.015

	# Warm nostalgic pastel portrait backdrop
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.95, 0.89, 0.79, 1.0))

	# Soft warm sun-halo behind her head
	draw_circle(Vector2(cx, h * 0.44), w * 0.36, Color(0.99, 0.94, 0.84, 0.85))
	draw_circle(Vector2(cx, h * 0.44), w * 0.27, Color(1.0, 0.97, 0.90, 0.90))

	# Subtle floral accents in corners
	_draw_small_flower(Vector2(w * 0.15, h * 0.18), w * 0.045, Color(0.92, 0.74, 0.30, 0.75))
	_draw_small_flower(Vector2(w * 0.84, h * 0.22), w * 0.038, Color(0.86, 0.55, 0.52, 0.70))

	# Shoulders & cozy warm yellow-ochre / dusty-rose cardigan
	var torso_top: float = h * 0.64
	var shoulder_pts := PackedVector2Array([
		Vector2(cx - w * 0.36, h * 1.02),
		Vector2(cx - w * 0.32, h * 0.76),
		Vector2(cx - w * 0.18, torso_top),
		Vector2(cx + w * 0.18, torso_top),
		Vector2(cx + w * 0.32, h * 0.76),
		Vector2(cx + w * 0.36, h * 1.02),
	])
	# Warm yellow cardigan (echoing her yellow sweater on the chair!)
	draw_colored_polygon(shoulder_pts, Color(0.90, 0.72, 0.24, 1.0))
	draw_polyline(shoulder_pts, outline, stroke, true)

	# White inner blouse V-neck
	var vneck := PackedVector2Array([
		Vector2(cx - w * 0.12, torso_top),
		Vector2(cx, h * 0.82),
		Vector2(cx + w * 0.12, torso_top),
	])
	draw_colored_polygon(vneck, Color(0.99, 0.98, 0.95, 1.0))
	draw_polyline(vneck, outline, stroke * 0.8, true)

	# Pearl necklace
	var pearl_count: int = 7
	for i in range(pearl_count):
		var t: float = float(i) / float(pearl_count - 1)
		var px: float = lerpf(cx - w * 0.13, cx + w * 0.13, t)
		var py: float = torso_top + sin(t * PI) * (h * 0.075) + h * 0.015
		draw_circle(Vector2(px, py), w * 0.017, Color(0.99, 0.98, 0.96, 1.0))
		draw_arc(Vector2(px, py), w * 0.017, 0.0, TAU, 24, outline, stroke * 0.45, true)

	# Neck
	var neck_rect := Rect2(cx - w * 0.045, h * 0.56, w * 0.09, h * 0.10)
	draw_rect(neck_rect, Color(1.0, 1.0, 1.0, 1.0))
	draw_line(Vector2(neck_rect.position.x, neck_rect.position.y), Vector2(neck_rect.position.x, neck_rect.end.y), outline, stroke * 0.85, true)
	draw_line(Vector2(neck_rect.end.x, neck_rect.position.y), Vector2(neck_rect.end.x, neck_rect.end.y), outline, stroke * 0.85, true)

	# Hair bun (back top)
	var hair_col := Color(0.84, 0.85, 0.88, 1.0)
	var head_center := Vector2(cx, h * 0.41)
	var head_r: float = w * 0.22
	var bun_center := Vector2(cx, head_center.y - head_r * 1.02)
	draw_circle(bun_center, head_r * 0.44, hair_col)
	draw_arc(bun_center, head_r * 0.44, 0.0, TAU, 48, outline, stroke, true)

	# Side silver hair puffs behind head
	draw_circle(head_center + Vector2(-head_r * 0.78, -head_r * 0.08), head_r * 0.44, hair_col)
	draw_arc(head_center + Vector2(-head_r * 0.78, -head_r * 0.08), head_r * 0.44, 0.0, TAU, 48, outline, stroke, true)
	draw_circle(head_center + Vector2(head_r * 0.78, -head_r * 0.08), head_r * 0.44, hair_col)
	draw_arc(head_center + Vector2(head_r * 0.78, -head_r * 0.08), head_r * 0.44, 0.0, TAU, 48, outline, stroke, true)

	# Minimalist white round head + crisp black outline
	draw_circle(head_center, head_r, Color(1.0, 1.0, 1.0, 1.0))
	draw_arc(head_center, head_r, 0.0, TAU, 72, outline, stroke * 1.05, true)

	# Gentle parted bangs across forehead
	var left_bang := PackedVector2Array([
		head_center + Vector2(-head_r * 0.96, -head_r * 0.12),
		head_center + Vector2(-head_r * 0.78, -head_r * 0.75),
		head_center + Vector2(-head_r * 0.02, -head_r * 0.98),
		head_center + Vector2(-head_r * 0.15, -head_r * 0.50),
		head_center + Vector2(-head_r * 0.65, -head_r * 0.25),
	])
	var right_bang := PackedVector2Array([
		head_center + Vector2(head_r * 0.96, -head_r * 0.12),
		head_center + Vector2(head_r * 0.78, -head_r * 0.75),
		head_center + Vector2(head_r * 0.02, -head_r * 0.98),
		head_center + Vector2(head_r * 0.15, -head_r * 0.50),
		head_center + Vector2(head_r * 0.65, -head_r * 0.25),
	])
	draw_colored_polygon(left_bang, hair_col)
	draw_polyline(left_bang, outline, stroke * 0.85, true)
	draw_colored_polygon(right_bang, hair_col)
	draw_polyline(right_bang, outline, stroke * 0.85, true)

	# Rosy cheeks
	var cheek_col := Color(0.95, 0.66, 0.66, 0.55)
	draw_circle(head_center + Vector2(-head_r * 0.48, head_r * 0.14), head_r * 0.14, cheek_col)
	draw_circle(head_center + Vector2(head_r * 0.48, head_r * 0.14), head_r * 0.14, cheek_col)

	# Warm happy curved eyes
	var eye_y: float = head_center.y - head_r * 0.02
	var eye_dx: float = head_r * 0.34
	var eye_r: float = head_r * 0.16
	draw_arc(Vector2(head_center.x - eye_dx, eye_y + eye_r * 0.35), eye_r, deg_to_rad(205.0), deg_to_rad(335.0), 24, outline, stroke * 0.9, true)
	draw_arc(Vector2(head_center.x + eye_dx, eye_y + eye_r * 0.35), eye_r, deg_to_rad(205.0), deg_to_rad(335.0), 24, outline, stroke * 0.9, true)

	# Warm gentle smile
	draw_arc(head_center + Vector2(0.0, head_r * 0.18), head_r * 0.28, deg_to_rad(25.0), deg_to_rad(155.0), 32, outline, stroke * 0.9, true)

	# Subtle warm paper border inside the frame
	draw_rect(Rect2(Vector2(10, 10), size - Vector2(20, 20)), Color(0.84, 0.76, 0.64, 0.85), false, 4.0)


func _draw_small_flower(pos: Vector2, r: float, col: Color) -> void:
	for i in range(5):
		var a: float = float(i) * TAU / 5.0
		draw_circle(pos + Vector2(cos(a), sin(a)) * (r * 0.55), r * 0.45, col)
	draw_circle(pos, r * 0.30, Color(1.0, 0.97, 0.88, 0.9))
