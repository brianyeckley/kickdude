extends Node3D

# Environment director: builds the floor, props, procedural mountain rings,
# sky, fog, lighting and weather particles for each arena theme.

const THEME_COUNT = 5
const THEME_NAMES = ["NEON GRID", "VOLCANIC WASTES", "MIDNIGHT DOJO", "VAPORWAVE VISTA", "THUNDER PEAKS"]

const TRANSITION_TIME = 1.4

@onready var floor_mesh: MeshInstance3D = $FloorMesh
@onready var world_env: WorldEnvironment = $"../WorldEnvironment"
@onready var dir_light: DirectionalLight3D = $"../DirectionalLight3D"

var sky_mat: ShaderMaterial
var skirt: MeshInstance3D

var current_type = 0
var props: Array = []
var active_tweens: Array = []

# Volcano state
var crater_mat: StandardMaterial3D = null
var crater_light: OmniLight3D = null
var eruption_burst: GPUParticles3D = null
var eruption_timer := 0.0

# Storm state
var lightning_timer := 0.0

func _ready():
	sky_mat = world_env.environment.sky.sky_material
	_build_skirt()
	set_scenery(0, false)

func _process(delta):
	if current_type == 1:
		eruption_timer -= delta
		if eruption_timer <= 0.0:
			_eruption_pulse()
			eruption_timer = randf_range(4.0, 9.0)
	elif current_type == 4:
		lightning_timer -= delta
		if lightning_timer <= 0.0:
			_strike_lightning()
			lightning_timer = randf_range(2.5, 7.0)

func set_scenery(type: int, animate := true):
	current_type = type
	_clear()

	if not floor_mesh:
		return

	match type:
		0: _build_neon_grid()
		1: _build_volcano()
		2: _build_dojo()
		3: _build_vaporwave()
		4: _build_storm()

	_apply_atmosphere(_theme_config(type), animate)

# ------------------------------------------------------------------
# Atmosphere (sky / fog / lighting) per theme
# ------------------------------------------------------------------

func _theme_config(type: int) -> Dictionary:
	match type:
		1: # VOLCANIC WASTES
			return {
				"sky": {
					"top_color": Color(0.02, 0.005, 0.01), "mid_color": Color(0.12, 0.025, 0.01),
					"horizon_color": Color(0.85, 0.22, 0.04), "horizon_falloff": 5.0,
					"sun_amount": 0.0, "sun_stripes": 0.0, "sun_glow": 0.0,
					"sun_color": Color(1, 0.4, 0.1), "sun_color2": Color(1, 0.7, 0.2),
					"sun_direction": Vector3(0, 0.12, -1), "sun_size": 0.14,
					"stars_amount": 0.12, "clouds_amount": 0.45,
					"cloud_color": Color(0.14, 0.03, 0.01), "cloud_speed": 0.012,
				},
				"fog_color": Color(0.22, 0.05, 0.02), "fog_density": 0.006,
				"ambient_color": Color(0.35, 0.12, 0.06), "ambient_energy": 1.5,
				"light_color": Color(1.0, 0.55, 0.3), "light_energy": 0.9,
			}
		2: # MIDNIGHT DOJO
			return {
				"sky": {
					"top_color": Color(0.008, 0.018, 0.035), "mid_color": Color(0.02, 0.05, 0.07),
					"horizon_color": Color(0.08, 0.28, 0.22), "horizon_falloff": 8.0,
					"sun_amount": 1.0, "sun_stripes": 0.0, "sun_glow": 0.3,
					"sun_color": Color(0.9, 0.95, 1.0), "sun_color2": Color(0.75, 0.85, 0.95),
					"sun_direction": Vector3(0.35, 0.12, -0.9), "sun_size": 0.05,
					"stars_amount": 0.8, "clouds_amount": 0.0,
					"cloud_color": Color(0.05, 0.09, 0.08), "cloud_speed": 0.006,
				},
				"fog_color": Color(0.05, 0.13, 0.11), "fog_density": 0.007,
				"ambient_color": Color(0.16, 0.24, 0.22), "ambient_energy": 1.6,
				"light_color": Color(0.65, 0.85, 0.9), "light_energy": 0.8,
			}
		3: # VAPORWAVE VISTA
			return {
				"sky": {
					"top_color": Color(0.03, 0.0, 0.08), "mid_color": Color(0.13, 0.01, 0.2),
					"horizon_color": Color(0.85, 0.12, 0.45), "horizon_falloff": 5.0,
					"sun_amount": 1.0, "sun_stripes": 1.0, "sun_glow": 0.5,
					"sun_color": Color(1.0, 0.15, 0.5), "sun_color2": Color(1.0, 0.85, 0.3),
					"sun_direction": Vector3(0, 0.1, -1), "sun_size": 0.125,
					"stars_amount": 0.5, "clouds_amount": 0.0,
					"cloud_color": Color(0.1, 0.02, 0.12), "cloud_speed": 0.008,
				},
				"fog_color": Color(0.24, 0.03, 0.2), "fog_density": 0.004,
				"ambient_color": Color(0.25, 0.08, 0.25), "ambient_energy": 1.2,
				"light_color": Color(1.0, 0.5, 0.9), "light_energy": 0.7,
			}
		4: # THUNDER PEAKS
			return {
				"sky": {
					"top_color": Color(0.02, 0.03, 0.055), "mid_color": Color(0.07, 0.08, 0.12),
					"horizon_color": Color(0.17, 0.2, 0.29), "horizon_falloff": 6.0,
					"sun_amount": 0.0, "sun_stripes": 0.0, "sun_glow": 0.0,
					"sun_color": Color(0.9, 0.9, 1.0), "sun_color2": Color(0.8, 0.8, 0.9),
					"sun_direction": Vector3(0, 0.12, -1), "sun_size": 0.05,
					"stars_amount": 0.0, "clouds_amount": 0.9,
					"cloud_color": Color(0.07, 0.08, 0.11), "cloud_speed": 0.022,
				},
				"fog_color": Color(0.09, 0.11, 0.15), "fog_density": 0.008,
				"ambient_color": Color(0.2, 0.23, 0.29), "ambient_energy": 1.4,
				"light_color": Color(0.65, 0.7, 0.85), "light_energy": 0.65,
			}
		_: # NEON GRID
			return {
				"sky": {
					"top_color": Color(0.008, 0.01, 0.05), "mid_color": Color(0.02, 0.03, 0.09),
					"horizon_color": Color(0.0, 0.4, 0.55), "horizon_falloff": 7.0,
					"sun_amount": 0.0, "sun_stripes": 0.0, "sun_glow": 0.0,
					"sun_color": Color(0, 0.7, 1), "sun_color2": Color(0.4, 0.9, 1),
					"sun_direction": Vector3(0, 0.12, -1), "sun_size": 0.1,
					"stars_amount": 0.55, "clouds_amount": 0.0,
					"cloud_color": Color(0.02, 0.04, 0.08), "cloud_speed": 0.006,
				},
				"fog_color": Color(0.0, 0.12, 0.16), "fog_density": 0.004,
				"ambient_color": Color(0.1, 0.2, 0.3), "ambient_energy": 1.0,
				"light_color": Color(0.7, 0.85, 1.0), "light_energy": 0.7,
			}

