extends Control

func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect buttons programmatically
	$VBox/ResumeButton.pressed.connect(_on_resume_pressed)
	$VBox/QuitButton.pressed.connect(_on_quit_pressed)
	
	# Set focus neighbors for wrap-around
	$VBox/ResumeButton.focus_neighbor_top = $VBox/QuitButton.get_path()
	$VBox/ResumeButton.focus_neighbor_bottom = $VBox/QuitButton.get_path()
	$VBox/QuitButton.focus_neighbor_top = $VBox/ResumeButton.get_path()
	$VBox/QuitButton.focus_neighbor_bottom = $VBox/ResumeButton.get_path()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		var game = get_tree().current_scene
		# Don't show pause if the game is already over
		if game and "is_game_over" in game and game.is_game_over:
			return
			
		toggle_pause()

func toggle_pause():
	var new_paused = not get_tree().paused
	get_tree().paused = new_paused
	visible = new_paused
	if visible:
		$VBox/ResumeButton.grab_focus()

func _on_resume_pressed():
	get_tree().paused = false
	hide()

func _on_quit_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
