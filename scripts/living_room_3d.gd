extends Node3D
class_name LivingRoom3D
## Stylized warm 3D living room powered by Kenney Furniture Kit CC0 (.glb) 3D models
## enhanced with procedural warm wood textures, soft shadows (OmniLight3D), ACES tonemapping,
## falling snow GPUParticles3D, 2D-driven wall clock (6:00), and framed wife portrait.

@onready var clock_viewport: SubViewport = $ClockViewport
@onready var portrait_viewport: SubViewport = $PortraitViewport
@onready var snow_particles: GPUParticles3D = $OutsideWindow/SnowParticles
@onready var room_geometry: Node3D = $RoomGeometry
@onready var furniture_root: Node3D = $Furniture
@onready var wall_decor_root: Node3D = $WallDecor
@onready var outside_root: Node3D = $OutsideWindow
@onready var pendant_lamp_root: Node3D = $PendantLamp

var portrait_world_position: Vector3 = Vector3(2.22, 1.94, -2.18)

var _warm_wood_tex: ImageTexture
var _warm_wood_mat: StandardMaterial3D
var _chair_wood_mat: StandardMaterial3D


func _ready() -> void:
	_warm_wood_tex = _create_warm_wood_texture()
	_warm_wood_mat = _make_triplanar_wood_mat(Color(0.86, 0.64, 0.44), 0.72, 1.6)
	_chair_wood_mat = _make_triplanar_wood_mat(Color(0.92, 0.72, 0.50), 0.74, 1.8)

	_build_room_shell()
	_build_window_and_outside()
	_build_furniture_from_kenney_glbs()
	_build_wall_decor_from_kenney_glbs()
	_build_pendant_lamp_from_glb()
	_setup_snow_particles()


func _build_room_shell() -> void:
	var wallpaper_tex := _create_wallpaper_texture()
	var floor_tex := _create_wood_floor_texture()
	var rug_tex := _create_multicolor_rug_texture()

	var wall_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, wallpaper_tex, Vector3(4.0, 2.5, 1.0))
	var wainscot_mat := _make_matte_mat(Color(0.36, 0.44, 0.50), 0.85)
	var trim_mat := _make_matte_mat(Color(0.28, 0.35, 0.41), 0.78)
	var floor_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.74, floor_tex, Vector3(4.0, 4.0, 1.0))
	var ceiling_mat := _make_matte_mat(Color(0.93, 0.89, 0.82), 0.95)

	# Floor & ceiling
	_add_box(room_geometry, "Floor", Vector3(6.4, 0.10, 5.2), Vector3(0.0, -0.05, 0.1), floor_mat)
	_add_box(room_geometry, "Ceiling", Vector3(6.4, 0.10, 5.2), Vector3(0.0, 3.25, 0.1), ceiling_mat)

	# Back wall with window cutout (X in [-0.75, 1.25], Y in [0.90, 2.35])
	_add_box(room_geometry, "BackWallLeft", Vector3(2.45, 3.2, 0.14), Vector3(-1.975, 1.6, -2.47), wall_mat)
	_add_box(room_geometry, "BackWallRight", Vector3(1.95, 3.2, 0.14), Vector3(2.225, 1.6, -2.47), wall_mat)
	_add_box(room_geometry, "BackWallTop", Vector3(2.0, 0.85, 0.14), Vector3(0.25, 2.775, -2.47), wall_mat)
	_add_box(room_geometry, "BackWallBottom", Vector3(2.0, 0.90, 0.14), Vector3(0.25, 0.45, -2.47), wall_mat)

	# Side & rear walls
	_add_box(room_geometry, "LeftWall", Vector3(0.14, 3.2, 5.2), Vector3(-3.27, 1.6, 0.1), wall_mat)
	_add_box(room_geometry, "RightWall", Vector3(0.14, 3.2, 5.2), Vector3(3.27, 1.6, 0.1), wall_mat)
	_add_box(room_geometry, "FrontWall", Vector3(6.4, 3.2, 0.14), Vector3(0.0, 1.6, 2.70), wall_mat)

	# Blue-grey wood wainscoting & chair rail
	_add_box(room_geometry, "WainscotBack", Vector3(6.4, 0.84, 0.04), Vector3(0.0, 0.42, -2.385), wainscot_mat)
	_add_box(room_geometry, "RailBack", Vector3(6.4, 0.055, 0.065), Vector3(0.0, 0.855, -2.38), trim_mat)
	_add_box(room_geometry, "BaseboardBack", Vector3(6.4, 0.11, 0.055), Vector3(0.0, 0.055, -2.38), trim_mat)

	_add_box(room_geometry, "WainscotLeft", Vector3(0.04, 0.84, 5.2), Vector3(-3.185, 0.42, 0.1), wainscot_mat)
	_add_box(room_geometry, "RailLeft", Vector3(0.065, 0.055, 5.2), Vector3(-3.18, 0.855, 0.1), trim_mat)

	_add_box(room_geometry, "WainscotRight", Vector3(0.04, 0.84, 5.2), Vector3(3.185, 0.42, 0.1), wainscot_mat)
	_add_box(room_geometry, "RailRight", Vector3(0.065, 0.055, 5.2), Vector3(3.18, 0.855, 0.1), trim_mat)

	# Kenney 3D Round Rug (rugRound.glb) with warm multicolor braided rug texture
	var rug_mat := StandardMaterial3D.new()
	rug_mat.albedo_texture = rug_tex
	rug_mat.roughness = 0.95
	rug_mat.uv1_triplanar = true
	rug_mat.uv1_scale = Vector3(0.34, 0.34, 0.34)
	rug_mat.uv1_offset = Vector3(0.5, 0.0, 0.5)
	_spawn_glb_centered(
		room_geometry,
		"CircularRugGLB",
		"res://assets/models/rugRound.glb",
		Vector3(0.05, 0.004, -0.65),
		Vector3(3.15, 1.5, 3.15),
		Vector3.ZERO,
		rug_mat
	)


