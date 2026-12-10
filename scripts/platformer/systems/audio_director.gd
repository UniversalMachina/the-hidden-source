class_name AudioDirector
extends Node
## Named sound hooks. Every gameplay sound goes through play(id); if the slot
## assets/game/audio/sfx/<id>.ogg is empty, nothing plays. Music is one stream per theme.
## Volumes come from settings; 0 means no player is started at all.

const SFX_IDS := ["jump", "land", "footstep", "slash", "hit", "dash", "leap", "hurt", "respawn",
	"spring", "checkpoint", "gate_open", "enemy_windup", "enemy_defeated", "level_exit", "restore", "ui_move", "ui_accept"]

var music_volume := 0.0   # muted until turned up in Settings
var effects_volume := 0.0
var _music: AudioStreamPlayer
var _music_id := ""
var _players: Array[AudioStreamPlayer] = []
var _cache := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = AudioStreamPlayer.new()
	add_child(_music)
	for i in 8:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)

func play(id: String) -> void:
	if effects_volume <= 0.0:
		return
	if not _cache.has(id):
		if not id in SFX_IDS:
			push_warning("Unknown sound id '%s' (add it to AudioDirector.SFX_IDS and ASSET_SLOTS.md)" % id)
		_cache[id] = AssetLibrary.audio_stream("sfx", id)
	var stream: AudioStream = _cache[id]
	if stream == null:
		return
	for player in _players:
		if not player.playing:
			player.stream = stream
			player.volume_db = linear_to_db(effects_volume)
			player.play()
			return

func play_music(id: String) -> void:
	if id == _music_id and _music.playing:
		return
	_music_id = id
	_music.stop()
	if music_volume <= 0.0:
		return
	var stream := AssetLibrary.audio_stream("music", id)
	if stream == null:
		return
	_set_looping(stream)
	_music.stream = stream
	_music.volume_db = linear_to_db(music_volume)
	_music.play()

## Music slots always loop, whatever the import settings say.
static func _set_looping(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		stream.set("loop", true)
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		if wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			wav.loop_end = wav.get_length() * wav.mix_rate if wav.mix_rate > 0 else 0

func set_volumes(music: float, effects: float) -> void:
	music_volume = music
	effects_volume = effects
	if music <= 0.0:
		_music.stop()
	elif _music.playing:
		_music.volume_db = linear_to_db(music)
	elif _music_id != "":
		var id := _music_id
		_music_id = ""
		play_music(id)