func _apply_atmosphere(cfg: Dictionary, animate: bool):
	var env: Environment = world_env.environment
	env.fog_enabled = true

	if animate:
		var tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
		for key in cfg.sky:
			tw.tween_property(sky_mat, "shader_parameter/" + key, cfg.sky[key], TRANSITION_TIME)
		tw.tween_property(env, "fog_light_color", cfg.fog_color, TRANSITION_TIME)
		tw.tween_property(env, "fog_density", cfg.fog_density, TRANSITION_TIME)
		tw.tween_property(env, "ambient_light_color", cfg.ambient_color, TRANSITION_TIME)
		tw.tween_property(env, "ambient_light_energy", cfg.ambient_energy, TRANSITION_TIME)
		tw.tween_property(dir_light, "light_color", cfg.light_color, TRANSITION_TIME)
		tw.tween_property(dir_light, "light_energy", cfg.light_energy, TRANSITION_TIME)
		active_tweens.append(tw)
	else:
		for key in cfg.sky:
			sky_mat.set_shader_parameter(key, cfg.sky[key])
		env.fog_light_color = cfg.fog_color
		env.fog_density = cfg.fog_density
		env.ambient_light_color = cfg.ambient_color
		env.ambient_light_energy = cfg.ambient_energy
		dir_light.light_color = cfg.light_color
		dir_light.light_energy = cfg.light_energy

	sky_mat.set_shader_parameter("flash", 0.0)

# ------------------------------------------------------------------
# Theme builders
# ------------------------------------------------------------------

