extends CharacterBody3D

signal enemy_kicked(enemy)

@onready var visuals = $Visuals

var is_kicking = false
var kick_direction = Vector3.ZERO
var current_kick_tween: Tween

# References to procedurally created nodes
var hat_node: Node3D = null
var outfit_node: Node3D = null
var left_foot_node: Node3D = null
var right_foot_node: Node3D = null

func _ready():
	build_base_body()
	update_armor()

func build_base_body():
	# Torso (Capsule)
	var torso = MeshInstance3D.new()
	var torso_mesh = CapsuleMesh.new()
	torso_mesh.radius = 0.3
	torso_mesh.height = 1.0
	torso.mesh = torso_mesh
	torso.material_override = load("res://materials/player_body.tres")
	torso.position = Vector3(0, 0.9, 0)
	torso.name = "Torso"
	visuals.add_child(torso)
	
	# Head (Sphere)
	var head = MeshInstance3D.new()
	var head_mesh = SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	head.mesh = head_mesh
	head.material_override = load("res://materials/player_body.tres")
	head.position = Vector3(0, 1.6, 0)
	head.name = "Head"
	visuals.add_child(head)

	# Left Leg / Foot Pivot
	var left_leg_pivot = Node3D.new()
	left_leg_pivot.name = "LeftLegPivot"
	left_leg_pivot.position = Vector3(-0.25, 0.4, 0)
	visuals.add_child(left_leg_pivot)
	
	var left_leg = MeshInstance3D.new()
	var leg_mesh = BoxMesh.new()
	leg_mesh.size = Vector3(0.12, 0.5, 0.12)
	left_leg.mesh = leg_mesh
	left_leg.material_override = load("res://materials/player_body.tres")
	left_leg.position = Vector3(0, -0.2, 0)
	left_leg.name = "Leg"
	left_leg_pivot.add_child(left_leg)
	
	# Right Leg / Foot Pivot
	var right_leg_pivot = Node3D.new()
	right_leg_pivot.name = "RightLegPivot"
	right_leg_pivot.position = Vector3(0.25, 0.4, 0)
	visuals.add_child(right_leg_pivot)
	
	var right_leg = MeshInstance3D.new()
	right_leg.mesh = leg_mesh
	right_leg.material_override = load("res://materials/player_body.tres")
	right_leg.position = Vector3(0, -0.2, 0)
	right_leg.name = "Leg"
	right_leg_pivot.add_child(right_leg)

