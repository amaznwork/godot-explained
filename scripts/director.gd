extends Node3D
class_name Director
## Scene Director & 12-second automated narrative timeline ("Every Sunday at six...").
## Controls cinematic camera shots, character animation cues, phone screen state,
## synchronized TikTok/Reels word-by-word subtitles, and optional PNG sequence export.

const TOTAL_DURATION: float = 12.0

@export var export_png_sequence: bool = false
@export var export_fps: int = 30
@export var export_dir: String = "res://renders"
@export var loop_sequence: bool = true

const LivingRoom3DScript = preload("res://scripts/living_room_3d.gd")
const CharacterRigScript = preload("res://scripts/character_rig.gd")
const PhonePropScript = preload("res://scripts/phone_prop.gd")
const SubtitleOverlayScript = preload("res://scripts/subtitle_overlay.gd")

@onready var living_room: LivingRoom3DScript = $LivingRoom3D
@onready var character_rig: CharacterRigScript = $CharacterRig
@onready var phone_prop: PhonePropScript = $PhoneProp
@onready var camera: Camera3D = $MainCamera
@onready var subtitle_overlay: SubtitleOverlayScript = $SubtitleLayer/SubtitleOverlay

var timeline_time: float = 0.0
var _active_shot: int = -1
var _export_frame_idx: int = 0
var _export_finished: bool = false
var _mid_gesture_triggered: bool = false
var _happy_cue_triggered: bool = false

# Table resting transform vs Close-up in-hand transform for PhoneProp
const PHONE_TABLE_POS := Vector3(-0.04, 0.778, -0.78)
const PHONE_TABLE_ROT := Vector3(0.0, -24.0, 0.0)
const PHONE_CLOSEUP_POS := Vector3(-0.32, 1.24, 0.56)
const PHONE_CLOSEUP_ROT := Vector3(0.0, 0.0, 0.0)

# Word-by-word TikTok/Reels subtitle schedule: [start_time, end_time, text, is_accent]
var _subtitles: Array = [
	# Shot 1 (0.0s - 3.5s)
	[0.05, 0.45, "Every", false],
	[0.45, 0.95, "Sunday", false],
	[0.95, 1.25, "at", false],
	[1.25, 1.85, "SIX,", true],
	[1.85, 2.15, "he", false],
	[2.15, 2.55, "calls", false],
	[2.55, 2.85, "his", false],
	[2.85, 3.48, "WIFE.", true],
	# Shot 2 (3.5s - 7.0s)
	[3.55, 3.85, "Her", false],
	[3.85, 4.30, "YELLOW", true],
	[4.30, 4.82, "SWEATER", true],
	[4.82, 5.15, "still", false],
	[5.15, 5.55, "waits", false],
	[5.55, 5.82, "by", false],
	[5.82, 6.22, "the", false],
	[6.22, 6.95, "WINDOW.", true],
	# Shot 3 (7.0s - 12.0s)
	[7.05, 7.45, "She", false],
	[7.45, 7.90, "never", false],
	[7.90, 8.35, "picks", false],
	[8.35, 8.90, "up...", false],
	[8.90, 9.25, "he", false],
	[9.25, 9.65, "just", false],
	[9.65, 10.18, "listens", false],
	[10.18, 10.45, "to", false],
	[10.45, 10.75, "her", false],
	[10.75, 11.35, "VOICEMAIL", true],
	[11.35, 11.98, "GREETING.", true],
]


func _ready() -> void:
	if export_png_sequence:
		var abs_dir: String = ProjectSettings.globalize_path(export_dir)
		DirAccess.make_dir_recursive_absolute(abs_dir)
		print("[Director] PNG sequence export enabled -> ", abs_dir)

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
			print("[Director] Exported %d frames successfully." % _export_frame_idx)
			get_tree().quit()
		elif loop_sequence:
			_reset_sequence()
		else:
			timeline_time = TOTAL_DURATION


func _reset_sequence() -> void:
	timeline_time = 0.0
	_active_shot = -1
	_mid_gesture_triggered = false
	_happy_cue_triggered = false
	_enter_shot_1()


func _update_timeline(t: float) -> void:
	if t < 3.5:
		if _active_shot != 1:
			_enter_shot_1()
		_animate_shot_1(t / 3.5)
	elif t < 7.0:
		if _active_shot != 2:
			_enter_shot_2()
		_animate_shot_2((t - 3.5) / 3.5)
	else:
		if _active_shot != 3:
			_enter_shot_3()
		_animate_shot_3(clampf((t - 7.0) / 5.0, 0.0, 1.0), t - 7.0)

	_update_subtitles(t)


# ------------------------------------------------------------------------------
# Shot 1 (0.0s - 3.5s): Medium shot of the elderly man looking at "Calling MY WIFE"
# ------------------------------------------------------------------------------

