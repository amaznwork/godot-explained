extends Node3D
class_name LivingRoom3D
## Cozy moody nighttime 3D living room with dramatic warm spotlighting, muted wall/slate palette,
## beveled/rounded hardwood walnut furniture (#7a5236, roughness 0.85), short scalloped pleated
## valance curtain, snow-dusted dark pine trees + subtle falling snow/rain outside, and contact AO.

const TEX_WALLPAPER := preload("res://assets/textures/wallpaper_pattern.png")
const TEX_WOOD_PLANKS := preload("res://assets/textures/wood_planks.png")
const TEX_WALL_CLOCK := preload("res://assets/textures/wall_clock.png")
const TEX_WIFE_PORTRAIT := preload("res://assets/characters/wife_portrait.png")

@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var snow_particles: GPUParticles3D = $OutsideWindow/SnowParticles
@onready var room_geometry: Node3D = $RoomGeometry
@onready var furniture_root: Node3D = $Furniture
@onready var wall_decor_root: Node3D = $WallDecor
@onready var outside_root: Node3D = $OutsideWindow
@onready var pendant_lamp_root: Node3D = $PendantLamp

var portrait_world_position: Vector3 = Vector3(2.24, 1.94, -2.19)

var _walnut_mat: StandardMaterial3D
var _chair_walnut_mat: StandardMaterial3D


func _ready() -> void:
	if world_env != null and world_env.environment != null:
		var render_method: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "gl_compatibility"))
		if render_method == "forward_plus":
			world_env.environment.ssao_enabled = true
			world_env.environment.ssao_radius = 0.65
			world_env.environment.ssao_intensity = 1.8
			world_env.environment.ssao_power = 1.5

	# Muted walnut/oak wood (#7a5236) with high matte roughness (0.85)
	_walnut_mat = _make_triplanar_wood_mat(Color("#7a5236"), 0.85, 1.15)
	_chair_walnut_mat = _make_triplanar_wood_mat(Color("#845a3d"), 0.85, 1.35)

	_build_room_shell()
	_build_window_and_outside()
	_build_rounded_furniture()
	_build_wall_decor()
	_build_pendant_lamp()
	_build_contact_shadows()
	_setup_snow_particles()


func _build_room_shell() -> void:
	var rug_tex := _create_muted_vintage_rug_texture()

	# Muted warm-grey/cream upper walls + muted slate-blue wainscoting (#4a5d73)
	var wall_mat := _make_matte_mat(Color(0.92, 0.90, 0.87), 0.94, TEX_WALLPAPER, Vector3(4.0, 2.4, 1.0))
	var wainscot_mat := _make_matte_mat(Color("#4a5d73"), 0.88)
	var trim_mat := _make_matte_mat(Color("#3a4a5c"), 0.84)
	var floor_mat := _make_matte_mat(Color(0.86, 0.78, 0.72), 0.84, TEX_WOOD_PLANKS, Vector3(3.4, 3.4, 1.0))
	var ceiling_mat := _make_matte_mat(Color(0.74, 0.71, 0.67), 0.96)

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

	# Slate-blue wainscoting (#4a5d73) with beveled chair rail & baseboard
	_add_box(room_geometry, "WainscotBack", Vector3(6.4, 0.84, 0.04), Vector3(0.0, 0.42, -2.385), wainscot_mat)
	_add_beveled_box(room_geometry, "RailBack", Vector3(6.4, 0.06, 0.07), 0.015, Vector3(0.0, 0.855, -2.38), trim_mat)
	_add_beveled_box(room_geometry, "BaseboardBack", Vector3(6.4, 0.11, 0.06), 0.014, Vector3(0.0, 0.055, -2.38), trim_mat)

	_add_box(room_geometry, "WainscotLeft", Vector3(0.04, 0.84, 5.2), Vector3(-3.185, 0.42, 0.1), wainscot_mat)
	_add_box(room_geometry, "RailLeft", Vector3(0.065, 0.055, 5.2), Vector3(-3.18, 0.855, 0.1), trim_mat)

	_add_box(room_geometry, "WainscotRight", Vector3(0.04, 0.84, 5.2), Vector3(3.185, 0.42, 0.1), wainscot_mat)
	_add_box(room_geometry, "RailRight", Vector3(0.065, 0.055, 5.2), Vector3(3.18, 0.855, 0.1), trim_mat)

	# Kenney 3D Round Rug (rugRound.glb) with muted vintage woven palette
	var rug_mat := StandardMaterial3D.new()
	rug_mat.albedo_texture = rug_tex
	rug_mat.roughness = 0.96
	rug_mat.uv1_triplanar = true
	rug_mat.uv1_scale = Vector3(0.34, 0.34, 0.34)
	rug_mat.uv1_offset = Vector3(0.5, 0.0, 0.5)
	_spawn_glb_centered(
		room_geometry,
		"CircularRugGLB",
		"res://assets/models/rugRound.glb",
		Vector3(0.05, 0.004, -0.65),
		Vector3(3.15, 1.4, 3.15),
		Vector3.ZERO,
		rug_mat
	)