func _build_neon_grid():
	var floor_mat = _grid_material(Color(0.0, 0.7, 1.0), Color(0.01, 0.01, 0.04), Color(0.0, 0.12, 0.16))
	floor_mesh.material_override = floor_mat
	skirt.material_override = floor_mat

	_spawn_grid_mountains(11, Color(0.0, 0.8, 1.0), Color(0.004, 0.008, 0.016), 26.0)
	_spawn_motes(Color(0.1, 0.8, 1.0), 90)

	# Floating cyan cyber-boxes at the corners
	var positions = [Vector3(-8, 0.8, -8), Vector3(8, 0.8, -8), Vector3(-8, 0.8, 8), Vector3(8, 0.8, 8)]
	for pos in positions:
		var box = MeshInstance3D.new()
		var box_mesh = BoxMesh.new()
		box_mesh.size = Vector3(1.0, 1.0, 1.0)
		box.mesh = box_mesh
		box.material_override = _glow_material(Color(0.0, 0.7, 1.0), Color(0.0, 0.5, 1.0), 1.5)
		box.position = pos
		_add_prop(box)

		var tween = create_tween().set_loops()
		tween.tween_property(box, "position:y", pos.y + 0.3, 1.4).set_trans(Tween.TRANS_SINE)
		tween.tween_property(box, "position:y", pos.y, 1.4).set_trans(Tween.TRANS_SINE)
		active_tweens.append(tween)

func _build_volcano():
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.12, 0.1, 0.1)
	floor_mat.roughness = 0.95
	floor_mesh.material_override = floor_mat
	skirt.material_override = _plain_ground_material(Color(0.1, 0.08, 0.08), Color(0.22, 0.05, 0.02))

	_spawn_solid_mountains(23, Color(0.07, 0.05, 0.05), Color(0.22, 0.13, 0.09), 30.0)
	_spawn_volcano_cone(Vector3(22, 0, -108))
	_spawn_embers()

	# Volcanic pillars with glowing lava ring inserts
	var positions = [Vector3(-8, 2.0, -8), Vector3(8, 2.0, -8), Vector3(-8, 2.0, 8), Vector3(8, 2.0, 8)]
	for pos in positions:
		var pillar = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.45
		cyl.bottom_radius = 0.6
		cyl.height = 4.0
		pillar.mesh = cyl

		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.16, 0.16)
		mat.roughness = 0.85
		pillar.material_override = mat
		pillar.position = pos
		_add_prop(pillar)

		var lava = MeshInstance3D.new()
		var ring = CylinderMesh.new()
		ring.top_radius = 0.52
		ring.bottom_radius = 0.52
		ring.height = 0.4
		lava.mesh = ring
		lava.material_override = _glow_material(Color(1.0, 0.3, 0.0), Color(1.0, 0.2, 0.0), 3.0)
		lava.position = Vector3(0, -1.0, 0)
		pillar.add_child(lava)

func _build_dojo():
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.18, 0.09, 0.04)
	floor_mat.roughness = 0.15
	floor_mat.metallic = 0.2
	floor_mesh.material_override = floor_mat
	skirt.material_override = _plain_ground_material(Color(0.12, 0.06, 0.03), Color(0.05, 0.13, 0.11))

	# Layered ink-wash ridges fading toward the horizon haze
	var layers = [
		{"seed": 71, "inner": 40.0, "outer": 60.0, "h": 12.0, "color": Color(0.022, 0.05, 0.045)},
		{"seed": 72, "inner": 62.0, "outer": 88.0, "h": 20.0, "color": Color(0.05, 0.1, 0.09)},
		{"seed": 73, "inner": 90.0, "outer": 132.0, "h": 30.0, "color": Color(0.08, 0.16, 0.14)},
	]
	var pagoda_ridge = null
	for layer in layers:
		var pts = _mountain_points(layer.seed, 72, 4, layer.inner, layer.outer, layer.h)
		var mesh = _mountain_solid_mesh(pts, layer.h, layer.color, layer.color)
		var mi = _make_mountain_instance(mesh, _silhouette_material(), layer.h)
		if layer.seed == 72:
			pagoda_ridge = pts
	if pagoda_ridge:
		_spawn_pagoda(pagoda_ridge)

	_spawn_petals()
	_spawn_mist()

	# Dojo pillars with glowing lanterns
	var positions = [Vector3(-8.5, 2.0, -8.5), Vector3(8.5, 2.0, -8.5), Vector3(-8.5, 2.0, 8.5), Vector3(8.5, 2.0, 8.5)]
	for pos in positions:
		var pillar = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(0.5, 4.0, 0.5)
		pillar.mesh = box

		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.08, 0.08, 0.08)
		mat.roughness = 0.7
		pillar.material_override = mat
		pillar.position = pos
		_add_prop(pillar)

		var lantern = MeshInstance3D.new()
		var l_box = BoxMesh.new()
		l_box.size = Vector3(0.4, 0.6, 0.4)
		lantern.mesh = l_box
		lantern.material_override = _glow_material(Color(0.0, 1.0, 0.2), Color(0.0, 0.8, 0.1), 2.5)
		lantern.position = Vector3(0, 0.6, 0)
		pillar.add_child(lantern)

