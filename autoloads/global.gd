extends Node

const SAVE_PATH = "user://kickdude_save.cfg"

# High Score data structure: Array of Dictionaries with "name" and "score"
var high_scores: Array = []
var max_score: int = 0

# Equipped items
var equipped_hat: String = "none"
var equipped_outfit: String = "none"
var equipped_shoes: String = "none"

# Audio settings
var music_volume: float = 0.5
var sfx_volume: float = 0.5

# Current gameplay session score
var current_score: int = 0

# Equipment database with unlock requirements (max score required)
var equipment_db = {
	"hat": {
		"none": {"name": "No Hat", "score": 0},
		"cowboy": {"name": "Cowboy Hat", "score": 10},
		"viking": {"name": "Viking Helmet", "score": 25},
		"chef": {"name": "Chef Hat", "score": 50}
	},
	"outfit": {
		"none": {"name": "No Outfit", "score": 0},
		"cape": {"name": "Superhero Cape", "score": 15},
		"ninja": {"name": "Ninja Suit", "score": 35},
		"suit": {"name": "Dapper Tuxedo", "score": 60}
	},
	"shoes": {
		"none": {"name": "No Shoes", "score": 0},
		"spikes": {"name": "Spiked Cleats", "score": 20},
		"golden": {"name": "Golden Boots", "score": 40},
		"rocket": {"name": "Rocket Sneakers", "score": 75}
	}
}

func _ready():
	setup_inputs()
	load_data()

func setup_inputs():
	var inputs = {
		"kick_up": [KEY_UP, KEY_W],
		"kick_down": [KEY_DOWN, KEY_S],
		"kick_left": [KEY_LEFT, KEY_A],
		"kick_right": [KEY_RIGHT, KEY_D]
	}
	for action in inputs:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key in inputs[action]:
				var ev = InputEventKey.new()
				ev.physical_keycode = key
				InputMap.action_add_event(action, ev)

func load_data():
	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	
	if err == OK:
		max_score = config.get_value("player", "max_score", 0)
		equipped_hat = config.get_value("player", "equipped_hat", "none")
		equipped_outfit = config.get_value("player", "equipped_outfit", "none")
		equipped_shoes = config.get_value("player", "equipped_shoes", "none")
		
		high_scores = config.get_value("scores", "high_scores", [])
		
		music_volume = config.get_value("audio", "music_volume", 0.5)
		sfx_volume = config.get_value("audio", "sfx_volume", 0.5)
	
	# If high scores are empty, populate default arcade scores
	if high_scores.is_empty():
		high_scores = [
			{"name": "KIK", "score": 80},
			{"name": "DUD", "score": 60},
			{"name": "LEG", "score": 40},
			{"name": "BOO", "score": 20},
			{"name": "NEW", "score": 5}
		]
		save_data()

func save_data():
	var config = ConfigFile.new()
	config.set_value("player", "max_score", max_score)
	config.set_value("player", "equipped_hat", equipped_hat)
	config.set_value("player", "equipped_outfit", equipped_outfit)
	config.set_value("player", "equipped_shoes", equipped_shoes)
	config.set_value("scores", "high_scores", high_scores)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.save(SAVE_PATH)

func is_unlocked(category: String, item_id: String) -> bool:
	if not equipment_db.has(category) or not equipment_db[category].has(item_id):
		return false
	return max_score >= equipment_db[category][item_id]["score"]

func is_score_high_enough(score: int) -> bool:
	if high_scores.size() < 10:
		return true
	for entry in high_scores:
		if score > entry["score"]:
			return true
	return false

func add_high_score(name: String, score: int):
	name = name.to_upper().substr(0, 3)
	if name.is_empty():
		name = "AAA"
	
	high_scores.append({"name": name, "score": score})
	high_scores.sort_custom(func(a, b): return a["score"] > b["score"])
	
	if high_scores.size() > 10:
		high_scores.resize(10)
	
	if score > max_score:
		max_score = score
		
	save_data()