func _build_window_and_outside() -> void:
	var frame_mat := _walnut_mat
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.60, 0.74, 0.92, 0.14)
	glass_mat.albedo_texture = _create_window_raindrops_texture()
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.14
	glass_mat.metallic = 0.05

	var win_cx: float = 0.25
	var win_cy: float = 1.625
	var win_w: float = 2.0
	var win_h: float = 1.45
	var win_z: float = -2.42

	# Rounded/beveled walnut window casing & sill
	_add_beveled_box(room_geometry, "WinFrameTop", Vector3(win_w + 0.20, 0.095, 0.18), 0.018, Vector3(win_cx, win_cy + win_h * 0.5 + 0.02, win_z), frame_mat)
	_add_beveled_box(room_geometry, "WinFrameBottom", Vector3(win_w + 0.26, 0.085, 0.24), 0.020, Vector3(win_cx, win_cy - win_h * 0.5 - 0.02, win_z + 0.04), frame_mat)
	_add_beveled_box(room_geometry, "WinFrameLeft", Vector3(0.095, win_h + 0.08, 0.18), 0.018, Vector3(win_cx - win_w * 0.5 - 0.02, win_cy, win_z), frame_mat)
	_add_beveled_box(room_geometry, "WinFrameRight", Vector3(0.095, win_h + 0.08, 0.18), 0.018, Vector3(win_cx + win_w * 0.5 + 0.02, win_cy, win_z), frame_mat)
	_add_beveled_box(room_geometry, "WinMullionV", Vector3(0.046, win_h, 0.06), 0.010, Vector3(win_cx, win_cy, win_z - 0.02), frame_mat)
	_add_beveled_box(room_geometry, "WinMullionH", Vector3(win_w, 0.046, 0.06), 0.010, Vector3(win_cx, win_cy + 0.05, win_z - 0.02), frame_mat)

	# Dark glass pane with subtle raindrop/frost bokeh texture
	var glass_inst := MeshInstance3D.new()
	glass_inst.name = "WindowGlass"
	var glass_quad := QuadMesh.new()
	glass_quad.size = Vector2(win_w, win_h)
	glass_inst.mesh = glass_quad
	glass_inst.material_override = glass_mat
	glass_inst.position = Vector3(win_cx, win_cy, win_z - 0.04)
	glass_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room_geometry.add_child(glass_inst)

	# Short Top Valance Curtain (cenefa superior corta) with smooth wavy cylindrical pleats in muted red & cream
	var plaid_tex := _create_muted_valance_plaid_texture()
	var valance_mat := StandardMaterial3D.new()
	valance_mat.albedo_texture = plaid_tex
	valance_mat.roughness = 0.94
	valance_mat.uv1_triplanar = true
	valance_mat.uv1_scale = Vector3(2.4, 2.4, 2.4)

	var rod_mat := _make_matte_mat(Color(0.20, 0.15, 0.12), 0.65)
	var rod := MeshInstance3D.new()
	rod.name = "CurtainRod"
	var rod_cyl := CylinderMesh.new()
	rod_cyl.top_radius = 0.016
	rod_cyl.bottom_radius = 0.016
	rod_cyl.height = 2.38
	rod.mesh = rod_cyl
	rod.material_override = rod_mat
	rod.position = Vector3(win_cx, 2.44, -2.31)
	rod.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	room_geometry.add_child(rod)

	# Rounded finials at ends of curtain rod
	for side in [-1.0, 1.0]:
		var finial := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.028
		sm.height = 0.056
		finial.mesh = sm
		finial.material_override = rod_mat
		finial.position = Vector3(win_cx + side * 1.20, 2.44, -2.31)
		room_geometry.add_child(finial)

	# Soft wavy pleated short top valance (only ~24cm tall, scalloped wave bottom, NO bulky side blocks)
	var wave_count: int = 19
	for i in range(wave_count):
		var u: float = float(i) / float(wave_count - 1)
		var px: float = lerpf(win_cx - 1.08, win_cx + 1.08, u)
		var wave_z: float = -2.295 + sin(u * TAU * 4.5) * 0.026
		var scallop_h: float = 0.21 + 0.055 * (0.5 + 0.5 * cos(u * TAU * 3.0))
		var pleat := MeshInstance3D.new()
		pleat.name = "ValanceWave_%d" % i
		var cm := CapsuleMesh.new()
		cm.radius = 0.068
		cm.height = scallop_h + 0.08
		cm.radial_segments = 16
		pleat.mesh = cm
		pleat.material_override = valance_mat
		pleat.scale = Vector3(1.15, 1.0, 0.52)
		pleat.position = Vector3(px, 2.42 - scallop_h * 0.45, wave_z)
		room_geometry.add_child(pleat)

	# Outside deep midnight blue-indigo night sky backdrop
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
	sky_inst.position = Vector3(0.25, 1.75, -5.6)
	outside_root.add_child(sky_inst)

	# Dark tiered snow-dusted pine tree silhouettes outside the window
	var pine_dark_mat := StandardMaterial3D.new()
	pine_dark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pine_dark_mat.albedo_color = Color(0.04, 0.06, 0.12, 1.0)
	var pine_snow_mat := StandardMaterial3D.new()
	pine_snow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pine_snow_mat.albedo_color = Color(0.18, 0.25, 0.38, 0.88)

	var pine_specs := [
		{ "pos": Vector3(-1.05, 0.55, -4.2), "scale": 1.05 },
		{ "pos": Vector3(-0.32, 0.62, -4.6), "scale": 1.18 },
		{ "pos": Vector3(0.55, 0.50, -4.8), "scale": 0.95 },
		{ "pos": Vector3(1.18, 0.58, -4.3), "scale": 1.12 },
		{ "pos": Vector3(1.85, 0.65, -4.7), "scale": 1.08 },
	]
	for i in range(pine_specs.size()):
		var spec: Dictionary = pine_specs[i]
		var tree := Node3D.new()
		tree.name = "SnowPine_%d" % i
		tree.position = spec["pos"]
		var sc: float = spec["scale"]
		tree.scale = Vector3(sc, sc, sc)
		outside_root.add_child(tree)

		# Three layered spruce bough tiers + subtle moonlit snow caps on each tier
		for tier in range(3):
			var ty: float = 0.45 + float(tier) * 0.42
			var rad: float = 0.42 - float(tier) * 0.095
			var h: float = 0.68 - float(tier) * 0.08
			var bough := MeshInstance3D.new()
			var bm := CylinderMesh.new()
			bm.top_radius = 0.015
			bm.bottom_radius = rad
			bm.height = h
			bm.radial_segments = 14
			bough.mesh = bm
			bough.material_override = pine_dark_mat
			bough.position = Vector3(0.0, ty, 0.0)
			tree.add_child(bough)

			var cap := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.014
			cm.bottom_radius = rad * 0.62
			cm.height = h * 0.44
			cm.radial_segments = 14
			cap.mesh = cm
			cap.material_override = pine_snow_mat
			cap.position = Vector3(0.0, ty + h * 0.28, 0.02)
			tree.add_child(cap)