func _build_vaporwave():
	var floor_mat = _grid_material(Color(1.0, 0.0, 0.7), Color(0.02, 0.0, 0.04), Color(0.24, 0.03, 0.2))
	floor_mesh.material_override = floor_mat
	skirt.material_override = floor_mat

	_spawn_grid_mountains(37, Color(1.0, 0.15, 0.65), Color(0.015, 0.0, 0.03), 28.0)
	_spawn_motes(Color(1.0, 0.3, 0.8), 70)

	# Background wireframe sunset pink pyramids
	var positions = [Vector3(-6, 1.2, -9), Vector3(0, 2.2, -11), Vector3(6, 1.2, -9)]
	for pos in positions:
		var pyr = MeshInstance3D.new()
		var prism = PrismMesh.new()
		prism.size = Vector3(2.5, 2.5, 2.5)
		pyr.mesh = prism
		pyr.material_override = _glow_material(Color(1.0, 0.0, 0.5), Color(0.8, 0.0, 0.6), 1.3)
		pyr.position = pos
		_add_prop(pyr)

func _build_storm():
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.06, 0.07, 0.09)
	floor_mat.roughness = 0.15
	floor_mat.metallic = 0.55
	floor_mesh.material_override = floor_mat
	skirt.material_override = _plain_ground_material(Color(0.05, 0.06, 0.08), Color(0.09, 0.11, 0.15))

	_spawn_solid_mountains(51, Color(0.09, 0.1, 0.13), Color(0.72, 0.78, 0.88), 34.0)
	_spawn_rain()

	# Jagged standing stones with crackling blue runes
	var positions = [Vector3(-9, 0, -9), Vector3(9, 0, -9), Vector3(-9, 0, 9), Vector3(9, 0, 9)]
	var idx = 0
	for pos in positions:
		var stone = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(1.3, 4.0, 0.9)
		stone.mesh = box

		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.12, 0.13, 0.16)
		mat.roughness = 0.6
		mat.metallic = 0.3
		stone.material_override = mat
		stone.position = pos + Vector3(0, 1.8, 0)
		stone.rotation_degrees = Vector3(randf_range(-6, 6), idx * 35.0, randf_range(-8, 8))
		_add_prop(stone)

		var rune = MeshInstance3D.new()
		var r_box = BoxMesh.new()
		r_box.size = Vector3(0.12, 2.4, 0.5)
		rune.mesh = r_box
		rune.material_override = _glow_material(Color(0.15, 0.3, 0.55), Color(0.25, 0.5, 1.0), 1.1)
		rune.position = Vector3(0.62, 0.2, 0)
		stone.add_child(rune)
		idx += 1

	lightning_timer = randf_range(1.0, 2.5)

# ------------------------------------------------------------------
# Procedural mountains
# ------------------------------------------------------------------

func _mountain_points(seed_v: int, segs: int, rows: int, inner_r: float, outer_r: float, max_h: float) -> Array:
	var noise = FastNoiseLite.new()
	noise.seed = seed_v
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.018
	noise.fractal_octaves = 4
	var pts = []
	for i in range(rows + 1):
		var t = float(i) / rows
		var r = lerp(inner_r, outer_r, t)
		var env_h = pow(sin(t * PI), 1.3)
		var row = []
		for j in range(segs):
			var a = TAU * float(j) / segs
			var x = cos(a) * r
			var z = sin(a) * r
			var n = noise.get_noise_2d(x, z)
			var n2 = noise.get_noise_2d(x * 3.1 + 400.0, z * 3.1 + 400.0)
			var h = env_h * max_h * clamp(0.55 + 0.55 * n + 0.3 * n2, 0.06, 1.5)
			row.append(Vector3(x, h, z))
		pts.append(row)
	return pts

func _mountain_solid_mesh(pts: Array, max_h: float, base_color: Color, peak_color: Color, peak_start := 0.45, peak_end := 0.85) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows = pts.size() - 1
	var segs = pts[0].size()
	for i in range(rows):
		for j in range(segs):
			var j2 = (j + 1) % segs
			_add_face(st, pts[i][j], pts[i][j2], pts[i + 1][j], max_h, base_color, peak_color, peak_start, peak_end)
			_add_face(st, pts[i][j2], pts[i + 1][j2], pts[i + 1][j], max_h, base_color, peak_color, peak_start, peak_end)
	return st.commit()

func _add_face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, max_h: float, base_color: Color, peak_color: Color, peak_start: float, peak_end: float):
	var n = (b - a).cross(c - a)
	if n.length_squared() < 0.000001:
		return
	if n.y < 0.0:
		n = -n
	n = n.normalized()
	for v in [a, b, c]:
		st.set_normal(n)
		st.set_color(base_color.lerp(peak_color, smoothstep(peak_start * max_h, peak_end * max_h, v.y)))
		st.add_vertex(v)

