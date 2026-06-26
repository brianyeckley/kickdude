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

var music_slider: HSlider
var sfx_slider: HSlider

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
	
	# Clean up settings placeholder text
	$UI/SettingsPanel/Info.text = "CONTROLS:\n- UP/DOWN/LEFT/RIGHT or WASD to Kick!\n- Arrow keys / Enter for initials entry.\n\nSETTINGS DATA:\n- Game runs in Full HD.\n- High score data saved locally."
	
	# Construct settings UI controls programmatically
	var music_container = VBoxContainer.new()
	music_container.add_theme_constant_override("separation", 8)
	
	var music_label = Label.new()
	music_label.text = "Music Volume: %d%%" % int(Global.music_volume * 100)
	music_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	music_label.add_theme_font_size_override("font_size", 20)
	
	music_slider = HSlider.new()
	music_slider.min_value = 0.0
	music_slider.max_value = 1.0
	music_slider.step = 0.05
	music_slider.value = Global.music_volume
	music_slider.custom_minimum_size = Vector2(300, 0)
	music_slider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	
	music_container.add_child(music_label)
	music_container.add_child(music_slider)
	
	settings_panel.add_child(music_container)
	settings_panel.move_child(music_container, settings_panel.get_child_count() - 2)
	
	var sfx_container = VBoxContainer.new()
	sfx_container.add_theme_constant_override("separation", 8)
	
	var sfx_label = Label.new()
	sfx_label.text = "Effects Volume: %d%%" % int(Global.sfx_volume * 100)
	sfx_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sfx_label.add_theme_font_size_override("font_size", 20)
	
	sfx_slider = HSlider.new()
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.05
	sfx_slider.value = Global.sfx_volume
	sfx_slider.custom_minimum_size = Vector2(300, 0)
	sfx_slider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	
	sfx_container.add_child(sfx_label)
	sfx_container.add_child(sfx_slider)
	
	settings_panel.add_child(sfx_container)
	settings_panel.move_child(sfx_container, settings_panel.get_child_count() - 2)
	
	# Connect slider events
	music_slider.value_changed.connect(func(val):
		Global.music_volume = val
		Global.save_data()
		AudioManager.set_music_volume(val)
		music_label.text = "Music Volume: %d%%" % int(val * 100)
	)
	
	sfx_slider.value_changed.connect(func(val):
		Global.sfx_volume = val
		Global.save_data()
		AudioManager.set_sfx_volume(val)
		sfx_label.text = "Effects Volume: %d%%" % int(val * 100)
	)
	
	sfx_slider.drag_ended.connect(func(val_changed):
		if val_changed:
			AudioManager.play_sfx_kick()
	)
	
	# Focus neighbors configuration for settings menu
	music_slider.focus_neighbor_top = $UI/SettingsPanel/BackButton.get_path()
	music_slider.focus_neighbor_bottom = sfx_slider.get_path()
	
	sfx_slider.focus_neighbor_top = music_slider.get_path()
	sfx_slider.focus_neighbor_bottom = $UI/SettingsPanel/BackButton.get_path()
	
	$UI/SettingsPanel/BackButton.focus_neighbor_top = sfx_slider.get_path()
	$UI/SettingsPanel/BackButton.focus_neighbor_bottom = music_slider.get_path()
	
	# Wrap focus between Start and Quit buttons
	$UI/MainPanel/StartButton.focus_neighbor_top = $UI/MainPanel/QuitButton.get_path()
	$UI/MainPanel/QuitButton.focus_neighbor_bottom = $UI/MainPanel/StartButton.get_path()
	
	$UI/MainPanel/StartButton.grab_focus()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		# If any sub-panel is open, go back to main menu
		if customization_panel.visible or high_scores_panel.visible or settings_panel.visible:
			_on_back_pressed()
			get_viewport().set_input_as_handled()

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
	var hat_buttons = hats_container.get_children().filter(func(c): return c is Button)
	if not hat_buttons.is_empty():
		hat_buttons[0].grab_focus()
	else:
		$UI/CustomizationPanel/BackButton.grab_focus()

func _on_high_scores_button_pressed():
	build_high_scores_ui()
	main_buttons.hide()
	high_scores_panel.show()
	$UI/HighScoresPanel/BackButton.grab_focus()

