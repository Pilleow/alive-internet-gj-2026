extends Node
## przeplyw gry: menu, poziomy, pauza, przegrana, przejscia miedzy scenami
## liste poziomow ustawiasz w core/game.tscn, pierwszy na liscie = pierwszy w grze

## poziomy po kolei, po ostatnim jest win_scene
@export var levels: Array[PackedScene] = []
@export var main_menu_scene: PackedScene
@export var input_tutorial_scene: PackedScene
@export var win_scene: PackedScene
## ile sekund po przegranej zanim wyskoczy ekran przegranej
@export var lose_screen_delay: float = 0.8
@onready var shader = $Shader/ColorRect

## true gdy gramy poziom, false w menu
var is_in_level: bool = false
var ended := false
var first_play := true

var _is_changing: bool = false

@onready var _hud_slot: Control = $UI/HudSlot
@onready var _pause_menu: Control = $UI/PauseMenu
@onready var _lose_screen: Control = $UI/LoseScreen
@onready var _transition: SceneTransition = $UI/Transition


func _ready() -> void:
	Events.level_failed.connect(_on_level_failed)
	Events.level_completed.connect(_on_level_completed)
	_hide_overlays()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.PAUSE) and _can_pause():
		get_viewport().set_input_as_handled()
		toggle_pause()


## nowa gra od pierwszego poziomu z listy
func start_game() -> void:
	RunState.reset()
	if first_play:
		first_play = false
		change_scene(input_tutorial_scene)
	else:
		if levels.is_empty():
			push_error("Game.levels jest puste, dodaj poziomy w core/game.tscn")
			return
		change_scene(levels[0])


func go_to_main_menu() -> void:
	change_scene(main_menu_scene)


## od poczatku poziomu, RunState wraca do stanu z wejscia
func restart_level() -> void:
	RunState.restore_level_start()
	var path := get_tree().current_scene.scene_file_path
	change_scene(load(path) as PackedScene)


## poziom spoza listy (np F6) wraca do menu
func go_to_next_level() -> void:
	var index := _current_level_index()
	if index == -1:
		go_to_main_menu()
	elif index + 1 < levels.size():
		change_scene(levels[index + 1])
	else:
		change_scene(win_scene)


## zaslania, podmienia scene, odslania; w trakcie nic innego sie nie zmieni
func change_scene(scene: PackedScene) -> void:
	if _is_changing or scene == null:
		return
	_is_changing = true
	await _transition.cover()
	get_tree().paused = false
	is_in_level = false
	_hide_overlays()
	get_tree().change_scene_to_packed(scene)
	await get_tree().scene_changed
	await _transition.reveal()
	_is_changing = false


## wola Level w _ready, dzieki temu F6 na poziomie dziala jak w grze
func start_level(level: Level) -> void:
	is_in_level = true
	_show_hud(level.hud_scene)
	InputHints.use_crosshair(level.use_crosshair)
	Audio.play_music(level.music)
	RunState.remember_level_start()


func toggle_pause() -> void:
	set_paused(not get_tree().paused)


func set_paused(paused: bool) -> void:
	get_tree().paused = paused
	_pause_menu.visible = paused
	InputHints.use_crosshair(not paused and _current_level_wants_crosshair())


func _can_pause() -> bool:
	return is_in_level and not _is_changing and not _lose_screen.visible


func _hide_overlays() -> void:
	_clear_hud()
	_pause_menu.hide()
	_lose_screen.hide()
	InputHints.use_crosshair(false)


# HUD jest wlasnoscia poziomu, Game tylko go trzyma nad gra
func _show_hud(hud_scene: PackedScene) -> void:
	_clear_hud()
	if hud_scene != null:
		_hud_slot.add_child(hud_scene.instantiate())


func _clear_hud() -> void:
	for child in _hud_slot.get_children():
		child.queue_free()


func _current_level_index() -> int:
	var path := get_tree().current_scene.scene_file_path
	for i in levels.size():
		if levels[i].resource_path == path:
			return i
	return -1


func _current_level_wants_crosshair() -> bool:
	var level := get_tree().current_scene as Level
	return level != null and level.use_crosshair


func _on_level_failed(reason) -> void:
	if not is_in_level or _is_changing:
		return
	get_tree().paused = true
	_pause_menu.hide()
	_lose_screen.show()
	_lose_screen.set_reason(reason)
	InputHints.use_crosshair(false)


func _on_level_completed() -> void:
	go_to_next_level()