func update_armor():
	# Clear existing armor attachments
	if hat_node:
		hat_node.queue_free()
		hat_node = null
	if outfit_node:
		outfit_node.queue_free()
		outfit_node = null
	if left_foot_node:
		left_foot_node.queue_free()
		left_foot_node = null
	if right_foot_node:
		right_foot_node.queue_free()
		right_foot_node = null
		
	var head = visuals.get_node_or_null("Head")
	var torso = visuals.get_node_or_null("Torso")
	var left_leg_pivot = visuals.get_node_or_null("LeftLegPivot")
	var right_leg_pivot = visuals.get_node_or_null("RightLegPivot")
	
	if not head or not torso or not left_leg_pivot or not right_leg_pivot:
		return
		
	# 1. HATS
	if Global.equipped_hat != "none":
		hat_node = Node3D.new()
		hat_node.name = "Hat"
		head.add_child(hat_node)
		
		if Global.equipped_hat == "cowboy":
			var brim = MeshInstance3D.new()
			var brim_mesh = CylinderMesh.new()
			brim_mesh.top_radius = 0.45
			brim_mesh.bottom_radius = 0.45
			brim_mesh.height = 0.02
			brim.mesh = brim_mesh
			brim.material_override = load("res://materials/armor_cowboy.tres")
			brim.position = Vector3(0, 0.15, 0)
			hat_node.add_child(brim)
			
			var crown = MeshInstance3D.new()
			var crown_mesh = CylinderMesh.new()
			crown_mesh.top_radius = 0.22
			crown_mesh.bottom_radius = 0.25
			crown_mesh.height = 0.2
			crown.mesh = crown_mesh
			crown.material_override = load("res://materials/armor_cowboy.tres")
			crown.position = Vector3(0, 0.25, 0)
			hat_node.add_child(crown)
			
		elif Global.equipped_hat == "viking":
			var cap = MeshInstance3D.new()
			var cap_mesh = SphereMesh.new()
			cap_mesh.radius = 0.26
			cap_mesh.height = 0.3
			cap.mesh = cap_mesh
			cap.material_override = load("res://materials/armor_viking.tres")
			cap.position = Vector3(0, 0.12, 0)
			hat_node.add_child(cap)
			
			var horn_mesh = CylinderMesh.new()
			horn_mesh.top_radius = 0.01
			horn_mesh.bottom_radius = 0.06
			horn_mesh.height = 0.25
			
			var l_horn = MeshInstance3D.new()
			l_horn.mesh = horn_mesh
			l_horn.material_override = load("res://materials/armor_chef.tres") # horns white
			l_horn.position = Vector3(-0.2, 0.25, 0)
			l_horn.rotation_degrees = Vector3(0, 0, 45)
			hat_node.add_child(l_horn)
			
			var r_horn = MeshInstance3D.new()
			r_horn.mesh = horn_mesh
			r_horn.material_override = load("res://materials/armor_chef.tres")
			r_horn.position = Vector3(0.2, 0.25, 0)
			r_horn.rotation_degrees = Vector3(0, 0, -45)
			hat_node.add_child(r_horn)
			
		elif Global.equipped_hat == "chef":
			var hat = MeshInstance3D.new()
			var hat_mesh = CylinderMesh.new()
			hat_mesh.top_radius = 0.3
			hat_mesh.bottom_radius = 0.22
			hat_mesh.height = 0.35
			hat.mesh = hat_mesh
			hat.material_override = load("res://materials/armor_chef.tres")
			hat.position = Vector3(0, 0.28, 0)
			hat_node.add_child(hat)

	# 2. OUTFITS
	if Global.equipped_outfit != "none":
		outfit_node = Node3D.new()
		outfit_node.name = "Outfit"
		torso.add_child(outfit_node)
		
		if Global.equipped_outfit == "cape":
			# Left shoulder strap to connect the cape visually
			var l_strap = MeshInstance3D.new()
			var strap_mesh = BoxMesh.new()
			strap_mesh.size = Vector3(0.08, 0.06, 0.25)
			l_strap.mesh = strap_mesh
			l_strap.material_override = load("res://materials/armor_cape.tres")
			l_strap.position = Vector3(-0.18, 0.44, 0.16)
			l_strap.rotation_degrees = Vector3(10, 0, 0)
			outfit_node.add_child(l_strap)
			
			# Right shoulder strap
			var r_strap = MeshInstance3D.new()
			r_strap.mesh = strap_mesh
			r_strap.material_override = load("res://materials/armor_cape.tres")
			r_strap.position = Vector3(0.18, 0.44, 0.16)
			r_strap.rotation_degrees = Vector3(10, 0, 0)
			outfit_node.add_child(r_strap)

			# Single smooth, wind-blown, curved cape mesh
			var cape = MeshInstance3D.new()
			cape.mesh = generate_cape_mesh()
			cape.material_override = load("res://materials/armor_cape.tres")
			# Position it high on the back near the neck/shoulders
			cape.position = Vector3(0, 0.44, 0.28)
			outfit_node.add_child(cape)
			
		elif Global.equipped_outfit == "ninja":
			# 1. Head Cowl wrapping the player's head
			var cowl = MeshInstance3D.new()
			var cowl_mesh = SphereMesh.new()
			cowl_mesh.radius = 0.26
			cowl_mesh.height = 0.52
			cowl.mesh = cowl_mesh
			cowl.material_override = load("res://materials/armor_ninja.tres") # Black
			cowl.name = "NinjaCowl"
			head.add_child(cowl)
			
			# Horizontal cyan slit showing eyes through the cowl
			var slit = MeshInstance3D.new()
			var slit_mesh = BoxMesh.new()
			slit_mesh.size = Vector3(0.28, 0.08, 0.02)
			slit.mesh = slit_mesh
			# Use the cyan player body material for the eyes/skin showing through
			slit.material_override = load("res://materials/player_body.tres")
			slit.position = Vector3(0, 0.06, -0.245)
			cowl.add_child(slit)

			# 2. Black ninja Gi vest covering the torso capsule
			var vest = MeshInstance3D.new()
			var vest_mesh = CylinderMesh.new()
			vest_mesh.top_radius = 0.31
			vest_mesh.bottom_radius = 0.31
			vest_mesh.height = 0.85
			vest.mesh = vest_mesh
			vest.material_override = load("res://materials/armor_ninja.tres")
			vest.position = Vector3(0, 0.05, 0)
			outfit_node.add_child(vest)
			
			# Red sash waist belt
			var sash = MeshInstance3D.new()
			var sash_mesh = CylinderMesh.new()
			sash_mesh.top_radius = 0.32
			sash_mesh.bottom_radius = 0.32
			sash_mesh.height = 0.08
			sash.mesh = sash_mesh
			sash.material_override = load("res://materials/armor_cape.tres") # Glowing Red
			sash.position = Vector3(0, -0.2, 0)
			outfit_node.add_child(sash)

			# Left slanted shoulder guard
			var l_guard = MeshInstance3D.new()
			var guard_mesh = BoxMesh.new()
			guard_mesh.size = Vector3(0.18, 0.08, 0.25)
			l_guard.mesh = guard_mesh
			l_guard.material_override = load("res://materials/armor_ninja.tres")
			l_guard.position = Vector3(-0.34, 0.38, 0)
			l_guard.rotation_degrees = Vector3(0, 0, 15)
			outfit_node.add_child(l_guard)
			
			# Right slanted shoulder guard
			var r_guard = MeshInstance3D.new()
			r_guard.mesh = guard_mesh
			r_guard.material_override = load("res://materials/armor_ninja.tres")
			r_guard.position = Vector3(0.34, 0.38, 0)
			r_guard.rotation_degrees = Vector3(0, 0, -15)
			outfit_node.add_child(r_guard)

			# 3. Flowing wind-swept red scarf trailing from the collar
			var scarf = MeshInstance3D.new()
			scarf.mesh = generate_scarf_mesh()
			scarf.material_override = load("res://materials/armor_cape.tres") # Red
			scarf.position = Vector3(0.08, 0.42, 0.28) # Off-center flow
			outfit_node.add_child(scarf)
			
		elif Global.equipped_outfit == "suit":
			# Black shoulder pads to give the suit structure
			var shoulders = MeshInstance3D.new()
			var pad_mesh = BoxMesh.new()
			pad_mesh.size = Vector3(0.68, 0.1, 0.35)
			shoulders.mesh = pad_mesh
			shoulders.material_override = load("res://materials/armor_suit.tres")
			shoulders.position = Vector3(0, 0.42, 0)
			outfit_node.add_child(shoulders)
			
			# Black jacket back
			var jacket_back = MeshInstance3D.new()
			var back_mesh = BoxMesh.new()
			back_mesh.size = Vector3(0.62, 0.75, 0.06)
			jacket_back.mesh = back_mesh
			jacket_back.material_override = load("res://materials/armor_suit.tres")
			jacket_back.position = Vector3(0, 0.04, 0.29)
			outfit_node.add_child(jacket_back)
			
			# White shirt insert
			var shirt = MeshInstance3D.new()
			var shirt_mesh = BoxMesh.new()
			shirt_mesh.size = Vector3(0.24, 0.35, 0.02)
			shirt.mesh = shirt_mesh
			shirt.material_override = load("res://materials/armor_chef.tres") # Solid white
			shirt.position = Vector3(0, 0.22, -0.30)
			outfit_node.add_child(shirt)
			
			# Left slanted lapel
			var l_lapel = MeshInstance3D.new()
			var lapel_mesh = BoxMesh.new()
			lapel_mesh.size = Vector3(0.06, 0.42, 0.03)
			l_lapel.mesh = lapel_mesh
			l_lapel.material_override = load("res://materials/armor_suit.tres")
			l_lapel.position = Vector3(-0.09, 0.18, -0.31)
			l_lapel.rotation_degrees = Vector3(0, 5, 20)
			outfit_node.add_child(l_lapel)
			
			# Right slanted lapel
			var r_lapel = MeshInstance3D.new()
			r_lapel.mesh = lapel_mesh
			r_lapel.material_override = load("res://materials/armor_suit.tres")
			r_lapel.position = Vector3(0.09, 0.18, -0.31)
			r_lapel.rotation_degrees = Vector3(0, -5, -20)
			outfit_node.add_child(r_lapel)
			
			# Red Bow Tie - Center Knot
			var tie_knot = MeshInstance3D.new()
			var knot_mesh = BoxMesh.new()
			knot_mesh.size = Vector3(0.05, 0.05, 0.04)
			tie_knot.mesh = knot_mesh
			tie_knot.material_override = load("res://materials/armor_cape.tres") # Red
			tie_knot.position = Vector3(0, 0.36, -0.32)
			outfit_node.add_child(tie_knot)
			
			# Red Bow Tie - Left Wing
			var tie_l = MeshInstance3D.new()
			var wing_mesh = PrismMesh.new()
			wing_mesh.size = Vector3(0.06, 0.1, 0.03)
			tie_l.mesh = wing_mesh
			tie_l.material_override = load("res://materials/armor_cape.tres")
			tie_l.position = Vector3(-0.06, 0.36, -0.32)
			tie_l.rotation_degrees = Vector3(0, 0, -90) # Point tip to center
			outfit_node.add_child(tie_l)
			
			# Red Bow Tie - Right Wing
			var tie_r = MeshInstance3D.new()
			tie_r.mesh = wing_mesh
			tie_r.material_override = load("res://materials/armor_cape.tres")
			tie_r.position = Vector3(0.06, 0.36, -0.32)
			tie_r.rotation_degrees = Vector3(0, 0, 90) # Point tip to center
			outfit_node.add_child(tie_r)
			
			# Gold Button at the waist
			var button = MeshInstance3D.new()
			var btn_mesh = CylinderMesh.new()
			btn_mesh.top_radius = 0.025
			btn_mesh.bottom_radius = 0.025
			btn_mesh.height = 0.015
			button.mesh = btn_mesh
			button.material_override = load("res://materials/armor_golden.tres")
			button.position = Vector3(0, -0.05, -0.32)
			button.rotation_degrees = Vector3(90, 0, 0)
			outfit_node.add_child(button)

	# 3. SHOES
	if Global.equipped_shoes != "none":
		var shoe_mat: Material = null
		if Global.equipped_shoes == "spikes":
			shoe_mat = load("res://materials/armor_viking.tres")
		elif Global.equipped_shoes == "golden":
			shoe_mat = load("res://materials/armor_golden.tres")
		elif Global.equipped_shoes == "rocket":
			shoe_mat = load("res://materials/armor_rocket.tres")
			
		if shoe_mat:
			# Left Shoe
			var left_leg = left_leg_pivot.get_node_or_null("Leg")
			if left_leg:
				left_foot_node = MeshInstance3D.new()
				var foot_mesh = BoxMesh.new()
				foot_mesh.size = Vector3(0.16, 0.12, 0.3)
				left_foot_node.mesh = foot_mesh
				if Global.equipped_shoes == "rocket":
					left_foot_node.material_override = load("res://materials/armor_ninja.tres") # Black base
				else:
					left_foot_node.material_override = shoe_mat
				left_foot_node.position = Vector3(0, -0.15, -0.08)
				left_leg.add_child(left_foot_node)
				_customize_shoe(left_foot_node, Global.equipped_shoes, shoe_mat, -1)
				
			# Right Shoe
			var right_leg = right_leg_pivot.get_node_or_null("Leg")
			if right_leg:
				right_foot_node = MeshInstance3D.new()
				var foot_mesh = BoxMesh.new()
				foot_mesh.size = Vector3(0.16, 0.12, 0.3)
				right_foot_node.mesh = foot_mesh
				if Global.equipped_shoes == "rocket":
					right_foot_node.material_override = load("res://materials/armor_ninja.tres") # Black base
				else:
					right_foot_node.material_override = shoe_mat
				right_foot_node.position = Vector3(0, -0.15, -0.08)
				right_leg.add_child(right_foot_node)
				_customize_shoe(right_foot_node, Global.equipped_shoes, shoe_mat, 1)