func _build_window_and_outside() -> void:
	var frame_mat := _warm_wood_mat
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.68, 0.80, 0.95, 0.16)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.12
	glass_mat.metallic = 0.05

	var win_cx: float = 0.25
	var win_cy: float = 1.625
	var win_w: float = 2.0
	var win_h: float = 1.45
	var win_z: float = -2.42

	_add_box(room_geometry, "WinFrameTop", Vector3(win_w + 0.18, 0.09, 0.18), Vector3(win_cx, win_cy + win_h * 0.5 + 0.02, win_z), frame_mat)
	_add_box(room_geometry, "WinFrameBottom", Vector3(win_w + 0.24, 0.08, 0.24), Vector3(win_cx, win_cy - win_h * 0.5 - 0.02, win_z + 0.04), frame_mat)
	_add_box(room_geometry, "WinFrameLeft", Vector3(0.09, win_h + 0.08, 0.18), Vector3(win_cx - win_w * 0.5 - 0.02, win_cy, win_z), frame_mat)
	_add_box(room_geometry, "WinFrameRight", Vector3(0.09, win_h + 0.08, 0.18), Vector3(win_cx + win_w * 0.5 + 0.02, win_cy, win_z), frame_mat)
	_add_box(room_geometry, "WinMullionV", Vector3(0.045, win_h, 0.06), Vector3(win_cx, win_cy, win_z - 0.02), frame_mat)
	_add_box(room_geometry, "WinMullionH", Vector3(win_w, 0.045, 0.06), Vector3(win_cx, win_cy + 0.05, win_z - 0.02), frame_mat)

	var glass_inst := MeshInstance3D.new()
	glass_inst.name = "WindowGlass"
	var glass_quad := QuadMesh.new()
	glass_quad.size = Vector2(win_w, win_h)
	glass_inst.mesh = glass_quad
	glass_inst.material_override = glass_mat
	glass_inst.position = Vector3(win_cx, win_cy, win_z - 0.04)
	glass_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room_geometry.add_child(glass_inst)

	# Checkered top curtain valance & side panels
	var plaid_tex := _create_checkered_curtain_texture()
	var curtain_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, plaid_tex, Vector3(3.0, 1.0, 1.0))
	var rod_mat := _make_matte_mat(Color(0.24, 0.18, 0.14), 0.55)

	var rod := MeshInstance3D.new()
	rod.name = "CurtainRod"
	var rod_cyl := CylinderMesh.new()
	rod_cyl.top_radius = 0.018
	rod_cyl.bottom_radius = 0.018
	rod_cyl.height = 2.45
	rod.mesh = rod_cyl
	rod.material_override = rod_mat
	rod.position = Vector3(win_cx, 2.46, -2.31)
	rod.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	room_geometry.add_child(rod)

	var pleat_count: int = 11
	for i in range(pleat_count):
		var t: float = float(i) / float(pleat_count - 1)
		var px: float = lerpf(win_cx - 1.08, win_cx + 1.08, t)
		var pz: float = -2.29 + (0.018 if i % 2 == 0 else -0.014)
		var ph: float = 0.34 + (0.03 if i % 2 == 0 else 0.0)
		_add_box(room_geometry, "ValancePleat_%d" % i, Vector3(0.22, ph, 0.035), Vector3(px, 2.28, pz), curtain_mat)

	var side_curtain_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, plaid_tex, Vector3(0.8, 3.0, 1.0))
	_add_box(room_geometry, "CurtainLeft", Vector3(0.24, 1.48, 0.05), Vector3(win_cx - 1.04, 1.66, -2.30), side_curtain_mat)
	_add_box(room_geometry, "CurtainRight", Vector3(0.24, 1.48, 0.05), Vector3(win_cx + 1.04, 1.66, -2.30), side_curtain_mat)

	# Outside dark night sky backdrop & silhouettes
	var night_tex := _create_night_sky_texture()
	var sky_mat := StandardMaterial3D.new()
	sky_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky_mat.albedo_texture = night_tex
	var sky_inst := MeshInstance3D.new()
	sky_inst.name = "NightBackdrop"
	var sky_quad := QuadMesh.new()
	sky_quad.size = Vector2(7.5, 4.8)
	sky_inst.mesh = sky_quad
	sky_inst.material_override = sky_mat
	sky_inst.position = Vector3(0.25, 1.75, -5.4)
	outside_root.add_child(sky_inst)

	var pine_mat := StandardMaterial3D.new()
	pine_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pine_mat.albedo_color = Color(0.08, 0.13, 0.24, 1.0)
	var pine_positions := [
		Vector3(-1.1, 0.9, -4.3),
		Vector3(-0.35, 1.05, -4.6),
		Vector3(0.85, 0.95, -4.4),
		Vector3(1.65, 1.10, -4.7),
	]
	for i in range(pine_positions.size()):
		var cone := MeshInstance3D.new()
		cone.name = "DistantPine_%d" % i
		var cm := CylinderMesh.new()
		cm.top_radius = 0.02
		cm.bottom_radius = 0.42
		cm.height = 1.65
		cone.mesh = cm
		cone.material_override = pine_mat
		cone.position = pine_positions[i]
		outside_root.add_child(cone)


