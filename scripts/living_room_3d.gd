extends Node3D
class_name LivingRoom3D
## Stylized warm 3D living room constructed procedurally with matte materials,
## procedural textures (wallpaper, wood planks, braided rug, checkered curtain, night sky),
## falling snow GPUParticles3D, 2D-driven wall clock (6:00), and framed wife portrait.

@onready var clock_viewport: SubViewport = $ClockViewport
@onready var portrait_viewport: SubViewport = $PortraitViewport
@onready var snow_particles: GPUParticles3D = $OutsideWindow/SnowParticles
@onready var room_geometry: Node3D = $RoomGeometry
@onready var furniture_root: Node3D = $Furniture
@onready var wall_decor_root: Node3D = $WallDecor
@onready var outside_root: Node3D = $OutsideWindow

var portrait_world_position: Vector3 = Vector3(2.22, 1.94, -2.18)


func _ready() -> void:
	_build_room_shell()
	_build_window_and_outside()
	_build_furniture()
	_build_wall_decor()
	_setup_snow_particles()


func _build_room_shell() -> void:
	# Procedural textures
	var wallpaper_tex := _create_wallpaper_texture()
	var floor_tex := _create_wood_floor_texture()
	var rug_tex := _create_multicolor_rug_texture()

	var wall_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, wallpaper_tex, Vector3(4.0, 2.5, 1.0))
	var wainscot_mat := _make_matte_mat(Color(0.36, 0.44, 0.50), 0.85)
	var trim_mat := _make_matte_mat(Color(0.28, 0.35, 0.41), 0.78)
	var floor_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.78, floor_tex, Vector3(4.0, 4.0, 1.0))
	var ceiling_mat := _make_matte_mat(Color(0.93, 0.89, 0.82), 0.95)

	# Floor (6.4m x 5.2m)
	_add_box(room_geometry, "Floor", Vector3(6.4, 0.10, 5.2), Vector3(0.0, -0.05, 0.1), floor_mat)
	# Ceiling
	_add_box(room_geometry, "Ceiling", Vector3(6.4, 0.10, 5.2), Vector3(0.0, 3.25, 0.1), ceiling_mat)

	# Back wall with window cutout (Window opening: X in [-0.75, 1.25], Y in [0.90, 2.35])
	# Left segment: X in [-3.2, -0.75] -> width 2.45, center -1.975
	_add_box(room_geometry, "BackWallLeft", Vector3(2.45, 3.2, 0.14), Vector3(-1.975, 1.6, -2.47), wall_mat)
	# Right segment: X in [1.25, 3.2] -> width 1.95, center 2.225
	_add_box(room_geometry, "BackWallRight", Vector3(1.95, 3.2, 0.14), Vector3(2.225, 1.6, -2.47), wall_mat)
	# Top header above window: X in [-0.75, 1.25] -> width 2.0, Y in [2.35, 3.2] -> height 0.85
	_add_box(room_geometry, "BackWallTop", Vector3(2.0, 0.85, 0.14), Vector3(0.25, 2.775, -2.47), wall_mat)
	# Bottom sill wall below window: X in [-0.75, 1.25], Y in [0.0, 0.90]
	_add_box(room_geometry, "BackWallBottom", Vector3(2.0, 0.90, 0.14), Vector3(0.25, 0.45, -2.47), wall_mat)

	# Side walls & rear wall (behind camera for warm light bounce)
	_add_box(room_geometry, "LeftWall", Vector3(0.14, 3.2, 5.2), Vector3(-3.27, 1.6, 0.1), wall_mat)
	_add_box(room_geometry, "RightWall", Vector3(0.14, 3.2, 5.2), Vector3(3.27, 1.6, 0.1), wall_mat)
	_add_box(room_geometry, "FrontWall", Vector3(6.4, 3.2, 0.14), Vector3(0.0, 1.6, 2.70), wall_mat)

	# Blue-grey wood wainscoting (zócalo) & chair rail along lower 0.84m
	_add_box(room_geometry, "WainscotBack", Vector3(6.4, 0.84, 0.04), Vector3(0.0, 0.42, -2.385), wainscot_mat)
	_add_box(room_geometry, "RailBack", Vector3(6.4, 0.055, 0.065), Vector3(0.0, 0.855, -2.38), trim_mat)
	_add_box(room_geometry, "BaseboardBack", Vector3(6.4, 0.11, 0.055), Vector3(0.0, 0.055, -2.38), trim_mat)

	_add_box(room_geometry, "WainscotLeft", Vector3(0.04, 0.84, 5.2), Vector3(-3.185, 0.42, 0.1), wainscot_mat)
	_add_box(room_geometry, "RailLeft", Vector3(0.065, 0.055, 5.2), Vector3(-3.18, 0.855, 0.1), trim_mat)

	_add_box(room_geometry, "WainscotRight", Vector3(0.04, 0.84, 5.2), Vector3(3.185, 0.42, 0.1), wainscot_mat)
	_add_box(room_geometry, "RailRight", Vector3(0.065, 0.055, 5.2), Vector3(3.18, 0.855, 0.1), trim_mat)

	# Circular multicolor braided rug in the center
	var rug_mesh := CylinderMesh.new()
	rug_mesh.top_radius = 1.48
	rug_mesh.bottom_radius = 1.50
	rug_mesh.height = 0.016
	rug_mesh.radial_segments = 48
	var rug_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.96, rug_tex)
	var rug_inst := MeshInstance3D.new()
	rug_inst.name = "CircularRug"
	rug_inst.mesh = rug_mesh
	rug_inst.material_override = rug_mat
	rug_inst.position = Vector3(0.05, 0.008, -0.65)
	room_geometry.add_child(rug_inst)


