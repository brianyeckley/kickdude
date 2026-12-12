extends Node3D

@onready var player = $Player
@onready var hud_score_label = $HUD/ScoreLabel
@onready var game_over_panel = $GameOverPanel
@onready var final_score_label = $GameOverPanel/FinalScoreLabel
@onready var initials_label_0 = $GameOverPanel/InitialsContainer/Letter0
@onready var initials_label_1 = $GameOverPanel/InitialsContainer/Letter1
@onready var initials_label_2 = $GameOverPanel/InitialsContainer/Letter2
@onready var initials_info = $GameOverPanel/InitialsInfo

var score: int = 0
var combo: int = 0
var combo_timer: float = 0.0
const COMBO_DURATION: float = 2.5

var spawn_timer: float = 0.0
var current_spawn_interval: float = 1.8
var min_spawn_interval: float = 0.45
var is_game_over: bool = false

# Initials entry state
var active_char_index = 0
var letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ_!"
var letter_indices = [0, 0, 0]

var enemy_scene = preload("res://entities/enemy/enemy.tscn")

func _ready():
	Global.current_score = 0
	score = 0
	combo = 0
	update_hud()
	game_over_panel.hide()
	
	player.enemy_kicked.connect(_on_enemy_kicked)
	
	# Wait 1.0s before spawning first enemy
	spawn_timer = 1.0
	
	AudioManager.play_game()

func _process(delta):
	if is_game_over:
		handle_initials_input()
		return
		
	# Combo decay
	if combo > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			combo = 0
			update_hud()
			
	# Spawn enemy timer
	spawn_timer -= delta
	if spawn_timer <= 0:
		spawn_enemy()
		# Scale spawn frequency down as score increases (more frequent enemies)
		var diff = clamp(score * 0.04, 0.0, 1.35)
		current_spawn_interval = clamp(1.8 - diff, min_spawn_interval, 1.8)
		spawn_timer = randf_range(current_spawn_interval * 0.8, current_spawn_interval * 1.2)

func spawn_enemy():
	var directions = [
		Vector3(0, 0, -15), # North
		Vector3(0, 0, 15),  # South
		Vector3(-15, 0, 0), # West
		Vector3(15, 0, 0)   # East
	]
	var spawn_pos = directions[randi() % directions.size()]
	
	var enemy = enemy_scene.instantiate()
	enemy.target_player = player
	add_child(enemy)
	enemy.global_position = spawn_pos

func _on_enemy_kicked(enemy):
	score += 1
	combo += 1
	combo_timer = COMBO_DURATION
	Global.current_score = score
	
	update_hud()
	spawn_sparks(enemy.global_position)
	
	# Quick zoom-bounce effect on score text
	var tween = create_tween()
	tween.tween_property(hud_score_label, "scale", Vector2(1.2, 1.2), 0.04)
	tween.tween_property(hud_score_label, "scale", Vector2(1.0, 1.0), 0.08)
	
	# Transition scenery every 20 kills
	if score > 0 and score % 20 == 0:
		change_scenery()

func spawn_sparks(pos: Vector3):
	var particles = CPUParticles3D.new()
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 15
	particles.lifetime = 0.4
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.gravity = Vector3(0, -9.8, 0)
	particles.initial_velocity_min = 4.0
	particles.initial_velocity_max = 8.0
	
	var mat = StandardMaterial3D.new()
	mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.0) # Gold sparks
	particles.material_override = mat
	
	var box = BoxMesh.new()
	box.size = Vector3(0.08, 0.08, 0.08)
	particles.mesh = box
	
	add_child(particles)
	particles.emitting = true
	particles.global_position = pos + Vector3(0, 0.8, 0) # Offset to enemy torso height
	
	get_tree().create_timer(particles.lifetime + 0.1).timeout.connect(particles.queue_free)

func update_hud():
	hud_score_label.text = "SCORE: %d" % score

func game_over():
	if is_game_over:
		return
	is_game_over = true
	
	AudioManager.stop_music()
	AudioManager.play_sfx_game_over()
	
	# Freeze all active enemies
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.speed = 0.0
			
	# Disable player inputs
	player.set_process(false)
	
	# Update final score display
	final_score_label.text = "FINAL SCORE: %d" % score
	
	# Check if high score achieved
	if Global.is_score_high_enough(score):
		initials_info.text = "NEW HIGH SCORE!\nUSE UP/DOWN ARROWS TO SCROLL LETTERS\nLEFT/RIGHT TO SWITCH SLOTS\nPRESS ENTER/SPACE TO SUBMIT"
		active_char_index = 0
		$GameOverPanel/InitialsContainer.show()
		update_initials_display()
	else:
		initials_info.text = "GAME OVER\nPRESS ENTER/SPACE TO RETURN TO MENU"
		$GameOverPanel/InitialsContainer.hide()
		
	game_over_panel.show()

func update_initials_display():
	var labels = [initials_label_0, initials_label_1, initials_label_2]
	for i in range(3):
		labels[i].text = letters[letter_indices[i]]
		if i == active_char_index:
			labels[i].add_theme_color_override("font_color", Color(1, 0.8, 0, 1)) # Active gold-yellow
		else:
			labels[i].add_theme_color_override("font_color", Color(1, 1, 1, 1)) # Inactive white

func handle_initials_input():
	if Global.is_score_high_enough(score):
		if Input.is_action_just_pressed("kick_up"):
			letter_indices[active_char_index] = (letter_indices[active_char_index] - 1 + letters.length()) % letters.length()
			update_initials_display()
		elif Input.is_action_just_pressed("kick_down"):
			letter_indices[active_char_index] = (letter_indices[active_char_index] + 1) % letters.length()
			update_initials_display()
		elif Input.is_action_just_pressed("kick_left"):
			active_char_index = (active_char_index - 1 + 3) % 3
			update_initials_display()
		elif Input.is_action_just_pressed("kick_right"):
			active_char_index = (active_char_index + 1) % 3
			update_initials_display()
			
		if Input.is_action_just_pressed("ui_accept"):
			var initials = letters[letter_indices[0]] + letters[letter_indices[1]] + letters[letter_indices[2]]
			Global.add_high_score(initials, score)
			get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	else:
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")

var current_scenery_idx = 0

func change_scenery():
	var scenery = get_node_or_null("Scenery")
	if not scenery or not scenery.has_method("set_scenery"):
		return
	# Cycle through every scenery theme; sky, fog and lighting transitions
	# are handled inside the scenery node itself
	current_scenery_idx = (current_scenery_idx + 1) % scenery.THEME_COUNT
	scenery.set_scenery(current_scenery_idx)
	show_theme_toast(scenery.THEME_NAMES[current_scenery_idx])

func show_theme_toast(theme_name: String):
	var label = $HUD/ThemeLabel
	label.text = "ENTERING: %s" % theme_name
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.35)
	tween.tween_interval(1.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