func _process(delta):
	# Animate rocket boots if equipped
	if Global.equipped_shoes == "rocket":
		animate_rocket_boots(delta)
		
	if is_kicking:
		return
		
	if Input.is_action_just_pressed("kick_up"):
		kick(Vector3(0, 0, -1))
	elif Input.is_action_just_pressed("kick_down"):
		kick(Vector3(0, 0, 1))
	elif Input.is_action_just_pressed("kick_left"):
		kick(Vector3(-1, 0, 0))
	elif Input.is_action_just_pressed("kick_right"):
		kick(Vector3(1, 0, 0))

func kick(dir: Vector3):
	var left_leg = visuals.get_node_or_null("LeftLegPivot")
	var right_leg = visuals.get_node_or_null("RightLegPivot")
	
	if not left_leg or not right_leg:
		return
		
	is_kicking = true
	kick_direction = dir
	
	# Face the kick direction
	var target_angle = atan2(-dir.x, -dir.z)
	visuals.rotation.y = target_angle
	
	# Select leg randomly
	var active_leg = left_leg if randf() > 0.5 else right_leg
	var original_pos = active_leg.position
	var original_rot = active_leg.rotation
	
	if current_kick_tween:
		current_kick_tween.kill()
		
	current_kick_tween = create_tween()
	
	# 1. Kick extension (parallel position + rotation)
	# Rotate leg almost horizontal (+95 degrees) and slide hip forward only slightly (-0.35 Z)
	current_kick_tween.tween_property(active_leg, "position", original_pos + Vector3(0, 0.15, -0.35), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	current_kick_tween.parallel().tween_property(active_leg, "rotation_degrees", Vector3(95, 0, 0), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# 2. Hit detection at peak of kick
	current_kick_tween.tween_callback(perform_hit_check)
	
	# 3. Retract back (parallel position + rotation)
	current_kick_tween.tween_property(active_leg, "position", original_pos, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	current_kick_tween.parallel().tween_property(active_leg, "rotation", original_rot, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# 4. Clean up state
	current_kick_tween.tween_callback(func(): is_kicking = false)

func perform_hit_check():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var hit_any = false
	var kick_range = 2.5
	var kick_angle_limit = 45.0
	
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.state != 0: # STATE_WALKING
			continue
			
		var to_enemy = enemy.global_position - global_position
		to_enemy.y = 0
		var distance = to_enemy.length()
		
		if distance <= kick_range:
			var dir_to_enemy = to_enemy.normalized()
			var dot = kick_direction.dot(dir_to_enemy)
			var angle = rad_to_deg(acos(dot))
			
			if angle <= kick_angle_limit:
				enemy.kick(kick_direction)
				enemy_kicked.emit(enemy)
				hit_any = true
				
	if hit_any:
		AudioManager.play_sfx_kick()

func generate_cape_mesh() -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var num_segments = 8
	var top_width = 0.36
	var bottom_width = 0.65
	var total_length = 0.95
	
	# Generate points for each horizontal segment slice
	var points = []
	for i in range(num_segments + 1):
		var t = float(i) / num_segments
		var w = lerp(top_width, bottom_width, t)
		var y = -total_length * t
		
		# Base curve: folds backward progressively
		var base_z = 0.28 * (t * t)
		
		# Wind sway: sways to the side (X) and ripples back and forth (Z)
		# We use sine functions to create a dynamic frozen-ripple shape
		var wind_sway_x = 0.08 * sin(t * PI * 1.5)
		var wind_ripple_z = 0.06 * sin(t * PI * 2.2)
		
		# For the top segment (i == 0), keep displacement 0 so it attaches perfectly to the neck/shoulders
		if i == 0:
			wind_sway_x = 0.0
			wind_ripple_z = 0.0
			
		var final_z = base_z + wind_ripple_z
		
		# Left and Right vertices of the slice
		var left_v = Vector3(-w / 2.0 + wind_sway_x, y, final_z)
		var right_v = Vector3(w / 2.0 + wind_sway_x, y, final_z)
		
		points.append([left_v, right_v])
		
	# Build the triangles using the points
	for i in range(num_segments):
		var p0_l = points[i][0]
		var p0_r = points[i][1]
		var p1_l = points[i+1][0]
		var p1_r = points[i+1][1]
		
		# Front faces
		st.add_vertex(p0_l)
		st.add_vertex(p1_l)
		st.add_vertex(p0_r)
		
		st.add_vertex(p0_r)
		st.add_vertex(p1_l)
		st.add_vertex(p1_r)
		
		# Back faces (for double-sided visibility)
		st.add_vertex(p0_l)
		st.add_vertex(p0_r)
		st.add_vertex(p1_l)
		
		st.add_vertex(p0_r)
		st.add_vertex(p1_r)
		st.add_vertex(p1_l)
		
	st.generate_normals()
	return st.commit()

func generate_scarf_mesh() -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var num_segments = 8
	var top_width = 0.12
	var bottom_width = 0.16
	var total_length = 0.85
	
	var points = []
	for i in range(num_segments + 1):
		var t = float(i) / num_segments
		var w = lerp(top_width, bottom_width, t)
		var y = -0.15 * t # Drops slightly
		
		# Flows backward dynamically
		var base_z = 0.75 * t
		
		# Wind sways: sways horizontally and ripples vertically
		var wind_sway_x = 0.15 * sin(t * PI * 1.8)
		var wind_ripple_z = 0.08 * sin(t * PI * 2.5)
		
		if i == 0:
			wind_sway_x = 0.0
			wind_ripple_z = 0.0
			
		var final_z = base_z + wind_ripple_z
		
		# Left and Right vertices of the scarf slice
		var left_v = Vector3(-w / 2.0 + wind_sway_x, y, final_z)
		var right_v = Vector3(w / 2.0 + wind_sway_x, y, final_z)
		points.append([left_v, right_v])
		
	# Build geometry
	for i in range(num_segments):
		var p0_l = points[i][0]
		var p0_r = points[i][1]
		var p1_l = points[i+1][0]
		var p1_r = points[i+1][1]
		
		# Front faces
		st.add_vertex(p0_l)
		st.add_vertex(p1_l)
		st.add_vertex(p0_r)
		
		st.add_vertex(p0_r)
		st.add_vertex(p1_l)
		st.add_vertex(p1_r)
		
		# Back faces
		st.add_vertex(p0_l)
		st.add_vertex(p0_r)
		st.add_vertex(p1_l)
		
		st.add_vertex(p0_r)
		st.add_vertex(p1_r)
		st.add_vertex(p1_l)
		
	st.generate_normals()
	return st.commit()

func _customize_shoe(foot_node: MeshInstance3D, type: String, mat: Material, side_sign: int):
	if type == "spikes":
		var spike = MeshInstance3D.new()
		var spike_mesh = CylinderMesh.new()
		spike_mesh.top_radius = 0.0
		spike_mesh.bottom_radius = 0.04
		spike_mesh.height = 0.12
		spike.mesh = spike_mesh
		spike.material_override = mat
		spike.position = Vector3(0, 0, -0.18)
		spike.rotation_degrees = Vector3(-90, 0, 0)
		foot_node.add_child(spike)
		
	elif type == "golden":
		# Golden wing on outer side
		var wing = MeshInstance3D.new()
		var wing_mesh = PrismMesh.new()
		wing_mesh.size = Vector3(0.02, 0.12, 0.16)
		wing.mesh = wing_mesh
		wing.material_override = mat
		wing.position = Vector3(0.09 * side_sign, 0.05, 0.06)
		wing.rotation_degrees = Vector3(0, 90 * side_sign, 15 * side_sign)
		foot_node.add_child(wing)
		
		# Golden ankle cuff
		var cuff = MeshInstance3D.new()
		var cuff_mesh = BoxMesh.new()
		cuff_mesh.size = Vector3(0.18, 0.04, 0.18)
		cuff.mesh = cuff_mesh
		cuff.material_override = mat
		cuff.position = Vector3(0, 0.07, 0)
		foot_node.add_child(cuff)
		
	elif type == "rocket":
		# Neon green fuel cell on top
		var cell = MeshInstance3D.new()
		var cell_mesh = BoxMesh.new()
		cell_mesh.size = Vector3(0.14, 0.03, 0.18)
		cell.mesh = cell_mesh
		cell.material_override = mat # Green rocket material
		cell.position = Vector3(0, 0.07, -0.04)
		foot_node.add_child(cell)
		
		# Thruster nozzle at the heel (pointing backwards)
		var nozzle = MeshInstance3D.new()
		var nozzle_mesh = CylinderMesh.new()
		nozzle_mesh.top_radius = 0.045
		nozzle_mesh.bottom_radius = 0.045
		nozzle_mesh.height = 0.08
		nozzle.mesh = nozzle_mesh
		nozzle.material_override = load("res://materials/armor_viking.tres") # Steel grey
		nozzle.position = Vector3(0, -0.04, 0.15)
		nozzle.rotation_degrees = Vector3(90, 0, 0)
		nozzle.name = "Nozzle"
		foot_node.add_child(nozzle)
		
		# Orange-red flame
		var flame = MeshInstance3D.new()
		var flame_mesh = CylinderMesh.new()
		flame_mesh.top_radius = 0.035
		flame_mesh.bottom_radius = 0.005
		flame_mesh.height = 0.25
		flame.mesh = flame_mesh
		flame.name = "Flame"
		
		var flame_mat = StandardMaterial3D.new()
		flame_mat.albedo_color = Color(1.0, 0.4, 0.0, 1.0)
		flame_mat.emission_enabled = true
		flame_mat.emission = Color(1.0, 0.3, 0.0, 1.0)
		flame_mat.emission_energy_multiplier = 2.0
		flame.material_override = flame_mat
		flame.position = Vector3(0, -0.15, 0)
		nozzle.add_child(flame)

func animate_rocket_boots(delta):
	var l_flame = null
	var r_flame = null
	
	if is_instance_valid(left_foot_node):
		var nozzle = left_foot_node.get_node_or_null("Nozzle")
		if nozzle:
			l_flame = nozzle.get_node_or_null("Flame")
			
	if is_instance_valid(right_foot_node):
		var nozzle = right_foot_node.get_node_or_null("Nozzle")
		if nozzle:
			r_flame = nozzle.get_node_or_null("Flame")
			
	var base_scale_y = 1.0
	if is_kicking:
		base_scale_y = 3.0
		
	var time_val = Time.get_ticks_msec() * 0.03
	var flicker_y = base_scale_y * (1.0 + 0.2 * sin(time_val) + randf_range(-0.15, 0.15))
	var flicker_xz = 1.0 + 0.08 * cos(time_val * 1.5)
	
	if l_flame:
		l_flame.scale = Vector3(flicker_xz, flicker_y, flicker_xz)
	if r_flame:
		r_flame.scale = Vector3(flicker_xz, flicker_y, flicker_xz)