func _enter_shot_1() -> void:
	_active_shot = 1
	character_rig.visible = true
	character_rig.set_seated(true)
	character_rig.set_expression("normal")
	character_rig.talk(false)
	character_rig.hold_phone(false)

	phone_prop.set_in_hand(false)
	phone_prop.set_mode("calling")
	phone_prop.position = PHONE_TABLE_POS
	phone_prop.rotation_degrees = PHONE_TABLE_ROT

	camera.fov = 42.0


func _animate_shot_1(u: float) -> void:
	var eased: float = _smoothstep(u)
	var cam_pos := Vector3(-0.56, 1.32, 1.48).lerp(Vector3(-0.46, 1.26, 1.18), eased)
	var look_target := Vector3(-0.44, 1.08, -0.82).lerp(Vector3(-0.34, 1.04, -0.82), eased)
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)

	# Trigger gentle seated hand gesture & tender smile midway through Shot 1
	if not _mid_gesture_triggered and u > 0.25:
		_mid_gesture_triggered = true
		character_rig.gentle_table_gesture()
	if not _happy_cue_triggered and u > 0.62:
		_happy_cue_triggered = true
		character_rig.set_expression("happy")


# ------------------------------------------------------------------------------
# Shot 2 (3.5s - 7.0s): Smooth pan right across snowy window, table, yellow sweater
#                       and zoom into the wife's framed portrait on the shelf
# ------------------------------------------------------------------------------

func _enter_shot_2() -> void:
	_active_shot = 2
	character_rig.visible = true
	phone_prop.set_in_hand(false)
	phone_prop.set_mode("calling")
	phone_prop.position = PHONE_TABLE_POS
	phone_prop.rotation_degrees = PHONE_TABLE_ROT


func _animate_shot_2(u: float) -> void:
	var portrait_pos: Vector3 = living_room.portrait_world_position
	if u < 0.52:
		# Phase 2A: Pan across the snowy window, table, and yellow sweater on right chair
		var p: float = _smoothstep(u / 0.52)
		var cam_pos := Vector3(-0.36, 1.34, 1.38).lerp(Vector3(0.95, 1.48, 0.72), p)
		var look_target := Vector3(0.25, 1.22, -1.35).lerp(Vector3(1.18, 1.28, -1.15), p)
		camera.fov = lerpf(42.0, 40.0, p)
		camera.look_at_from_position(cam_pos, look_target, Vector3.UP)
	else:
		# Phase 2B: Smooth glide & zoom directly into the framed portrait of the wife
		var p: float = _smoothstep((u - 0.52) / 0.48)
		var start_pos := Vector3(0.95, 1.48, 0.72)
		var end_pos := portrait_pos + Vector3(-0.20, 0.02, 1.05)
		var cam_pos := start_pos.lerp(end_pos, p)
		var look_target := Vector3(1.18, 1.28, -1.15).lerp(portrait_pos, p)
		camera.fov = lerpf(40.0, 32.0, p)
		camera.look_at_from_position(cam_pos, look_target, Vector3.UP)


# ------------------------------------------------------------------------------
# Shot 3 (7.0s - 12.0s): Close-up of the phone held in hand ("VOICEMAIL GREETING")
#                        with animated yellow audio bars vibrating to simulated voice
# ------------------------------------------------------------------------------

func _enter_shot_3() -> void:
	_active_shot = 3
	# Keep elderly man out of direct foreground occlusion during tight close-up
	character_rig.visible = false
	phone_prop.set_in_hand(true)
	phone_prop.set_mode("voicemail")
	phone_prop.position = PHONE_CLOSEUP_POS
	phone_prop.rotation_degrees = PHONE_CLOSEUP_ROT


func _animate_shot_3(u: float, local_t: float) -> void:
	# Subtle handheld breathing motion on phone & camera
	var sway_x: float = sin(local_t * 1.4) * 0.0045
	var sway_y: float = cos(local_t * 1.1) * 0.0035
	phone_prop.position = PHONE_CLOSEUP_POS + Vector3(sway_x, sway_y, 0.0)
	phone_prop.rotation_degrees = Vector3(sin(local_t * 0.9) * 1.2, cos(local_t * 0.7) * 1.8, 1.5)

	var eased: float = _smoothstep(u)
	var cam_z: float = lerpf(0.93, 0.87, eased)
	var cam_pos := Vector3(PHONE_CLOSEUP_POS.x + sway_x * 0.4, PHONE_CLOSEUP_POS.y + 0.004, cam_z)
	var look_target := phone_prop.position + Vector3(0.0, -0.005, 0.0)
	camera.fov = 34.0
	camera.look_at_from_position(cam_pos, look_target, Vector3.UP)


# ------------------------------------------------------------------------------
# Subtitles & PNG Sequence Export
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
