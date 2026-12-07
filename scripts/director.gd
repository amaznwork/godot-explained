extends Node3D
class_name Director
## 1:1 Scene Director matching the exact 12-second 6-shot narrative sequence of the reference video:
## 0.00 - 1.75s: Shot 1 — Medium close-up on Old Man & "Calling... MY WIFE" phone (Rainy Twilight, 6:00)
## 1.75 - 3.75s: Shot 2 — Wide pull-back revealing full room, rug, lamp & yellow cardigan on right chair
## 3.75 - 5.25s: Shot 3 — Smooth pan & push-in onto Wife's framed portrait (with mourning ribbon) & books
## 5.25 - 7.25s: Shot 4 — Hard cut to Sunny Afternoon Flashback: close-up of yellow-bordered VOICEMAIL GREETING phone held by black stickman arm
## 7.25 - 11.45s: Shot 5 — Sunny Flashback medium shot of the Wife waving & speaking cheerfully on the rug (4:20)
## 11.45 - 12.00s: Shot 6 — Return cut to Rainy Twilight: Old Man listening peacefully with closed happy eyes.

const TOTAL_DURATION: float = 12.0

@export var export_png_sequence: bool = false
@export var export_fps: int = 30
@export var export_dir: String = "res://renders"
@export var loop_sequence: bool = true

const LivingRoom3DScript = preload("res://scripts/living_room_3d.gd")
const CharacterRigScript = preload("res://scripts/character_rig.gd")
const WifeRigScript = preload("res://scripts/wife_rig.gd")
const PhonePropScript = preload("res://scripts/phone_prop.gd")
const SubtitleOverlayScript = preload("res://scripts/subtitle_overlay.gd")

@onready var living_room: LivingRoom3DScript = $LivingRoom3D
@onready var character_rig: CharacterRigScript = $CharacterRig
@onready var wife_rig: WifeRigScript = $WifeRig
@onready var phone_prop: PhonePropScript = $PhoneProp
@onready var camera: Camera3D = $MainCamera
@onready var subtitle_overlay: SubtitleOverlayScript = $SubtitleLayer/SubtitleOverlay

var timeline_time: float = 0.0
var _active_shot: int = -1
var _export_frame_idx: int = 0
var _export_finished: bool = false
var _shot1_gesture_done: bool = false
var _shot5_happy_done: bool = false
var _shot5_wave_done: bool = false

const PHONE_TABLE_POS := Vector3(-0.34, 0.76, -1.14)
const PHONE_TABLE_ROT := Vector3(0.0, -22.0, 0.0)
const PHONE_CLOSEUP_POS := Vector3(0.18, 1.06, 0.42)
const PHONE_CLOSEUP_ROT := Vector3(0.0, 0.0, 0.0)

# Exact word-by-word subtitle transcript matching reference video 0.0s - 12.0s
var _subtitles: Array = [
	[0.00, 0.45, "Every", false],
	[0.45, 1.00, "Sunday", false],
	[1.00, 1.75, "at six,", false],
	[1.75, 2.05, "this", false],
	[2.05, 2.35, "old", false],
	[2.35, 2.65, "man", false],
	[2.65, 3.00, "puts", false],
	[3.00, 3.40, "on a bow", false],
	[3.40, 3.75, "tie", false],
	[3.75, 4.05, "and", false],
	[4.05, 4.35, "calls", false],
	[4.35, 4.65, "his", false],
	[4.65, 4.95, "dead", false],
	[4.95, 5.25, "wife.", false],
	[5.25, 5.65, "All", false],
	[5.65, 6.10, "he gets", false],
	[6.10, 6.45, "is", false],
	[6.45, 7.25, "voicemail:", false],
	[7.25, 7.70, "\"Hi,", false],
	[7.70, 8.00, "it's", false],
	[8.00, 8.55, "me!", false],
	[8.55, 8.95, "I can't", false],
	[8.95, 9.25, "talk", false],
	[9.25, 9.55, "right", false],
	[9.55, 9.90, "now,", false],
	[9.90, 10.20, "but", false],
	[10.20, 10.65, "I promise", false],
	[10.65, 10.95, "I'll", false],
	[10.95, 11.20, "call", false],
	[11.20, 11.45, "back.\"", false],
	[11.45, 11.72, "that's", false],
	[11.72, 12.00, "enough,", false],
]


func _ready() -> void:
	if export_png_sequence:
		var abs_dir: String = ProjectSettings.globalize_path(export_dir)
		DirAccess.make_dir_recursive_absolute(abs_dir)
	_reset_sequence()


func _process(delta: float) -> void:
	if _export_finished:
		return

	var step: float = (1.0 / float(export_fps)) if export_png_sequence else delta
	_update_timeline(timeline_time)

	if export_png_sequence:
		_capture_export_frame()
		_export_frame_idx += 1

	timeline_time += step
	if timeline_time >= TOTAL_DURATION:
		if export_png_sequence:
			_export_finished = true
			get_tree().quit()
		elif loop_sequence:
			_reset_sequence()
		else:
			timeline_time = TOTAL_DURATION


