extends Node3D
class_name LivingRoom3D
## 1:1 recreation of the reference video's stylized 3D living room supporting instant
## switching between Rainy Twilight ("night") and Sunny Golden Afternoon Flashback ("day"):
## - Botanical sprig wallpaper, vertical beaded slate-blue wainscoting, cream chair rail
## - Two-tone dining table (honey-oak top + slate-blue apron/drawer & legs)
## - Two warm oak chairs + ribbed yellow knit button-up cardigan on right chair
## - White cast-iron radiator + vintage 0..5 thermostat dial + wall clock (6:00 / 4:20)
## - Right shelf with Wife's mourning-ribbon portrait, tan/teal books, ceramic jar + fern & hills prints
## - Cream 4-pane window with short scalloped gingham valance, raindrop glass, and night/day exteriors.

const TEX_WALLPAPER := preload("res://assets/textures/wallpaper_pattern.png")
const TEX_WAINSCOT := preload("res://assets/textures/wainscot_planks.png")
const TEX_WOOD_PLANKS := preload("res://assets/textures/wood_planks.png")
const TEX_WALL_CLOCK_NIGHT := preload("res://assets/textures/wall_clock.png")
const TEX_WALL_CLOCK_DAY := preload("res://assets/textures/wall_clock_day.png")
const TEX_WIFE_PORTRAIT := preload("res://assets/characters/wife_portrait.png")
const TEX_ART_FERN := preload("res://assets/textures/art_fern.png")
const TEX_ART_HILLS := preload("res://assets/textures/art_hills.png")
const TEX_THERMOSTAT := preload("res://assets/textures/thermostat_dial.png")
const TEX_WINDOW_RAIN := preload("res://assets/textures/window_rain.png")

@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var snow_particles: GPUParticles3D = $OutsideWindow/SnowParticles
@onready var night_exterior: Node3D = $OutsideWindow/NightExterior
@onready var day_exterior: Node3D = $OutsideWindow/DayExterior
@onready var room_geometry: Node3D = $RoomGeometry
@onready var furniture_root: Node3D = $Furniture
@onready var wall_decor_root: Node3D = $WallDecor
@onready var pendant_lamp_root: Node3D = $PendantLamp
@onready var warm_lamp_spot: SpotLight3D = $PendantLamp/WarmLampSpot
@onready var lamp_soft_spill: OmniLight3D = $PendantLamp/LampSoftSpill
@onready var cool_window_fill: SpotLight3D = $CoolWindowFill
@onready var day_sun_spot: SpotLight3D = $DaySunSpot

var portrait_world_position: Vector3 = Vector3(1.56, 1.38, -2.26)

var _oak_mat: StandardMaterial3D
var _chair_oak_mat: StandardMaterial3D
var _slate_table_mat: StandardMaterial3D
var _clock_face_sprite: Sprite3D
var _rain_glass_mesh: MeshInstance3D
var _yellow_cardigan_node: Node3D
var _lamp_bulb_mat: StandardMaterial3D
var _lamp_shade_mat: StandardMaterial3D
var _mug_evening: Node3D
var _mug_day: Node3D


func _ready() -> void:
	_oak_mat = _make_triplanar_wood_mat(Color("#c4864b"), 0.80, 1.2)
	_chair_oak_mat = _make_triplanar_wood_mat(Color("#9e6b3e"), 0.82, 1.4)
	_slate_table_mat = _make_matte_mat(Color("#4c647a"), 0.84)

	_build_room_shell()
	_build_window_and_exteriors()
	_build_furniture()
	_build_wall_decor()
	_build_pendant_lamp()
	_build_contact_shadows()
	_setup_rain_snow_particles()
	set_time_of_day("night")


func set_time_of_day(mode: String) -> void:
	var is_day: bool = (mode == "day")
	if night_exterior != null:
		night_exterior.visible = not is_day
	if day_exterior != null:
		day_exterior.visible = is_day
	if _rain_glass_mesh != null:
		_rain_glass_mesh.visible = not is_day
	if snow_particles != null:
		snow_particles.visible = not is_day
	if _clock_face_sprite != null:
		_clock_face_sprite.texture = TEX_WALL_CLOCK_DAY if is_day else TEX_WALL_CLOCK_NIGHT
	if _yellow_cardigan_node != null:
		# Wife wears her yellow cardigan in the sunny flashback!
		_yellow_cardigan_node.visible = not is_day
	if _mug_evening != null:
		_mug_evening.visible = not is_day
	if _mug_day != null:
		_mug_day.visible = is_day

	if warm_lamp_spot != null:
		warm_lamp_spot.visible = not is_day
	if lamp_soft_spill != null:
		lamp_soft_spill.visible = not is_day
	if cool_window_fill != null:
		cool_window_fill.visible = not is_day
	if day_sun_spot != null:
		day_sun_spot.visible = is_day

	if _lamp_shade_mat != null:
		_lamp_shade_mat.emission_energy_multiplier = 0.05 if is_day else 0.65
	if _lamp_bulb_mat != null:
		_lamp_bulb_mat.albedo_color = Color(0.95, 0.92, 0.86, 1.0) if is_day else Color(1.45, 1.25, 0.90, 1.0)

	if world_env != null and world_env.environment != null:
		var env := world_env.environment
		if is_day:
			env.background_color = Color(0.86, 0.83, 0.72, 1.0)
			env.ambient_light_color = Color(0.96, 0.88, 0.74, 1.0)
			env.ambient_light_energy = 0.82
			env.tonemap_exposure = 1.04
		else:
			env.background_color = Color(0.18, 0.21, 0.30, 1.0)
			env.ambient_light_color = Color(0.54, 0.58, 0.76, 1.0)
			env.ambient_light_energy = 0.64
			env.tonemap_exposure = 1.00