func _build_rounded_furniture() -> void:
	# 1. Smoothed Beveled Walnut Dining Table (#7a5236, roughness 0.85, tabletop Y = 0.76m)
	var table := Node3D.new()
	table.name = "RoundedWalnutTable"
	table.position = Vector3(0.10, 0.0, -0.85)
	furniture_root.add_child(table)

	# Beveled thick tabletop slab
	_add_beveled_box(table, "TableTop", Vector3(1.36, 0.062, 0.82), 0.022, Vector3(0.0, 0.735, 0.0), _walnut_mat)
	# Rounded under-apron rails
	_add_beveled_box(table, "ApronFront", Vector3(1.16, 0.072, 0.036), 0.010, Vector3(0.0, 0.675, 0.31), _walnut_mat)
	_add_beveled_box(table, "ApronBack", Vector3(1.16, 0.072, 0.036), 0.010, Vector3(0.0, 0.675, -0.31), _walnut_mat)
	_add_beveled_box(table, "ApronLeft", Vector3(0.036, 0.072, 0.62), 0.010, Vector3(-0.56, 0.675, 0.0), _walnut_mat)
	_add_beveled_box(table, "ApronRight", Vector3(0.036, 0.072, 0.62), 0.010, Vector3(0.56, 0.675, 0.0), _walnut_mat)
	# Turned tapered wooden legs + lower stretcher rail
	for lx in [-0.55, 0.55]:
		for lz in [-0.30, 0.30]:
			_add_tapered_cylinder(table, "TableLeg", 0.034, 0.024, 0.71, Vector3(lx, 0.355, lz), _walnut_mat)
	_add_tapered_cylinder(table, "StretcherL", 0.015, 0.015, 0.60, Vector3(-0.55, 0.16, 0.0), _walnut_mat, Vector3(90.0, 0.0, 0.0))
	_add_tapered_cylinder(table, "StretcherR", 0.015, 0.015, 0.60, Vector3(0.55, 0.16, 0.0), _walnut_mat, Vector3(90.0, 0.0, 0.0))

	# Matte stoneware coffee mug with curved handle on the walnut table
	var mug_mat := _make_matte_mat(Color(0.84, 0.79, 0.72), 0.58)
	var mug := Node3D.new()
	mug.name = "CoffeeMug"
	mug.position = Vector3(-0.24, 0.766, -0.98)
	furniture_root.add_child(mug)
	_add_tapered_cylinder(mug, "MugBody", 0.042, 0.037, 0.094, Vector3(0.0, 0.047, 0.0), mug_mat)
	var handle := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.018
	tm.outer_radius = 0.030
	handle.mesh = tm
	handle.material_override = mug_mat
	handle.position = Vector3(0.042, 0.050, 0.0)
	handle.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	mug.add_child(handle)

	# 2. Left Beveled & Turned Hardwood Chair (for the elderly man, seat top at Y = 0.46m)
	var left_chair := _create_rounded_wooden_chair("LeftChair", _chair_walnut_mat)
	left_chair.position = Vector3(-0.85, 0.0, -0.85)
	left_chair.rotation_degrees = Vector3(0.0, 82.0, 0.0)
	furniture_root.add_child(left_chair)

	# 3. Right Beveled & Turned Hardwood Chair + Muted Cozy Mustard Sweater
	var right_chair := _create_rounded_wooden_chair("RightChair", _chair_walnut_mat)
	right_chair.position = Vector3(1.02, 0.0, -0.82)
	right_chair.rotation_degrees = Vector3(0.0, -72.0, 0.0)
	furniture_root.add_child(right_chair)

	var sweater_mat := _make_matte_mat(Color("#b58f3b"), 0.96)
	var sweater := Node3D.new()
	sweater.name = "YellowSweater"
	sweater.position = Vector3(0.0, 0.95, -0.19)
	right_chair.add_child(sweater)

	var top_roll := MeshInstance3D.new()
	var roll_cap := CapsuleMesh.new()
	roll_cap.radius = 0.062
	roll_cap.height = 0.44
	top_roll.mesh = roll_cap
	top_roll.material_override = sweater_mat
	top_roll.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	top_roll.position = Vector3(0.0, 0.03, 0.0)
	sweater.add_child(top_roll)

	var front_panel := _add_beveled_box(sweater, "SweaterFront", Vector3(0.40, 0.34, 0.048), 0.018, Vector3(0.0, -0.15, 0.042), sweater_mat)
	front_panel.rotation_degrees = Vector3(-5.0, 0.0, 0.0)
	var back_panel := _add_beveled_box(sweater, "SweaterBack", Vector3(0.41, 0.38, 0.048), 0.018, Vector3(0.0, -0.17, -0.045), sweater_mat)
	back_panel.rotation_degrees = Vector3(6.0, 0.0, 0.0)

	for side in [-1.0, 1.0]:
		var sleeve := MeshInstance3D.new()
		var sl_cap := CapsuleMesh.new()
		sl_cap.radius = 0.046
		sl_cap.height = 0.38
		sleeve.mesh = sl_cap
		sleeve.material_override = sweater_mat
		sleeve.position = Vector3(side * 0.21, -0.17, 0.02)
		sleeve.rotation_degrees = Vector3(-10.0, 0.0, side * 12.0)
		sweater.add_child(sleeve)

	# 4. Muted Off-White Cast-Iron Radiator built from Kenney paneling.glb
	var rad_mat := _make_matte_mat(Color(0.76, 0.75, 0.73), 0.68)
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

	# 5. Potted plant, low bookcase, and vintage radio in back-right corner (in cozy penumbra)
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
		_walnut_mat
	)
	_spawn_glb_centered(
		furniture_root,
		"VintageRadioGLB",
		"res://assets/models/radio.glb",
		Vector3(1.88, 0.74, -2.05),
		Vector3(1.15, 1.15, 1.15),
		Vector3(0.0, -12.0, 0.0)
	)