func _make_mountain_instance(mesh: ArrayMesh, mat: Material, max_h: float) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_prop(mi)
	# Mountains rise out of the ground on theme change
	mi.position.y = -max_h
	var tw = create_tween()
	tw.tween_property(mi, "position:y", 0.0, 1.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	active_tweens.append(tw)
	return mi

func _spawn_solid_mountains(seed_v: int, base_color: Color, peak_color: Color, max_h: float):
	var pts = _mountain_points(seed_v, 90, 6, 42.0, 135.0, max_h)
	var mesh = _mountain_solid_mesh(pts, max_h, base_color, peak_color)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_make_mountain_instance(mesh, mat, max_h)

func _spawn_grid_mountains(seed_v: int, line_color: Color, fill_color: Color, max_h: float):
	# Neon grid projected over the terrain: classic outrun wireframe look
	var pts = _mountain_points(seed_v, 90, 6, 42.0, 135.0, max_h)
	var mesh = _mountain_solid_mesh(pts, max_h, fill_color, fill_color)
	var mat = _grid_material(line_color, fill_color, Color(0, 0, 0))
	mat.set_shader_parameter("grid_size", 5.0)
	mat.set_shader_parameter("line_width", 0.1)
	mat.set_shader_parameter("fog_color", fill_color.lerp(line_color, 0.25))
	mat.set_shader_parameter("fog_start", 60.0)
	mat.set_shader_parameter("fog_end", 220.0)
	_make_mountain_instance(mesh, mat, max_h)

func _silhouette_material() -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

func _spawn_volcano_cone(pos: Vector3):
	var noise = FastNoiseLite.new()
	noise.seed = 99
	noise.frequency = 0.05
	var segs = 44
	var rows = 5
	var base_r = 36.0
	var crater_r = 5.5
	var height = 27.0
	var pts = []
	for i in range(rows + 1):
		var t = float(i) / rows
		var r = lerp(base_r, crater_r, pow(t, 0.8))
		var row = []
		for j in range(segs):
			var a = TAU * float(j) / segs
			var jitter = 1.0 + 0.18 * noise.get_noise_2d(cos(a) * 60.0, sin(a) * 60.0 + t * 40.0)
			row.append(Vector3(cos(a) * r * jitter, t * height, sin(a) * r * jitter))
		pts.append(row)

	var mesh = _mountain_solid_mesh(pts, height, Color(0.06, 0.04, 0.04), Color(0.14, 0.08, 0.06), 0.3, 0.9)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cone = _make_mountain_instance(mesh, mat, height)
	cone.position.x = pos.x
	cone.position.z = pos.z

	# Glowing crater
	var crater = MeshInstance3D.new()
	var disc = CylinderMesh.new()
	disc.top_radius = crater_r * 0.95
	disc.bottom_radius = crater_r * 0.95
	disc.height = 1.2
	crater.mesh = disc
	crater_mat = _glow_material(Color(1.0, 0.35, 0.05), Color(1.0, 0.25, 0.0), 3.5)
	crater.material_override = crater_mat
	crater.position = Vector3(0, height - 0.8, 0)
	cone.add_child(crater)

	# Lava streaks hugging the slope from the crater rim downward
	var slope = height / (base_r - crater_r)
	for k in range(5):
		var streak = MeshInstance3D.new()
		var s_box = BoxMesh.new()
		s_box.size = Vector3(1.1, 0.5, 14.0)
		streak.mesh = s_box
		streak.material_override = _glow_material(Color(1.0, 0.3, 0.0), Color(1.0, 0.2, 0.0), 2.2)
		var a = TAU * (float(k) / 5.0) + 0.4
		var dir_out = Vector3(cos(a), 0, sin(a))
		var t_mid = 0.62
		var r_mid = lerp(base_r, crater_r, pow(t_mid, 0.8))
		streak.position = dir_out * r_mid + Vector3(0, t_mid * height, 0)
		var downhill = (dir_out - Vector3(0, slope, 0)).normalized()
		streak.look_at_from_position(streak.position, streak.position + downhill, Vector3.UP)
		cone.add_child(streak)

	# Warm light spilling from the crater onto the smoke
	crater_light = OmniLight3D.new()
	crater_light.light_color = Color(1.0, 0.4, 0.1)
	crater_light.light_energy = 3.0
	crater_light.omni_range = 45.0
	crater_light.position = Vector3(0, height + 4.0, 0)
	cone.add_child(crater_light)

	# Smoke plume
	var smoke = GPUParticles3D.new()
	smoke.amount = 36
	smoke.lifetime = 9.0
	smoke.preprocess = 9.0
	smoke.visibility_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 70, 60))
	var smoke_pm = ParticleProcessMaterial.new()
	smoke_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	smoke_pm.emission_sphere_radius = crater_r * 0.6
	smoke_pm.direction = Vector3(0, 1, 0)
	smoke_pm.spread = 12.0
	smoke_pm.initial_velocity_min = 2.5
	smoke_pm.initial_velocity_max = 4.0
	smoke_pm.gravity = Vector3(1.2, 0.6, 0.4)
	smoke_pm.scale_min = 3.0
	smoke_pm.scale_max = 5.0
	smoke_pm.scale_over_velocity_min = 0.0
	smoke_pm.color = Color(0.16, 0.09, 0.08, 0.5)
	smoke.process_material = smoke_pm
	var smoke_quad = QuadMesh.new()
	smoke_quad.size = Vector2(4.0, 4.0)
	smoke_quad.material = _particle_material(Color(0.35, 0.2, 0.16, 0.4))
	smoke.draw_pass_1 = smoke_quad
	smoke.position = Vector3(0, height, 0)
	cone.add_child(smoke)

	# One-shot ember burst for eruption pulses
	eruption_burst = GPUParticles3D.new()
	eruption_burst.amount = 90
	eruption_burst.lifetime = 3.5
	eruption_burst.one_shot = true
	eruption_burst.explosiveness = 0.9
	eruption_burst.emitting = false
	eruption_burst.visibility_aabb = AABB(Vector3(-30, -40, -30), Vector3(60, 70, 60))
	var burst_pm = ParticleProcessMaterial.new()
	burst_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	burst_pm.emission_sphere_radius = crater_r * 0.5
	burst_pm.direction = Vector3(0, 1, 0)
	burst_pm.spread = 25.0
	burst_pm.initial_velocity_min = 14.0
	burst_pm.initial_velocity_max = 26.0
	burst_pm.gravity = Vector3(0, -9.0, 0)
	burst_pm.scale_min = 0.6
	burst_pm.scale_max = 1.4
	eruption_burst.process_material = burst_pm
	var burst_quad = QuadMesh.new()
	burst_quad.size = Vector2(0.5, 0.5)
	burst_quad.material = _particle_material(Color(1.0, 0.45, 0.08, 0.95), true)
	eruption_burst.draw_pass_1 = burst_quad
	eruption_burst.position = Vector3(0, height, 0)
	cone.add_child(eruption_burst)

	eruption_timer = randf_range(2.0, 5.0)

