extends Node

const BOARD_ID := "brd_564e5426-63c5-4457-a29c-81d230356890"

const SAVE_PATH := "user://profile.cfg"
const STORAGE_KEY := "player_username"

const ADJECTIVES := ["Swift", "Rusty", "Sneaky", "Turbo", "Lucky", "Grumpy", "Silent", "Crazy"]
const NOUNS := ["Driver", "Fox", "Bandit", "Rocket", "Pigeon", "Wheel", "Ghost", "Badger"]

var max = 10000
var min = 0
var value := 0
var username := ""
var is_test := false


func _ready() -> void:
	username = _load_username()
	if username.is_empty():
		username = _generate_username()
		_save_username(username)


func _generate_username() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(OS.get_unique_id() + str(Time.get_unix_time_from_system()))
	return "%s%s%d" % [
		ADJECTIVES[rng.randi() % ADJECTIVES.size()],
		NOUNS[rng.randi() % NOUNS.size()],
		rng.randi_range(100, 999),
	]


func _load_username() -> String:
	if OS.has_feature("web"):
		var stored = JavaScriptBridge.eval(
			"(function(){ try { return localStorage.getItem('%s'); } catch(e) { return null; } })()" % STORAGE_KEY,
			true)
		return stored if stored is String else ""

	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		return cfg.get_value("player", "username", "")
	return ""


func _save_username(name: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
			"(function(){ try { localStorage.setItem('%s', %s); } catch(e) {} })()" % [STORAGE_KEY, JSON.stringify(name)],
			true)
		return

	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)  # keep other saved values if the file already exists
	cfg.set_value("player", "username", name)
	cfg.save(SAVE_PATH)