func _reset_sequence() -> void:
	timeline_time = 0.0
	_active_shot = -1
	_shot1_gesture_done = false
	_shot5_happy_done = false
	_shot5_wave_done = false
	_enter_shot_1()


func _update_timeline(t: float) -> void:
	if t < 1.75:
		if _active_shot != 1:
			_enter_shot_1()
		_animate_shot_1(t / 1.75)
	elif t < 3.75:
		if _active_shot != 2:
			_enter_shot_2()
		_animate_shot_2((t - 1.75) / 2.0)
	elif t < 5.25:
		if _active_shot != 3:
			_enter_shot_3()
		_animate_shot_3((t - 3.75) / 1.5)
	elif t < 7.25:
		if _active_shot != 4:
			_enter_shot_4()
		_animate_shot_4((t - 5.25) / 2.0, t - 5.25)
	elif t < 11.45:
		if _active_shot != 5:
			_enter_shot_5()
		_animate_shot_5((t - 7.25) / 4.2, t - 7.25)
	else:
		if _active_shot != 6:
			_enter_shot_6()
		_animate_shot_6((t - 11.45) / 0.55)

	_update_subtitles(t)


func _set_dof_far(distance: float, transition: float, amount: float) -> void:
	if camera != null and camera.attributes is CameraAttributesPractical:
		var attrs: CameraAttributesPractical = camera.attributes as CameraAttributesPractical
		attrs.dof_blur_far_enabled = true
		attrs.dof_blur_far_distance = distance
		attrs.dof_blur_far_transition = transition
		attrs.dof_blur_amount = amount


# ------------------------------------------------------------------------------
# Shot 1 (0.00 - 1.75s): Medium close-up on Old Man & "Calling MY WIFE" (Rainy Dusk)
# ------------------------------------------------------------------------------
func _enter_shot_1() -> void:
	_active_shot = 1
	living_room.set_time_of_day("night")
	character_rig.visible = true
	character_rig.set_seated(true)
	character_rig.set_expression("normal")
	character_rig.talk(false)
	wife_rig.visible = false

	phone_prop.visible = true
	phone_prop.set_in_hand(false)
	phone_prop.set_mode("calling")
	phone_prop.position = PHONE_TABLE_POS
	phone_prop.rotation_degrees = PHONE_TABLE_ROT

	camera.fov = 42.0
	_set_dof_far(3.2, 2.2, 0.08)


func _animate_shot_1(u: float) -> void:
	var eased: float = _smoothstep(u)
	var cam_pos := Vector3(-0.62, 1.30, 0.85).lerp(Vector3(-0.36, 1.38, 1.78), eased)
	var look_target := Vector3(-0.62, 1.02, -1.24).lerp(Vector3(-0.42, 1.08, -1.28), eased)
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)

	if not _shot1_gesture_done and u > 0.35:
		_shot1_gesture_done = true
		character_rig.gentle_table_gesture()


# ------------------------------------------------------------------------------
# Shot 2 (1.75 - 3.75s): Full room wide pull-back revealing rug, lamp & yellow cardigan
# ------------------------------------------------------------------------------
func _enter_shot_2() -> void:
	_active_shot = 2
	living_room.set_time_of_day("night")
	character_rig.visible = true
	wife_rig.visible = false
	phone_prop.visible = true
	phone_prop.set_in_hand(false)
	phone_prop.set_mode("calling")
	phone_prop.position = PHONE_TABLE_POS
	phone_prop.rotation_degrees = PHONE_TABLE_ROT


func _animate_shot_2(u: float) -> void:
	var eased: float = _smoothstep(u)
	# Full wide pull-back showing clock 6:00, radiator, old man, pendant lamp, table, yellow cardigan & rug
	var cam_pos := Vector3(-0.36, 1.38, 1.78).lerp(Vector3(0.08, 1.44, 3.85), eased)
	var look_target := Vector3(-0.42, 1.08, -1.28).lerp(Vector3(0.08, 1.18, -1.55), eased)
	camera.fov = lerpf(42.0, 49.0, eased)
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)


# ------------------------------------------------------------------------------
# Shot 3 (3.75 - 5.25s): Glide right & push-in on Wife's framed portrait & yellow cardigan
# ------------------------------------------------------------------------------
func _enter_shot_3() -> void:
	_active_shot = 3
	living_room.set_time_of_day("night")
	character_rig.visible = true
	wife_rig.visible = false
	phone_prop.visible = true


func _animate_shot_3(u: float) -> void:
	var eased: float = _smoothstep(u)
	var portrait_pos: Vector3 = living_room.portrait_world_position
	var cam_pos := Vector3(0.08, 1.44, 3.85).lerp(Vector3(portrait_pos.x + 0.14, 1.36, -0.35), eased)
	var look_target := Vector3(0.08, 1.18, -1.55).lerp(portrait_pos + Vector3(0.14, -0.02, 0.0), eased)
	camera.fov = lerpf(49.0, 38.0, eased)
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)