func _create_rounded_wooden_chair(chair_name: String, mat: Material) -> Node3D:
	var chair := Node3D.new()
	chair.name = chair_name
	# Beveled wooden seat (top surface at Y = 0.46m)
	_add_beveled_box(chair, "Seat", Vector3(0.47, 0.052, 0.45), 0.020, Vector3(0.0, 0.434, 0.0), mat)
	# Turned wooden legs
	for lx in [-0.185, 0.185]:
		for lz in [-0.175, 0.175]:
			_add_tapered_cylinder(chair, "Leg", 0.023, 0.017, 0.43, Vector3(lx, 0.215, lz), mat)
	# Side stretchers
	_add_tapered_cylinder(chair, "StretcherL", 0.011, 0.011, 0.35, Vector3(-0.185, 0.15, 0.0), mat, Vector3(90.0, 0.0, 0.0))
	_add_tapered_cylinder(chair, "StretcherR", 0.011, 0.011, 0.35, Vector3(0.185, 0.15, 0.0), mat, Vector3(90.0, 0.0, 0.0))
	# Rounded backrest posts
	_add_tapered_cylinder(chair, "BackPostL", 0.020, 0.022, 0.54, Vector3(-0.19, 0.72, -0.195), mat, Vector3(-4.0, 0.0, 0.0))
	_add_tapered_cylinder(chair, "BackPostR", 0.020, 0.022, 0.54, Vector3(0.19, 0.72, -0.195), mat, Vector3(-4.0, 0.0, 0.0))
	# Soft rounded crest rail & turned vertical spindles
	var top_rail := MeshInstance3D.new()
	var rc := CapsuleMesh.new()
	rc.radius = 0.030
	rc.height = 0.46
	top_rail.mesh = rc
	top_rail.material_override = mat
	top_rail.position = Vector3(0.0, 0.96, -0.21)
	top_rail.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	chair.add_child(top_rail)

	_add_beveled_box(chair, "MidRail", Vector3(0.39, 0.048, 0.026), 0.010, Vector3(0.0, 0.72, -0.195), mat)
	for sx in [-0.10, 0.0, 0.10]:
		_add_tapered_cylinder(chair, "Spindle", 0.012, 0.012, 0.48, Vector3(sx, 0.70, -0.198), mat, Vector3(-4.0, 0.0, 0.0))
	return chair