func _build_window_and_outside() -> void:
	var frame_mat := _make_matte_mat(Color(0.46, 0.31, 0.20), 0.78)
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

	# Outer window casing & wooden sill
	_add_box(room_geometry, "WinFrameTop", Vector3(win_w + 0.18, 0.09, 0.18), Vector3(win_cx, win_cy + win_h * 0.5 + 0.02, win_z), frame_mat)
	_add_box(room_geometry, "WinFrameBottom", Vector3(win_w + 0.24, 0.08, 0.24), Vector3(win_cx, win_cy - win_h * 0.5 - 0.02, win_z + 0.04), frame_mat)
	_add_box(room_geometry, "WinFrameLeft", Vector3(0.09, win_h + 0.08, 0.18), Vector3(win_cx - win_w * 0.5 - 0.02, win_cy, win_z), frame_mat)
	_add_box(room_geometry, "WinFrameRight", Vector3(0.09, win_h + 0.08, 0.18), Vector3(win_cx + win_w * 0.5 + 0.02, win_cy, win_z), frame_mat)

	# Inner muntin crossbars
	_add_box(room_geometry, "WinMullionV", Vector3(0.045, win_h, 0.06), Vector3(win_cx, win_cy, win_z - 0.02), frame_mat)
	_add_box(room_geometry, "WinMullionH", Vector3(win_w, 0.045, 0.06), Vector3(win_cx, win_cy + 0.05, win_z - 0.02), frame_mat)

	# Semi-transparent glass pane
	var glass_inst := MeshInstance3D.new()
	glass_inst.name = "WindowGlass"
	var glass_quad := QuadMesh.new()
	glass_quad.size = Vector2(win_w, win_h)
	glass_inst.mesh = glass_quad
	glass_inst.material_override = glass_mat
	glass_inst.position = Vector3(win_cx, win_cy, win_z - 0.04)
	glass_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room_geometry.add_child(glass_inst)

	# Checkered top curtain valance & side panels (cortina superior a cuadros)
	var plaid_tex := _create_checkered_curtain_texture()
	var curtain_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, plaid_tex, Vector3(3.0, 1.0, 1.0))
	var rod_mat := _make_matte_mat(Color(0.24, 0.18, 0.14), 0.55)

	# Curtain rod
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

	# Pleated checkered valance across top of window
	var pleat_count: int = 11
	for i in range(pleat_count):
		var t: float = float(i) / float(pleat_count - 1)
		var px: float = lerpf(win_cx - 1.08, win_cx + 1.08, t)
		var pz: float = -2.29 + (0.018 if i % 2 == 0 else -0.014)
		var ph: float = 0.34 + (0.03 if i % 2 == 0 else 0.0)
		_add_box(room_geometry, "ValancePleat_%d" % i, Vector3(0.22, ph, 0.035), Vector3(px, 2.28, pz), curtain_mat)

	# Side checkered curtain panels framing the snowy window
	var side_curtain_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, plaid_tex, Vector3(0.8, 3.0, 1.0))
	_add_box(room_geometry, "CurtainLeft", Vector3(0.24, 1.48, 0.05), Vector3(win_cx - 1.04, 1.66, -2.30), side_curtain_mat)
	_add_box(room_geometry, "CurtainRight", Vector3(0.24, 1.48, 0.05), Vector3(win_cx + 1.04, 1.66, -2.30), side_curtain_mat)

	# Outside dark night blue sky backdrop (unshaded)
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

	# Distant snowy pine silhouettes outside the window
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


