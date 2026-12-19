extends Node

const BOARD_ID := "brd_23acf05b-30d3-44ce-81d8-7a0089b9f7af"

const SAVE_PATH := "user://profile.cfg"
const STORAGE_KEY := "player_username"
const BEST_SCORE_STORAGE_KEY := "player_best_score"

const ADJECTIVES := ["Swift", "Rusty", "Sneaky", "Turbo", "Lucky", "Grumpy", "Silent", "Crazy"]
const NOUNS := ["Driver", "Fox", "Bandit", "Rocket", "Pigeon", "Wheel", "Ghost", "Badger"]

var max = 10000
var min = 0
var value := 0
var username := ""
var is_test := false

# true po wczytaniu zapisanych danych – wczesniej setter niczego nie zapisuje
var _loaded := false

## Najlepszy wynik gracza – przypisanie automatycznie zapisuje go w pamieci stalej
var best_score := 0:
	set(new_value):
		best_score = new_value
		if _loaded:
			_save_string(BEST_SCORE_STORAGE_KEY, "best_score", str(new_value))


func _ready() -> void:
	username = _load_string(STORAGE_KEY, "username")
	if username.is_empty():
		username = _generate_username()
		_save_string(STORAGE_KEY, "username", username)

	var stored_best := _load_string(BEST_SCORE_STORAGE_KEY, "best_score")
	best_score = stored_best.to_int() if stored_best.is_valid_int() else 0

	_loaded = true


func _generate_username() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(OS.get_unique_id() + str(Time.get_unix_time_from_system()))
	return "%s%s%d" % [
		ADJECTIVES[rng.randi() % ADJECTIVES.size()],
		NOUNS[rng.randi() % NOUNS.size()],
		rng.randi_range(100, 999),
	]


## Odczyt: na webie z localStorage (storage_key), na desktopie z pliku cfg (sekcja "player", cfg_key)
func _load_string(storage_key: String, cfg_key: String) -> String:
	if OS.has_feature("web"):
		var stored = JavaScriptBridge.eval(
			"(function(){ try { return localStorage.getItem('%s'); } catch(e) { return null; } })()" % storage_key,
			true)
		return stored if stored is String else ""

	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		return str(cfg.get_value("player", cfg_key, ""))
	return ""


## Zapis: na webie do localStorage (storage_key), na desktopie do pliku cfg (sekcja "player", cfg_key)
func _save_string(storage_key: String, cfg_key: String, text: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
			"(function(){ try { localStorage.setItem('%s', %s); } catch(e) {} })()" % [storage_key, JSON.stringify(text)],
			true)
		return

	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)  # keep other saved values if the file already exists
	cfg.set_value("player", cfg_key, text)
	cfg.save(SAVE_PATH)