func _build_wall_decor() -> void:
	var frame_wood_mat := _make_triplanar_wood_mat(Color("#69462e"), 0.84, 1.8)

	# 1. Round Wall Clock showing 6:00 (wall_clock.png)
	var clock_root := Node3D.new()
	clock_root.name = "WallClock"
	clock_root.position = Vector3(-1.58, 2.06, -2.36)
	wall_decor_root.add_child(clock_root)

	var clock_body := MeshInstance3D.new()
	var body_cyl := CylinderMesh.new()
	body_cyl.top_radius = 0.245
	body_cyl.bottom_radius = 0.245
	body_cyl.height = 0.052
	body_cyl.radial_segments = 48
	clock_body.mesh = body_cyl
	clock_body.material_override = frame_wood_mat
	clock_body.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	clock_root.add_child(clock_body)

	var clock_face := Sprite3D.new()
	clock_face.name = "ClockFaceSprite"
	clock_face.texture = TEX_WALL_CLOCK
	clock_face.pixel_size = 0.000248
	clock_face.shaded = true
	clock_face.transparent = true
	clock_face.position = Vector3(0.0, 0.0, 0.028)
	clock_root.add_child(clock_face)

	# 2. Beveled Walnut Wall Shelf + Kenney 3D Books (books.glb)
	var shelf_root := Node3D.new()
	shelf_root.name = "WallShelf"
	shelf_root.position = Vector3(2.02, 1.62, -2.23)
	wall_decor_root.add_child(shelf_root)

	_add_beveled_box(shelf_root, "ShelfPlank", Vector3(1.18, 0.052, 0.28), 0.015, Vector3(0.0, 0.026, 0.0), _walnut_mat)
	_add_beveled_box(shelf_root, "BracketL", Vector3(0.044, 0.16, 0.21), 0.010, Vector3(-0.44, -0.075, -0.02), _walnut_mat)
	_add_beveled_box(shelf_root, "BracketR", Vector3(0.044, 0.16, 0.21), 0.010, Vector3(0.44, -0.075, -0.02), _walnut_mat)

	_spawn_glb_centered(
		shelf_root,
		"BooksClusterA",
		"res://assets/models/books.glb",
		Vector3(-0.36, 0.052, 0.0),
		Vector3(2.05, 2.35, 1.95),
		Vector3(0.0, 4.0, 0.0)
	)
	_spawn_glb_centered(
		shelf_root,
		"BooksClusterB",
		"res://assets/models/books.glb",
		Vector3(-0.14, 0.052, 0.01),
		Vector3(1.65, 2.05, 1.85),
		Vector3(0.0, -8.0, 0.0)
	)

	# 3. Beveled Wooden Framed Portrait of the Wife
	var portrait_frame := Node3D.new()
	portrait_frame.name = "WifePortraitFrame"
	portrait_frame.position = Vector3(0.22, 0.295, 0.04)
	portrait_frame.rotation_degrees = Vector3(-5.0, -10.0, 0.0)
	shelf_root.add_child(portrait_frame)

	var fw: float = 0.40
	var fh: float = 0.42
	_add_box(portrait_frame, "Backing", Vector3(fw, fh, 0.022), Vector3(0.0, 0.0, -0.012), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailTop", Vector3(fw + 0.045, 0.036, 0.036), 0.010, Vector3(0.0, fh * 0.5 + 0.008, 0.0), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailBot", Vector3(fw + 0.045, 0.036, 0.036), 0.010, Vector3(0.0, -fh * 0.5 - 0.008, 0.0), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailLeft", Vector3(0.036, fh + 0.02, 0.036), 0.010, Vector3(-fw * 0.5 - 0.008, 0.0, 0.0), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailRight", Vector3(0.036, fh + 0.02, 0.036), 0.010, Vector3(fw * 0.5 + 0.008, 0.0, 0.0), frame_wood_mat)

	var portrait_mesh := MeshInstance3D.new()
	portrait_mesh.name = "WifePortraitArt"
	var p_quad := QuadMesh.new()
	p_quad.size = Vector2(fw - 0.02, fh - 0.02)
	portrait_mesh.mesh = p_quad
	var p_mat := StandardMaterial3D.new()
	p_mat.albedo_texture = TEX_WIFE_PORTRAIT
	p_mat.roughness = 0.72
	p_mat.emission_enabled = true
	p_mat.emission_texture = TEX_WIFE_PORTRAIT
	p_mat.emission_energy_multiplier = 0.22
	p_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	portrait_mesh.material_override = p_mat
	portrait_mesh.position = Vector3(0.0, 0.0, 0.004)
	portrait_frame.add_child(portrait_mesh)

	portrait_world_position = shelf_root.position + portrait_frame.position