func _build_furniture_from_kenney_glbs() -> void:
	# 1. Kenney Wooden Table (table.glb) with warm wood texture, tabletop aligned at Y = 0.77m
	_spawn_glb_centered(
		furniture_root,
		"WoodenTableGLB",
		"res://assets/models/table.glb",
		Vector3(0.10, 0.0, -0.85),
		Vector3(1.65, 2.33, 1.75),
		Vector3.ZERO,
		_warm_wood_mat
	)

	# Cozy ceramic coffee mug on the table
	var mug_cream := _make_matte_mat(Color(0.94, 0.89, 0.80), 0.45)
	var mug := MeshInstance3D.new()
	mug.name = "CoffeeMug"
	var mug_mesh := CylinderMesh.new()
	mug_mesh.top_radius = 0.042
	mug_mesh.bottom_radius = 0.038
	mug_mesh.height = 0.095
	mug.mesh = mug_mesh
	mug.material_override = mug_cream
	mug.position = Vector3(-0.24, 0.818, -0.98)
	furniture_root.add_child(mug)

	# 2. Left Wooden Chair (Kenney chair.glb) for the elderly man
	_spawn_glb_centered(
		furniture_root,
		"LeftChairGLB",
		"res://assets/models/chair.glb",
		Vector3(-0.85, 0.0, -0.85),
		Vector3(2.25, 2.15, 2.25),
		Vector3(0.0, 82.0, 0.0),
		_chair_wood_mat
	)

	# 3. Right Wooden Chair (Kenney chair.glb) + wife's yellow sweater draped over backrest
	var right_chair := _spawn_glb_centered(
		furniture_root,
		"RightChairGLB",
		"res://assets/models/chair.glb",
		Vector3(1.02, 0.0, -0.82),
		Vector3(2.25, 2.15, 2.25),
		Vector3(0.0, -72.0, 0.0),
		_chair_wood_mat
	)

	var sweater_yellow := _make_matte_mat(Color(0.92, 0.73, 0.18), 0.94)
	var sweater := Node3D.new()
	sweater.name = "YellowSweater"
	sweater.position = Vector3(0.0, 0.96, -0.18)
	right_chair.add_child(sweater)

	var top_roll := MeshInstance3D.new()
	var roll_cap := CapsuleMesh.new()
	roll_cap.radius = 0.062
	roll_cap.height = 0.44
	top_roll.mesh = roll_cap
	top_roll.material_override = sweater_yellow
	top_roll.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	top_roll.position = Vector3(0.0, 0.03, 0.0)
	sweater.add_child(top_roll)

	var front_panel := _add_box(sweater, "SweaterFront", Vector3(0.40, 0.34, 0.045), Vector3(0.0, -0.15, 0.042), sweater_yellow)
	front_panel.rotation_degrees = Vector3(-5.0, 0.0, 0.0)
	var back_panel := _add_box(sweater, "SweaterBack", Vector3(0.41, 0.38, 0.045), Vector3(0.0, -0.17, -0.045), sweater_yellow)
	back_panel.rotation_degrees = Vector3(6.0, 0.0, 0.0)

	for side in [-1.0, 1.0]:
		var sleeve := MeshInstance3D.new()
		var sl_cap := CapsuleMesh.new()
		sl_cap.radius = 0.046
		sl_cap.height = 0.38
		sleeve.mesh = sl_cap
		sleeve.material_override = sweater_yellow
		sleeve.position = Vector3(side * 0.21, -0.17, 0.02)
		sleeve.rotation_degrees = Vector3(-10.0, 0.0, side * 12.0)
		sweater.add_child(sleeve)

	# 4. White Cast-Iron Radiator on the left wall built from Kenney paneling.glb fins
	var rad_mat := _make_matte_mat(Color(0.92, 0.90, 0.87), 0.55)
	var rad_root := Node3D.new()
	rad_root.name = "WhiteRadiatorGLB"
	rad_root.position = Vector3(-1.78, 0.0, -2.23)
	furniture_root.add_child(rad_root)
	var fin_count: int = 8
	for i in range(fin_count):
		var fx: float = (float(i) - float(fin_count - 1) * 0.5) * 0.088
		_spawn_glb_centered(
			rad_root,
			"RadiatorFin_%d" % i,
			"res://assets/models/paneling.glb",
			Vector3(fx, 0.06, 0.0),
			Vector3(0.28, 1.05, 1.45),
			Vector3(0.0, 90.0, 0.0),
			rad_mat
		)

	# 5. Cozy potted plant (Kenney pottedPlant.glb) & vintage radio on low bookcase in back-right corner
	_spawn_glb_centered(
		furniture_root,
		"PottedPlantGLB",
		"res://assets/models/pottedPlant.glb",
		Vector3(2.48, 0.0, -1.95),
		Vector3(1.55, 1.55, 1.55),
		Vector3(0.0, -25.0, 0.0)
	)
	_spawn_glb_centered(
		furniture_root,
		"LowBookcaseGLB",
		"res://assets/models/bookcaseOpenLow.glb",
		Vector3(1.88, 0.0, -2.05),
		Vector3(1.85, 1.85, 1.35),
		Vector3.ZERO,
		_warm_wood_mat
	)
	_spawn_glb_centered(
		furniture_root,
		"VintageRadioGLB",
		"res://assets/models/radio.glb",
		Vector3(1.88, 0.74, -2.05),
		Vector3(1.15, 1.15, 1.15),
		Vector3(0.0, -12.0, 0.0)
	)