func _build_room_shell() -> void:
	var rug_tex := _create_reference_rug_texture()

	var wall_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.92, TEX_WALLPAPER, Vector3(4.5, 2.5, 1.0))
	var wainscot_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.86, TEX_WAINSCOT, Vector3(7.0, 1.0, 1.0))
	var chair_rail_mat := _make_matte_mat(Color("#dcd5c5"), 0.84)
	var rail_line_mat := _make_matte_mat(Color("#2d2c30"), 0.88)
	var baseboard_mat := _make_matte_mat(Color("#dcd8cc"), 0.84)
	# Floor planks oriented front-to-back (matching reference sec_03 & sec_08)
	var floor_mat := _make_matte_mat(Color(0.96, 0.92, 0.86), 0.82, TEX_WOOD_PLANKS, Vector3(3.6, 3.6, 1.0))
	var ceiling_mat := _make_matte_mat(Color("#c4c0cc"), 0.95)

	# Floor (rotated 90 deg so planks run front-to-back toward camera!)
	var floor_mesh := _add_box(room_geometry, "Floor", Vector3(7.6, 0.10, 6.8), Vector3(0.0, -0.05, 1.1), floor_mat)
	floor_mesh.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	_add_box(room_geometry, "Ceiling", Vector3(6.8, 0.10, 7.6), Vector3(0.0, 3.25, 1.1), ceiling_mat)

	# Back wall with large centered window cutout (X in [-0.78, 1.02], Y in [0.95, 2.25])
	_add_box(room_geometry, "BackWallLeft", Vector3(2.62, 3.2, 0.14), Vector3(-2.09, 1.6, -2.47), wall_mat)
	_add_box(room_geometry, "BackWallRight", Vector3(2.38, 3.2, 0.14), Vector3(2.21, 1.6, -2.47), wall_mat)
	_add_box(room_geometry, "BackWallTop", Vector3(1.80, 0.95, 0.14), Vector3(0.12, 2.725, -2.47), wall_mat)
	_add_box(room_geometry, "BackWallBottom", Vector3(1.80, 0.95, 0.14), Vector3(0.12, 0.475, -2.47), wall_mat)

	# Side & rear walls
	_add_box(room_geometry, "LeftWall", Vector3(0.14, 3.2, 7.6), Vector3(-3.35, 1.6, 1.1), wall_mat)
	_add_box(room_geometry, "RightWall", Vector3(0.14, 3.2, 7.6), Vector3(3.35, 1.6, 1.1), wall_mat)
	_add_box(room_geometry, "FrontWall", Vector3(6.8, 3.2, 0.14), Vector3(0.0, 1.6, 4.85), wall_mat)

	# Vertical beaded slate-blue wainscoting + crisp cream chair rail & off-white baseboard
	_add_box(room_geometry, "WainscotBack", Vector3(6.7, 0.92, 0.035), Vector3(0.0, 0.46, -2.385), wainscot_mat)
	_add_box(room_geometry, "ChairRailBack", Vector3(6.7, 0.068, 0.055), Vector3(0.0, 0.95, -2.38), chair_rail_mat)
	_add_box(room_geometry, "ChairRailLine", Vector3(6.7, 0.012, 0.058), Vector3(0.0, 0.988, -2.378), rail_line_mat)
	_add_box(room_geometry, "BaseboardBack", Vector3(6.7, 0.11, 0.05), Vector3(0.0, 0.055, -2.38), baseboard_mat)

	# Foreground circular concentric-ring braided rug (exact sec_03 & sec_08 position!)
	var rug_mesh := CylinderMesh.new()
	rug_mesh.top_radius = 1.42
	rug_mesh.bottom_radius = 1.44
	rug_mesh.height = 0.012
	rug_mesh.radial_segments = 64
	var rug_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.96, rug_tex)
	var rug_inst := MeshInstance3D.new()
	rug_inst.name = "CircularRug"
	rug_inst.mesh = rug_mesh
	rug_inst.material_override = rug_mat
	rug_inst.position = Vector3(0.05, 0.006, 0.72)
	room_geometry.add_child(rug_inst)


