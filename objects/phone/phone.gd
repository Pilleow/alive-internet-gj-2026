extends CanvasLayer

enum STATES {
	HIDDEN,
	SHOWN
}

@export var phone_state := STATES.HIDDEN
@export var scroll_speed := 0.5
@export var attention_increase := 3.0


@onready var hand := $Hand
@onready var frame := $Hand/Frame
@onready var reels := $Hand/Frame/screenMask/reels
@onready var reel_1 := $Hand/Frame/screenMask/reels/reel1
@onready var reel_2 := $Hand/Frame/screenMask/reels/reel2

var rotation_on_hidden := 20.0
var transition_time := 0.0
var scroll_time := 1.1

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	hand.rotation_degrees = sin(Time.get_ticks_msec()/600.0)/7.0
	
	if transition_time <= 1.0:
		var d = Util.easeOutElastic(transition_time, 3, -10, 5, 1)
		var state_decr = 0
		if phone_state == STATES.SHOWN:
			state_decr = -20
			d *= -1
		frame.rotation_degrees = -d * rotation_on_hidden + state_decr
		transition_time += delta
	
	if scroll_time <= 1.0:
		var d = Util.easeOutQuad(scroll_time)
		reels.position.y = -d * 686.55
		if scroll_time > 1.0:
			reels.position.y = 0
			reel_1.texture = reel_2.texture
			reel_2.flip_h = not reel_2.flip_h
		scroll_time += delta / scroll_speed

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_phone"):
		show_phone() if phone_state == STATES.HIDDEN else hide_phone()
	elif event.is_action_pressed("scroll_phone"):
		if not is_scrolling() and phone_state == STATES.SHOWN:
			scroll_phone()

func is_scrolling():
	return scroll_time <= 1.0

func scroll_phone():
	scroll_time = 0.0
	AttentionSpan.add(attention_increase)

func show_phone():
	phone_state = STATES.SHOWN
	reels.show()
	transition_time = 0.0

func hide_phone():
	phone_state = STATES.HIDDEN
	reels.hide()
	transition_time = 0.0