func _build_wall_decor_from_kenney_glbs() -> void:
	var frame_wood_mat := _make_triplanar_wood_mat(Color(0.72, 0.50, 0.34), 0.70, 2.2)

	# 1. Round Wall Clock showing 6:00 (left-back wall above radiator)
	var clock_root := Node3D.new()
	clock_root.name = "WallClock"
	clock_root.position = Vector3(-1.62, 2.08, -2.36)
	wall_decor_root.add_child(clock_root)

	var clock_body := MeshInstance3D.new()
	var body_cyl := CylinderMesh.new()
	body_cyl.top_radius = 0.245
	body_cyl.bottom_radius = 0.245
	body_cyl.height = 0.055
	body_cyl.radial_segments = 48
	clock_body.mesh = body_cyl
	clock_body.material_override = frame_wood_mat
	clock_body.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	clock_root.add_child(clock_body)

	var clock_face := Sprite3D.new()
	clock_face.name = "ClockFaceSprite"
	clock_face.texture = clock_viewport.get_texture()
	clock_face.pixel_size = 0.00095
	clock_face.shaded = false
	clock_face.transparent = true
	clock_face.position = Vector3(0.0, 0.0, 0.030)
	clock_root.add_child(clock_face)

	# 2. Wall Shelf built from Kenney kitchenCabinetUpperLow.glb with warm wood texture
	var shelf_root := Node3D.new()
	shelf_root.name = "WallShelf"
	shelf_root.position = Vector3(2.02, 1.62, -2.23)
	wall_decor_root.add_child(shelf_root)

	_spawn_glb_centered(
		shelf_root,
		"ShelfUnitGLB",
		"res://assets/models/kitchenCabinetUpperLow.glb",
		Vector3(0.0, 0.0, 0.0),
		Vector3(2.70, 0.38, 1.35),
		Vector3.ZERO,
		_warm_wood_mat
	)

	# 3. Kenney 3D Books (books.glb) resting on the left side of the wall shelf
	_spawn_glb_centered(
		shelf_root,
		"BooksClusterA",
		"res://assets/models/books.glb",
		Vector3(-0.36, 0.076, 0.0),
		Vector3(2.05, 2.35, 1.95),
		Vector3(0.0, 4.0, 0.0)
	)
	_spawn_glb_centered(
		shelf_root,
		"BooksClusterB",
		"res://assets/models/books.glb",
		Vector3(-0.14, 0.076, 0.01),
		Vector3(1.65, 2.05, 1.85),
		Vector3(0.0, -8.0, 0.0)
	)

	# 4. Framed Portrait of the Wife resting on the right side of the shelf
	var portrait_frame := Node3D.new()
	portrait_frame.name = "WifePortraitFrame"
	portrait_frame.position = Vector3(0.22, 0.315, 0.04)
	portrait_frame.rotation_degrees = Vector3(-5.0, -10.0, 0.0)
	shelf_root.add_child(portrait_frame)

	var fw: float = 0.36
	var fh: float = 0.46
	_add_box(portrait_frame, "Backing", Vector3(fw, fh, 0.022), Vector3(0.0, 0.0, -0.012), frame_wood_mat)
	_add_box(portrait_frame, "RailTop", Vector3(fw + 0.04, 0.032, 0.034), Vector3(0.0, fh * 0.5 + 0.008, 0.0), frame_wood_mat)
	_add_box(portrait_frame, "RailBot", Vector3(fw + 0.04, 0.032, 0.034), Vector3(0.0, -fh * 0.5 - 0.008, 0.0), frame_wood_mat)
	_add_box(portrait_frame, "RailLeft", Vector3(0.032, fh + 0.02, 0.034), Vector3(-fw * 0.5 - 0.008, 0.0, 0.0), frame_wood_mat)
	_add_box(portrait_frame, "RailRight", Vector3(0.032, fh + 0.02, 0.034), Vector3(fw * 0.5 + 0.008, 0.0, 0.0), frame_wood_mat)

	var portrait_mesh := MeshInstance3D.new()
	portrait_mesh.name = "WifePortraitArt"
	var p_quad := QuadMesh.new()
	p_quad.size = Vector2(fw - 0.02, fh - 0.02)
	portrait_mesh.mesh = p_quad
	var p_mat := StandardMaterial3D.new()
	p_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p_mat.albedo_texture = portrait_viewport.get_texture()
	p_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	portrait_mesh.material_override = p_mat
	portrait_mesh.position = Vector3(0.0, 0.0, 0.004)
	portrait_frame.add_child(portrait_mesh)

	portrait_world_position = shelf_root.position + portrait_frame.position


