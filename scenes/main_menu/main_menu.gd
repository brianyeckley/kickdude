extends Control

@onready var main_buttons = $UI/MainPanel
@onready var customization_panel = $UI/CustomizationPanel
@onready var high_scores_panel = $UI/HighScoresPanel
@onready var settings_panel = $UI/SettingsPanel

@onready var scores_list = $UI/HighScoresPanel/ScrollContainer/ScoresList
@onready var preview_player = $SubViewportContainer/SubViewport/PreviewWorld/Player

# Customization UI references
@onready var hats_container = $UI/CustomizationPanel/ScrollContainer/VBox/HatsSection/Grid
@onready var outfits_container = $UI/CustomizationPanel/ScrollContainer/VBox/OutfitsSection/Grid
@onready var shoes_container = $UI/CustomizationPanel/ScrollContainer/VBox/ShoesSection/Grid
@onready var max_score_label = $UI/CustomizationPanel/MaxScoreLabel

func _ready():
	# Connect buttons programmatically to prevent missing signals
	$UI/MainPanel/StartButton.pressed.connect(_on_start_button_pressed)
	$UI/MainPanel/CustomizationButton.pressed.connect(_on_customization_button_pressed)
	$UI/MainPanel/HighScoresButton.pressed.connect(_on_high_scores_button_pressed)
	$UI/MainPanel/SettingsButton.pressed.connect(_on_settings_button_pressed)
	$UI/MainPanel/QuitButton.pressed.connect(_on_quit_button_pressed)
	
	$UI/CustomizationPanel/BackButton.pressed.connect(_on_back_pressed)
	$UI/HighScoresPanel/BackButton.pressed.connect(_on_back_pressed)
	$UI/SettingsPanel/BackButton.pressed.connect(_on_back_pressed)
	
	# Hide all sub-panels on start
	customization_panel.hide()
	high_scores_panel.hide()
	settings_panel.hide()
	main_buttons.show()
	
	# Initial armor setup for preview player
	if is_instance_valid(preview_player):
		preview_player.update_armor()
		
	# Pre-populate lists
	build_customization_ui()
	build_high_scores_ui()
	
	AudioManager.play_menu()
	
	$UI/MainPanel/StartButton.grab_focus()

func _process(delta):
	# Rotate the player showcase model slowly
	if is_instance_valid(preview_player):
		preview_player.visuals.rotate_y(deg_to_rad(35 * delta))

func _on_start_button_pressed():
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")

func _on_customization_button_pressed():
	build_customization_ui() # Rebuild to catch new unlocks
	main_buttons.hide()
	customization_panel.show()
	$UI/CustomizationPanel/BackButton.grab_focus()

func _on_high_scores_button_pressed():
	build_high_scores_ui()
	main_buttons.hide()
	high_scores_panel.show()
	$UI/HighScoresPanel/BackButton.grab_focus()

func _on_settings_button_pressed():
	main_buttons.hide()
	settings_panel.show()
	$UI/SettingsPanel/BackButton.grab_focus()

func _on_quit_button_pressed():
	get_tree().quit()

func _on_back_pressed():
	customization_panel.hide()
	high_scores_panel.hide()
	settings_panel.hide()
	main_buttons.show()
	$UI/MainPanel/StartButton.grab_focus()

func build_high_scores_ui():
	# Clear previous listings
	for child in scores_list.get_children():
		child.queue_free()
		
	# Header Row
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 40)
	
	var lbl_rank = Label.new()
	lbl_rank.text = "RANK"
	lbl_rank.custom_minimum_size = Vector2(80, 0)
	lbl_rank.add_theme_font_size_override("font_size", 20)
	lbl_rank.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	header.add_child(lbl_rank)
	
	var lbl_name = Label.new()
	lbl_name.text = "NAME"
	lbl_name.custom_minimum_size = Vector2(120, 0)
	lbl_name.add_theme_font_size_override("font_size", 20)
	lbl_name.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	header.add_child(lbl_name)
	
	var lbl_score = Label.new()
	lbl_score.text = "SCORE"
	lbl_score.custom_minimum_size = Vector2(100, 0)
	lbl_score.add_theme_font_size_override("font_size", 20)
	lbl_score.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	header.add_child(lbl_score)
	
	scores_list.add_child(header)
	
	var index = 1
	for entry in Global.high_scores:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 40)
		
		var val_rank = Label.new()
		val_rank.text = "#%d" % index
		val_rank.custom_minimum_size = Vector2(80, 0)
		val_rank.add_theme_font_size_override("font_size", 22)
		if index == 1:
			val_rank.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0)) # Gold for 1st
		elif index == 2:
			val_rank.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85)) # Silver
		elif index == 3:
			val_rank.add_theme_color_override("font_color", Color(0.7, 0.45, 0.25)) # Bronze
		row.add_child(val_rank)
		
		var val_name = Label.new()
		val_name.text = entry["name"]
		val_name.custom_minimum_size = Vector2(120, 0)
		val_name.add_theme_font_size_override("font_size", 22)
		row.add_child(val_name)
		
		var val_score = Label.new()
		val_score.text = str(entry["score"])
		val_score.custom_minimum_size = Vector2(100, 0)
		val_score.add_theme_font_size_override("font_size", 22)
		row.add_child(val_score)
		
		scores_list.add_child(row)
		index += 1

func build_customization_ui():
	max_score_label.text = "BEST SCORE: %d" % Global.max_score
	
	_clear_container(hats_container)
	_clear_container(outfits_container)
	_clear_container(shoes_container)
	
	_populate_category("hat", hats_container)
	_populate_category("outfit", outfits_container)
	_populate_category("shoes", shoes_container)

func _clear_container(container: Control):
	for child in container.get_children():
		child.queue_free()

func _populate_category(category: String, container: Control):
	var items = Global.equipment_db[category]
	for item_id in items:
		var item_data = items[item_id]
		var unlocked = Global.is_unlocked(category, item_id)
		
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(160, 80)
		
		var equipped_key = ""
		if category == "hat": equipped_key = Global.equipped_hat
		elif category == "outfit": equipped_key = Global.equipped_outfit
		elif category == "shoes": equipped_key = Global.equipped_shoes
		
		if not unlocked:
			btn.text = "%s\n(Locked: Req %d)" % [item_data["name"], item_data["score"]]
			btn.disabled = true
			btn.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1.0))
		else:
			if equipped_key == item_id:
				btn.text = "%s\n[ EQUIPPED ]" % item_data["name"]
				btn.add_theme_color_override("font_color", Color(0.1, 0.9, 0.3)) # Green highlight
			else:
				btn.text = "%s\n[ EQUIP ]" % item_data["name"]
				
			btn.pressed.connect(func(): _equip_item(category, item_id))
			
		container.add_child(btn)

func _equip_item(category: String, item_id: String):
	if category == "hat":
		Global.equipped_hat = item_id
	elif category == "outfit":
		Global.equipped_outfit = item_id
	elif category == "shoes":
		Global.equipped_shoes = item_id
		
	Global.save_data()
	
	# Refresh visual update on the preview player
	if is_instance_valid(preview_player):
		preview_player.update_armor()
		
	# Refresh buttons state
	build_customization_ui()
