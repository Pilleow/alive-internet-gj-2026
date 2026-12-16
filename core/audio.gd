extends Node
## dzwieki i muzyka z kazdego miejsca: Audio.play_sfx(stream)
## sfx z puli odtwarzaczy, muzyka na dwoch odtwarzaczach do crossfade

const BUS_MASTER := &"Master"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"

const SFX_POOL_SIZE := 12
# tyle db to dla ucha cisza, nizej tween nic nie zmienia
const SILENT_DB := -60.0

var _sfx_players: Array[AudioStreamPlayer] = []
var _next_sfx: int = 0
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _current_music: AudioStreamPlayer
var _music_tween: Tween


func _ready() -> void:
	# muzyka i dzwieki menu graja tez w pauzie
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in SFX_POOL_SIZE:
		_sfx_players.append(_make_player(BUS_SFX))
	_music_a = _make_player(BUS_MUSIC)
	_music_b = _make_player(BUS_MUSIC)
	_music_a.finished.connect(_on_music_finished.bind(_music_a))
	_music_b.finished.connect(_on_music_finished.bind(_music_b))
	_current_music = _music_a


## null nic nie robi, wiec mozna wolac z pustym @export
## jak gra 12 dzwiekow naraz, najstarszy sie urywa
func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player := _sfx_players[_next_sfx]
	_next_sfx = (_next_sfx + 1) % SFX_POOL_SIZE
	player.stream = stream
	player.volume_db = volume_db
	player.play()


## ten sam utwor co gra teraz nie zaczyna sie od nowa, null wycisza
func play_music(stream: AudioStream, fade_time: float = 1.0) -> void:
	if stream == null:
		stop_music(fade_time)
		return
	if _current_music.stream == stream and _current_music.playing:
		return
	var old := _current_music
	_current_music = _other_music_player()
	_current_music.stream = stream
	_current_music.volume_db = SILENT_DB
	_current_music.play()
	_start_music_tween()
	_music_tween.tween_property(_current_music, "volume_db", 0.0, fade_time)
	_fade_out(old, fade_time)


func stop_music(fade_time: float = 1.0) -> void:
	var old := _current_music
	# podmiana od razu, zeby play_music w trakcie wyciszania zadzialal
	_current_music = _other_music_player()
	# pusty tween sypie bledem w konsoli
	if not old.playing:
		return
	_start_music_tween()
	_fade_out(old, fade_time)


## linear od 0 do 1, tak jak suwak w ustawieniach
func set_bus_volume(bus: StringName, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_linear(index, linear)


func get_bus_volume(bus: StringName) -> float:
	var index := AudioServer.get_bus_index(bus)
	return AudioServer.get_bus_volume_linear(index)


func _make_player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _other_music_player() -> AudioStreamPlayer:
	if _current_music == _music_a:
		return _music_b
	return _music_a


func _start_music_tween() -> void:
	if _music_tween != null:
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.set_parallel(true)


func _fade_out(player: AudioStreamPlayer, fade_time: float) -> void:
	if not player.playing:
		return
	_music_tween.tween_property(player, "volume_db", SILENT_DB, fade_time)
	var stop_step := _music_tween.tween_callback(player.stop)
	stop_step.set_delay(fade_time)


# zapetla muzyke nawet jak ktos zapomni wlaczyc Loop w imporcie
func _on_music_finished(player: AudioStreamPlayer) -> void:
	if player == _current_music:
		player.play()