func _build_pendant_lamp_from_glb() -> void:
	# Kenney Ceiling Pendant Lamp (lampSquareCeiling.glb) hanging from ceiling at Y = 3.20
	var lamp_mat := StandardMaterial3D.new()
	lamp_mat.albedo_color = Color(0.96, 0.88, 0.72, 1.0)
	lamp_mat.roughness = 0.80
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(1.0, 0.83, 0.55, 1.0)
	lamp_mat.emission_energy_multiplier = 0.45

	_spawn_glb_centered(
		pendant_lamp_root,
		"CeilingLampGLB",
		"res://assets/models/lampSquareCeiling.glb",
		Vector3(0.0, -0.62, 0.0),
		Vector3(2.8, 2.7, 2.8),
		Vector3.ZERO,
		lamp_mat
	)


func _setup_snow_particles() -> void:
	if snow_particles == null:
		return
	var proc_mat := ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(2.2, 0.25, 0.9)
	proc_mat.direction = Vector3(0.18, -1.0, 0.0)
	proc_mat.spread = 18.0
	proc_mat.gravity = Vector3(0.06, -0.25, 0.0)
	proc_mat.initial_velocity_min = 0.35
	proc_mat.initial_velocity_max = 0.72
	proc_mat.scale_min = 0.55
	proc_mat.scale_max = 1.25
	proc_mat.color = Color(0.96, 0.98, 1.0, 0.88)
	snow_particles.process_material = proc_mat

	var flake_quad := QuadMesh.new()
	flake_quad.size = Vector2(0.055, 0.055)
	var flake_mat := StandardMaterial3D.new()
	flake_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flake_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	flake_mat.albedo_texture = _create_snowflake_texture()
	flake_quad.material = flake_mat

	snow_particles.draw_pass_1 = flake_quad
	snow_particles.amount = 220
	snow_particles.lifetime = 6.5
	snow_particles.preprocess = 5.0
	snow_particles.emitting = true