func _build_window_and_exteriors() -> void:
	# Cream-colored wooden window frame (exact reference sec_01/03!)
	var cream_frame_mat := _make_matte_mat(Color("#dad2bc"), 0.82)
	var win_cx: float = 0.12
	var win_cy: float = 1.60
	var win_w: float = 1.80
	var win_h: float = 1.30
	var win_z: float = -2.41

	_add_beveled_box(room_geometry, "WinFrameTop", Vector3(win_w + 0.24, 0.10, 0.16), 0.014, Vector3(win_cx, win_cy + win_h * 0.5 + 0.03, win_z), cream_frame_mat)
	_add_beveled_box(room_geometry, "WinFrameBottom", Vector3(win_w + 0.34, 0.065, 0.24), 0.014, Vector3(win_cx, win_cy - win_h * 0.5 - 0.02, win_z + 0.05), cream_frame_mat)
	_add_beveled_box(room_geometry, "WinFrameLeft", Vector3(0.11, win_h + 0.08, 0.16), 0.014, Vector3(win_cx - win_w * 0.5 - 0.03, win_cy, win_z), cream_frame_mat)
	_add_beveled_box(room_geometry, "WinFrameRight", Vector3(0.11, win_h + 0.08, 0.16), 0.014, Vector3(win_cx + win_w * 0.5 + 0.03, win_cy, win_z), cream_frame_mat)
	_add_beveled_box(room_geometry, "WinMullionV", Vector3(0.055, win_h, 0.06), 0.008, Vector3(win_cx, win_cy, win_z - 0.02), cream_frame_mat)
	_add_beveled_box(room_geometry, "WinMullionH", Vector3(win_w, 0.055, 0.06), 0.008, Vector3(win_cx, win_cy + 0.02, win_z - 0.02), cream_frame_mat)

	# Raindrop glass overlay (visible in Rainy Twilight mode, hidden in Sunny Flashback)
	_rain_glass_mesh = MeshInstance3D.new()
	_rain_glass_mesh.name = "RaindropGlass"
	var gq := QuadMesh.new()
	gq.size = Vector2(win_w, win_h)
	_rain_glass_mesh.mesh = gq
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_texture = TEX_WINDOW_RAIN
	gm.albedo_color = Color(1.0, 1.0, 1.0, 0.92)
	_rain_glass_mesh.material_override = gm
	_rain_glass_mesh.position = Vector3(win_cx, win_cy, win_z - 0.04)
	_rain_glass_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room_geometry.add_child(_rain_glass_mesh)

	# Short Scalloped Pastel-Pink/Terracotta Gingham Top Valance (exact sec_03/08!)
	var plaid_tex := _create_pastel_gingham_texture()
	var valance_mat := StandardMaterial3D.new()
	valance_mat.albedo_texture = plaid_tex
	valance_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.94)
	valance_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	valance_mat.roughness = 0.92
	valance_mat.uv1_triplanar = true
	valance_mat.uv1_scale = Vector3(2.8, 2.8, 2.8)

	var rod_mat := _make_matte_mat(Color("#704c2e"), 0.78)
	_add_tapered_cylinder(room_geometry, "CurtainRod", 0.015, 0.015, 2.16, Vector3(win_cx, 2.34, -2.31), rod_mat, Vector3(0.0, 0.0, 90.0))

	var wave_count: int = 17
	for i in range(wave_count):
		var u: float = float(i) / float(wave_count - 1)
		var px: float = lerpf(win_cx - 0.98, win_cx + 0.98, u)
		var wave_z: float = -2.30 + sin(u * TAU * 4.0) * 0.016
		var scallop_h: float = 0.25 + 0.045 * (0.5 + 0.5 * cos(u * TAU * 4.0))
		var pleat := MeshInstance3D.new()
		pleat.name = "ValanceWave_%d" % i
		var cm := CapsuleMesh.new()
		cm.radius = 0.068
		cm.height = scallop_h + 0.07
		cm.radial_segments = 14
		pleat.mesh = cm
		pleat.material_override = valance_mat
		pleat.scale = Vector3(1.12, 1.0, 0.35)
		pleat.position = Vector3(px, 2.32 - scallop_h * 0.45, wave_z)
		room_geometry.add_child(pleat)

	# --- EXTERIOR A: RAINY DUSK / TWILIGHT (suburban houses w/ glowing tiny windows + dark branches) ---
	var dusk_mat := StandardMaterial3D.new()
	dusk_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dusk_mat.albedo_texture = _create_dusk_suburb_texture()
	var dusk_quad := MeshInstance3D.new()
	dusk_quad.name = "DuskBackdrop"
	var dq := QuadMesh.new()
	dq.size = Vector2(4.6, 3.0)
	dusk_quad.mesh = dq
	dusk_quad.material_override = dusk_mat
	dusk_quad.position = Vector3(win_cx, 1.65, -4.4)
	night_exterior.add_child(dusk_quad)

	# --- EXTERIOR B: SUNNY GOLDEN AFTERNOON FLASHBACK (green/yellow trees, wooden fence & house) ---
	var day_mat := StandardMaterial3D.new()
	day_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	day_mat.albedo_texture = _create_sunny_garden_texture()
	var day_quad := MeshInstance3D.new()
	day_quad.name = "SunnyBackdrop"
	var sq := QuadMesh.new()
	sq.size = Vector2(4.6, 3.0)
	day_quad.mesh = sq
	day_quad.material_override = day_mat
	day_quad.position = Vector3(win_cx, 1.65, -4.4)
	day_exterior.add_child(day_quad)