func _build_furniture() -> void:
	var table_wood := _make_matte_mat(Color(0.45, 0.28, 0.17), 0.76)
	var chair_wood := _make_matte_mat(Color(0.50, 0.33, 0.20), 0.78)
	var sweater_yellow := _make_matte_mat(Color(0.92, 0.73, 0.18), 0.94)
	var mug_cream := _make_matte_mat(Color(0.94, 0.89, 0.80), 0.45)

	# 1. Brown Wooden Table in front of the window
	var table := Node3D.new()
	table.name = "WoodenTable"
	table.position = Vector3(0.10, 0.0, -0.85)
	furniture_root.add_child(table)

	_add_box(table, "TableTop", Vector3(1.28, 0.055, 0.78), Vector3(0.0, 0.75, 0.0), table_wood)
	_add_box(table, "ApronFront", Vector3(1.12, 0.075, 0.03), Vector3(0.0, 0.69, 0.32), table_wood)
	_add_box(table, "ApronBack", Vector3(1.12, 0.075, 0.03), Vector3(0.0, 0.69, -0.32), table_wood)
	_add_box(table, "ApronLeft", Vector3(0.03, 0.075, 0.64), Vector3(-0.56, 0.69, 0.0), table_wood)
	_add_box(table, "ApronRight", Vector3(0.03, 0.075, 0.64), Vector3(0.56, 0.69, 0.0), table_wood)
	for lx in [-0.54, 0.54]:
		for lz in [-0.30, 0.30]:
			_add_box(table, "Leg", Vector3(0.06, 0.73, 0.06), Vector3(lx, 0.365, lz), table_wood)

	# Small warm ceramic coffee mug on the table
	var mug := MeshInstance3D.new()
	mug.name = "CoffeeMug"
	var mug_mesh := CylinderMesh.new()
	mug_mesh.top_radius = 0.042
	mug_mesh.bottom_radius = 0.038
	mug_mesh.height = 0.095
	mug.mesh = mug_mesh
	mug.material_override = mug_cream
	mug.position = Vector3(-0.34, 0.825, -0.14)
	table.add_child(mug)

	# 2. Left Wooden Chair (for the elderly man)
	var left_chair := _create_wooden_chair("LeftChair", chair_wood)
	left_chair.position = Vector3(-0.85, 0.0, -0.85)
	left_chair.rotation_degrees = Vector3(0.0, 82.0, 0.0)
	furniture_root.add_child(left_chair)

	# 3. Right Wooden Chair with the wife's Yellow Sweater draped over the backrest
	var right_chair := _create_wooden_chair("RightChair", chair_wood)
	right_chair.position = Vector3(1.02, 0.0, -0.82)
	right_chair.rotation_degrees = Vector3(0.0, -72.0, 0.0)
	furniture_root.add_child(right_chair)

	# Yellow knit sweater draped naturally over RightChair's backrest (backrest is at local Z = -0.20, Y = 0.94)
	var sweater := Node3D.new()
	sweater.name = "YellowSweater"
	sweater.position = Vector3(0.0, 0.92, -0.20)
	right_chair.add_child(sweater)

	# Soft shoulder roll resting across top rail
	var top_roll := MeshInstance3D.new()
	var roll_cap := CapsuleMesh.new()
	roll_cap.radius = 0.062
	roll_cap.height = 0.44
	top_roll.mesh = roll_cap
	top_roll.material_override = sweater_yellow
	top_roll.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	top_roll.position = Vector3(0.0, 0.03, 0.0)
	sweater.add_child(top_roll)

	# Front & back draped knit torso panels
	var front_panel := _add_box(sweater, "SweaterFront", Vector3(0.40, 0.34, 0.045), Vector3(0.0, -0.15, 0.042), sweater_yellow)
	front_panel.rotation_degrees = Vector3(-5.0, 0.0, 0.0)
	var back_panel := _add_box(sweater, "SweaterBack", Vector3(0.41, 0.38, 0.045), Vector3(0.0, -0.17, -0.045), sweater_yellow)
	back_panel.rotation_degrees = Vector3(6.0, 0.0, 0.0)

	# Draped left & right sleeves hanging down softly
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

	# 4. White Cast-Iron Radiator on the left wall
	var rad_mat := _make_matte_mat(Color(0.92, 0.90, 0.87), 0.58)
	var rad_root := Node3D.new()
	rad_root.name = "WhiteRadiator"
	rad_root.position = Vector3(-1.78, 0.0, -2.23)
	furniture_root.add_child(rad_root)

	var fin_count: int = 9
	for i in range(fin_count):
		var fx: float = (float(i) - float(fin_count - 1) * 0.5) * 0.082
		_add_box(rad_root, "Fin_%d" % i, Vector3(0.042, 0.64, 0.14), Vector3(fx, 0.39, 0.0), rad_mat)
	# Top & bottom connecting pipes + feet
	_add_box(rad_root, "TopManifold", Vector3(0.76, 0.045, 0.06), Vector3(0.0, 0.64, 0.0), rad_mat)
	_add_box(rad_root, "BotManifold", Vector3(0.76, 0.045, 0.06), Vector3(0.0, 0.14, 0.0), rad_mat)
	_add_box(rad_root, "FootLeft", Vector3(0.045, 0.09, 0.13), Vector3(-0.33, 0.045, 0.0), rad_mat)
	_add_box(rad_root, "FootRight", Vector3(0.045, 0.09, 0.13), Vector3(0.33, 0.045, 0.0), rad_mat)