func _build_pendant_lamp() -> void:
	# Smooth dome-shaped vintage hanging pendant lamp with warm glowing bulb inside
	var cord_mat := _make_matte_mat(Color(0.10, 0.09, 0.08), 0.85)
	_add_tapered_cylinder(pendant_lamp_root, "Cord", 0.007, 0.007, 0.58, Vector3(0.0, -0.29, 0.0), cord_mat)

	var shade_mat := StandardMaterial3D.new()
	shade_mat.albedo_color = Color(0.82, 0.68, 0.50, 1.0)
	shade_mat.roughness = 0.76
	shade_mat.emission_enabled = true
	shade_mat.emission = Color(1.0, 0.64, 0.28, 1.0)
	shade_mat.emission_energy_multiplier = 1.35
	_add_tapered_cylinder(pendant_lamp_root, "LampShadeDome", 0.075, 0.27, 0.22, Vector3(0.0, -0.64, 0.0), shade_mat)

	var bulb := MeshInstance3D.new()
	bulb.name = "WarmBulb"
	var sm := SphereMesh.new()
	sm.radius = 0.055
	sm.height = 0.11
	bulb.mesh = sm
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb_mat.albedo_color = Color(1.4, 1.05, 0.65, 1.0)
	bulb.material_override = bulb_mat
	bulb.position = Vector3(0.0, -0.71, 0.0)
	pendant_lamp_root.add_child(bulb)


func _build_contact_shadows() -> void:
	var shadow_tex := _create_contact_shadow_texture()
	var ao_root := Node3D.new()
	ao_root.name = "ContactShadowsAO"
	room_geometry.add_child(ao_root)

	_add_contact_shadow(ao_root, "TableAO", Vector3(0.10, 0.012, -0.85), Vector2(1.80, 1.20), 0.26, shadow_tex)
	_add_contact_shadow(ao_root, "LeftChairAO", Vector3(-0.85, 0.013, -0.85), Vector2(0.80, 0.80), 0.28, shadow_tex)
	_add_contact_shadow(ao_root, "RightChairAO", Vector3(1.02, 0.013, -0.82), Vector2(0.80, 0.80), 0.28, shadow_tex)
	_add_contact_shadow(ao_root, "BookcaseAO", Vector3(1.88, 0.011, -2.05), Vector2(0.98, 0.58), 0.30, shadow_tex)
	_add_contact_shadow(ao_root, "PlantAO", Vector3(2.48, 0.011, -1.95), Vector2(0.58, 0.58), 0.28, shadow_tex)
	_add_contact_shadow(ao_root, "RadiatorAO", Vector3(-1.78, 0.011, -2.23), Vector2(0.94, 0.38), 0.28, shadow_tex)

	# Tabletop contact shadows under coffee mug & phone stand
	_add_contact_shadow(ao_root, "MugAO", Vector3(-0.24, 0.768, -0.98), Vector2(0.19, 0.19), 0.38, shadow_tex)
	_add_contact_shadow(ao_root, "PhoneStandAO", Vector3(-0.04, 0.768, -0.78), Vector2(0.24, 0.22), 0.38, shadow_tex)

	# Baseboard floor-wall ambient occlusion crease
	_add_contact_shadow(ao_root, "BackWallCreaseAO", Vector3(0.0, 0.010, -2.24), Vector2(6.2, 0.55), 0.25, shadow_tex)