func _build_furniture() -> void:
	# 1. TWO-TONE DINING TABLE (Honey-Oak tabletop + Muted Slate-Blue Apron/Drawer & Legs!)
	var table := Node3D.new()
	table.name = "TwoToneDiningTable"
	table.position = Vector3(0.08, 0.0, -1.25)
	furniture_root.add_child(table)

	# Honey-oak beveled tabletop (top at Y = 0.76m)
	_add_beveled_box(table, "TableTop", Vector3(1.32, 0.056, 0.78), 0.016, Vector3(0.0, 0.732, 0.0), _oak_mat)
	# Slate-blue painted apron frame + tiny dark center drawer knob
	_add_beveled_box(table, "ApronFront", Vector3(1.18, 0.125, 0.045), 0.008, Vector3(0.0, 0.642, 0.31), _slate_table_mat)
	_add_beveled_box(table, "ApronBack", Vector3(1.18, 0.125, 0.045), 0.008, Vector3(0.0, 0.642, -0.31), _slate_table_mat)
	_add_beveled_box(table, "ApronLeft", Vector3(0.045, 0.125, 0.62), 0.008, Vector3(-0.56, 0.642, 0.0), _slate_table_mat)
	_add_beveled_box(table, "ApronRight", Vector3(0.045, 0.125, 0.62), 0.008, Vector3(0.56, 0.642, 0.0), _slate_table_mat)
	var knob := MeshInstance3D.new()
	var km := SphereMesh.new()
	km.radius = 0.016
	km.height = 0.032
	knob.mesh = km
	knob.material_override = _make_matte_mat(Color("#1d232b"), 0.5)
	knob.position = Vector3(0.0, 0.642, 0.342)
	table.add_child(knob)

	# Four square beveled slate-blue legs
	for lx in [-0.55, 0.55]:
		for lz in [-0.29, 0.29]:
			_add_beveled_box(table, "SlateLeg", Vector3(0.072, 0.68, 0.072), 0.008, Vector3(lx, 0.34, lz), _slate_table_mat)

	# Ceramic mugs (muted grey-blue on right side in evening; crisp white w/ coffee on left-center in day!)
	_mug_evening = _create_coffee_mug("EveningMug", Color("#8c94a0"), Color("#302016"))
	_mug_evening.position = Vector3(0.54, 0.76, -1.30)
	furniture_root.add_child(_mug_evening)

	_mug_day = _create_coffee_mug("DayMug", Color("#f2f0eb"), Color("#2c1b10"))
	_mug_day.position = Vector3(-0.18, 0.76, -1.25)
	_mug_day.visible = false
	furniture_root.add_child(_mug_day)

	# 2. Left Oak Chair (Old Man's chair)
	var left_chair := _create_reference_oak_chair("LeftChair", _chair_oak_mat)
	left_chair.position = Vector3(-0.88, 0.0, -1.25)
	left_chair.rotation_degrees = Vector3(0.0, 62.0, 0.0)
	furniture_root.add_child(left_chair)

	# 3. Right Oak Chair + Textured Ribbed Yellow Knit Button-Up Cardigan (exact sec_03/05!)
	var right_chair := _create_reference_oak_chair("RightChair", _chair_oak_mat)
	right_chair.position = Vector3(1.18, 0.0, -1.18)
	right_chair.rotation_degrees = Vector3(0.0, -18.0, 0.0)
	furniture_root.add_child(right_chair)

	_yellow_cardigan_node = _create_yellow_ribbed_cardigan()
	_yellow_cardigan_node.position = Vector3(0.0, 0.94, -0.19)
	right_chair.add_child(_yellow_cardigan_node)

	# 4. White Vertical-Fin Cast-Iron Radiator + Vintage 0..5 Thermostat Dial on Left Wall
	var rad_mat := _make_matte_mat(Color("#e6e3da"), 0.62)
	var rad_root := Node3D.new()
	rad_root.name = "WhiteRadiator"
	rad_root.position = Vector3(-1.72, 0.0, -2.24)
	furniture_root.add_child(rad_root)
	var fin_count: int = 8
	for i in range(fin_count):
		var fx: float = (float(i) - float(fin_count - 1) * 0.5) * 0.088
		_add_beveled_box(rad_root, "Fin_%d" % i, Vector3(0.052, 0.70, 0.16), 0.016, Vector3(fx, 0.42, 0.0), rad_mat)
	_add_tapered_cylinder(rad_root, "TopPipe", 0.024, 0.024, 0.72, Vector3(0.0, 0.68, 0.0), rad_mat, Vector3(0.0, 0.0, 90.0))
	_add_tapered_cylinder(rad_root, "BotPipe", 0.024, 0.024, 0.72, Vector3(0.0, 0.14, 0.0), rad_mat, Vector3(0.0, 0.0, 90.0))

	# Cute round vintage thermostat dial (0 1 2 3 4 5) standing right beside radiator!
	var dial_post := _add_tapered_cylinder(furniture_root, "ThermostatPost", 0.014, 0.014, 0.84, Vector3(-1.18, 0.42, -2.28), rad_mat)
	dial_post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dial_sprite := Sprite3D.new()
	dial_sprite.name = "ThermostatDial"
	dial_sprite.texture = TEX_THERMOSTAT
	dial_sprite.pixel_size = 0.000145
	dial_sprite.shaded = true
	dial_sprite.transparent = true
	dial_sprite.position = Vector3(-1.18, 0.86, -2.26)
	furniture_root.add_child(dial_sprite)


func _create_reference_oak_chair(chair_name: String, mat: Material) -> Node3D:
	var chair := Node3D.new()
	chair.name = chair_name
	_add_beveled_box(chair, "Seat", Vector3(0.48, 0.048, 0.46), 0.016, Vector3(0.0, 0.436, 0.0), mat)
	for lx in [-0.19, 0.19]:
		for lz in [-0.18, 0.18]:
			_add_tapered_cylinder(chair, "Leg", 0.024, 0.019, 0.43, Vector3(lx, 0.215, lz), mat)
	_add_tapered_cylinder(chair, "StretcherL", 0.012, 0.012, 0.36, Vector3(-0.19, 0.15, 0.0), mat, Vector3(90.0, 0.0, 0.0))
	_add_tapered_cylinder(chair, "StretcherR", 0.012, 0.012, 0.36, Vector3(0.19, 0.15, 0.0), mat, Vector3(90.0, 0.0, 0.0))
	# Two backrest posts + two horizontal wooden slats (exact sec_01/08 match!)
	_add_beveled_box(chair, "PostL", Vector3(0.042, 0.56, 0.042), 0.008, Vector3(-0.195, 0.72, -0.20), mat)
	_add_beveled_box(chair, "PostR", Vector3(0.042, 0.56, 0.042), 0.008, Vector3(0.195, 0.72, -0.20), mat)
	_add_beveled_box(chair, "TopSlat", Vector3(0.42, 0.088, 0.028), 0.008, Vector3(0.0, 0.92, -0.20), mat)
	_add_beveled_box(chair, "MidSlat", Vector3(0.42, 0.072, 0.028), 0.008, Vector3(0.0, 0.72, -0.20), mat)
	return chair