# ------------------------------------------------------------------------------
# Shot 4 (5.25 - 7.25s): HARD CUT to Sunny Afternoon Flashback — Yellow-Bordered VOICEMAIL Phone
# ------------------------------------------------------------------------------
func _enter_shot_4() -> void:
	_active_shot = 4
	living_room.set_time_of_day("day")
	character_rig.visible = false
	wife_rig.visible = false

	phone_prop.visible = true
	phone_prop.set_in_hand(true)
	phone_prop.set_mode("voicemail")
	phone_prop.position = PHONE_CLOSEUP_POS
	phone_prop.rotation_degrees = PHONE_CLOSEUP_ROT
	_set_dof_far(0.95, 1.5, 0.12)


func _animate_shot_4(u: float, local_t: float) -> void:
	var sway_x: float = sin(local_t * 1.8) * 0.004
	var sway_y: float = cos(local_t * 1.5) * 0.003
	phone_prop.position = PHONE_CLOSEUP_POS + Vector3(sway_x, sway_y, 0.0)
	phone_prop.rotation_degrees = Vector3(sin(local_t * 1.1) * 1.2, cos(local_t * 0.9) * 1.6, 2.5)

	var eased: float = _smoothstep(u)
	var cam_z: float = lerpf(1.06, 0.98, eased)
	var cam_pos := Vector3(PHONE_CLOSEUP_POS.x + 0.01, PHONE_CLOSEUP_POS.y + 0.02, cam_z)
	var look_target := phone_prop.position + Vector3(-0.008, -0.015, 0.0)
	camera.fov = 34.0
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)


# ------------------------------------------------------------------------------
# Shot 5 (7.25 - 11.45s): Sunny Flashback — Wife Standing on Rug Waving & Talking
# ------------------------------------------------------------------------------
func _enter_shot_5() -> void:
	_active_shot = 5
	living_room.set_time_of_day("day")
	character_rig.visible = false
	phone_prop.visible = false
	wife_rig.visible = true
	wife_rig.set_expression("normal")
	wife_rig.talk(true)
	_set_dof_far(3.8, 2.2, 0.06)


func _animate_shot_5(u: float, _local_t: float) -> void:
	var eased: float = _smoothstep(u)
	# Frame Wife full-body on the braided rug with 4:20 clock, thermostat dial, and pendant lamp visible
	var cam_pos := Vector3(-0.06, 1.32, 3.92).lerp(Vector3(-0.04, 1.26, 3.42), eased)
	var look_target := Vector3(-0.06, 1.02, 0.65).lerp(Vector3(-0.04, 1.00, 0.65), eased)
	camera.fov = 45.0
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)

	if not _shot5_wave_done and u > 0.25:
		_shot5_wave_done = true
		wife_rig.wave_cheerfully()
	if not _shot5_happy_done and u > 0.42:
		_shot5_happy_done = true
		wife_rig.set_expression("happy")
	elif u > 0.82:
		wife_rig.set_expression("normal")


# ------------------------------------------------------------------------------
# Shot 6 (11.45 - 12.00s): Return Cut to Rainy Twilight — Old Man Listening Happily
# ------------------------------------------------------------------------------
func _enter_shot_6() -> void:
	_active_shot = 6
	living_room.set_time_of_day("night")
	wife_rig.visible = false
	character_rig.visible = true
	character_rig.set_seated(true)
	character_rig.set_expression("happy")
	character_rig.talk(false)
	character_rig.hold_phone(true)

	phone_prop.visible = true
	phone_prop.set_in_hand(false)
	phone_prop.set_mode("calling")
	phone_prop.position = PHONE_TABLE_POS
	phone_prop.rotation_degrees = PHONE_TABLE_ROT
	_set_dof_far(3.2, 2.2, 0.08)


func _animate_shot_6(u: float) -> void:
	var eased: float = _smoothstep(u)
	var cam_pos := Vector3(-0.62, 1.28, 1.05).lerp(Vector3(-0.60, 1.26, 0.92), eased)
	var look_target := Vector3(-0.66, 1.04, -1.20)
	camera.fov = 40.0
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)


# ------------------------------------------------------------------------------
# Subtitles & Export Helpers
# ------------------------------------------------------------------------------

func _update_subtitles(t: float) -> void:
	if subtitle_overlay == null:
		return
	for entry in _subtitles:
		if t >= entry[0] and t < entry[1]:
			subtitle_overlay.show_word(entry[2], entry[3])
			return
	subtitle_overlay.clear()


func _capture_export_frame() -> void:
	var vp_tex := get_viewport().get_texture()
	if vp_tex == null:
		return
	var img: Image = vp_tex.get_image()
	if img == null or img.is_empty():
		return
	var filename: String = "%s/frame_%04d.png" % [ProjectSettings.globalize_path(export_dir), _export_frame_idx]
	img.save_png(filename)


func _smoothstep(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)