# ------------------------------------------------------------------------------
# Kenney GLB Loader & Auto-Centering Helper
# ------------------------------------------------------------------------------

func _spawn_glb_centered(
	parent: Node3D,
	node_name: String,
	res_path: String,
	world_pos: Vector3,
	model_scale: Vector3,
	rot_deg: Vector3 = Vector3.ZERO,
	mat_override: Material = null
) -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = world_pos
	holder.rotation_degrees = rot_deg
	parent.add_child(holder)

	var packed := load(res_path) as PackedScene
	if packed == null:
		push_warning("Could not load GLB model: " + res_path)
		return holder

	var inst := packed.instantiate()
	var aabb := _get_combined_aabb(inst)
	var center := aabb.get_center()
	var offset := Vector3(-center.x, -aabb.position.y, -center.z)

	var inner := Node3D.new()
	inner.name = "ModelPivot"
	inner.scale = model_scale
	holder.add_child(inner)

	if inst is Node3D:
		(inst as Node3D).position = offset
	inner.add_child(inst)

	if mat_override != null:
		_apply_material_recursive(inst, mat_override)

	return holder


func _get_combined_aabb(node: Node, parent_xform: Transform3D = Transform3D.IDENTITY) -> AABB:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	var result := AABB()
	var has_aabb := false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		result = xform * (node as MeshInstance3D).mesh.get_aabb()
		has_aabb = true
	for child in node.get_children():
		var ca := _get_combined_aabb(child, xform)
		if ca.size != Vector3.ZERO:
			if has_aabb:
				result = result.merge(ca)
			else:
				result = ca
				has_aabb = true
	return result