func _create_yellow_ribbed_cardigan() -> Node3D:
	## Textured ribbed yellow knit button-up cardigan with V-neck, 4 dark buttons & hanging sleeves!
	var card := Node3D.new()
	card.name = "YellowCardigan"
	var rib_tex := _create_yellow_ribbed_knit_texture()
	var card_mat := _make_matte_mat(Color(1.0, 1.0, 1.0), 0.95, rib_tex, Vector3(2.2, 2.0, 1.0))
	var btn_mat := _make_matte_mat(Color("#4f2c14"), 0.65)

	# Draped front & back panels
	_add_beveled_box(card, "FrontBody", Vector3(0.44, 0.48, 0.055), 0.020, Vector3(0.0, -0.22, 0.036), card_mat)
	_add_beveled_box(card, "BackBody", Vector3(0.44, 0.44, 0.050), 0.020, Vector3(0.0, -0.20, -0.038), card_mat)
	# Soft rounded shoulder shoulders
	var sh_roll := MeshInstance3D.new()
	var sc := CapsuleMesh.new()
	sc.radius = 0.056
	sc.height = 0.48
	sh_roll.mesh = sc
	sh_roll.material_override = card_mat
	sh_roll.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	sh_roll.position = Vector3(0.0, 0.02, 0.0)
	card.add_child(sh_roll)

	# Four dark wooden cardigan buttons down the center front
	for i in range(4):
		var btn := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.015
		bm.bottom_radius = 0.015
		bm.height = 0.014
		btn.mesh = bm
		btn.material_override = btn_mat
		btn.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		btn.position = Vector3(0.0, -0.14 - float(i) * 0.075, 0.066)
		card.add_child(btn)

	# Draped ribbed knit sleeves hanging naturally down both sides
	for side in [-1.0, 1.0]:
		var sleeve := MeshInstance3D.new()
		var sl := CapsuleMesh.new()
		sl.radius = 0.054
		sl.height = 0.44
		sleeve.mesh = sl
		sleeve.material_override = card_mat
		sleeve.position = Vector3(side * 0.25, -0.18, 0.01)
		sleeve.rotation_degrees = Vector3(-4.0, 0.0, side * 8.0)
		card.add_child(sleeve)

	return card


func _create_coffee_mug(mug_name: String, body_col: Color, coffee_col: Color) -> Node3D:
	var mug := Node3D.new()
	mug.name = mug_name
	var m_mat := _make_matte_mat(body_col, 0.50)
	_add_tapered_cylinder(mug, "Body", 0.044, 0.039, 0.096, Vector3(0.0, 0.048, 0.0), m_mat)
	var coffee := _add_tapered_cylinder(mug, "Coffee", 0.038, 0.038, 0.006, Vector3(0.0, 0.094, 0.0), _make_matte_mat(coffee_col, 0.25))
	coffee.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var handle := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.018
	tm.outer_radius = 0.030
	handle.mesh = tm
	handle.material_override = m_mat
	handle.position = Vector3(0.044, 0.050, 0.0)
	handle.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	mug.add_child(handle)
	return mug