func _setup_snow_particles() -> void:
	if snow_particles == null:
		return
	var proc_mat := ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(2.2, 0.25, 0.85)
	proc_mat.direction = Vector3(0.22, -1.0, 0.0)
	proc_mat.spread = 14.0
	proc_mat.gravity = Vector3(0.08, -0.35, 0.0)
	proc_mat.initial_velocity_min = 0.42
	proc_mat.initial_velocity_max = 0.85
	proc_mat.scale_min = 0.45
	proc_mat.scale_max = 1.05
	proc_mat.color = Color(0.84, 0.90, 1.0, 0.72)
	snow_particles.process_material = proc_mat

	var flake_quad := QuadMesh.new()
	flake_quad.size = Vector2(0.036, 0.052)
	var flake_mat := StandardMaterial3D.new()
	flake_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flake_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	flake_mat.albedo_texture = _create_snowflake_texture()
	flake_quad.material = flake_mat

	snow_particles.draw_pass_1 = flake_quad
	snow_particles.amount = 180
	snow_particles.lifetime = 5.5
	snow_particles.preprocess = 4.5
	snow_particles.emitting = true


# ------------------------------------------------------------------------------
# Beveled / Rounded Geometry Generators
# ------------------------------------------------------------------------------

func _add_beveled_box(parent: Node3D, node_name: String, size: Vector3, bevel: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = _create_beveled_box_mesh(size, bevel)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _create_beveled_box_mesh(size: Vector3, bevel: float) -> ArrayMesh:
	## Creates a smoothly beveled rectangular prism by subdividing a rounded box surface
	## with chamfered corners and smooth vertex normals so wood edges catch soft light.
	var b: float = clampf(bevel, 0.002, minf(minf(size.x, size.y), size.z) * 0.38)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var ix: float = hx - b
	var iy: float = hy - b
	var iz: float = hz - b

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Build a smooth 4x4x4 beveled superellipsoid-like rounded box grid on each of the 6 faces
	var segs: int = 3
	var faces := [
		[Vector3.RIGHT, Vector3.UP, Vector3.BACK],      # +Z
		[Vector3.LEFT, Vector3.UP, Vector3.FORWARD],    # -Z
		[Vector3.FORWARD, Vector3.UP, Vector3.RIGHT],   # +X
		[Vector3.BACK, Vector3.UP, Vector3.LEFT],       # -X
		[Vector3.RIGHT, Vector3.FORWARD, Vector3.UP],   # +Y
		[Vector3.RIGHT, Vector3.BACK, Vector3.DOWN],    # -Y
	]
	var inner := Vector3(ix, iy, iz)

	for f in faces:
		var u_axis: Vector3 = f[0]
		var v_axis: Vector3 = f[1]
		var n_axis: Vector3 = f[2]
		var grid: Array = []
		for j in range(segs + 1):
			var row: Array = []
			var tv: float = -1.0 + 2.0 * float(j) / float(segs)
			for i in range(segs + 1):
				var tu: float = -1.0 + 2.0 * float(i) / float(segs)
				var raw: Vector3 = u_axis * tu + v_axis * tv + n_axis
				var sx: float = signf(raw.x)
				var sy: float = signf(raw.y)
				var sz: float = signf(raw.z)
				var core := Vector3(sx * inner.x, sy * inner.y, sz * inner.z)
				# Smooth spherical corner pushout along normalized edge direction
				var edge_dir := Vector3(
					raw.x if absf(raw.x) > 0.5 else 0.0,
					raw.y if absf(raw.y) > 0.5 else 0.0,
					raw.z if absf(raw.z) > 0.5 else 0.0
				).normalized()
				var pos: Vector3 = core + edge_dir * b
				# Keep interior face points flat on outer plane
				if absf(tu) < 0.999 and absf(tv) < 0.999:
					var flat_pos := Vector3(
						(u_axis.x * tu + v_axis.x * tv) * inner.x + n_axis.x * hx,
						(u_axis.y * tu + v_axis.y * tv) * inner.y + n_axis.y * hy,
						(u_axis.z * tu + v_axis.z * tv) * inner.z + n_axis.z * hz
					)
					pos = flat_pos
				row.append(pos)
			grid.append(row)

		for j in range(segs):
			for i in range(segs):
				var p00: Vector3 = grid[j][i]
				var p10: Vector3 = grid[j][i + 1]
				var p11: Vector3 = grid[j + 1][i + 1]
				var p01: Vector3 = grid[j + 1][i]
				st.set_smooth_group(0)
				st.add_vertex(p00)
				st.add_vertex(p11)
				st.add_vertex(p10)
				st.set_smooth_group(0)
				st.add_vertex(p00)
				st.add_vertex(p01)
				st.add_vertex(p11)

	st.generate_normals()
	return st.commit()


func _add_tapered_cylinder(
	parent: Node3D,
	node_name: String,
	top_r: float,
	bot_r: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = height
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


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
# Muted Vintage Accent Textures
# ------------------------------------------------------------------------------

func _create_muted_vintage_rug_texture() -> ImageTexture:
	var s := 256
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	# Muted heirloom woven tones (zero bright neon saturation)
	var palette := [
		Color("#6b4036"), # Dusty terracotta
		Color("#876f44"), # Muted antique ochre
		Color("#4a574b"), # Deep sage
		Color("#8d8374"), # Warm linen
		Color("#3f4e5e"), # Slate blue
	]
	var half: float = float(s) * 0.5
	for y in range(s):
		for x in range(s):
			var dx: float = (float(x) - half) / half
			var dy: float = (float(y) - half) / half
			var dist: float = sqrt(dx * dx + dy * dy)
			var ring_idx: int = int(floor(dist * 10.0)) % palette.size()
			var angle: float = atan2(dy, dx)
			var braid: float = 0.92 + 0.08 * sin(angle * 40.0 + dist * 42.0)
			var c: Color = palette[ring_idx]
			img.set_pixel(x, y, Color(c.r * braid, c.g * braid, c.b * braid, 1.0))
	return ImageTexture.create_from_image(img)


func _create_muted_valance_plaid_texture() -> ImageTexture:
	var s := 128
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var cream := Color("#cfc4b2")
	var red_soft := Color("#8f4b42")
	var red_deep := Color("#6b322c")
	for y in range(s):
		var row_band: bool = ((y / 16) % 2) == 0
		for x in range(s):
			var col_band: bool = ((x / 16) % 2) == 0
			var c: Color = red_deep if (row_band and col_band) else (red_soft if (row_band or col_band) else cream)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _create_window_raindrops_texture() -> ImageTexture:
	var s := 256
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.55, 0.70, 0.90, 0.14))
	# Deterministic subtle raindrops/frost beads on dark night window glass
	for i in range(48):
		var rx: int = (i * 53 + 17) % (s - 12) + 6
		var ry: int = (i * 97 + 29) % (s - 12) + 6
		var rad: float = 2.0 + float(i % 3)
		for dy in range(-5, 6):
			for dx in range(-4, 5):
				var d: float = sqrt(float(dx * dx) + float(dy * dy) * 0.65)
				if d < rad:
					var px: int = clampi(rx + dx, 0, s - 1)
					var py: int = clampi(ry + dy, 0, s - 1)
					var a: float = clampf(0.14 + (1.0 - d / rad) * 0.35, 0.0, 0.65)
					img.set_pixel(px, py, Color(0.75, 0.85, 0.98, a))
	return ImageTexture.create_from_image(img)