func _spawn_pagoda(pts: Array):
	# Sit a pagoda silhouette on the mid ridge, under the moon
	var segs = pts[0].size()
	var moon_azimuth = atan2(-0.9, 0.35)
	var j = int(round(fposmod(moon_azimuth, TAU) / TAU * segs)) % segs
	var mid_row = pts[pts.size() / 2]
	var base: Vector3 = mid_row[j]

	var pagoda = Node3D.new()
	pagoda.position = Vector3(base.x, base.y * 0.7, base.z)
	_add_prop(pagoda)

	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.012, 0.028, 0.026)

	var tier_widths = [9.0, 6.5, 4.2]
	var roof_widths = [12.0, 9.0, 6.0]
	var y = 0.0
	for i in range(3):
		var tier = MeshInstance3D.new()
		var t_box = BoxMesh.new()
		t_box.size = Vector3(tier_widths[i], 2.2, tier_widths[i])
		tier.mesh = t_box
		tier.material_override = mat
		tier.position = Vector3(0, y + 1.1, 0)
		pagoda.add_child(tier)
		y += 2.2

		var roof = MeshInstance3D.new()
		var r_prism = PrismMesh.new()
		r_prism.size = Vector3(roof_widths[i], 1.8, roof_widths[i])
		roof.mesh = r_prism
		roof.material_override = mat
		roof.position = Vector3(0, y + 0.9, 0)
		pagoda.add_child(roof)
		y += 1.4

# ------------------------------------------------------------------
# Weather particle systems
# ------------------------------------------------------------------

func _spawn_motes(color: Color, amount: int):
	var p = GPUParticles3D.new()
	p.amount = amount
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.visibility_aabb = AABB(Vector3(-30, -2, -30), Vector3(60, 20, 60))
	var pm = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 2.5, 24)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 30.0
	pm.initial_velocity_min = 0.15
	pm.initial_velocity_max = 0.5
	pm.gravity = Vector3(0, 0.25, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	pm.color_ramp = _fade_ramp(color)
	p.process_material = pm
	var quad = QuadMesh.new()
	quad.size = Vector2(0.07, 0.07)
	quad.material = _particle_material(Color(color.r, color.g, color.b, 0.9), true)
	p.draw_pass_1 = quad
	p.position = Vector3(0, 2.5, 0)
	_add_prop(p)

func _spawn_embers():
	var p = GPUParticles3D.new()
	p.amount = 220
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.visibility_aabb = AABB(Vector3(-30, -2, -30), Vector3(60, 25, 60))
	var pm = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 0.5, 24)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 20.0
	pm.initial_velocity_min = 0.3
	pm.initial_velocity_max = 0.9
	pm.gravity = Vector3(0.5, 0.9, 0.2)
	pm.scale_min = 0.4
	pm.scale_max = 1.0
	pm.color_ramp = _fade_ramp(Color(1.0, 0.5, 0.1))
	p.process_material = pm
	var quad = QuadMesh.new()
	quad.size = Vector2(0.09, 0.09)
	quad.material = _particle_material(Color(1.0, 0.55, 0.12, 0.95), true)
	p.draw_pass_1 = quad
	p.position = Vector3(0, 0.4, 0)
	_add_prop(p)

