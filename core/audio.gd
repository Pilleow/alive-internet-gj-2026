extends Node
## dzwieki i muzyka z kazdego miejsca: Audio.play_sfx(stream)
## sfx z puli odtwarzaczy, muzyka na dwoch odtwarzaczach do crossfade

const BUS_MASTER := &"Master"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"

const AUDIO_EXTENSIONS := ["wav", "ogg", "mp3"]

const SFX_POOL_SIZE := 12

# tyle db to dla ucha cisza, nizej tween nic nie zmienia
const SILENT_DB := -60.0

# powyzej tego ucho i tak nic nie slyszy, czyli filtr "wylaczony"
const LOW_PASS_OFF_HZ := 20500.0
var menu_low_pass = 600.0
var phone_low_pass = 100.0

# folder -> lista sciezek, zeby nie czytac dysku przy kazdym dzwieku
var _folder_cache: Dictionary = {}
# folder -> ostatnio wylosowana sciezka, zeby nie bylo dwa razy tego samego
var _last_random: Dictionary = {}

var _low_pass: AudioEffectLowPassFilter
var _low_pass_index := -1
var _low_pass_tween: Tween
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
	# na webie bez watkow domyslny tryb Sample omija efekty busa (low pass nie dziala)
	# Stream puszcza muzyke przez mikser Godota, wiec filtr dziala tez w przegladarce
	_music_a.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	_music_b.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	_music_a.finished.connect(_on_music_finished.bind(_music_a))
	_music_b.finished.connect(_on_music_finished.bind(_music_b))
	_current_music = _music_a
	set_bus_volume(BUS_MUSIC, 0.35)
	set_bus_volume(BUS_SFX, 0.5)
	_setup_low_pass()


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


func get_random_stream(folder: String) -> AudioStream:
	var paths := _get_audio_paths(folder)
	if paths.is_empty():
		push_warning("Audio: brak dzwiekow w %s" % folder)
		return null
	var path: String = paths.pick_random()
	if paths.size() > 1:
		while path == _last_random.get(folder, ""):
			path = paths.pick_random()
	_last_random[folder] = path
	return load(path) as AudioStream


func play_random_sfx(folder: String, volume_db: float = 0.0) -> void:
	play_sfx(get_random_stream(folder), volume_db)


func _get_audio_paths(folder: String) -> Array[String]:
	if _folder_cache.has(folder):
		return _folder_cache[folder]
	var paths: Array[String] = []
	var dir := DirAccess.open(folder)
	if dir == null:
		push_error("Audio: nie ma folderu %s" % folder)
		return paths
	for file in dir.get_files():
		# po eksporcie w folderze sa tylko pliki .import / .remap, oryginaly znikaja
		file = file.trim_suffix(".remap").trim_suffix(".import")
		if file.get_extension().to_lower() not in AUDIO_EXTENSIONS:
			continue
		var path := folder.path_join(file)
		if not paths.has(path):
			paths.append(path)
	_folder_cache[folder] = paths
	return paths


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


## tlumi muzyke, np. 800 w pauzie, 300 = jak zza sciany
func set_music_low_pass(cutoff_hz: float, fade_time: float = 0.3) -> void:
	_set_low_pass_enabled(true)
	_tween_low_pass(cutoff_hz, fade_time)


## wraca do czystej muzyki, po fadzie wylacza efekt zeby nie liczyl na darmo
func clear_music_low_pass(fade_time: float = 0.3) -> void:
	_tween_low_pass(LOW_PASS_OFF_HZ, fade_time)
	_low_pass_tween.tween_callback(_set_low_pass_enabled.bind(false))


# bierze filtr z busa jak ktos dodal go w edytorze, inaczej tworzy nowy
func _setup_low_pass() -> void:
	var bus := AudioServer.get_bus_index(BUS_MUSIC)
	for i in AudioServer.get_bus_effect_count(bus):
		var effect := AudioServer.get_bus_effect(bus, i)
		if effect is AudioEffectLowPassFilter:
			_low_pass = effect
			_low_pass_index = i
			break
	if _low_pass == null:
		_low_pass = AudioEffectLowPassFilter.new()
		AudioServer.add_bus_effect(bus, _low_pass)
		_low_pass_index = AudioServer.get_bus_effect_count(bus) - 1
	_low_pass.cutoff_hz = LOW_PASS_OFF_HZ
	_set_low_pass_enabled(false)


func _set_low_pass_enabled(enabled: bool) -> void:
	var bus := AudioServer.get_bus_index(BUS_MUSIC)
	AudioServer.set_bus_effect_enabled(bus, _low_pass_index, enabled)


# tween po logarytmie, bo liniowo w Hz caly efekt dzieje sie w ostatniej chwili
func _tween_low_pass(target_hz: float, fade_time: float) -> void:
	if _low_pass_tween != null:
		_low_pass_tween.kill()
	_low_pass_tween = create_tween()
	_low_pass_tween.tween_method(
		func(v: float) -> void: _low_pass.cutoff_hz = exp(v),
		log(_low_pass.cutoff_hz),
		log(target_hz),
		fade_time
	)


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
