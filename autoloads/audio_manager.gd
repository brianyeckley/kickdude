extends Node

var menu_music_player: AudioStreamPlayer
var game_music_player: AudioStreamPlayer
var kick_sfx = preload("res://assets/sfx/sfx_kick.wav")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	menu_music_player = AudioStreamPlayer.new()
	menu_music_player.stream = generate_menu_music()
	menu_music_player.bus = "Master"
	menu_music_player.volume_db = -18.0 # Lower volume significantly so it doesn't blast ears!
	add_child(menu_music_player)
	
	game_music_player = AudioStreamPlayer.new()
	game_music_player.stream = generate_game_music()
	game_music_player.bus = "Master"
	game_music_player.volume_db = -18.0 # Lower volume significantly so it doesn't blast ears!
	add_child(game_music_player)

func play_menu():
	if game_music_player.playing:
		game_music_player.stop()
	if not menu_music_player.playing:
		menu_music_player.play()

func play_game():
	if menu_music_player.playing:
		menu_music_player.stop()
	if not game_music_player.playing:
		game_music_player.play()

func stop_music():
	menu_music_player.stop()
	game_music_player.stop()

func play_sfx_kick():
	var p = AudioStreamPlayer.new()
	p.stream = kick_sfx
	p.volume_db = -6.0 # Subtle impact sound level
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func play_sfx_game_over():
	var p = AudioStreamPlayer.new()
	p.stream = generate_game_over_sfx()
	p.volume_db = -8.0 # Balanced game over slide level
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func generate_game_over_sfx() -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	
	var notes = [130.81, 98.0, 82.41, 65.41] # C3 -> G2 -> E2 -> C2
	var note_duration = 0.25
	var num_samples = int(note_duration * 4 * 22050)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	var phase = 0.0
	for i in range(num_samples):
		var note_idx = int(float(i) / (note_duration * 22050))
		var freq = notes[clamp(note_idx, 0, 3)]
		phase += freq / 22050.0
		
		var t_local = fmod(phase, 1.0)
		var val = 127
		if t_local < 0.25:
			val = 127 + int(35 * (t_local / 0.25))
		elif t_local < 0.75:
			val = 127 + int(35 * (1.0 - (t_local - 0.25) / 0.5))
		else:
			val = 127 - int(35 * (1.0 - (t_local - 0.75) / 0.25))
			
		var sample_in_note = i % int(note_duration * 22050)
		var note_t = float(sample_in_note) / (note_duration * 22050)
		var envelope = clamp((1.0 - note_t) * 3.5, 0.0, 1.0)
		
		data[i] = 127 + int((val - 127) * envelope)
		
	stream.data = data
	return stream

func generate_menu_music() -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	
	var duration = 4.0
	var num_samples = int(duration * 22050)
	stream.loop_end = num_samples
	var data = PackedByteArray()
	data.resize(num_samples)
	
	var bass_melody = [110.0, 110.0, 130.81, 130.81, 146.83, 146.83, 164.81, 164.81]
	var lead_melody = [220.0, 261.63, 293.66, 329.63, 349.23, 329.63, 293.66, 220.0]
	
	var bass_phase = 0.0
	var lead_phase = 0.0
	
	for i in range(num_samples):
		var t = float(i) / 22050.0
		var beat = int(t / 0.5)
		
		var bass_freq = bass_melody[beat % bass_melody.size()]
		var lead_freq = lead_melody[int(t / 0.25) % lead_melody.size()]
		
		bass_phase += bass_freq / 22050.0
		lead_phase += lead_freq / 22050.0
		
		var bass_val = 12 if fmod(bass_phase, 1.0) < 0.5 else -12
		var lead_t_local = fmod(lead_phase, 1.0)
		var lead_val = 0
		if lead_t_local < 0.5:
			lead_val = int(18 * (lead_t_local / 0.5))
		else:
			lead_val = int(18 * (1.0 - (lead_t_local - 0.5) / 0.5))
			
		data[i] = clamp(127 + bass_val + lead_val, 0, 255)
		
	stream.data = data
	return stream

func generate_game_music() -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	
	var duration = 4.0
	var num_samples = int(duration * 22050)
	stream.loop_end = num_samples
	var data = PackedByteArray()
	data.resize(num_samples)
	
	var bass_notes = [55.0, 65.41, 73.42, 82.41]
	var arpeggio = [110.0, 220.0, 164.81, 329.63, 130.81, 261.63, 196.00, 392.00]
	
	var bass_phase = 0.0
	var arp_phase = 0.0
	
	for i in range(num_samples):
		var t = float(i) / 22050.0
		var beat = int(t / 0.25)
		
		var bass_freq = bass_notes[int(beat / 4) % bass_notes.size()]
		var arp_freq = arpeggio[beat % arpeggio.size()]
		
		bass_phase += bass_freq / 22050.0
		arp_phase += arp_freq / 22050.0
		
		var bass_val = 14 if fmod(bass_phase, 1.0) < 0.25 else -14
		var arp_val = 16 if fmod(arp_phase, 1.0) < 0.5 else -16
		
		var noise_val = 0
		var sub_beat_t = fmod(t, 0.25)
		if sub_beat_t < 0.04:
			noise_val = int(18 * randf() * (1.0 - sub_beat_t / 0.04))
			
		data[i] = clamp(127 + bass_val + arp_val + noise_val, 0, 255)
		
	stream.data = data
	return stream