func _spawn_petals():
	var p = GPUParticles3D.new()
	p.amount = 130
	p.lifetime = 10.0
	p.preprocess = 10.0
	p.visibility_aabb = AABB(Vector3(-30, -2, -30), Vector3(60, 20, 60))
	var pm = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 5, 24)
	pm.direction = Vector3(0.3, -1, 0.1)
	pm.spread = 25.0
	pm.initial_velocity_min = 0.4
	pm.initial_velocity_max = 0.9
	pm.gravity = Vector3(0.4, -0.7, 0.15)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -90.0
	pm.angular_velocity_max = 90.0
	pm.scale_min = 0.6
	pm.scale_max = 1.1
	pm.color = Color(1.0, 0.68, 0.8, 0.9)
	p.process_material = pm
	var quad = QuadMesh.new()
	quad.size = Vector2(0.13, 0.13)
	quad.material = _particle_material(Color(1.0, 0.68, 0.8, 0.9))
	p.draw_pass_1 = quad
	p.position = Vector3(0, 6, 0)
	_add_prop(p)

func _spawn_mist():
	var p = GPUParticles3D.new()
	p.amount = 16
	p.lifetime = 14.0
	p.preprocess = 14.0
	p.visibility_aabb = AABB(Vector3(-32, -2, -32), Vector3(64, 12, 64))
	var pm = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 0.4, 24)
	pm.direction = Vector3(1, 0, 0.2)
	pm.spread = 12.0
	pm.initial_velocity_min = 0.3
	pm.initial_velocity_max = 0.7
	pm.gravity = Vector3(0, 0, 0)
	pm.scale_min = 3.0
	pm.scale_max = 5.5
	pm.color_ramp = _fade_ramp(Color(0.5, 0.7, 0.65), 0.09)
	p.process_material = pm
	var quad = QuadMesh.new()
	quad.size = Vector2(2.4, 1.4)
	quad.material = _particle_material(Color(0.5, 0.7, 0.65, 0.09))
	p.draw_pass_1 = quad
	p.position = Vector3(0, 0.7, 0)
	_add_prop(p)

func _spawn_rain():
	var p = GPUParticles3D.new()
	p.amount = 650
	p.lifetime = 0.9
	p.preprocess = 1.0
	p.visibility_aabb = AABB(Vector3(-30, -2, -30), Vector3(60, 25, 60))
	var pm = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(26, 1, 26)
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 0.0
	pm.initial_velocity_min = 16.0
	pm.initial_velocity_max = 22.0
	pm.gravity = Vector3(0.8, -8.0, 0)
	p.process_material = pm
	var quad = QuadMesh.new()
	quad.size = Vector2(0.035, 0.55)
	var mat = _particle_material(Color(0.65, 0.75, 0.95, 0.3))
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	quad.material = mat
	p.draw_pass_1 = quad
	p.position = Vector3(0, 13, 0)
	_add_prop(p)

# ------------------------------------------------------------------
# Dynamic events
# ------------------------------------------------------------------

func _eruption_pulse():
	if crater_mat:
		var tw = create_tween()
		tw.tween_property(crater_mat, "emission_energy_multiplier", 8.0, 0.4).set_trans(Tween.TRANS_SINE)
		tw.tween_property(crater_mat, "emission_energy_multiplier", 3.5, 1.6).set_trans(Tween.TRANS_SINE)
		active_tweens.append(tw)
	if crater_light:
		var tw2 = create_tween()
		tw2.tween_property(crater_light, "light_energy", 7.0, 0.4).set_trans(Tween.TRANS_SINE)
		tw2.tween_property(crater_light, "light_energy", 3.0, 1.6).set_trans(Tween.TRANS_SINE)
		active_tweens.append(tw2)
	if eruption_burst:
		eruption_burst.restart()