func _on_settings_button_pressed():
	main_buttons.hide()
	settings_panel.show()
	if is_instance_valid(music_slider):
		music_slider.grab_focus()
	else:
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
	# Save current focus before clearing
	var focused_category = ""
	var focused_index = -1
	var current_focus = get_viewport().gui_get_focus_owner() if get_viewport() else null
	if current_focus:
		if current_focus.get_parent() == hats_container:
			focused_category = "hat"
			focused_index = hats_container.get_children().find(current_focus)
		elif current_focus.get_parent() == outfits_container:
			focused_category = "outfit"
			focused_index = outfits_container.get_children().find(current_focus)
		elif current_focus.get_parent() == shoes_container:
			focused_category = "shoes"
			focused_index = shoes_container.get_children().find(current_focus)
		elif current_focus == $UI/CustomizationPanel/BackButton:
			focused_category = "back"

	max_score_label.text = "BEST SCORE: %d" % Global.max_score
	
	_clear_container(hats_container)
	_clear_container(outfits_container)
	_clear_container(shoes_container)
	
	_populate_category("hat", hats_container)
	_populate_category("outfit", outfits_container)
	_populate_category("shoes", shoes_container)
	
	# Set up focus neighbors for grid navigation
	setup_customization_focus_navigation()
	
	# Restore focus if we had one
	if focused_category == "hat" and focused_index != -1 and focused_index < hats_container.get_child_count():
		hats_container.get_child(focused_index).grab_focus()
	elif focused_category == "outfit" and focused_index != -1 and focused_index < outfits_container.get_child_count():
		outfits_container.get_child(focused_index).grab_focus()
	elif focused_category == "shoes" and focused_index != -1 and focused_index < shoes_container.get_child_count():
		shoes_container.get_child(focused_index).grab_focus()
	elif focused_category == "back":
		$UI/CustomizationPanel/BackButton.grab_focus()

func setup_customization_focus_navigation():
	var hat_buttons = hats_container.get_children().filter(func(c): return c is Button)
	var outfit_buttons = outfits_container.get_children().filter(func(c): return c is Button)
	var shoe_buttons = shoes_container.get_children().filter(func(c): return c is Button)
	var back_button = $UI/CustomizationPanel/BackButton
	
	if hat_buttons.is_empty() or outfit_buttons.is_empty() or shoe_buttons.is_empty():
		return
		
	# Link Hats
	for i in range(hat_buttons.size()):
		var btn = hat_buttons[i]
		btn.focus_neighbor_left = hat_buttons[(i - 1 + hat_buttons.size()) % hat_buttons.size()].get_path()
		btn.focus_neighbor_right = hat_buttons[(i + 1) % hat_buttons.size()].get_path()
		btn.focus_neighbor_top = back_button.get_path()
		btn.focus_neighbor_bottom = outfit_buttons[clamp(i, 0, outfit_buttons.size() - 1)].get_path()
		
	# Link Outfits
	for i in range(outfit_buttons.size()):
		var btn = outfit_buttons[i]
		btn.focus_neighbor_left = outfit_buttons[(i - 1 + outfit_buttons.size()) % outfit_buttons.size()].get_path()
		btn.focus_neighbor_right = outfit_buttons[(i + 1) % outfit_buttons.size()].get_path()
		btn.focus_neighbor_top = hat_buttons[clamp(i, 0, hat_buttons.size() - 1)].get_path()
		btn.focus_neighbor_bottom = shoe_buttons[clamp(i, 0, shoe_buttons.size() - 1)].get_path()
		
	# Link Shoes
	for i in range(shoe_buttons.size()):
		var btn = shoe_buttons[i]
		btn.focus_neighbor_left = shoe_buttons[(i - 1 + shoe_buttons.size()) % shoe_buttons.size()].get_path()
		btn.focus_neighbor_right = shoe_buttons[(i + 1) % shoe_buttons.size()].get_path()
		btn.focus_neighbor_top = outfit_buttons[clamp(i, 0, outfit_buttons.size() - 1)].get_path()
		btn.focus_neighbor_bottom = back_button.get_path()
		
	# Link BackButton
	back_button.focus_neighbor_top = shoe_buttons[0].get_path()
	back_button.focus_neighbor_bottom = hat_buttons[0].get_path()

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
			btn.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 0.6))
		else:
			if equipped_key == item_id:
				btn.text = "%s\n[ EQUIPPED ]" % item_data["name"]
				btn.add_theme_color_override("font_color", Color(0.1, 0.9, 0.3)) # Green highlight
			else:
				btn.text = "%s\n[ EQUIP ]" % item_data["name"]
				
		btn.pressed.connect(func(): _equip_item(category, item_id))
		container.add_child(btn)

func _equip_item(category: String, item_id: String):
	if not Global.is_unlocked(category, item_id):
		return # Do not allow equipping locked items
		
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