func _apply_material_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_apply_material_recursive(child, mat)


# ------------------------------------------------------------------------------
# Procedural Texture Generators (Warm Wood, Wallpaper, Rug, Curtains, Night Sky)
# ------------------------------------------------------------------------------

func _create_warm_wood_texture() -> ImageTexture:
	var w := 256
	var h := 256
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var u: float = float(x) / float(w)
			var v: float = float(y) / float(h)
			var grain: float = sin(v * 68.0 + sin(u * 14.0) * 1.8) * 0.055
			var fine: float = sin(v * 180.0 + u * 12.0) * 0.02
			var knot: float = exp(-pow((u - 0.35) * 7.0, 2.0) - pow((v - 0.52) * 10.0, 2.0)) * -0.10
			var delta: float = grain + fine + knot
			var col := Color(
				clampf(0.58 + delta, 0.0, 1.0),
				clampf(0.37 + delta * 0.72, 0.0, 1.0),
				clampf(0.22 + delta * 0.48, 0.0, 1.0),
				1.0
			)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _create_wallpaper_texture() -> ImageTexture:
	var w := 128
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base := Color(0.95, 0.89, 0.79, 1.0)
	var stripe := Color(0.91, 0.84, 0.72, 1.0)
	var motif := Color(0.86, 0.78, 0.66, 1.0)

	for y in range(h):
		for x in range(w):
			var c: Color = stripe if ((x % 32) < 4) else base
			var dx: int = absi((x % 32) - 18)
			var dy: int = absi((y % 32) - 16)
			if dx + dy <= 4:
				c = motif
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _create_wood_floor_texture() -> ImageTexture:
	var w := 256
	var h := 256
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var plank_h := 32

	for y in range(h):
		var plank_idx: int = int(y / plank_h)
		var local_y: int = y % plank_h
		var plank_tint: float = 0.94 + float((plank_idx * 37) % 13) * 0.01
		for x in range(w):
			var seam_x: int = (x + plank_idx * 91) % 128
			var is_seam: bool = (local_y <= 1 or seam_x <= 1)
			var grain: float = sin(float(x) * 0.08 + float(plank_idx) * 2.1 + sin(float(y) * 0.35) * 1.4) * 0.035
			var col: Color
			if is_seam:
				col = Color(0.36, 0.22, 0.13, 1.0)
			else:
				col = Color(
					clampf(0.64 * plank_tint + grain, 0.0, 1.0),
					clampf(0.43 * plank_tint + grain * 0.7, 0.0, 1.0),
					clampf(0.26 * plank_tint + grain * 0.4, 0.0, 1.0),
					1.0
				)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _create_multicolor_rug_texture() -> ImageTexture:
	var s := 256
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var palette := [
		Color(0.76, 0.34, 0.26, 1.0),
		Color(0.90, 0.73, 0.28, 1.0),
		Color(0.46, 0.58, 0.46, 1.0),
		Color(0.92, 0.87, 0.77, 1.0),
		Color(0.36, 0.48, 0.58, 1.0),
	]
	var half: float = float(s) * 0.5
	for y in range(s):
		for x in range(s):
			var dx: float = (float(x) - half) / half
			var dy: float = (float(y) - half) / half
			var dist: float = sqrt(dx * dx + dy * dy)
			var ring_idx: int = int(floor(dist * 10.0)) % palette.size()
			var angle: float = atan2(dy, dx)
			var braid: float = 0.94 + 0.06 * sin(angle * 36.0 + dist * 40.0)
			var c: Color = palette[ring_idx]
			img.set_pixel(x, y, Color(c.r * braid, c.g * braid, c.b * braid, 1.0))
	return ImageTexture.create_from_image(img)


