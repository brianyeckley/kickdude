extends Node3D

@onready var floor_mesh = $FloorMesh

var current_type = 0
var props: Array = []
var active_tweens: Array = []

func _ready():
	# Initial scenery load (Cyber Grid by default)
	set_scenery(0)

func set_scenery(type: int):
	current_type = type
	
	# Clear active tweens
	for t in active_tweens:
		if is_instance_valid(t):
			t.kill()
	active_tweens.clear()
	
	# Clear existing props
	for prop in props:
		if is_instance_valid(prop):
			prop.queue_free()
	props.clear()
	
	if not floor_mesh:
		return
		
	match type:
		0: # CYBER_GRID
			floor_mesh.material_override = load("res://materials/floor_grid.tres")
			
			# Floating cyan cyber-boxes at the corners
			var positions = [Vector3(-8, 0.8, -8), Vector3(8, 0.8, -8), Vector3(-8, 0.8, 8), Vector3(8, 0.8, 8)]
			for pos in positions:
				var box = MeshInstance3D.new()
				var box_mesh = BoxMesh.new()
				box_mesh.size = Vector3(1.0, 1.0, 1.0)
				box.mesh = box_mesh
				
				var mat = StandardMaterial3D.new()
				mat.albedo_color = Color(0.0, 0.7, 1.0)
				mat.emission_enabled = true
				mat.emission = Color(0.0, 0.5, 1.0)
				mat.emission_energy_multiplier = 1.5
				box.material_override = mat
				
				box.position = pos
				add_child(box)
				props.append(box)
				
				# Float up and down
				var tween = create_tween().set_loops()
				tween.tween_property(box, "position:y", pos.y + 0.3, 1.4).set_trans(Tween.TRANS_SINE)
				tween.tween_property(box, "position:y", pos.y, 1.4).set_trans(Tween.TRANS_SINE)
				active_tweens.append(tween)
				
		1: # VOLCANO
			# Magma stone floor
			var floor_mat = StandardMaterial3D.new()
			floor_mat.albedo_color = Color(0.12, 0.1, 0.1)
			floor_mat.roughness = 0.95
			floor_mesh.material_override = floor_mat
			
			# Volcanic Pillars with glowing lava ring inserts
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
				add_child(pillar)
				props.append(pillar)
				
				# Lava Ring
				var lava = MeshInstance3D.new()
				var ring = CylinderMesh.new()
				ring.top_radius = 0.52
				ring.bottom_radius = 0.52
				ring.height = 0.4
				lava.mesh = ring
				
				var lava_mat = StandardMaterial3D.new()
				lava_mat.albedo_color = Color(1.0, 0.3, 0.0)
				lava_mat.emission_enabled = true
				lava_mat.emission = Color(1.0, 0.2, 0.0)
				lava_mat.emission_energy_multiplier = 3.0
				lava.material_override = lava_mat
				lava.position = Vector3(0, -1.0, 0)
				pillar.add_child(lava)
				
		2: # CYBER_DOJO
			# Sleek dark wood floor
			var floor_mat = StandardMaterial3D.new()
			floor_mat.albedo_color = Color(0.18, 0.09, 0.04)
			floor_mat.roughness = 0.15
			floor_mat.metallic = 0.2
			floor_mesh.material_override = floor_mat
			
			# Dojo pillars with glowing green lights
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
				add_child(pillar)
				props.append(pillar)
				
				# Lantern light
				var lantern = MeshInstance3D.new()
				var l_box = BoxMesh.new()
				l_box.size = Vector3(0.4, 0.6, 0.4)
				lantern.mesh = l_box
				
				var l_mat = StandardMaterial3D.new()
				l_mat.albedo_color = Color(0.0, 1.0, 0.2)
				l_mat.emission_enabled = true
				l_mat.emission = Color(0.0, 0.8, 0.1)
				l_mat.emission_energy_multiplier = 2.5
				lantern.material_override = l_mat
				lantern.position = Vector3(0, 0.6, 0)
				pillar.add_child(lantern)
				
		3: # VAPORWAVE
			# Pink/Purple Grid
			var mat_purple = load("res://materials/floor_grid.tres").duplicate()
			mat_purple.set_shader_parameter("grid_color", Color(1.0, 0.0, 0.7))
			mat_purple.set_shader_parameter("bg_color", Color(0.02, 0.0, 0.04))
			floor_mesh.material_override = mat_purple
			
			# Background wireframe sunset pink pyramids
			var positions = [Vector3(-6, 1.2, -9), Vector3(0, 2.2, -11), Vector3(6, 1.2, -9)]
			for pos in positions:
				var pyr = MeshInstance3D.new()
				var prism = PrismMesh.new()
				prism.size = Vector3(2.5, 2.5, 2.5)
				pyr.mesh = prism
				
				var mat = StandardMaterial3D.new()
				mat.albedo_color = Color(1.0, 0.0, 0.5)
				mat.emission_enabled = true
				mat.emission = Color(0.8, 0.0, 0.6)
				mat.emission_energy_multiplier = 1.3
				pyr.material_override = mat
				pyr.position = pos
				add_child(pyr)
				props.append(pyr)
