extends Node

var music_player: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var music_volume := 0.0
var effects_volume := 0.0
var current_theme := ""

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	for i in 8:
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func configure(settings: Dictionary) -> void:
	music_volume = float(settings.music)
	effects_volume = float(settings.effects)
	music_player.volume_db = linear_to_db(maxf(0.0001, music_volume)) - 8.0
	if music_volume <= 0.0:
		music_player.stop()
	elif not music_player.playing:
		theme(current_theme if not current_theme.is_empty() else "coast")

func theme(key: String) -> void:
	if key == current_theme and music_player.playing:
		return
	current_theme = key
	if music_volume <= 0.0:
		music_player.stop()
		return
	var path = "res://assets/audio/" + key + ".wav"
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/coast.wav"
	if ResourceLoader.exists(path):
		var stream = load(path) as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
		music_player.stream = stream
		music_player.play()

func play(key: String) -> void:
	if effects_volume <= 0.0:
		return
	var path = "res://assets/audio/" + key + ".wav"
	if not ResourceLoader.exists(path):
		return
	for voice in voices:
		if not voice.playing:
			voice.stream = load(path)
			voice.volume_db = linear_to_db(maxf(0.0001, effects_volume)) - 7.0
			voice.play()
			return
