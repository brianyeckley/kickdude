extends Node

var menu_music_player: AudioStreamPlayer
var game_music_player: AudioStreamPlayer
var kick_sfx = preload("res://assets/sfx/sfx_kick.wav")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	setup_audio_buses()
	
	menu_music_player = AudioStreamPlayer.new()
	menu_music_player.stream = generate_menu_music()
	menu_music_player.bus = "Music"
	# Force streamed playback: on the web the default for AudioStreamWAV is
	# sample playback, which can't route to buses created at runtime -> silence.
	menu_music_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	menu_music_player.volume_db = -18.0 # Lower volume significantly so it doesn't blast ears!
	add_child(menu_music_player)

	game_music_player = AudioStreamPlayer.new()
	game_music_player.stream = generate_game_music()
	game_music_player.bus = "Music"
	game_music_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	game_music_player.volume_db = -18.0 # Lower volume significantly so it doesn't blast ears!
	add_child(game_music_player)
	
	# Apply initial volume settings from Global
	set_music_volume(Global.music_volume)
	set_sfx_volume(Global.sfx_volume)

func setup_audio_buses():
	# Ensure "Music" bus exists
	var music_idx = AudioServer.get_bus_index("Music")
	if music_idx == -1:
		AudioServer.add_bus()
		music_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(music_idx, "Music")
		AudioServer.set_bus_send(music_idx, "Master")
	
	# Ensure "SFX" bus exists
	var sfx_idx = AudioServer.get_bus_index("SFX")
	if sfx_idx == -1:
		AudioServer.add_bus()
		sfx_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(sfx_idx, "SFX")
		AudioServer.set_bus_send(sfx_idx, "Master")

func set_music_volume(value: float):
	var bus_idx = AudioServer.get_bus_index("Music")
	if bus_idx != -1:
		if value <= 0.0:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))

func set_sfx_volume(value: float):
	var bus_idx = AudioServer.get_bus_index("SFX")
	if bus_idx != -1:
		if value <= 0.0:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))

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
	p.bus = "SFX"
	p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	p.volume_db = -6.0 # Subtle impact sound level
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func play_sfx_game_over():
	var p = AudioStreamPlayer.new()
	p.stream = generate_game_over_sfx()
	p.bus = "SFX"
	p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	p.volume_db = -8.0 # Balanced game over slide level
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

var thunder_stream: AudioStreamWAV = null

