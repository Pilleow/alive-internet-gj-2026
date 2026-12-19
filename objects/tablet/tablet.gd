class_name Tablet
extends CanvasLayer

enum STATES {
	HIDDEN,
	SHOWN
}

const GD_LEVEL := preload("res://objects/gd/levels/geometry_dash_level1.tscn")

@export var phone: Phone
@export var tablet_state := STATES.HIDDEN
@export var scroll_speed := 0.5
@export var attention_increase := 8.0

@onready var hand := $Hand
@onready var frame := $Hand/Frame
@onready var gd_viewport: SubViewport = $Hand/Frame/screenMask/SubViewport

var gd_level: Node
var rotation_on_hidden := 20.0
var transition_time := 1.0


func _ready() -> void:
	show()
	Events.camera_sees_player.connect(check_penalty)
	gd_level = gd_viewport.get_child(0)
	_stop_level()
	Events.attention_span_depleted.connect(_on_attention_span_depleted)

func _on_attention_span_depleted():
	show_tablet()

func _stop_level() -> void:
	gd_viewport.process_mode = Node.PROCESS_MODE_DISABLED

func _restart_level() -> void:
	if is_instance_valid(gd_level):
		gd_viewport.remove_child(gd_level)
		gd_level.queue_free()
	gd_level = GD_LEVEL.instantiate()
	gd_viewport.add_child(gd_level)
	gd_viewport.process_mode = Node.PROCESS_MODE_INHERIT
	
func check_penalty():
	if tablet_state == STATES.SHOWN:
		for cam in get_tree().get_nodes_in_group("policeCamera"):
			if cam.sees_player:
				cam.play_sound()
				Events.police_penalizes_player.emit()
				hide_tablet()
				break

func _physics_process(delta: float) -> void:
	hand.rotation_degrees = sin(Time.get_ticks_msec() / 600.0) / 7.0
	AttentionSpan.add(delta * 2.0)
	if AttentionSpan.value >= AttentionSpan.max_attention_span:
		hide_tablet()
	if transition_time <= 1.0:
		var d = Util.easeOutElastic(transition_time, 3, -10, 5, 1)
		var state_decr = 0
		if tablet_state == STATES.SHOWN:
			state_decr = -20
			d *= -1
		frame.rotation_degrees = -d * rotation_on_hidden + state_decr
		transition_time += delta
		if transition_time > 1.0:
			check_penalty()

func show_tablet() -> void:
	if tablet_state == STATES.SHOWN:
		return
	Audio.set_music_low_pass(Audio.phone_low_pass)
	tablet_state = STATES.SHOWN
	transition_time = 0.0
	_restart_level()

func hide_tablet() -> void:
	if tablet_state == STATES.HIDDEN:
		return
	Audio.clear_music_low_pass(0.7)
	tablet_state = STATES.HIDDEN
	transition_time = 0.0
	_stop_level()