func _build_wall_decor() -> void:
	var frame_wood_mat := _make_triplanar_wood_mat(Color("#6b4125"), 0.80, 1.8)
	var bracket_mat := _make_matte_mat(Color("#1e1c1e"), 0.65)

	# 1. Round Wooden Wall Clock (left wall above radiator, switches 6:00 <-> 4:20)
	var clock_root := Node3D.new()
	clock_root.name = "WallClock"
	clock_root.position = Vector3(-1.38, 1.88, -2.36)
	wall_decor_root.add_child(clock_root)

	var clock_body := MeshInstance3D.new()
	var body_cyl := CylinderMesh.new()
	body_cyl.top_radius = 0.295
	body_cyl.bottom_radius = 0.295
	body_cyl.height = 0.055
	body_cyl.radial_segments = 48
	clock_body.mesh = body_cyl
	clock_body.material_override = frame_wood_mat
	clock_body.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	clock_root.add_child(clock_body)

	_clock_face_sprite = Sprite3D.new()
	_clock_face_sprite.name = "ClockFaceSprite"
	_clock_face_sprite.texture = TEX_WALL_CLOCK_NIGHT
	_clock_face_sprite.pixel_size = 0.000302
	_clock_face_sprite.shaded = true
	_clock_face_sprite.transparent = true
	_clock_face_sprite.position = Vector3(0.0, 0.0, 0.030)
	clock_root.add_child(_clock_face_sprite)

	# 2. Right Wall Shelf on Two Dark L-Brackets (exact sec_03/05 layout!)
	var shelf_root := Node3D.new()
	shelf_root.name = "WallShelf"
	shelf_root.position = Vector3(1.92, 1.12, -2.26)
	wall_decor_root.add_child(shelf_root)

	_add_beveled_box(shelf_root, "ShelfPlank", Vector3(1.36, 0.044, 0.24), 0.010, Vector3(0.0, 0.022, 0.0), _oak_mat)
	for bx in [-0.46, 0.46]:
		_add_box(shelf_root, "BracketV", Vector3(0.022, 0.17, 0.026), Vector3(bx, -0.085, -0.10), bracket_mat)
		_add_box(shelf_root, "BracketH", Vector3(0.022, 0.024, 0.19), Vector3(bx, -0.01, -0.01), bracket_mat)
		var brace := _add_box(shelf_root, "BracketDiag", Vector3(0.018, 0.18, 0.018), Vector3(bx, -0.085, -0.02), bracket_mat)
		brace.rotation_degrees = Vector3(38.0, 0.0, 0.0)

	# 3. Wife's Framed Portrait on the LEFT side of the shelf (with black mourning ribbon!)
	var portrait_frame := Node3D.new()
	portrait_frame.name = "WifePortraitFrame"
	portrait_frame.position = Vector3(-0.34, 0.24, 0.01)
	portrait_frame.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
	shelf_root.add_child(portrait_frame)

	var fw: float = 0.34
	var fh: float = 0.38
	_add_box(portrait_frame, "Backing", Vector3(fw, fh, 0.022), Vector3(0.0, 0.0, -0.012), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailTop", Vector3(fw + 0.04, 0.032, 0.034), 0.008, Vector3(0.0, fh * 0.5 + 0.008, 0.0), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailBot", Vector3(fw + 0.04, 0.032, 0.034), 0.008, Vector3(0.0, -fh * 0.5 - 0.008, 0.0), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailLeft", Vector3(0.032, fh + 0.02, 0.034), 0.008, Vector3(-fw * 0.5 - 0.008, 0.0, 0.0), frame_wood_mat)
	_add_beveled_box(portrait_frame, "RailRight", Vector3(0.032, fh + 0.02, 0.034), 0.008, Vector3(fw * 0.5 + 0.008, 0.0, 0.0), frame_wood_mat)

	var portrait_mesh := MeshInstance3D.new()
	portrait_mesh.name = "WifePortraitArt"
	var p_quad := QuadMesh.new()
	p_quad.size = Vector2(fw - 0.02, fh - 0.02)
	portrait_mesh.mesh = p_quad
	var p_mat := StandardMaterial3D.new()
	p_mat.albedo_texture = TEX_WIFE_PORTRAIT
	p_mat.roughness = 0.70
	p_mat.emission_enabled = true
	p_mat.emission_texture = TEX_WIFE_PORTRAIT
	p_mat.emission_energy_multiplier = 0.20
	portrait_mesh.material_override = p_mat
	portrait_mesh.position = Vector3(0.0, 0.0, 0.004)
	portrait_frame.add_child(portrait_mesh)

	portrait_world_position = shelf_root.position + portrait_frame.position

	# 4. Row of Vertical Books (tan & dusty-teal spines with cream label bands — exact sec_05!)
	var white_band_mat := _make_matte_mat(Color("#e8e2d6"), 0.88)
	var book_colors := [
		Color("#ab8855"), Color("#9e7a48"), Color("#b3905c"), Color("#967444"),
		Color("#466e75"), Color("#3e6369"),
	]
	for i in range(book_colors.size()):
		var bx: float = 0.04 + float(i) * 0.072
		var b_mat := _make_matte_mat(book_colors[i], 0.88)
		_add_beveled_box(shelf_root, "Book_%d" % i, Vector3(0.064, 0.255, 0.175), 0.006, Vector3(bx, 0.172, 0.0), b_mat)
		_add_box(shelf_root, "BookLabel_%d" % i, Vector3(0.044, 0.21, 0.006), Vector3(bx, 0.172, 0.090), white_band_mat)

	# Small muted grey ceramic jar at far right of shelf
	var jar_mat := _make_matte_mat(Color("#73818c"), 0.72)
	_add_tapered_cylinder(shelf_root, "CeramicJar", 0.062, 0.066, 0.18, Vector3(0.56, 0.135, 0.0), jar_mat)
	_add_tapered_cylinder(shelf_root, "JarLid", 0.056, 0.056, 0.028, Vector3(0.56, 0.235, 0.0), _make_matte_mat(Color("#55626d"), 0.75))

	# 5. TWO Minimalist Framed Wall Art Prints Above the Shelf (Fern + Green Hills & Sun!)
	_add_framed_wall_print(wall_decor_root, "FernPrint", Vector3(1.62, 1.98, -2.37), Vector2(0.36, 0.44), TEX_ART_FERN, frame_wood_mat)
	_add_framed_wall_print(wall_decor_root, "HillsPrint", Vector3(2.14, 1.90, -2.37), Vector2(0.42, 0.34), TEX_ART_HILLS, frame_wood_mat)


func _add_framed_wall_print(parent: Node3D, node_name: String, pos: Vector3, art_size: Vector2, tex: Texture2D, frame_mat: Material) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = pos
	parent.add_child(root)

	var w: float = art_size.x
	var h: float = art_size.y
	_add_box(root, "Back", Vector3(w, h, 0.016), Vector3(0.0, 0.0, -0.008), frame_mat)
	_add_box(root, "Top", Vector3(w + 0.04, 0.028, 0.026), Vector3(0.0, h * 0.5 + 0.008, 0.0), frame_mat)
	_add_box(root, "Bot", Vector3(w + 0.04, 0.028, 0.026), Vector3(0.0, -h * 0.5 - 0.008, 0.0), frame_mat)
	_add_box(root, "Left", Vector3(0.028, h + 0.02, 0.026), Vector3(-w * 0.5 - 0.008, 0.0, 0.0), frame_mat)
	_add_box(root, "Right", Vector3(0.028, h + 0.02, 0.026), Vector3(w * 0.5 + 0.008, 0.0, 0.0), frame_mat)

	var quad := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = art_size
	quad.mesh = qm
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.85
	quad.material_override = mat
	quad.position = Vector3(0.0, 0.0, 0.004)
	root.add_child(quad)


func _build_pendant_lamp() -> void:
	# Flared rust-terracotta conical dome pendant lamp (exact sec_02/03/08!)
	var cord_mat := _make_matte_mat(Color("#1a1718"), 0.85)
	_add_tapered_cylinder(pendant_lamp_root, "CeilingCap", 0.045, 0.055, 0.03, Vector3(0.0, -0.015, 0.0), cord_mat)
	_add_tapered_cylinder(pendant_lamp_root, "Cord", 0.006, 0.006, 0.68, Vector3(0.0, -0.34, 0.0), cord_mat)

	_lamp_shade_mat = StandardMaterial3D.new()
	_lamp_shade_mat.albedo_color = Color("#824331")
	_lamp_shade_mat.roughness = 0.72
	_lamp_shade_mat.emission_enabled = true
	_lamp_shade_mat.emission = Color("#ff9848")
	_lamp_shade_mat.emission_energy_multiplier = 0.65
	_add_tapered_cylinder(pendant_lamp_root, "TerracottaShade", 0.055, 0.34, 0.19, Vector3(0.0, -0.72, 0.0), _lamp_shade_mat)

	# Glowing warm underside disc
	var glow_disc := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.31
	dm.bottom_radius = 0.31
	dm.height = 0.01
	dm.radial_segments = 32
	glow_disc.mesh = dm
	_lamp_bulb_mat = StandardMaterial3D.new()
	_lamp_bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp_bulb_mat.albedo_color = Color(1.45, 1.25, 0.90, 1.0)
	glow_disc.material_override = _lamp_bulb_mat
	glow_disc.position = Vector3(0.0, -0.812, 0.0)
	glow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pendant_lamp_root.add_child(glow_disc)


func _build_contact_shadows() -> void:
	var shadow_tex := _create_contact_shadow_texture()
	var ao_root := Node3D.new()
	ao_root.name = "ContactShadowsAO"
	room_geometry.add_child(ao_root)

	_add_contact_shadow(ao_root, "TableAO", Vector3(0.08, 0.012, -1.25), Vector2(1.65, 1.08), 0.30, shadow_tex)
	_add_contact_shadow(ao_root, "LeftChairAO", Vector3(-0.88, 0.013, -1.25), Vector2(0.75, 0.75), 0.30, shadow_tex)
	_add_contact_shadow(ao_root, "RightChairAO", Vector3(1.18, 0.013, -1.18), Vector2(0.75, 0.75), 0.30, shadow_tex)
	_add_contact_shadow(ao_root, "RadiatorAO", Vector3(-1.72, 0.011, -2.24), Vector2(0.88, 0.34), 0.28, shadow_tex)
	_add_contact_shadow(ao_root, "PhoneStandAO", Vector3(-0.34, 0.764, -1.14), Vector2(0.22, 0.20), 0.35, shadow_tex)
	_add_contact_shadow(ao_root, "BackWallCreaseAO", Vector3(0.0, 0.010, -2.24), Vector2(6.5, 0.45), 0.22, shadow_tex)


func _setup_rain_snow_particles() -> void:
	if snow_particles == null:
		return
	var proc_mat := ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(1.8, 0.25, 0.65)
	proc_mat.direction = Vector3(0.18, -1.0, 0.0)
	proc_mat.spread = 10.0
	proc_mat.gravity = Vector3(0.05, -0.55, 0.0)
	proc_mat.initial_velocity_min = 0.65
	proc_mat.initial_velocity_max = 1.25
	proc_mat.scale_min = 0.4
	proc_mat.scale_max = 0.9
	proc_mat.color = Color(0.84, 0.90, 0.98, 0.65)
	snow_particles.process_material = proc_mat

	var flake_quad := QuadMesh.new()
	flake_quad.size = Vector2(0.022, 0.048)
	var flake_mat := StandardMaterial3D.new()
	flake_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flake_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	flake_mat.albedo_texture = _create_snowflake_texture()
	flake_quad.material = flake_mat

	snow_particles.draw_pass_1 = flake_quad
	snow_particles.amount = 160
	snow_particles.lifetime = 5.0
	snow_particles.preprocess = 4.0
	snow_particles.emitting = true


# ------------------------------------------------------------------------------
# Reference-Matched Procedural Textures
# ------------------------------------------------------------------------------

func _create_reference_rug_texture() -> ImageTexture:
	var s := 256
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var palette := [
		Color("#5a707c"), # Dusty blue-grey
		Color("#8d5244"), # Muted terracotta
		Color("#b0a48c"), # Warm beige
		Color("#5e7060"), # Muted sage
		Color("#4c616e"), # Slate teal
		Color("#a89476"), # Sand
	]
	var half: float = float(s) * 0.5
	for y in range(s):
		for x in range(s):
			var dx: float = (float(x) - half) / half
			var dy: float = (float(y) - half) / half
			var dist: float = sqrt(dx * dx + dy * dy)
			var ring_idx: int = int(floor(dist * 9.0)) % palette.size()
			var angle: float = atan2(dy, dx)
			var braid: float = 0.93 + 0.07 * sin(angle * 44.0 + dist * 46.0)
			var c: Color = palette[ring_idx]
			img.set_pixel(x, y, Color(c.r * braid, c.g * braid, c.b * braid, 1.0))
	return ImageTexture.create_from_image(img)


func _create_pastel_gingham_texture() -> ImageTexture:
	var s := 128
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var cream := Color("#e8dfd2")
	var pink_soft := Color("#c79388")
	var pink_deep := Color("#ab7469")
	for y in range(s):
		var row_band: bool = ((y / 16) % 2) == 0
		for x in range(s):
			var col_band: bool = ((x / 16) % 2) == 0
			var c: Color = pink_deep if (row_band and col_band) else (pink_soft if (row_band or col_band) else cream)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _create_yellow_ribbed_knit_texture() -> ImageTexture:
	var s := 128
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var base := Color("#e0b224")
	var groove := Color("#bd8f14")
	for y in range(s):
		for x in range(s):
			var rib: float = 0.5 + 0.5 * sin(float(x) * TAU / 10.0)
			var knit_stitch: float = 0.96 + 0.04 * sin(float(y) * TAU / 6.0)
			var c: Color = groove.lerp(base, rib)
			img.set_pixel(x, y, Color(c.r * knit_stitch, c.g * knit_stitch, c.b * knit_stitch, 1.0))
	return ImageTexture.create_from_image(img)


func _create_dusk_suburb_texture() -> ImageTexture:
	## Rainy twilight sky + suburban house silhouettes with warm tiny glowing windows + dark tree branches
	var w := 256
	var h := 192
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var sky_top := Color("#465269")
	var sky_bot := Color("#6a7991")
	for y in range(h):
		var c := sky_top.lerp(sky_bot, float(y) / float(h - 1))
		for x in range(w):
			img.set_pixel(x, y, c)

	# Distant moody suburban house silhouette & picket fence
	var house_col := Color("#3b4659")
	var fence_col := Color("#2f3848")
	var lit_win := Color("#e3a85b")
	for y in range(112, h):
		for x in range(36, 122):
			img.set_pixel(x, y, house_col)
		for x in range(148, 232):
			img.set_pixel(x, y, house_col)
	# Warm glowing house windows
	for wy in range(132, 152):
		for wx in range(62, 82):
			img.set_pixel(wx, wy, lit_win)
		for wx in range(186, 200):
			img.set_pixel(wx, wy, lit_win)
	# Picket fence slats along bottom
	for y in range(154, h):
		for x in range(w):
			if (x % 12) < 7:
				img.set_pixel(x, y, fence_col)
	# Dark winter tree silhouettes
	var branch_col := Color("#232b38")
	for y in range(20, 140):
		var bx1: int = int(68.0 + sin(float(y) * 0.04) * 10.0)
		var bx2: int = int(84.0 - float(y - 20) * 0.35)
		for dx in range(-4, 5):
			img.set_pixel(clampi(bx1 + dx, 0, w - 1), y, branch_col)
			if y < 95:
				img.set_pixel(clampi(bx2 + dx, 0, w - 1), y, branch_col)
	return ImageTexture.create_from_image(img)


func _create_sunny_garden_texture() -> ImageTexture:
	## Bright golden afternoon flashback view: warm sky, lush green/yellow stylized trees, wooden fence & house
	var w := 256
	var h := 192
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var sky_top := Color("#e0d9b8")
	var sky_bot := Color("#f2ebd0")
	for y in range(h):
		var c := sky_top.lerp(sky_bot, float(y) / float(h - 1))
		for x in range(w):
			img.set_pixel(x, y, c)

	# Sunny house in background
	var house := Color("#d4c7a8")
	for y in range(72, 156):
		for x in range(28, 128):
			img.set_pixel(x, y, house)
	# White window frame on neighbor house
	for y in range(96, 124):
		for x in range(58, 86):
			img.set_pixel(x, y, Color("#f7f4eb") if (x < 62 or x > 82 or y < 100 or y > 120 or abs(x - 72) < 2 or abs(y - 110) < 2) else Color("#9e9682"))

	# Wooden backyard fence
	var fence := Color("#8a7e6b")
	for y in range(128, h):
		for x in range(w):
			if (x % 16) < 12:
				img.set_pixel(x, y, fence)

	# Lush stylized sunlit green/yellow foliage blobs
	var tree_blobs := [
		[Vector2(178, 72), 46.0, Color("#a3b046")],
		[Vector2(138, 62), 34.0, Color("#8d9c3c")],
		[Vector2(82, 156), 44.0, Color("#7c8f38")],
		[Vector2(174, 154), 48.0, Color("#9aa83f")],
		[Vector2(228, 148), 40.0, Color("#85963a")],
	]
	for b in tree_blobs:
		var c: Vector2 = b[0]
		var r: float = b[1]
		var col: Color = b[2]
		for y in range(maxi(0, int(c.y - r)), mini(h, int(c.y + r))):
			for x in range(maxi(0, int(c.x - r)), mini(w, int(c.x + r))):
				if Vector2(float(x), float(y)).distance_to(c) < r:
					img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


# ------------------------------------------------------------------------------
# Beveled Geometry & Material Helpers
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
	var b: float = clampf(bevel, 0.002, minf(minf(size.x, size.y), size.z) * 0.38)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var inner := Vector3(hx - b, hy - b, hz - b)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var segs: int = 3
	var faces := [
		[Vector3.RIGHT, Vector3.UP, Vector3.BACK],
		[Vector3.LEFT, Vector3.UP, Vector3.FORWARD],
		[Vector3.FORWARD, Vector3.UP, Vector3.RIGHT],
		[Vector3.BACK, Vector3.UP, Vector3.LEFT],
		[Vector3.RIGHT, Vector3.FORWARD, Vector3.UP],
		[Vector3.RIGHT, Vector3.BACK, Vector3.DOWN],
	]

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
				var core := Vector3(signf(raw.x) * inner.x, signf(raw.y) * inner.y, signf(raw.z) * inner.z)
				var edge_dir := Vector3(
					raw.x if absf(raw.x) > 0.5 else 0.0,
					raw.y if absf(raw.y) > 0.5 else 0.0,
					raw.z if absf(raw.z) > 0.5 else 0.0
				).normalized()
				var pos: Vector3 = core + edge_dir * b
				if absf(tu) < 0.999 and absf(tv) < 0.999:
					pos = Vector3(
						(u_axis.x * tu + v_axis.x * tv) * inner.x + n_axis.x * hx,
						(u_axis.y * tu + v_axis.y * tv) * inner.y + n_axis.y * hy,
						(u_axis.z * tu + v_axis.z * tv) * inner.z + n_axis.z * hz
					)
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
	parent: Node3D, node_name: String, top_r: float, bot_r: float, height: float,
	pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO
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


func _add_contact_shadow(parent: Node3D, node_name: String, pos: Vector3, quad_size: Vector2, opacity: float, tex: Texture2D) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var qm := QuadMesh.new()
	qm.size = quad_size
	mi.mesh = qm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.05, 0.04, 0.05, opacity)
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