func _create_wooden_chair(chair_name: String, mat: Material) -> Node3D:
	var chair := Node3D.new()
	chair.name = chair_name
	# Seat
	_add_box(chair, "Seat", Vector3(0.46, 0.045, 0.44), Vector3(0.0, 0.45, 0.0), mat)
	# Four legs
	for lx in [-0.19, 0.19]:
		for lz in [-0.18, 0.18]:
			_add_box(chair, "Leg", Vector3(0.045, 0.45, 0.045), Vector3(lx, 0.225, lz), mat)
	# Backrest side posts
	_add_box(chair, "BackPostL", Vector3(0.042, 0.52, 0.042), Vector3(-0.19, 0.72, -0.20), mat)
	_add_box(chair, "BackPostR", Vector3(0.042, 0.52, 0.042), Vector3(0.19, 0.72, -0.20), mat)
	# Top rail & vertical slats
	_add_box(chair, "TopRail", Vector3(0.44, 0.065, 0.042), Vector3(0.0, 0.95, -0.20), mat)
	for sx in [-0.09, 0.0, 0.09]:
		_add_box(chair, "Slat", Vector3(0.036, 0.44, 0.022), Vector3(sx, 0.70, -0.20), mat)
	return chair


func _build_wall_decor() -> void:
	var wood_shelf_mat := _make_matte_mat(Color(0.44, 0.29, 0.19), 0.78)
	var frame_wood_mat := _make_matte_mat(Color(0.38, 0.23, 0.14), 0.72)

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

	# 2. Wooden Wall Shelf on the right-back wall with books & wife's framed portrait
	var shelf_root := Node3D.new()
	shelf_root.name = "WallShelf"
	shelf_root.position = Vector3(2.02, 1.66, -2.23)
	wall_decor_root.add_child(shelf_root)

	_add_box(shelf_root, "ShelfPlank", Vector3(1.18, 0.045, 0.28), Vector3(0.0, 0.0, 0.0), wood_shelf_mat)
	_add_box(shelf_root, "BracketL", Vector3(0.04, 0.16, 0.22), Vector3(-0.44, -0.10, -0.02), wood_shelf_mat)
	_add_box(shelf_root, "BracketR", Vector3(0.04, 0.16, 0.22), Vector3(0.44, -0.10, -0.02), wood_shelf_mat)

	# Colorful matte books on the left side of the shelf
	var book_specs := [
		{ "x": -0.46, "w": 0.052, "h": 0.24, "col": Color(0.58, 0.22, 0.22), "rot": 0.0 },
		{ "x": -0.40, "w": 0.048, "h": 0.21, "col": Color(0.24, 0.44, 0.46), "rot": 0.0 },
		{ "x": -0.34, "w": 0.056, "h": 0.26, "col": Color(0.76, 0.58, 0.22), "rot": 0.0 },
		{ "x": -0.28, "w": 0.044, "h": 0.22, "col": Color(0.22, 0.28, 0.42), "rot": 0.0 },
		{ "x": -0.19, "w": 0.048, "h": 0.23, "col": Color(0.38, 0.48, 0.34), "rot": -15.0 },
	]
	for i in range(book_specs.size()):
		var b: Dictionary = book_specs[i]
		var bm := _make_matte_mat(b["col"], 0.85)
		var book := _add_box(
			shelf_root,
			"Book_%d" % i,
			Vector3(b["w"], b["h"], 0.18),
			Vector3(b["x"], b["h"] * 0.5 + 0.022, 0.0),
			bm
		)
		book.rotation_degrees = Vector3(0.0, 0.0, b["rot"])

	# 3. Framed Portrait of the Wife resting on the shelf
	var portrait_frame := Node3D.new()
	portrait_frame.name = "WifePortraitFrame"
	portrait_frame.position = Vector3(0.20, 0.275, 0.04)
	portrait_frame.rotation_degrees = Vector3(-5.0, -10.0, 0.0)
	shelf_root.add_child(portrait_frame)

	# Frame backing & 4 wooden moulding rails
	var fw: float = 0.36
	var fh: float = 0.46
	_add_box(portrait_frame, "Backing", Vector3(fw, fh, 0.022), Vector3(0.0, 0.0, -0.012), frame_wood_mat)
	_add_box(portrait_frame, "RailTop", Vector3(fw + 0.04, 0.032, 0.034), Vector3(0.0, fh * 0.5 + 0.008, 0.0), frame_wood_mat)
	_add_box(portrait_frame, "RailBot", Vector3(fw + 0.04, 0.032, 0.034), Vector3(0.0, -fh * 0.5 - 0.008, 0.0), frame_wood_mat)
	_add_box(portrait_frame, "RailLeft", Vector3(0.032, fh + 0.02, 0.034), Vector3(-fw * 0.5 - 0.008, 0.0, 0.0), frame_wood_mat)
	_add_box(portrait_frame, "RailRight", Vector3(0.032, fh + 0.02, 0.034), Vector3(fw * 0.5 + 0.008, 0.0, 0.0), frame_wood_mat)

	# 2D Wife Portrait Quad mapped from SubViewport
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
# Procedural Texture Generators (Zero External Asset Dependencies)
# ------------------------------------------------------------------------------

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
			# Subtle diamond motif centered between stripes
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
		Color(0.76, 0.34, 0.26, 1.0), # Terracotta
		Color(0.90, 0.73, 0.28, 1.0), # Warm mustard
		Color(0.46, 0.58, 0.46, 1.0), # Sage green
		Color(0.92, 0.87, 0.77, 1.0), # Warm cream
		Color(0.36, 0.48, 0.58, 1.0), # Slate blue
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
	# Subtle moon glow in upper-right sky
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
# Mesh & Material Helpers
# ------------------------------------------------------------------------------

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