func play_sfx_thunder():
	if thunder_stream == null:
		thunder_stream = generate_thunder_sfx()
	var p = AudioStreamPlayer.new()
	p.stream = thunder_stream
	p.bus = "SFX"
	p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	p.volume_db = -10.0
	p.pitch_scale = randf_range(0.8, 1.15) # Vary each strike a little
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func generate_thunder_sfx() -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED

	var duration = 2.0
	var num_samples = int(duration * 22050)
	var data = PackedByteArray()
	data.resize(num_samples)

	# Sharp noise crack followed by a low-pass filtered rolling rumble
	var filtered = 0.0
	for i in range(num_samples):
		var t = float(i) / 22050.0
		var noise_v = (randf() - 0.5) * 2.0
		var alpha = 0.035 + 0.025 * sin(t * 6.0)
		filtered += (noise_v - filtered) * alpha
		var crack = noise_v * 45.0 * exp(-t * 28.0)
		var rumble = filtered * 90.0 * exp(-t * 2.0) * (0.7 + 0.3 * sin(t * 11.0))
		data[i] = clamp(127 + int(crack + rumble), 0, 255)

	stream.data = data
	return stream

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
	
	var duration = 64.0 # Extended to 64 seconds for a full 32-bar composition
	var num_samples = int(duration * 22050)
	stream.loop_end = num_samples
	var data = PackedByteArray()
	data.resize(num_samples)
	
	# Note definitions for easier readability
	var ___ = 0.0 # Rest note
	var D4 = 293.66; var E4 = 329.63; var F4 = 349.23; var G4 = 392.00; var GS4 = 415.30
	var A4 = 440.0; var B4 = 493.88; var C5 = 523.25; var D5 = 587.33; var E5 = 659.25; var F5 = 698.46; var G5 = 783.99; var GS5 = 830.61
	var A5 = 880.0; var B5 = 987.77; var C6 = 1046.50
	
	# 32-bar melody in A minor, with 8 eighth-notes per bar (256 steps total)
	var melody = [
		# Section A (Bars 1-8): Melodic Intro Theme
		A4, A4, B4, C5, E5, E5, D5, C5,
		D5, A4, A4, ___, D5, C5, B4, A4,
		G4, G4, A4, B4, D5, D5, C5, B4,
		C5, G4, G4, ___, B4, C5, D5, E5,
		A4, A4, B4, C5, E5, E5, D5, C5,
		D5, A4, A4, ___, F5, E5, D5, C5,
		D5, E5, F5, A5, G5, F5, E5, D5,
		E5, B4, B4, ___, GS4, B4, D5, E5,
		
		# Section B (Bars 9-16): Development / B-Section
		F5, ___, F5, G5, A5, ___, A5, G5,
		G5, ___, G5, A5, B5, ___, B5, G5,
		E5, ___, E5, F5, G5, ___, G5, E5,
		G5, F5, E5, D5, C5, B4, A4, G4,
		A4, C5, F5, A5, G5, F5, E5, D5,
		B4, D5, G5, B5, A5, G5, F5, E5,
		C5, E5, G5, C6, B5, G5, E5, C5,
		B4, E5, GS5, B5, ___, E5, B4, GS4,
		
		# Section C (Bars 17-24): Climax / Fast Runs
		A5, E5, C5, E5, A5, E5, C5, E5,
		G5, D5, B4, D5, G5, D5, B4, D5,
		F5, C5, A4, C5, F5, C5, A4, C5,
		E5, B4, GS4, B4, E5, B4, GS4, B4,
		A5, B5, C6, A5, E5, D5, C5, B4,
		G5, A5, B5, G5, D5, C5, B4, A4,
		F5, G5, A5, F5, C5, B4, A4, G4,
		GS4, B4, D5, F5, E5, D5, B4, GS4,
		
		# Section D (Bars 25-32): Cool Down / Breakdown & Turnaround
		A4, C5, E5, F5, E5, C5, A4, C5,
		G4, C5, E5, G5, E5, C5, G4, C5,
		B4, D5, G5, B5, A5, G5, F5, D5,
		E5, ___, C5, ___, A4, ___, E4, ___,
		F4, A4, C5, F5, E5, C5, A4, F4,
		G4, C5, E5, G5, F5, E5, D5, C5,
		D4, F4, A4, D5, F5, D5, A4, F4,
		E4, GS4, B4, E5, ___, B4, GS4, E4
	]
	
	# Root frequencies for the bass (one per bar, 32 bars)
	var bass_roots = [
		# Section A
		110.0, 87.31, 130.81, 98.00, 110.0, 87.31, 73.42, 82.41,
		# Section B
		87.31, 98.00, 110.0, 82.41, 87.31, 98.00, 130.81, 82.41,
		# Section C
		110.0, 98.00, 87.31, 82.41, 110.0, 98.00, 87.31, 82.41,
		# Section D
		87.31, 130.81, 98.00, 110.0, 87.31, 130.81, 73.42, 82.41
	]
	
	# Chord backing arpeggios (root, third, fifth)
	var chords = [
		# Section A
		[440.0, 523.25, 659.25], # Am
		[349.23, 440.0, 523.25], # F
		[261.63, 329.63, 392.00], # C
		[392.00, 493.88, 587.33], # G
		[440.0, 523.25, 659.25], # Am
		[349.23, 440.0, 523.25], # F
		[293.66, 349.23, 440.0],  # Dm
		[329.63, 415.30, 493.88], # E
		
		# Section B
		[349.23, 440.0, 523.25], # F
		[392.00, 493.88, 587.33], # G
		[440.0, 523.25, 659.25], # Am
		[329.63, 392.00, 493.88], # Em
		[349.23, 440.0, 523.25], # F
		[392.00, 493.88, 587.33], # G
		[261.63, 329.63, 392.00], # C
		[329.63, 415.30, 493.88], # E
		
		# Section C
		[440.0, 523.25, 659.25], # Am
		[392.00, 493.88, 587.33], # G
		[349.23, 440.0, 523.25], # F
		[329.63, 415.30, 493.88], # E
		[440.0, 523.25, 659.25], # Am
		[392.00, 493.88, 587.33], # G
		[349.23, 440.0, 523.25], # F
		[329.63, 415.30, 493.88], # E
		
		# Section D
		[349.23, 440.0, 523.25], # F
		[261.63, 329.63, 392.00], # C
		[392.00, 493.88, 587.33], # G
		[440.0, 523.25, 659.25], # Am
		[349.23, 440.0, 523.25], # F
		[261.63, 329.63, 392.00], # C
		[293.66, 349.23, 440.0],  # Dm
		[329.63, 415.30, 493.88]  # E
	]
	
	var bass_phase = 0.0
	var melody_phase = 0.0
	var arp_phase = 0.0
	var kick_phase = 0.0
	
	for i in range(num_samples):
		var t = float(i) / 22050.0
		var step = int(t / 0.25) % 256 # 256 steps total (8 eighth-notes per bar * 32 bars)
		var beat = int(t / 0.5) % 128   # 128 beats total (4 beats per bar * 32 bars)
		var bar = int(beat / 4)         # 0 to 31
		var sub_beat_t = fmod(t, 0.5)
		var beat_in_bar = beat % 4
		
		# 1. Triangle Bassline (Bouncing eighth notes, flat & quiet during Section D breakdown)
		var eighth_beat = int(t / 0.25) % 2
		var bass_freq = bass_roots[bar]
		# Only bounce octaves if NOT in the Section D breakdown (bars 24-27)
		if eighth_beat == 1 and not (bar >= 24 and bar < 28):
			bass_freq *= 2.0
		bass_phase += bass_freq / 22050.0
		var bass_val = 16 * (4.0 * abs(fmod(bass_phase, 1.0) - 0.5) - 1.0)
		if bar >= 24 and bar < 28:
			bass_val *= 0.7 # Quieter bass during breakdown
			
		# 2. Pulse Wave Lead Melody (Dynamic duty cycle & decay envelope)
		var melody_freq = melody[step]
		var melody_val = 0.0
		if melody_freq > 0:
			melody_phase += melody_freq / 22050.0
			# Change duty cycle for the climax (Section C) to sound richer (50% square vs 25% pulse)
			var duty_cycle = 0.5 if (bar >= 16 and bar < 24) else 0.25
			var pulse_wave = 1.0 if fmod(melody_phase, 1.0) < duty_cycle else -1.0
			var step_t = fmod(t, 0.25)
			var env = clamp((0.25 - step_t) * 5.0, 0.0, 1.0) # Decay envelope for eighth note
			melody_val = 14 * pulse_wave * env
			
		# 3. Arpeggio (Triangle wave running sixteenth notes, muted during breakdown)
		var arp_val = 0.0
		var sixteenth_beat = int(t / 0.125) % 4
		var arp_freq = chords[bar][sixteenth_beat % chords[bar].size()]
		arp_phase += arp_freq / 22050.0
		if not (bar >= 24 and bar < 28):
			arp_val = 8 * (4.0 * abs(fmod(arp_phase, 1.0) - 0.5) - 1.0)
			
		# 4. Deep Kick Drum (Dynamic patterns, syncopated double-kick in Sections B/C, breakdown mute)
		var kick_val = 0.0
		var play_kick = false
		var kick_t = 0.0
		
		if beat_in_bar == 0:
			play_kick = true
			kick_t = sub_beat_t
		elif beat_in_bar == 2:
			# Syncopated double kick in Section B and C (bars 8-23)
			if bar >= 8 and bar < 24:
				if sub_beat_t < 0.25:
					play_kick = true
					kick_t = sub_beat_t
				else:
					play_kick = true
					kick_t = sub_beat_t - 0.25
			else:
				play_kick = true
				kick_t = sub_beat_t
				
		# In Section D breakdown (bars 24-27), mute kick on beat 3 to create space
		if bar >= 24 and bar < 28 and beat_in_bar == 2:
			play_kick = false
			
		if play_kick and kick_t < 0.15:
			var kick_freq = lerp(120.0, 45.0, kick_t / 0.15)
			kick_phase += kick_freq / 22050.0
			kick_val = 15 * sin(kick_phase * PI * 2.0) * (1.0 - kick_t / 0.15)
			
		# 5. Snare Drum (Decaying noise, with a sixteenth-note fill at climax bar 23, breakdown mute)
		var snare_val = 0.0
		var play_snare = false
		var snare_t = 0.0
		
		# Snare hits normally on beats 2 and 4 (beat_in_bar 1 and 3)
		if beat_in_bar == 1 or beat_in_bar == 3:
			play_snare = true
			snare_t = sub_beat_t
			
		# Snare roll/fill on bar 23, beat 4 (build-up into breakdown)
		if bar == 23 and beat_in_bar == 3:
			var snare_sub_step = int(sub_beat_t / 0.125)
			snare_t = fmod(sub_beat_t, 0.125)
			play_snare = true
			
		# In Section D breakdown (bars 24-27), mute snares completely
		if bar >= 24 and bar < 28:
			play_snare = false
			
		if play_snare and snare_t < 0.12:
			# White noise snare hit
			snare_val = 11 * (randf() - 0.5) * 2.0 * (1.0 - snare_t / 0.12)
			
		data[i] = clamp(127 + int(bass_val + melody_val + arp_val + kick_val + snare_val), 0, 255)
		
	stream.data = data
	return stream
