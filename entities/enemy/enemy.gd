extends CharacterBody3D

enum State { WALKING, KICKED, DYING }

var state: State = State.WALKING
var speed: float = 2.5
var target_player: Node3D = null

# Physics parameters for Kicked state
var velocity_3d: Vector3 = Vector3.ZERO
var gravity: float = 22.0
var spin_speed: Vector3 = Vector3.ZERO

# Limb pivots for programmatic animation
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var run_timer: float = 0.0

@onready var visuals = $Visuals

func _ready():
	add_to_group("enemies")
	build_meshes()
	
	# Increase speed with current score for progressive difficulty
	speed = 2.5 + clamp(Global.current_score * 0.08, 0.0, 4.0)
	
	# Random spin speeds for Kicked flight
	spin_speed = Vector3(
		randf_range(240, 480),
		randf_range(240, 480),
		randf_range(240, 480)
	)

func build_meshes():
	# Torso (Capsule)
	var torso = MeshInstance3D.new()
	var torso_mesh = CapsuleMesh.new()
	torso_mesh.radius = 0.25
	torso_mesh.height = 0.8
	torso.mesh = torso_mesh
	torso.material_override = load("res://materials/enemy_body.tres")
	torso.position = Vector3(0, 0.75, 0)
	torso.name = "Torso"
	visuals.add_child(torso)
	
	# Head (Sphere)
	var head = MeshInstance3D.new()
	var head_mesh = SphereMesh.new()
	head_mesh.radius = 0.2
	head_mesh.height = 0.4
	head.mesh = head_mesh
	head.material_override = load("res://materials/enemy_body.tres")
	head.position = Vector3(0, 1.3, 0)
	head.name = "Head"
	visuals.add_child(head)
	
	# Common limb meshes & materials
	var leg_mesh = BoxMesh.new()
	leg_mesh.size = Vector3(0.1, 0.45, 0.1)
	
	var arm_mesh = BoxMesh.new()
	arm_mesh.size = Vector3(0.08, 0.4, 0.08)
	
	var enemy_material = load("res://materials/enemy_body.tres")
	
	# Left Leg (Pivot placed at bottom hip joints)
	left_leg_pivot = Node3D.new()
	left_leg_pivot.name = "LeftLegPivot"
	left_leg_pivot.position = Vector3(-0.13, 0.45, 0)
	visuals.add_child(left_leg_pivot)
	
	var left_leg = MeshInstance3D.new()
	left_leg.mesh = leg_mesh
	left_leg.material_override = enemy_material
	left_leg.position = Vector3(0, -0.2, 0)
	left_leg_pivot.add_child(left_leg)
	
	# Right Leg
	right_leg_pivot = Node3D.new()
	right_leg_pivot.name = "RightLegPivot"
	right_leg_pivot.position = Vector3(0.13, 0.45, 0)
	visuals.add_child(right_leg_pivot)
	
	var right_leg = MeshInstance3D.new()
	right_leg.mesh = leg_mesh
	right_leg.material_override = enemy_material
	right_leg.position = Vector3(0, -0.2, 0)
	right_leg_pivot.add_child(right_leg)
	
	# Left Arm (Pivot placed at shoulder caps)
	left_arm_pivot = Node3D.new()
	left_arm_pivot.name = "LeftArmPivot"
	left_arm_pivot.position = Vector3(-0.28, 0.9, 0)
	left_arm_pivot.rotation_degrees = Vector3(0, 0, -12)
	visuals.add_child(left_arm_pivot)
	
	var left_arm = MeshInstance3D.new()
	left_arm.mesh = arm_mesh
	left_arm.material_override = enemy_material
	left_arm.position = Vector3(0, -0.18, 0)
	left_arm_pivot.add_child(left_arm)
	
	# Right Arm
	right_arm_pivot = Node3D.new()
	right_arm_pivot.name = "RightArmPivot"
	right_arm_pivot.position = Vector3(0.28, 0.9, 0)
	right_arm_pivot.rotation_degrees = Vector3(0, 0, 12)
	visuals.add_child(right_arm_pivot)
	
	var right_arm = MeshInstance3D.new()
	right_arm.mesh = arm_mesh
	right_arm.material_override = enemy_material
	right_arm.position = Vector3(0, -0.18, 0)
	right_arm_pivot.add_child(right_arm)