func _create_night_sky_texture() -> ImageTexture:
	var w := 128
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var top_col := Color(0.025, 0.04, 0.10, 1.0)
	var bot_col := Color(0.08, 0.13, 0.25, 1.0)
	for y in range(h):
		var t: float = float(y) / float(h - 1)
		var c: Color = top_col.lerp(bot_col, t)
		for x in range(w):
			img.set_pixel(x, y, c)
	var moon_c := Vector2(92.0, 32.0)
	for y in range(h):
		for x in range(w):
			var d: float = Vector2(float(x), float(y)).distance_to(moon_c)
			if d < 26.0:
				var glow: float = pow(1.0 - d / 26.0, 2.2) * 0.35
				var cur := img.get_pixel(x, y)
				img.set_pixel(x, y, cur.lerp(Color(0.72, 0.82, 0.96, 1.0), glow))
	return ImageTexture.create_from_image(img)


func _create_snowflake_texture() -> ImageTexture:
	var s := 32
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var half: float = float(s) * 0.5
	for y in range(s):
		for x in range(s):
			var d: float = Vector2(float(x) - half + 0.5, float(y) - half + 0.5).length() / half
			var alpha: float = clampf(1.0 - d * d, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.92, 0.96, 1.0, alpha))
	return ImageTexture.create_from_image(img)


func _add_contact_shadow(parent: Node3D, node_name: String, pos: Vector3, quad_size: Vector2, opacity: float, tex: Texture2D) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var qm := QuadMesh.new()
	qm.size = quad_size
	mi.mesh = qm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.03, 0.02, 0.02, opacity)
	mat.albedo_texture = tex
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _create_contact_shadow_texture() -> ImageTexture:
	var s := 64
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var half: float = float(s) * 0.5
	for y in range(s):
		for x in range(s):
			var dx: float = (float(x) - half + 0.5) / half
			var dy: float = (float(y) - half + 0.5) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var a: float = pow(clampf(1.0 - r, 0.0, 1.0), 1.85)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


# ------------------------------------------------------------------------------
# Material & Box Helpers
# ------------------------------------------------------------------------------

func _make_triplanar_wood_mat(tint: Color, roughness: float, scale_factor: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = TEX_WOOD_PLANKS
	mat.roughness = roughness
	mat.metallic = 0.0
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(scale_factor, scale_factor, scale_factor)
	return mat


func _make_matte_mat(color: Color, roughness: float = 0.90, tex: Texture2D = null, uv_scale: Vector3 = Vector3.ONE) -> StandardMaterial3D:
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
