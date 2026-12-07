extends Node3D
class_name PhoneProp
## 3D smartphone prop resting on a low oak table stand ("calling" mode) OR held close-up
## as the yellow-bordered illustrated phone cradled by the curved black stickman arm ("voicemail" mode).

const PhoneScreen2DScript = preload("res://scripts/phone_screen_2d.gd")

@onready var screen_viewport: SubViewport = $ScreenViewport
@onready var phone_screen_2d: PhoneScreen2DScript = $ScreenViewport/PhoneScreen2D
@onready var phone_pivot: Node3D = $PhonePivot
@onready var body_mesh: MeshInstance3D = $PhonePivot/BodyMesh
@onready var speaker_slot: MeshInstance3D = $PhonePivot/SpeakerSlot
@onready var screen_mesh: MeshInstance3D = $PhonePivot/ScreenMesh
@onready var table_stand: Node3D = $TableStand
@onready var hand_holder: Node3D = $PhonePivot/HandHolder

var _in_hand: bool = false


func _ready() -> void:
	_bind_screen_texture()
	set_in_hand(false)


func _bind_screen_texture() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.06, 1.04, 1.00, 1.0)
	mat.albedo_texture = screen_viewport.get_texture()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	screen_mesh.material_override = mat


func set_mode(mode: String) -> void:
	if phone_screen_2d != null:
		phone_screen_2d.set_mode(mode)


func set_in_hand(active: bool) -> void:
	_in_hand = active
	if table_stand != null:
		table_stand.visible = not active
	if body_mesh != null:
		body_mesh.visible = not active
	if speaker_slot != null:
		speaker_slot.visible = not active
	if hand_holder != null:
		hand_holder.visible = active
	if phone_pivot != null:
		if active:
			phone_pivot.position = Vector3(0.0, 0.0, 0.0)
			phone_pivot.rotation_degrees = Vector3(0.0, 0.0, 2.5)
			screen_mesh.scale = Vector3(1.18, 1.18, 1.0)
		else:
			phone_pivot.position = Vector3(0.0, 0.095, 0.0)
			phone_pivot.rotation_degrees = Vector3(-18.0, 0.0, 0.0)
			screen_mesh.scale = Vector3(1.0, 1.0, 1.0)