func _create_checkered_curtain_texture() -> ImageTexture:
	var s := 128
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var cream := Color(0.96, 0.92, 0.84, 1.0)
	var red_soft := Color(0.80, 0.40, 0.34, 1.0)
	var red_deep := Color(0.64, 0.24, 0.20, 1.0)

	for y in range(s):
		var row_band: bool = ((y / 16) % 2) == 0
		for x in range(s):
			var col_band: bool = ((x / 16) % 2) == 0
			var c: Color
			if row_band and col_band:
				c = red_deep
			elif row_band or col_band:
				c = red_soft
			else:
				c = cream
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _create_night_sky_texture() -> ImageTexture:
	var w := 128
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var top_col := Color(0.04, 0.08, 0.18, 1.0)
	var bot_col := Color(0.12, 0.21, 0.38, 1.0)
	for y in range(h):
		var t: float = float(y) / float(h - 1)
		var c: Color = top_col.lerp(bot_col, t)
		for x in range(w):
			img.set_pixel(x, y, c)
	var moon_c := Vector2(92.0, 32.0)
	for y in range(h):
		for x in range(w):
			var d: float = Vector2(float(x), float(y)).distance_to(moon_c)
			if d < 28.0:
				var glow: float = pow(1.0 - d / 28.0, 2.0) * 0.45
				var cur := img.get_pixel(x, y)
				img.set_pixel(x, y, cur.lerp(Color(0.85, 0.92, 1.0, 1.0), glow))
	return ImageTexture.create_from_image(img)


func _create_snowflake_texture() -> ImageTexture:
	var s := 32
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var half: float = float(s) * 0.5
	for y in range(s):
		for x in range(s):
			var d: float = Vector2(float(x) - half + 0.5, float(y) - half + 0.5).length() / half
			var alpha: float = clampf(1.0 - d * d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(img)


# ------------------------------------------------------------------------------
# Material & Geometry Helpers
# ------------------------------------------------------------------------------

func _make_triplanar_wood_mat(tint: Color, roughness: float, scale_factor: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = _warm_wood_tex
	mat.roughness = roughness
	mat.metallic = 0.0
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(scale_factor, scale_factor, scale_factor)
	return mat


func _make_matte_mat(color: Color, roughness: float = 0.88, tex: Texture2D = null, uv_scale: Vector3 = Vector3.ONE) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = 0.0
	if tex != null:
		mat.albedo_texture = tex
		mat.uv1_scale = uv_scale
	return mat


func _add_box(parent: Node3D, node_name: String, box_size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = box_size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
