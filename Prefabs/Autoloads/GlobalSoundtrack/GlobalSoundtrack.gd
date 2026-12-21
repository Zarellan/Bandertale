extends AudioStreamPlayer


func PlaySoundtrack(audio_path: String, vol_DB = 0.0,pit = 1.0,loop = true):
	var audio = load(audio_path)
	if audio == null:
		push_error("no audio found on "+ audio_path)
		return
	if stream == audio && playing:
		return
	SetLoop(audio, loop)
	stream = audio
	pitch_scale = pit
	volume_db = vol_DB
	bus = "Soundtrack"
	play()

func SetLoop(audio: AudioStream, loop: bool):
	if audio is AudioStreamOggVorbis or audio is AudioStreamMP3:
		audio.loop = loop
	elif audio is AudioStreamWAV:
		audio.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
		if loop && audio.loop_end == 0:
			audio.loop_end = int(audio.get_length() * audio.mix_rate)

func SetVolumeMixer(volume):
	var bus_index = AudioServer.get_bus_index("Soundtrack")
	volume = clamp(volume,0,120)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(volume/100.0))
