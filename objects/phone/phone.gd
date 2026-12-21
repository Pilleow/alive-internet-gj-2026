class_name Phone
extends CanvasLayer

enum STATES {
	HIDDEN,
	SHOWN
}

const REEL_HEIGHT := 686.55
const REELS_DIR := "res://assets/reels/"

@export var tablet: Tablet
@export var phone_state := STATES.HIDDEN
@export var scroll_speed := 0.5
@export var attention_increase := 5.0

@onready var hudHint := $HudHint
@onready var hand := $Hand
@onready var frame := $Hand/Frame
@onready var reels := $Hand/Frame/screenMask/reels
@onready var current_reel: VideoStreamPlayer = $Hand/Frame/screenMask/reels/reel1
@onready var next_reel: VideoStreamPlayer = $Hand/Frame/screenMask/reels/reel2

var rotation_on_hidden := 35.0
var transition_time := 1.0
var scroll_time := 1.1

var reel_paths: Array[String] = []
var bag: Array = []
var disabled := false
var last_path := ""


func _ready() -> void:
	show()
	reel_paths = _find_reels()
	if reel_paths.is_empty():
		push_warning("Brak plików .ogv w " + REELS_DIR)
	current_reel.finished.connect(current_reel.play)
	next_reel.finished.connect(next_reel.play)
	_load_video(current_reel)
	_load_video(next_reel)
	current_reel.play()
	_set_paused(phone_state == STATES.HIDDEN)
	Events.camera_sees_player.connect(check_penalty)
	Events.attention_span_depleted.connect(_on_attention_span_depleted)
	Events.level_completed.connect(hide)
	Events.level_failed.connect(func(_reason): hide())
	Events.enable_phone.connect(_enable)
	Events.disable_phone.connect(_disable)

func _enable():
	disabled = false
	$HudHint.show()

func _disable():
	disabled = true
	hide_phone()
	$HudHint.hide()

func _on_attention_span_depleted():
	hide_phone()


func check_penalty():
	if phone_state == STATES.SHOWN:
		for cam in get_tree().get_nodes_in_group("policeCamera"):
			if cam.sees_player:
				cam.play_sound()
				Events.police_penalizes_player.emit()
				hide_phone()
				break

func _physics_process(delta: float) -> void:
	hand.rotation_degrees = sin(Time.get_ticks_msec() / 600.0) / 7.0
	if phone_state == STATES.SHOWN:
		AttentionSpan.add(attention_increase * max(transition_time, 1) * delta)
	
	if transition_time <= 1.0:
		var d = Util.easeOutElastic(transition_time, 3, -10, 5, 1)
		var state_decr = 0
		if phone_state == STATES.SHOWN:
			state_decr = -35
			d *= -1
		frame.rotation_degrees = -d * rotation_on_hidden + state_decr
		transition_time += delta
		if transition_time > 1.0:
			check_penalty()

	if scroll_time <= 1.0:
		scroll_time += delta / scroll_speed
		var d = Util.easeOutQuad(minf(scroll_time, 1.0))
		reels.position.y = -d * REEL_HEIGHT
		if scroll_time > 1.0:
			_finish_scroll()


func _input(event: InputEvent) -> void:
	if disabled:
		return
	if tablet.tablet_state == Tablet.STATES.HIDDEN:
		if event.is_action_pressed("open_phone") and phone_state == STATES.HIDDEN:
			show_phone()
		if event.is_action_pressed("close_phone") and phone_state == STATES.SHOWN:
			hide_phone()
	if event.is_action_pressed("scroll_phone"):
		if not is_scrolling() and phone_state == STATES.SHOWN:
			scroll_phone()


func is_scrolling() -> bool:
	return scroll_time <= 1.0


func scroll_phone() -> void:
	scroll_time = 0.0
	next_reel.play()


func show_phone() -> void:
	hudHint.hide()
	Audio.set_music_low_pass(Audio.phone_low_pass)
	Events.phone_show.emit()
	phone_state = STATES.SHOWN
	reels.show()
	_set_paused(false)
	transition_time = 0.0


func hide_phone() -> void:
	hudHint.show()
	Audio.clear_music_low_pass()
	Events.phone_hide.emit()
	phone_state = STATES.HIDDEN
	reels.hide()
	_set_paused(true)
	transition_time = 0.0


func _finish_scroll() -> void:
	reels.position.y = 0.0
	current_reel.stop()
	var old_reel := current_reel
	current_reel = next_reel
	next_reel = old_reel
	current_reel.position.y -= REEL_HEIGHT
	next_reel.position.y += REEL_HEIGHT
	_load_video(next_reel)


func _load_video(reel: VideoStreamPlayer) -> void:
	var path := _next_reel_path()
	if path.is_empty():
		return
	reel.stream = load(path)


func _next_reel_path() -> String:
	if reel_paths.is_empty():
		return ""
	if bag.is_empty():
		bag = reel_paths.duplicate()
		bag.shuffle()
		if bag.size() > 1 and bag.back() == last_path:
			bag.push_front(bag.pop_back())
	last_path = bag.pop_back()
	return last_path


func _find_reels() -> Array[String]:
	var result: Array[String] = []
	for file in DirAccess.get_files_at(REELS_DIR):
		var clean: String = file.trim_suffix(".import").trim_suffix(".remap")
		var path := REELS_DIR + clean
		if clean.get_extension().to_lower() == "ogv" and not result.has(path):
			result.append(path)
	return result


func _set_paused(value: bool) -> void:
	current_reel.paused = value
	next_reel.paused = value