func _physics_process(delta):
	if state == State.WALKING:
		move_towards_player(delta)
		animate_running(delta)
	elif state == State.KICKED:
		fly_away(delta)
		animate_flailing(delta)

func animate_running(delta):
	if not left_leg_pivot or not right_leg_pivot or not left_arm_pivot or not right_arm_pivot:
		return
		
	# Increment running cycle relative to speed
	run_timer += delta * speed * 3.5
	
	var swing_amount = 0.65 # radians swing (~37 degrees)
	left_leg_pivot.rotation.x = sin(run_timer) * swing_amount
	right_leg_pivot.rotation.x = -sin(run_timer) * swing_amount
	
	left_arm_pivot.rotation.x = -sin(run_timer) * swing_amount
	right_arm_pivot.rotation.x = sin(run_timer) * swing_amount
	
	# Restore shoulder alignment
	left_arm_pivot.rotation.z = deg_to_rad(-12)
	right_arm_pivot.rotation.z = deg_to_rad(12)
	
	# Running bob
	visuals.position.y = abs(sin(run_timer)) * 0.06

func animate_flailing(delta):
	if not left_leg_pivot or not right_leg_pivot or not left_arm_pivot or not right_arm_pivot:
		return
		
	# Spin joints independently when flying
	left_leg_pivot.rotate_x(delta * 25.0)
	left_leg_pivot.rotate_y(delta * 12.0)
	
	right_leg_pivot.rotate_x(delta * -22.0)
	right_leg_pivot.rotate_z(delta * 15.0)
	
	left_arm_pivot.rotate_y(delta * 27.0)
	left_arm_pivot.rotate_z(delta * -18.0)
	
	right_arm_pivot.rotate_x(delta * -30.0)
	right_arm_pivot.rotate_y(delta * 21.0)

func move_towards_player(delta):
	var target = Vector3.ZERO
	if target_player and is_instance_valid(target_player):
		target = target_player.global_position
		
	var dir = (target - global_position)
	dir.y = 0
	
	# If enemy is close enough to touch the player
	if dir.length() < 0.7:
		state = State.DYING
		var game_node = get_tree().current_scene
		if game_node and game_node.has_method("game_over"):
			game_node.game_over()
		return
		
	var dir_norm = dir.normalized()
	global_position += dir_norm * speed * delta
	
	# Look at player (facing them)
	visuals.look_at(Vector3(target.x, global_position.y, target.z), Vector3.UP)
	visuals.rotate_y(PI) # Flip 180 degrees so the mesh faces them

func kick(kick_dir: Vector3):
	if state == State.KICKED:
		return
		
	state = State.KICKED
	remove_from_group("enemies")
	
	# Calculate dynamic flight velocity (horizontal and vertical launch)
	velocity_3d = kick_dir.normalized() * randf_range(16.0, 22.0)
	velocity_3d.y = randf_range(9.0, 13.0)
	
	# Visual squash, stretch, and fade out
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(visuals, "scale", Vector3(1.5, 0.4, 1.5), 0.04)
	
	var shrink_tween = create_tween()
	shrink_tween.tween_property(visuals, "scale", Vector3.ZERO, 0.8).set_delay(0.04).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	shrink_tween.tween_callback(queue_free)

func fly_away(delta):
	global_position += velocity_3d * delta
	velocity_3d.y -= gravity * delta
	
	# Rotate visuals on all three axes
	visuals.rotate_x(deg_to_rad(spin_speed.x * delta))
	visuals.rotate_y(deg_to_rad(spin_speed.y * delta))
	visuals.rotate_z(deg_to_rad(spin_speed.z * delta))