func _strike_lightning():
	# Double-flicker sky flash
	var tw = create_tween()
	tw.tween_property(sky_mat, "shader_parameter/flash", 1.0, 0.04)
	tw.tween_property(sky_mat, "shader_parameter/flash", 0.25, 0.09)
	tw.tween_property(sky_mat, "shader_parameter/flash", 0.85, 0.06)
	tw.tween_property(sky_mat, "shader_parameter/flash", 0.0, 0.45)
	active_tweens.append(tw)

	# The world lights up with the strike
	var resting_energy = _theme_config(current_type).light_energy
	var tw2 = create_tween()
	tw2.tween_property(dir_light, "light_energy", resting_energy + 2.2, 0.05)
	tw2.tween_property(dir_light, "light_energy", resting_energy, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	active_tweens.append(tw2)

	_spawn_lightning_bolt()

	if AudioManager.has_method("play_sfx_thunder"):
		AudioManager.play_sfx_thunder()

func _spawn_lightning_bolt():
	# Jagged bolt striking a distant mountain in the visible (north) half
	var bolt = Node3D.new()
	add_child(bolt)

	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.85, 0.9, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.7, 0.8, 1.0)
	mat.emission_energy_multiplier = 5.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# Strike in the visible gap between the arena and the mountain wall
	var pos = Vector3(randf_range(-40, 40), 26.0, randf_range(-68, -30))
	while pos.y > 4.0:
		var next = pos + Vector3(randf_range(-3.0, 3.0), -randf_range(4.5, 6.5), randf_range(-2.0, 2.0))
		var seg = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(0.35, pos.distance_to(next), 0.35)
		seg.mesh = box
		seg.material_override = mat
		seg.position = (pos + next) * 0.5
		var d = (next - pos).normalized()
		seg.basis = Basis(Quaternion(Vector3.UP, d))
		bolt.add_child(seg)
		pos = next

	var strike_light = OmniLight3D.new()
	strike_light.light_color = Color(0.7, 0.8, 1.0)
	strike_light.light_energy = 5.0
	strike_light.omni_range = 60.0
	strike_light.position = pos + Vector3(0, 8, 0)
	bolt.add_child(strike_light)

	var tw = create_tween()
	tw.tween_interval(0.12)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.18)
	tw.parallel().tween_property(strike_light, "light_energy", 0.0, 0.18)
	tw.tween_callback(bolt.queue_free)

# ------------------------------------------------------------------
# Helpers
# ------------------------------------------------------------------

func _build_skirt():
	# Huge ground plane carrying the floor look out to the horizon
	skirt = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(600, 600)
	skirt.mesh = plane
	skirt.position.y = -0.06
	skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(skirt)

func _grid_material(grid_color: Color, bg_color: Color, fog_color: Color) -> ShaderMaterial:
	var mat: ShaderMaterial = load("res://materials/floor_grid.tres").duplicate()
	mat.set_shader_parameter("grid_color", grid_color)
	mat.set_shader_parameter("bg_color", bg_color)
	mat.set_shader_parameter("fog_color", fog_color)
	mat.set_shader_parameter("fog_start", 25.0)
	mat.set_shader_parameter("fog_end", 130.0)
	return mat

func _plain_ground_material(color: Color, fog_color: Color) -> ShaderMaterial:
	# Lineless ground fading into the horizon haze: enormous grid cells with
	# black lines means no visible grid and zero line emission
	var mat = _grid_material(Color(0, 0, 0), color, fog_color)
	mat.set_shader_parameter("grid_size", 10000.0)
	mat.set_shader_parameter("line_width", 0.0)
	return mat

func _glow_material(albedo: Color, emission: Color, energy: float) -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.emission_enabled = true
	mat.emission = emission
	mat.emission_energy_multiplier = energy
	return mat

func _particle_material(color: Color, additive := false) -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = color
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	if additive:
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return mat

func _fade_ramp(color: Color, peak_alpha := 1.0) -> GradientTexture1D:
	# Fade in -> hold -> fade out over the particle lifetime
	var g = Gradient.new()
	g.set_color(0, Color(color.r, color.g, color.b, 0.0))
	g.set_color(1, Color(color.r, color.g, color.b, 0.0))
	g.add_point(0.15, Color(color.r, color.g, color.b, peak_alpha))
	g.add_point(0.75, Color(color.r, color.g, color.b, peak_alpha))
	var tex = GradientTexture1D.new()
	tex.gradient = g
	return tex

func _add_prop(node: Node3D):
	add_child(node)
	props.append(node)

func _clear():
	for t in active_tweens:
		if is_instance_valid(t):
			t.kill()
	active_tweens.clear()

	for prop in props:
		if is_instance_valid(prop):
			prop.queue_free()
	props.clear()

	crater_mat = null
	crater_light = null
	eruption_burst = null
	if sky_mat:
		sky_mat.set_shader_parameter("flash", 0.0)
